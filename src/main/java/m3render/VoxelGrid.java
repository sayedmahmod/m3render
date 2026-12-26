package m3render;

import java.nio.ByteBuffer;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.atomic.AtomicBoolean;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.core.BlockPos;
import net.minecraft.core.SectionPos;
import net.minecraft.tags.BlockTags;
import net.minecraft.tags.FluidTags;
import net.minecraft.world.level.LightLayer;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.VegetationBlock;
import net.minecraft.world.level.block.CarpetBlock;
import net.minecraft.world.level.block.RenderShape;
import net.minecraft.world.level.block.SnowLayerBlock;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.chunk.DataLayer;
import net.minecraft.world.level.chunk.LevelChunk;
import net.minecraft.world.level.chunk.LevelChunkSection;
import net.minecraft.world.level.lighting.LayerLightEventListener;
import net.minecraft.world.level.lighting.LevelLightEngine;
import net.minecraft.world.phys.Vec3;

/**
 * A world occupancy and light volume around the player, handed to Metal as one
 * RGBA8 3D texture. This is what lets the compute pass trace real sun shadows
 * and read block/sky light, instead of only seeing the finished camera image.
 *
 * <p>Channels per voxel: R = opacity, G = block light, B = sky light,
 * A = material (255 for water, 128 for other fluids, 64 for crossed plant
 * models, 32 for cobblestone, 40 for other carved blocks, 42 for wood, 44 for
 * dirt paths and 48 for sand, see {@link BlockRelief}; 80 soil, 88 gravel,
 * 96 leaves and carpets, 104 snow and ice, see {@link RainPuddles}; 145 to 159
 * lamps and fires with their light level), so the
 * shader can distinguish them without a material buffer.
 *
 * <p>A second RGBA8 volume of the same size holds plant models only: R and the
 * low nibble of G are the {@link PlantModels} id, the high nibble of G the
 * downward model offset in 1/60 block, and B/A the signed X/Z offset in 1/256
 * block. With the exact offset and quads, a flower's shadow lines up with the
 * flower Minecraft draws.
 *
 * <p>Two update paths:
 * <ul>
 * <li>A <b>full</b> rebuild when the player has walked far enough that the
 * volume has to recentre. ~25 ms on a worker thread.</li>
 * <li>A <b>partial</b> rebuild whenever blocks or light change inside the
 * volume (a torch placed, a crater blown, lava flowing). Only the affected
 * columns are re-read and only that box is uploaded, so a torch shows up in the
 * Metal lighting within a few frames instead of the next time the volume
 * happens to be rebuilt.</li>
 * </ul>
 *
 * <p>The volume lives in a buffer the GPU reads directly
 * ({@link MetalBackend#sharedBuffer}). Only the worker thread writes it, and
 * only while no finished build waits for its upload and the GPU is not copying
 * out of it, so the render thread never waits for either side.
 */
public final class VoxelGrid {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");

    /**
     * 1 voxel is 1 block. Minecraft terrain is wide and thin, so a cube wastes
     * most of its range on empty sky; this reaches +/-96 blocks horizontally
     * and +/-48 vertically for about the same memory.
     */
    /** Plus the light level: blocks that shine by themselves. */
    private static final int MATERIAL_LAMP = 144;
    public static final int DIM_XZ = 192;
    public static final int DIM_Y = 128;
    private static final int HALF_XZ = DIM_XZ / 2;
    /**
     * The volume sits mostly below the camera. Centring it wasted half the
     * vertical range on empty sky while the ocean at y=62 fell out the bottom,
     * which is what put every coverage miss on the Y axis.
     */
    private static final int BELOW_Y = 96;
    private static final int BYTES = DIM_XZ * DIM_Y * DIM_XZ * 4;
    /** Recentre once the player has left this many blocks of the current centre. */
    private static final int RECENTER_DISTANCE = 12;
    private static final long MIN_REBUILD_NANOS = 250_000_000L;
    /** Chunks are still streaming when the first world frame reaches us. */
    private static final long INCOMPLETE_RETRY_NANOS = 750_000_000L;
    /** Partial rebuilds are cheap; this only coalesces bursts of block updates. */
    private static final long DIRTY_REBUILD_NANOS = 45_000_000L;
    /**
     * Light spreads 15 blocks from a change, and a removed roof changes sky
     * light all the way down the column, so a dirty block widens to this
     * horizontally and to the whole height of the volume.
     */
    private static final int LIGHT_REACH = 16;

    private static final Object DIRTY_LOCK = new Object();
    private static boolean dirty;
    private static int dirtyMinX;
    private static int dirtyMinY;
    private static int dirtyMinZ;
    private static int dirtyMaxX;
    private static int dirtyMaxY;
    private static int dirtyMaxZ;
    private static volatile int boundsMinX = Integer.MIN_VALUE;
    private static volatile int boundsMinY;
    private static volatile int boundsMinZ;
    private static volatile int boundsMaxX = Integer.MIN_VALUE;
    private static volatile int boundsMaxY;
    private static volatile int boundsMaxZ;

    private final AtomicBoolean building = new AtomicBoolean();
    private final ExecutorService worker = Workers.single("m3render-voxels", Thread.NORM_PRIORITY - 1);
    private ByteBuffer mirror;
    private ByteBuffer plantMirror;
    private ClientLevel level;
    /** Counts worlds and dimensions; a build that was started in another one is dropped. */
    private int epoch;
    private volatile int pendingEpoch;
    private int plantGeneration;
    private volatile boolean pendingFull;
    private volatile boolean pendingRegion;
    private volatile int pendingX;
    private volatile int pendingY;
    private volatile int pendingZ;
    private volatile int regionX;
    private volatile int regionY;
    private volatile int regionZ;
    private volatile int regionW;
    private volatile int regionH;
    private volatile int regionD;
    private volatile boolean retryFull;
    private volatile long retryFullAfterNanos;

    private int originX = Integer.MIN_VALUE;
    private int originY;
    private int originZ;
    private boolean valid;
    private long lastBuildNanos;
    private long lastBuildMillis;
    private long lastRegionMillis;
    private int builds;
    private int regionBuilds;
    private static volatile int lastSolid;
    private static volatile int lastLit;
    private static volatile int lastMissingChunks;

    public int originX() {
        return originX;
    }

    public int originY() {
        return originY;
    }

    public int originZ() {
        return originZ;
    }

    public boolean valid() {
        return valid;
    }

    /** Marks the whole volume dirty. Cheap to call; the rebuild is coalesced. */
    public static void requestRebuild() {
        if (boundsMinX == Integer.MIN_VALUE) {
            return;
        }
        markDirty(boundsMinX, boundsMinY, boundsMinZ, boundsMaxX, boundsMaxY, boundsMaxZ);
    }

    /**
     * A block or its light changed. Called from the client light engine hooks
     * on whatever thread they run on; anything outside the current volume is
     * ignored.
     */
    public static void markBlockDirty(int x, int y, int z) {
        WaterMap.markBlockDirty(x, z);
        int minX = boundsMinX;
        if (minX == Integer.MIN_VALUE) {
            return;
        }
        if (x < minX - LIGHT_REACH || x > boundsMaxX + LIGHT_REACH
            || z < boundsMinZ - LIGHT_REACH || z > boundsMaxZ + LIGHT_REACH
            || y < boundsMinY - LIGHT_REACH || y > boundsMaxY + LIGHT_REACH) {
            return;
        }
        markDirty(x - LIGHT_REACH, boundsMinY, z - LIGHT_REACH, x + LIGHT_REACH, boundsMaxY, z + LIGHT_REACH);
    }

    /** A whole 16x16x16 section of light data arrived from the server. */
    public static void markSectionDirty(int sectionX, int sectionY, int sectionZ) {
        int minX = boundsMinX;
        if (minX == Integer.MIN_VALUE) {
            return;
        }
        int x0 = sectionX << 4;
        int y0 = sectionY << 4;
        int z0 = sectionZ << 4;
        if (x0 + 15 < minX || x0 > boundsMaxX || z0 + 15 < boundsMinZ || z0 > boundsMaxZ
            || y0 + 15 < boundsMinY || y0 > boundsMaxY) {
            return;
        }
        markDirty(x0, y0, z0, x0 + 15, y0 + 15, z0 + 15);
    }

    private static void markDirty(int x0, int y0, int z0, int x1, int y1, int z1) {
        synchronized (DIRTY_LOCK) {
            if (!dirty) {
                dirty = true;
                dirtyMinX = x0;
                dirtyMinY = y0;
                dirtyMinZ = z0;
                dirtyMaxX = x1;
                dirtyMaxY = y1;
                dirtyMaxZ = z1;
            } else {
                dirtyMinX = Math.min(dirtyMinX, x0);
                dirtyMinY = Math.min(dirtyMinY, y0);
                dirtyMinZ = Math.min(dirtyMinZ, z0);
                dirtyMaxX = Math.max(dirtyMaxX, x1);
                dirtyMaxY = Math.max(dirtyMaxY, y1);
                dirtyMaxZ = Math.max(dirtyMaxZ, z1);
            }
        }
    }

    public String stats() {
        return "dim=" + DIM_XZ + "x" + DIM_Y + "x" + DIM_XZ
            + " origin=" + originX + "," + originY + "," + originZ
            + " builds=" + builds + " lastBuildMs=" + lastBuildMillis
            + " regionBuilds=" + regionBuilds + " lastRegionMs=" + lastRegionMillis
            + " valid=" + valid
            + " solidVoxels=" + lastSolid + " litVoxels=" + lastLit
            + " missingChunks=" + lastMissingChunks;
    }

    /**
     * Uploads a finished grid or region if one is waiting and kicks off the
     * next build. Only the upload touches the render thread.
     */
    public void update(ClientLevel level, double camX, double camY, double camZ) {
        if (mirror == null) {
            mirror = MetalBackend.sharedBuffer(MetalBackend.BUFFER_VOXELS, BYTES);
            plantMirror = MetalBackend.sharedBuffer(MetalBackend.BUFFER_PLANTS, BYTES);
            if (mirror == null || plantMirror == null) {
                mirror = null;
                return;
            }
        }
        if (level != this.level) {
            // Another world or dimension: nothing in the volume belongs to it.
            this.level = level;
            epoch++;
            valid = false;
            retryFull = false;
            boundsMinX = Integer.MIN_VALUE;
            synchronized (DIRTY_LOCK) {
                dirty = false;
            }
        }
        if (pendingFull) {
            pendingFull = false;
            if (pendingEpoch == epoch) {
                originX = pendingX;
                originY = pendingY;
                originZ = pendingZ;
                MetalBackend.uploadVoxels(DIM_XZ, DIM_Y);
                valid = true;
                publishBounds();
            }
        } else if (pendingRegion) {
            pendingRegion = false;
            if (valid && pendingEpoch == epoch) {
                MetalBackend.uploadVoxelRegion(DIM_XZ, DIM_Y, regionX, regionY, regionZ, regionW, regionH, regionD);
            }
        }
        int wantX = (int) Math.floor(camX) - HALF_XZ;
        int wantY = (int) Math.floor(camY) - BELOW_Y;
        int wantZ = (int) Math.floor(camZ) - HALF_XZ;
        long now = System.nanoTime();
        boolean far = !valid
            || Math.abs(wantX - originX) > RECENTER_DISTANCE
            || Math.abs(wantY - originY) > RECENTER_DISTANCE
            || Math.abs(wantZ - originZ) > RECENTER_DISTANCE
            || chunksArrived(level, now)
            // Resources reloaded: every stored plant id refers to the old table.
            || plantGeneration != PlantModels.generation();
        boolean wantDirty;
        synchronized (DIRTY_LOCK) {
            wantDirty = dirty;
        }
        if (!far && !wantDirty) {
            return;
        }
        long wait = far ? MIN_REBUILD_NANOS : DIRTY_REBUILD_NANOS;
        if (now - lastBuildNanos < wait) {
            return;
        }
        if (MetalBackend.uploadBusy(MetalBackend.BUFFER_VOXELS) || !building.compareAndSet(false, true)) {
            return;
        }
        if (pendingFull || pendingRegion) {
            // A build finished since the check at the top. Its data still sits
            // in the mirror and must reach the GPU before the next one writes.
            building.set(false);
            return;
        }
        lastBuildNanos = now;
        if (far) {
            synchronized (DIRTY_LOCK) {
                // The full build reads everything; whatever was dirty is covered.
                dirty = false;
            }
            plantGeneration = PlantModels.generation();
            startFull(level, wantX, wantY, wantZ);
            return;
        }
        int x0;
        int y0;
        int z0;
        int x1;
        int y1;
        int z1;
        synchronized (DIRTY_LOCK) {
            dirty = false;
            x0 = dirtyMinX;
            y0 = dirtyMinY;
            z0 = dirtyMinZ;
            x1 = dirtyMaxX;
            y1 = dirtyMaxY;
            z1 = dirtyMaxZ;
        }
        // Clip to the volume, in grid coordinates.
        int gx0 = Math.max(x0 - originX, 0);
        int gy0 = Math.max(y0 - originY, 0);
        int gz0 = Math.max(z0 - originZ, 0);
        int gx1 = Math.min(x1 - originX, DIM_XZ - 1);
        int gy1 = Math.min(y1 - originY, DIM_Y - 1);
        int gz1 = Math.min(z1 - originZ, DIM_XZ - 1);
        if (gx1 < gx0 || gy1 < gy0 || gz1 < gz0) {
            building.set(false);
            return;
        }
        startRegion(level, gx0, gy0, gz0, gx1, gy1, gz1);
    }

    /**
     * Whether a volume that was built with chunks missing is worth building
     * again. At the edge of the loaded world some stay missing for good, so
     * this looks for chunks that have come in instead of rebuilding on a timer.
     */
    private boolean chunksArrived(ClientLevel level, long now) {
        if (!retryFull || now < retryFullAfterNanos) {
            return false;
        }
        int missing = 0;
        for (int cx = originX >> 4; cx <= (originX + DIM_XZ - 1) >> 4; cx++) {
            for (int cz = originZ >> 4; cz <= (originZ + DIM_XZ - 1) >> 4; cz++) {
                if (level.getChunkSource().getChunk(cx, cz, false) == null) {
                    missing++;
                }
            }
        }
        if (missing < lastMissingChunks) {
            return true;
        }
        retryFullAfterNanos = now + INCOMPLETE_RETRY_NANOS;
        return false;
    }

    private void publishBounds() {
        boundsMinY = originY;
        boundsMinZ = originZ;
        boundsMaxX = originX + DIM_XZ - 1;
        boundsMaxY = originY + DIM_Y - 1;
        boundsMaxZ = originZ + DIM_XZ - 1;
        // Written last: markBlockDirty treats MIN_VALUE as "no volume yet".
        boundsMinX = originX;
    }

    private void startFull(ClientLevel level, int wantX, int wantY, int wantZ) {
        int buildEpoch = epoch;
        worker.execute(() -> {
            long start = System.currentTimeMillis();
            try {
                lastSolid = 0;
                lastLit = 0;
                int missing = fill(level, wantX, wantY, wantZ, mirror, plantMirror,
                    0, 0, 0, DIM_XZ - 1, DIM_Y - 1, DIM_XZ - 1, true);
                lastMissingChunks = missing;
                retryFull = missing > 0;
                retryFullAfterNanos = System.nanoTime() + INCOMPLETE_RETRY_NANOS;
                pendingX = wantX;
                pendingY = wantY;
                pendingZ = wantZ;
                pendingEpoch = buildEpoch;
                pendingFull = true;
                builds++;
                lastBuildMillis = System.currentTimeMillis() - start;
            } catch (Throwable error) {
                LOGGER.warn("voxel build failed", error);
            } finally {
                building.set(false);
            }
        });
    }

    private void startRegion(ClientLevel level, int gx0, int gy0, int gz0, int gx1, int gy1, int gz1) {
        int ox = originX;
        int oy = originY;
        int oz = originZ;
        int buildEpoch = epoch;
        worker.execute(() -> {
            long start = System.currentTimeMillis();
            try {
                fill(level, ox, oy, oz, mirror, plantMirror, gx0, gy0, gz0, gx1, gy1, gz1, false);
                regionX = gx0;
                regionY = gy0;
                regionZ = gz0;
                regionW = gx1 - gx0 + 1;
                regionH = gy1 - gy0 + 1;
                regionD = gz1 - gz0 + 1;
                pendingEpoch = buildEpoch;
                pendingRegion = true;
                regionBuilds++;
                lastRegionMillis = System.currentTimeMillis() - start;
            } catch (Throwable error) {
                LOGGER.warn("voxel region build failed", error);
            } finally {
                building.set(false);
            }
        });
    }

    /**
     * Fills the grid box [g0, g1] (inclusive, grid coordinates) from the world.
     * Sections are read concurrently the same way chunk meshing does it; a torn
     * read costs one stale voxel for one rebuild.
     */
    private static int fill(
        ClientLevel level,
        int ox,
        int oy,
        int oz,
        ByteBuffer out,
        ByteBuffer plantOut,
        int gx0,
        int gy0,
        int gz0,
        int gx1,
        int gy1,
        int gz1,
        boolean countStats
    ) {
        LevelLightEngine lighting = level.getLightEngine();
        LayerLightEventListener blockLayer = lighting.getLayerListener(LightLayer.BLOCK);
        LayerLightEventListener skyLayer = lighting.getLayerListener(LightLayer.SKY);
        int minCX = (ox + gx0) >> 4;
        int maxCX = (ox + gx1) >> 4;
        int minCZ = (oz + gz0) >> 4;
        int maxCZ = (oz + gz1) >> 4;
        int minSY = (oy + gy0) >> 4;
        int maxSY = (oy + gy1) >> 4;
        byte[] row = new byte[16 * 4];
        byte[] plantRow = new byte[16 * 4];
        BlockPos.MutableBlockPos cursor = new BlockPos.MutableBlockPos();
        // Without data the overworld counts as open sky, so unloaded space
        // never throws a phantom shadow; the Nether and the End have no sky.
        byte noSkyData = (byte) (level.dimensionType().hasSkyLight() ? 255 : 0);
        int missingChunks = 0;
        for (int cx = minCX; cx <= maxCX; cx++) {
            for (int cz = minCZ; cz <= maxCZ; cz++) {
                LevelChunk chunk = level.getChunkSource().getChunk(cx, cz, false);
                if (chunk == null) {
                    missingChunks++;
                }
                LevelChunkSection[] sections = chunk != null ? chunk.getSections() : null;
                for (int sy = minSY; sy <= maxSY; sy++) {
                    LevelChunkSection section = null;
                    if (sections != null) {
                        int index = chunk.getSectionIndexFromSectionY(sy);
                        if (index >= 0 && index < sections.length) {
                            section = sections[index];
                        }
                    }
                    SectionPos pos = SectionPos.of(cx, sy, cz);
                    DataLayer blockData = blockLayer.getDataLayerData(pos);
                    DataLayer skyData = skyLayer.getDataLayerData(pos);
                    boolean empty = section == null || section.hasOnlyAir();
                    fillSection(out, plantOut, row, plantRow, cursor, ox, oy, oz, cx, sy, cz,
                        empty ? null : section, blockData, skyData, noSkyData,
                        gx0, gy0, gz0, gx1, gy1, gz1, countStats);
                }
            }
        }
        return missingChunks;
    }

    private static void fillSection(
        ByteBuffer out,
        ByteBuffer plantOut,
        byte[] row,
        byte[] plantRow,
        BlockPos.MutableBlockPos cursor,
        int ox,
        int oy,
        int oz,
        int cx,
        int sy,
        int cz,
        LevelChunkSection section,
        DataLayer blockData,
        DataLayer skyData,
        byte noSkyData,
        int gx0,
        int gy0,
        int gz0,
        int gx1,
        int gy1,
        int gz1,
        boolean countStats
    ) {
        int solid = 0;
        int lit = 0;
        for (int ly = 0; ly < 16; ly++) {
            int gy = ((sy << 4) + ly) - oy;
            if (gy < gy0 || gy > gy1) {
                continue;
            }
            for (int lz = 0; lz < 16; lz++) {
                int gz = ((cz << 4) + lz) - oz;
                if (gz < gz0 || gz > gz1) {
                    continue;
                }
                int rowBase = ((gz * DIM_Y) + gy) * DIM_XZ;
                int lxStart = Math.max(0, gx0 - ((cx << 4) - ox));
                int lxEnd = Math.min(15, gx1 - ((cx << 4) - ox));
                if (lxEnd < lxStart) {
                    continue;
                }
                int n = 0;
                for (int lx = lxStart; lx <= lxEnd; lx++) {
                    int opacity = 0;
                    int material = 0;
                    int plantId = 0;
                    Vec3 plantOffset = Vec3.ZERO;
                    if (section != null) {
                        BlockState state = section.getBlockState(lx, ly, lz);
                        opacity = opacityOf(state);
                        // Keep lava distinct from water. The old all-fluid flag
                        // sent lava through the blue water/reflection path.
                        if (isWaterPlant(state)) {
                            // Kelp, seagrass and coral stand in water, but the
                            // pixel is the plant: its texture, not the water.
                            material = 64;
                            plantId = PlantModels.idOf(state);
                        } else if (state.getFluidState().is(FluidTags.WATER)) {
                            material = 255;
                        } else if (!state.getFluidState().isEmpty()) {
                            material = 128;
                        } else if (state.getBlock() instanceof VegetationBlock) {
                            material = 64;
                            plantId = PlantModels.idOf(state);
                            if (plantId != 0) {
                                plantOffset = state.getOffset(cursor.set((cx << 4) + lx, (sy << 4) + ly, (cz << 4) + lz));
                            }
                        } else if (isCobblestone(state)) {
                            material = BlockRelief.MATERIAL_COBBLE;
                        } else {
                            material = BlockRelief.voxelMaterial(state);
                            int light = state.getLightEmission();
                            if (light > 0 && !BlockRelief.isCarved(material)) {
                                material = MATERIAL_LAMP + light;
                            }
                        }
                    }
                    if (opacity > 0) {
                        solid++;
                    }
                    byte sky = skyData != null ? (byte) (skyData.get(lx, ly, lz) * 17) : noSkyData;
                    row[n] = (byte) opacity;
                    row[n + 1] = (byte) (blockData != null ? blockData.get(lx, ly, lz) * 17 : 0);
                    row[n + 2] = sky;
                    row[n + 3] = (byte) material;
                    int dropY = Math.min(15, (int) Math.round(-plantOffset.y * 60.0));
                    plantRow[n] = (byte) plantId;
                    plantRow[n + 1] = (byte) (((plantId >> 8) & 15) | (Math.max(dropY, 0) << 4));
                    plantRow[n + 2] = (byte) Math.max(-127, Math.min(127, (int) Math.round(plantOffset.x * 256.0)));
                    plantRow[n + 3] = (byte) Math.max(-127, Math.min(127, (int) Math.round(plantOffset.z * 256.0)));
                    if (sky != 0) {
                        lit++;
                    }
                    n += 4;
                }
                int gx = ((cx << 4) + lxStart) - ox;
                out.put((rowBase + gx) << 2, row, 0, n);
                plantOut.put((rowBase + gx) << 2, plantRow, 0, n);
            }
        }
        if (countStats) {
            lastSolid += solid;
            lastLit += lit;
        }
    }

    /**
     * How much a block blocks a light ray. Vanilla's getLightBlock is too soft
     * for shadow tracing (leaves report 1), so occluding blocks are forced solid
     * and anything that dims light at all gets a strong partial value.
     */
    /**
     * Blocks drawn with the cobblestone texture in its default projection.
     * Mossy cobblestone shares the stone layout, so one height map fits both.
     */
    private static final java.util.Set<Block> COBBLESTONE = java.util.Set.of(
        Blocks.COBBLESTONE, Blocks.COBBLESTONE_STAIRS, Blocks.COBBLESTONE_SLAB, Blocks.COBBLESTONE_WALL,
        Blocks.MOSSY_COBBLESTONE, Blocks.MOSSY_COBBLESTONE_STAIRS, Blocks.MOSSY_COBBLESTONE_SLAB,
        Blocks.MOSSY_COBBLESTONE_WALL, Blocks.INFESTED_COBBLESTONE
    );

    private static boolean isCobblestone(BlockState state) {
        return COBBLESTONE.contains(state.getBlock());
    }

    /** Plants that live under water; their fluid state is water too. */
    static boolean isWaterPlant(BlockState state) {
        return state.is(Blocks.KELP) || state.is(Blocks.KELP_PLANT)
            || state.is(Blocks.SEAGRASS) || state.is(Blocks.TALL_SEAGRASS)
            || state.is(BlockTags.CORALS) || state.is(BlockTags.WALL_CORALS);
    }

    private static int opacityOf(BlockState state) {
        if (state.isAir()) {
            return 0;
        }
        // Crossed plant models occupy only a small, textured fraction of their
        // block. Keep them in the volume for dappled sun shadows, but don't let
        // the whole cube behave like a solid wall in AO or receiver lighting.
        if (state.getBlock() instanceof VegetationBlock || isWaterPlant(state)) {
            return 72;
        }
        // A dusting of snow or a carpet is no cube: counted as one it shaded the
        // foot of every wall behind it.
        if (state.getBlock() instanceof SnowLayerBlock && state.getValue(SnowLayerBlock.LAYERS) <= 3
            || state.getBlock() instanceof CarpetBlock) {
            return 0;
        }
        if (state.canOcclude()) {
            return 255;
        }
        if (!state.getFluidState().isEmpty()) {
            // Water and lava dim a ray rather than stopping it.
            return 45;
        }
        int block = state.getLightDampening();
        if (block >= 15) {
            return 255;
        }
        if (block > 0) {
            return 170;
        }
        // Grass, flowers and crops report no light blocking at all, so they cast
        // nothing on their own. A voxel is a whole block while a tuft fills a
        // fraction of it, and trilinear filtering thins it further, so the
        // value has to be well above what the geometry alone would suggest.
        if (state.getRenderShape() != RenderShape.INVISIBLE) {
            return 150;
        }
        return 0;
    }
}
