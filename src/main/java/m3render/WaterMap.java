package m3render;

import java.nio.ByteBuffer;
import java.io.IOException;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.atomic.AtomicBoolean;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.blaze3d.platform.NativeImage;

import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Holder;
import net.minecraft.tags.BiomeTags;
import net.minecraft.tags.BlockTags;
import net.minecraft.tags.FluidTags;
import net.minecraft.world.level.biome.Biome;
import net.minecraft.world.level.biome.Biomes;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.LeavesBlock;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.chunk.LevelChunk;
import net.minecraft.world.level.levelgen.Heightmap;
import net.minecraft.world.level.material.FlowingFluid;
import net.minecraft.world.level.material.FluidState;
import net.minecraft.world.phys.Vec3;

/**
 * A top-down map of every open water surface within 32 chunks, handed to Metal
 * as one 1024 x 1024 RGBA16Uint texture.
 *
 * <p>The voxel volume only reaches 96 blocks, so past it the shader could not
 * tell water from anything else and the sea turned back into flat vanilla
 * water. This map covers the whole water render distance and also says what
 * kind of water a column belongs to, so a well, a pond, a lake and the open
 * sea each get their own waves, foam and colour.
 *
 * <p>Per column, packed into four 16 bit channels:
 * <ul>
 * <li>R: surface block y + 129 (9 bits, 0 = no water), surface height in
 * 1/15 block (4 bits), falling, flowing and inflow flags.</li>
 * <li>G: water depth in blocks (8 bits) and log2 of the body's area x 16.</li>
 * <li>B: horizontal flow direction, signed bytes.</li>
 * <li>A: optical type (4 bits, see {@link WaterOptics}), body class (low 2
 * bits at bit 4, high bit at bit 14: 0 fountain, 1 pond, 2 lake, 3 ocean,
 * 4 pool) and the distance in quarter blocks, through the body, to the
 * nearest point where water falls or flows into it (8 bits, valid with the
 * inflow flag).</li>
 * </ul>
 *
 * <p>A second map (RGBA16Float) holds, per column, how high the sea's swell
 * stands (0 off the sea, rising with depth, blurred so the shore does not
 * step), how many seconds a surf wave still needs to reach the shore, the
 * depth smoothed over five blocks, and whether surf reaches the column. The
 * shader samples it filtered to raise the waves out of the flat sea and to
 * run the rare surf sets onto the beach.
 *
 * <p>The texture is addressed toroidally by world position, so walking only
 * rescans the chunks that newly enter the window. Chunks are scanned through
 * the MOTION_BLOCKING heightmap, which already stops at fluids, so a column
 * costs a handful of block reads rather than a full section walk.
 *
 * <p>The same scan fills the rain map for {@link RainPuddles}: per column the
 * top block rain lands on (y + 129 in the low 10 bits, 0 = unknown) and what
 * falls there (bits 12-13: 0 nothing, 1 rain, 2 snow).
 */
public final class WaterMap {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");

    public static final int SIZE = 1024;
    public static final int HALF = SIZE / 2;
    private static final int MASK = SIZE - 1;
    private static final int SLOTS = SIZE / 16;
    private static final int SLOT_MASK = SLOTS - 1;
    private static final long NONE = Long.MIN_VALUE;
    private static final long CYCLE_NANOS = 250_000_000L;
    private static final int CHUNK_BUDGET = 320;
    private static final int MAX_DEPTH_SCAN = 96;
    private static final int SPLASH_REACH = 3;
    /** Inflow rings are tracked this far through a body, in blocks. */
    private static final float INFLOW_REACH = 63.0F;
    /** Water this close to the sea, at sea height, is part of the sea. */
    private static final int COAST_REACH = 6;
    /** Surf is tracked this many seconds of travel out from the shore. */
    public static final float SURF_REACH = 20.0F;
    /** Land is tracked this many blocks inland from the sea, for swash and spray. */
    public static final float LAND_REACH = 12.0F;
    /** Longest distance to the sea the map holds: rays cross land by it. */
    private static final float LAND_FAR = 100.0F;
    /** Land smaller than this (columns) is a rock in the sea, not a shore the surf runs to. */
    private static final int SMALL_LAND = 200;
    /**
     * Share of the loaded area's rim a sea body must run out through to carry
     * surf sets. The open ocean runs on past the loaded area over a long
     * stretch (over half the rim at the tour's coasts); a lake that lies in
     * an ocean biome, or a bay of one, ends inside it or leaves through a
     * narrow neck (a village's inland sea: 6 %).
     */
    private static final float OPEN_SEA_SHARE = 0.2F;
    /** Floor of that rim in columns, for a small loaded area. */
    private static final int OPEN_SEA_RIM = 64;
    /** Seconds per block for a surf wave, by smoothed depth in eighths of a block. */
    private float[] surfSlowness;
    /** Wave period the slowness table and the surf map were built for. */
    private float slownessPeriod = Float.NaN;
    /**
     * Steps of the surf travel time march: the eight neighbours and the
     * knight moves, so fronts keep their shape at any angle to the grid.
     */
    private static final int[] SURF_STEPS = {
        1, 0, -1, 0, 0, 1, 0, -1, 1, 1, 1, -1, -1, 1, -1, -1,
        1, 2, 2, 1, -1, 2, -2, 1, 1, -2, 2, -1, -1, -2, -2, -1
    };

    public static final int CLASS_FOUNTAIN = 0;
    public static final int CLASS_POND = 1;
    public static final int CLASS_LAKE = 2;
    public static final int CLASS_OCEAN = 3;
    /** A built basin: flat and filling its bounding rectangle. */
    public static final int CLASS_POOL = 4;
    public static final int CLASSES = 5;

    private static final int BIOME_OTHER = 0;
    private static final int BIOME_OCEAN = 1;
    private static final int BIOME_WARM_OCEAN = 2;
    private static final int BIOME_COLD_OCEAN = 3;
    private static final int BIOME_RIVER = 4;
    private static final int BIOME_SWAMP = 5;
    private static final int BIOME_MANGROVE = 6;

    private static final int FLAG_FALLING = 1;
    private static final int FLAG_FLOWING = 2;

    /** Chunk offsets sorted by distance, so the nearest water fills in first. */
    private static final int[] RING = buildRing();

    private static final long[] DIRTY = new long[SLOTS * SLOTS];

    static {
        Arrays.fill(DIRTY, NONE);
    }

    private final AtomicBoolean building = new AtomicBoolean();
    private final short[] top = new short[SIZE * SIZE];
    private final byte[] height = new byte[SIZE * SIZE];
    private final byte[] flags = new byte[SIZE * SIZE];
    private final byte[] depth = new byte[SIZE * SIZE];
    private final byte[] flowX = new byte[SIZE * SIZE];
    private final byte[] flowZ = new byte[SIZE * SIZE];
    private final byte[] biome = new byte[SIZE * SIZE];
    private final byte[] type = new byte[SIZE * SIZE];
    private final byte[] bodyClass = new byte[SIZE * SIZE];
    /** For the top view: 1 the sea proper, 2 water that joined it by the shore or biome rules. */
    private final byte[] seaKind = new byte[SIZE * SIZE];
    /** For the top view: columns the surf sets may run through. */
    private final boolean[] surfMask = new boolean[SIZE * SIZE];
    /** Sea columns of a body open enough for surf sets (see OPEN_SEA_RIM). */
    private final boolean[] openSea = new boolean[SIZE * SIZE];
    private final long[] slotKey = new long[SLOTS * SLOTS];
    private final boolean[] slotLoaded = new boolean[SLOTS * SLOTS];
    private final int[] component = new int[SIZE * SIZE];
    private final int[] queue = new int[SIZE * SIZE];
    private final float[] inflowDist = new float[SIZE * SIZE];
    private final float[] inflowSrcI = new float[SIZE * SIZE];
    private final float[] inflowSrcJ = new float[SIZE * SIZE];
    private final float[] swellRaw = new float[SIZE * SIZE];
    /** Summed area table of sea columns, for markShelter. */
    private final int[] seaSum = new int[(SIZE + 1) * (SIZE + 1)];
    private static final int OPEN_RADIUS = 8;
    /** markShelter's result per column (1 off the sea). */
    private final float[] shelter = new float[SIZE * SIZE];
    private final float[] swellTmp = new float[SIZE * SIZE];
    /** GPU buffers ({@link MetalBackend#sharedBuffer}); written only while no upload waits or runs. */
    private ByteBuffer swell;
    private final float[] surfDepth = new float[SIZE * SIZE];
    private final float[] surfTmp = new float[SIZE * SIZE];
    private final float[] surfTime = new float[SIZE * SIZE];
    private final float[] landDist = new float[SIZE * SIZE];
    /** Like landDist, but to the open sea only: where swash runs up. */
    private final float[] surfLandDist = new float[SIZE * SIZE];
    private final int[] landSize = new int[SIZE * SIZE];
    private long[] surfHeap = new long[1 << 16];
    private int surfHeapSize;
    private final byte[] coastDist = new byte[SIZE * SIZE];
    private final short[] coastTop = new short[SIZE * SIZE];
    private ByteBuffer packed;
    private final short[] rain = new short[SIZE * SIZE];
    /** Solid blocks standing unbroken from the sea surface up (0..15): what a wave runs into. */
    private final byte[] face = new byte[SIZE * SIZE];
    private ByteBuffer rainPacked;

    private final ExecutorService worker = Workers.single("m3render-water", Thread.MIN_PRIORITY);
    private ClientLevel level;
    /** World the scanned columns belong to; worker thread only. */
    private ClientLevel scannedLevel;
    private volatile ClientLevel pendingLevel;
    private volatile boolean pendingUpload;
    private volatile boolean pendingSea;
    private boolean hasSea;
    private volatile int pendingCenterX;
    private volatile int pendingCenterZ;
    private int centerX;
    private int centerZ;
    private boolean ready;
    private long lastCycleNanos;
    private int builtCenterCX = Integer.MIN_VALUE;
    private int builtCenterCZ;
    private int builtRadius;
    /** Surface y + 129 of water standing at sea level. */
    private volatile int seaTop = 62 + 129;
    private volatile int lastChunks;
    private volatile int lastWaterColumns;
    private volatile long lastMillis;
    private volatile int[] classCounts = new int[CLASSES];
    private volatile int lastInflowColumns;
    private volatile int lastSurfColumns;
    /** Sea bodies of the last build, for the top view. */
    private volatile String bodyReport = "";
    private int uploads;

    public WaterMap() {
        Arrays.fill(slotKey, NONE);
    }

    /** A block changed; its chunk is rescanned on the next cycle. */
    public static void markBlockDirty(int x, int z) {
        int cx = x >> 4;
        int cz = z >> 4;
        DIRTY[((cz & SLOT_MASK) << 6) | (cx & SLOT_MASK)] = chunkKey(cx, cz);
    }

    public boolean ready() {
        return ready;
    }

    public int centerX() {
        return centerX;
    }

    public int centerZ() {
        return centerZ;
    }

    /** World y of the surface of water standing at sea level. */
    public float seaSurface() {
        return seaTop - 129 + 8.0F / 9.0F;
    }

    /** Optical type of the water at a column, or -1 when there is none. */
    public int typeAt(int x, int z) {
        int idx = index(x, z);
        return ready && top[idx] != 0 ? type[idx] : -1;
    }

    /** Body class of the water at a column ({@code CLASS_*}), or -1 when there is none. */
    public int classAt(int x, int z) {
        int idx = index(x, z);
        return ready && top[idx] != 0 ? bodyClass[idx] : -1;
    }

    public String stats() {
        int[] c = classCounts;
        return "center=" + centerX + "," + centerZ + " uploads=" + uploads + " chunks=" + lastChunks
            + " waterColumns=" + lastWaterColumns + " lastMs=" + lastMillis
            + " fountain=" + c[0] + " pond=" + c[1] + " lake=" + c[2] + " ocean=" + c[3] + " pool=" + c[4]
            + " inflow=" + lastInflowColumns + " surf=" + lastSurfColumns;
    }

    /**
     * Top view of the map for the debug dump, north up, one pixel per column:
     * land dark, fountain white, pond green, lake cyan, pool magenta, the sea
     * proper dark blue, water that joined the sea by the shore or biome rules
     * violet, surf columns orange, the camera red. Read while the next build
     * may run, so a frame can mix two builds.
     */
    public void writeTopView(Path path, double camX, double camZ) throws IOException {
        if (builtCenterCX == Integer.MIN_VALUE) {
            return;
        }
        int minX = (builtCenterCX - SLOTS / 2) << 4;
        int minZ = (builtCenterCZ - SLOTS / 2) << 4;
        try (NativeImage image = new NativeImage(SIZE, SIZE, false)) {
            for (int j = 0; j < SIZE; j++) {
                for (int i = 0; i < SIZE; i++) {
                    int idx = index(minX + i, minZ + j);
                    int rgb;
                    if (top[idx] == 0) {
                        rgb = 0x202020;
                    } else if (surfMask[idx] && ((i + j) & 3) == 0) {
                        rgb = 0xFF8C1A;
                    } else {
                        rgb = switch (bodyClass[idx]) {
                            case CLASS_FOUNTAIN -> 0xFFFFFF;
                            case CLASS_POND -> 0x3CB43C;
                            case CLASS_LAKE -> 0x3CC8DC;
                            case CLASS_POOL -> 0xDC3CDC;
                            default -> seaKind[idx] == 1 ? 0x1E3CA0 : 0x8C50DC;
                        };
                    }
                    image.setPixel(i, j, 0xFF000000 | rgb);
                }
            }
            int ci = (int) Math.floor(camX) - minX;
            int cj = (int) Math.floor(camZ) - minZ;
            for (int d = -12; d <= 12; d++) {
                for (int w = -1; w <= 1; w++) {
                    if (ci + d >= 0 && ci + d < SIZE && cj + w >= 0 && cj + w < SIZE) {
                        image.setPixel(ci + d, cj + w, 0xFFFF2020);
                    }
                    if (ci + w >= 0 && ci + w < SIZE && cj + d >= 0 && cj + d < SIZE) {
                        image.setPixel(ci + w, cj + d, 0xFFFF2020);
                    }
                }
            }
            image.writeToFile(path);
        }
        java.nio.file.Files.writeString(path.resolveSibling(path.getFileName().toString().replace(".png", ".txt")), bodyReport);
    }

    /** Uploads a finished map if one is waiting and starts the next cycle. */
    public void update(ClientLevel level, double camX, double camZ, int radiusBlocks) {
        if (packed == null) {
            packed = MetalBackend.sharedBuffer(MetalBackend.BUFFER_WATER, SIZE * SIZE * 8);
            swell = MetalBackend.sharedBuffer(MetalBackend.BUFFER_SWELL, SIZE * SIZE * 8);
            rainPacked = MetalBackend.sharedBuffer(MetalBackend.BUFFER_RAIN, SIZE * SIZE * 2);
            if (packed == null || swell == null || rainPacked == null) {
                packed = null;
                return;
            }
        }
        if (level != this.level) {
            // Another world or dimension: the old water is not there.
            this.level = level;
            ready = false;
        }
        if (pendingUpload) {
            if (pendingLevel == level) {
                MetalBackend.uploadWaterMap(SIZE);
                centerX = pendingCenterX;
                hasSea = pendingSea;
                centerZ = pendingCenterZ;
                ready = true;
                uploads++;
            }
            pendingUpload = false;
        }
        long now = System.nanoTime();
        if (now - lastCycleNanos < CYCLE_NANOS || MetalBackend.uploadBusy(MetalBackend.BUFFER_WATER)
            || !building.compareAndSet(false, true)) {
            return;
        }
        if (pendingUpload) {
            // Finished since the check above; it has to go out before the
            // next cycle writes over it.
            building.set(false);
            return;
        }
        lastCycleNanos = now;
        seaTop = level.getSeaLevel() - 1 + 129;
        int ccx = (int) Math.floor(camX) >> 4;
        int ccz = (int) Math.floor(camZ) >> 4;
        // Classifying a body needs to see it whole, so scan well past the
        // drawn distance; a pond cut by the edge would otherwise read as open.
        int radius = Math.max(4, Math.min(SLOTS / 2 - 1, (Math.max(radiusBlocks, 160) >> 4) + 1));
        worker.execute(() -> {
            long start = System.currentTimeMillis();
            try {
                if (cycle(level, ccx, ccz, radius)) {
                    lastMillis = System.currentTimeMillis() - start;
                    pendingCenterX = ccx << 4;
                    pendingCenterZ = ccz << 4;
                    pendingLevel = level;
                    pendingUpload = true;
                }
            } catch (Throwable error) {
                LOGGER.warn("water map build failed", error);
            } finally {
                building.set(false);
            }
        });
    }

    /** Scans what changed and repacks. Returns whether there is anything new to upload. */
    private boolean cycle(ClientLevel level, int ccx, int ccz, int radius) {
        boolean changed = ccx != builtCenterCX || ccz != builtCenterCZ || radius != builtRadius;
        if (level != scannedLevel) {
            scannedLevel = level;
            Arrays.fill(slotKey, NONE);
            Arrays.fill(slotLoaded, false);
            Arrays.fill(top, (short) 0);
            Arrays.fill(rain, (short) 0);
            Arrays.fill(face, (byte) 0);
            changed = true;
        }
        // Longer swell runs faster, so the travel times change with the period.
        float period = M3Settings.surfPeriod;
        if (period != slownessPeriod) {
            surfSlowness = buildSlowness(period);
            slownessPeriod = period;
            changed = true;
        }
        int scanned = 0;
        BlockPos.MutableBlockPos cursor = new BlockPos.MutableBlockPos();
        for (int i = 0; i < RING.length; i += 2) {
            int dx = RING[i];
            int dz = RING[i + 1];
            int cx = ccx + dx;
            int cz = ccz + dz;
            int slot = ((cz & SLOT_MASK) << 6) | (cx & SLOT_MASK);
            long key = chunkKey(cx, cz);
            boolean inside = dx * dx + dz * dz <= radius * radius;
            LevelChunk chunk = inside ? level.getChunkSource().getChunk(cx, cz, false) : null;
            if (chunk == null) {
                slotLoaded[slot] = false;
                if (slotKey[slot] != NONE) {
                    clearSlot(cx, cz);
                    slotKey[slot] = NONE;
                    changed = true;
                }
                continue;
            }
            boolean dirty = DIRTY[slot] == key;
            boolean known = slotKey[slot] == key;
            if (known && !dirty) {
                slotLoaded[slot] = true;
                continue;
            }
            if (scanned >= CHUNK_BUDGET) {
                // The rest waits for the next cycle; nearer chunks went first.
                // Until then the slot must not pass off the columns of the
                // chunk that held it before as this one's.
                if (!known) {
                    slotLoaded[slot] = false;
                    if (slotKey[slot] != NONE) {
                        clearSlot(cx, cz);
                        slotKey[slot] = NONE;
                        changed = true;
                    }
                }
                continue;
            }
            if (dirty) {
                DIRTY[slot] = NONE;
            }
            // Most block changes (a torch, a crater under a roof, a crop)
            // leave the surface as it was, and then the map stands.
            boolean differs = scanChunk(level, chunk, cx, cz, cursor);
            slotLoaded[slot] = true;
            slotKey[slot] = key;
            scanned++;
            changed |= differs || !known;
        }
        lastChunks = scanned;
        if (!changed) {
            return false;
        }
        builtCenterCX = ccx;
        builtCenterCZ = ccz;
        builtRadius = radius;
        classifyAndPack(ccx, ccz);
        return true;
    }

    private void clearSlot(int cx, int cz) {
        for (int lz = 0; lz < 16; lz++) {
            for (int lx = 0; lx < 16; lx++) {
                top[index((cx << 4) + lx, (cz << 4) + lz)] = 0;
                rain[index((cx << 4) + lx, (cz << 4) + lz)] = 0;
                face[index((cx << 4) + lx, (cz << 4) + lz)] = 0;
            }
        }
    }

    /** Reads one chunk's columns. Returns whether any of them came out different from before. */
    private boolean scanChunk(ClientLevel level, LevelChunk chunk, int cx, int cz, BlockPos.MutableBlockPos cursor) {
        boolean differs = false;
        int minY = level.getMinY();
        for (int lz = 0; lz < 16; lz++) {
            for (int lx = 0; lx < 16; lx++) {
                int x = (cx << 4) + lx;
                int z = (cz << 4) + lz;
                int idx = index(x, z);
                int oldTop = top[idx];
                top[idx] = 0;
                int y = chunk.getHeight(Heightmap.Types.MOTION_BLOCKING, lx, lz);
                short rained = rainColumn(level, chunk, cursor, x, y, z);
                differs |= rained != rain[idx];
                rain[idx] = rained;
                // A roof or a bridge over the beach is no wall; only what
                // stands up from the water line counts.
                int sea = level.getSeaLevel();
                int solid = 0;
                while (solid < 15) {
                    BlockState state = chunk.getBlockState(cursor.set(x, sea + solid, z));
                    if (!blocksMotion(state) || state.getBlock() instanceof LeavesBlock) {
                        break;
                    }
                    solid++;
                }
                differs |= face[idx] != (byte) solid;
                face[idx] = (byte) solid;
                // Leaves count as motion blocking; look under a canopy for
                // water. Also look under a roof: a pool under a balcony or a
                // canal under a bridge is still open water, and cutting it
                // out broke the body's shape (a pool under a glass-walled
                // upper floor read as two ponds). Water counts when there is
                // air right above it; water right under a solid block (ice,
                // a lily pad, the ground) ends the search, as before.
                int found = Integer.MIN_VALUE;
                FluidState fluid = null;
                boolean solidAbove = false;
                for (int k = 0; k < 16 && y - k >= minY; k++) {
                    BlockState state = chunk.getBlockState(cursor.set(x, y - k, z));
                    FluidState f = state.getFluidState();
                    if (f.is(FluidTags.WATER)) {
                        if (!solidAbove) {
                            found = y - k;
                            fluid = f;
                        }
                        break;
                    }
                    solidAbove = blocksMotion(state) && !(state.getBlock() instanceof LeavesBlock);
                    if (solidAbove && isGround(state)) {
                        // Natural ground: nothing below it is open water, and
                        // stopping here keeps the scan at one read per column
                        // on land.
                        break;
                    }
                }
                if (found == Integer.MIN_VALUE || found + 129 < 1 || found + 129 > 511) {
                    differs |= oldTop != 0;
                    continue;
                }
                int d = 1;
                boolean fallsBelow = false;
                while (d < MAX_DEPTH_SCAN && found - d >= minY) {
                    FluidState below = chunk.getBlockState(cursor.set(x, found - d, z)).getFluidState();
                    if (!below.is(FluidTags.WATER)) {
                        break;
                    }
                    if (d == 1) {
                        fallsBelow = isFalling(below);
                    }
                    d++;
                }
                int f = 0;
                boolean source = fluid.isSource();
                if (!source) {
                    f |= FLAG_FLOWING;
                }
                // A thin sheet spilling over an edge sits on a falling column;
                // either way this column is part of the fall, not a surface.
                if (isFalling(fluid) || (!source && fallsBelow)) {
                    f |= FLAG_FALLING;
                }
                float fx = 0.0F;
                float fz = 0.0F;
                if (!source) {
                    Vec3 flow = fluid.getFlow(level, cursor.set(x, found, z));
                    fx = (float) flow.x;
                    fz = (float) flow.z;
                }
                byte newHeight = (byte) Math.round(Math.min(1.0F, fluid.getOwnHeight()) * 15.0F);
                byte newDepth = (byte) Math.min(255, d);
                byte newFlowX = (byte) Math.round(Math.max(-1.0F, Math.min(1.0F, fx)) * 127.0F);
                byte newFlowZ = (byte) Math.round(Math.max(-1.0F, Math.min(1.0F, fz)) * 127.0F);
                // Biomes are stored per 4x4x4 cell; read the cell under the surface.
                Holder<Biome> holder = Compat.biome(chunk, x, found, z);
                byte newBiome = (byte) biomeKind(holder);
                differs |= oldTop != found + 129 || height[idx] != newHeight || flags[idx] != (byte) f
                    || depth[idx] != newDepth || flowX[idx] != newFlowX || flowZ[idx] != newFlowZ
                    || biome[idx] != newBiome;
                top[idx] = (short) (found + 129);
                height[idx] = newHeight;
                flags[idx] = (byte) f;
                depth[idx] = newDepth;
                flowX[idx] = newFlowX;
                flowZ[idx] = newFlowZ;
                biome[idx] = newBiome;
            }
        }
        return differs;
    }

    private static boolean blocksMotion(BlockState state) {
        return state.isSolid() && !state.is(Blocks.COBWEB) && !state.is(Blocks.BAMBOO_SAPLING);
    }

    private static boolean isGround(BlockState state) {
        return state.is(BlockTags.DIRT) || state.is(BlockTags.BASE_STONE_OVERWORLD) || state.is(BlockTags.SAND)
            || state.is(BlockTags.TERRACOTTA) || state.is(Blocks.GRAVEL) || state.is(BlockTags.SNOW)
            || state.is(BlockTags.ICE) || state.is(Blocks.SANDSTONE) || state.is(Blocks.RED_SANDSTONE);
    }

    /** Rain map entry of a column whose top motion blocking block is at y. */
    private static short rainColumn(ClientLevel level, LevelChunk chunk, BlockPos.MutableBlockPos cursor, int x, int y, int z) {
        if (y + 129 < 1 || y + 129 > 1023) {
            return 0;
        }
        Biome biome = Compat.biome(chunk, x, y + 1, z).value();
        int falls = switch (biome.getPrecipitationAt(cursor.set(x, y + 1, z), level.getSeaLevel())) {
            case RAIN -> 1;
            case SNOW -> 2;
            default -> 0;
        };
        return (short) ((y + 129) | (falls << 12));
    }

    private static boolean isFalling(FluidState fluid) {
        return !fluid.isSource() && Compat.falling(fluid);
    }

    private static int biomeKind(Holder<Biome> holder) {
        if (holder.is(Biomes.MANGROVE_SWAMP)) {
            return BIOME_MANGROVE;
        }
        if (holder.is(Biomes.SWAMP)) {
            return BIOME_SWAMP;
        }
        if (holder.is(BiomeTags.IS_RIVER)) {
            return BIOME_RIVER;
        }
        if (holder.is(Biomes.WARM_OCEAN) || holder.is(Biomes.LUKEWARM_OCEAN) || holder.is(Biomes.DEEP_LUKEWARM_OCEAN)) {
            return BIOME_WARM_OCEAN;
        }
        if (holder.is(Biomes.COLD_OCEAN) || holder.is(Biomes.DEEP_COLD_OCEAN)
            || holder.is(Biomes.FROZEN_OCEAN) || holder.is(Biomes.DEEP_FROZEN_OCEAN)) {
            return BIOME_COLD_OCEAN;
        }
        if (holder.is(BiomeTags.IS_OCEAN)) {
            return BIOME_OCEAN;
        }
        return BIOME_OTHER;
    }

    /**
     * Groups the columns into water bodies (4-connected, surfaces within one
     * block of each other), classifies every body by its size and biome, maps
     * the distance to where water enters each body and writes the packed
     * texture and the swell map.
     */
    private void classifyAndPack(int ccx, int ccz) {
        int minX = (ccx - SLOTS / 2) << 4;
        int minZ = (ccz - SLOTS / 2) << 4;
        Arrays.fill(component, -1);
        int[] counts = new int[CLASSES];
        int waterColumns = 0;
        int nextId = 0;
        // Component stats, grown as bodies are found.
        int[] area = new int[1024];
        int[] oceanColumns = new int[1024];
        boolean[] open = new boolean[1024];
        int[] rim = new int[1024];
        // Bounding box and surface range per body, for telling pools apart.
        int[] box = new int[1024 * 6];
        boolean[] fed = new boolean[1024];
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (top[idx] == 0 || component[idx] >= 0 || (flags[idx] & FLAG_FALLING) != 0) {
                    continue;
                }
                int id = nextId++;
                if (id >= area.length) {
                    area = Arrays.copyOf(area, id * 2);
                    oceanColumns = Arrays.copyOf(oceanColumns, id * 2);
                    open = Arrays.copyOf(open, id * 2);
                    rim = Arrays.copyOf(rim, id * 2);
                    box = Arrays.copyOf(box, id * 12);
                    fed = Arrays.copyOf(fed, id * 2);
                }
                int bo = id * 6;
                box[bo] = i;
                box[bo + 1] = i;
                box[bo + 2] = j;
                box[bo + 3] = j;
                box[bo + 4] = top[idx];
                box[bo + 5] = top[idx];
                int head = 0;
                int tail = 0;
                queue[tail++] = (j << 10) | i;
                component[idx] = id;
                while (head < tail) {
                    int q = queue[head++];
                    int qi = q & MASK;
                    int qj = q >> 10;
                    int qidx = index(minX + qi, minZ + qj);
                    area[id]++;
                    box[bo] = Math.min(box[bo], qi);
                    box[bo + 1] = Math.max(box[bo + 1], qi);
                    box[bo + 2] = Math.min(box[bo + 2], qj);
                    box[bo + 3] = Math.max(box[bo + 3], qj);
                    box[bo + 4] = Math.min(box[bo + 4], top[qidx]);
                    box[bo + 5] = Math.max(box[bo + 5], top[qidx]);
                    int b = biome[qidx];
                    if (b == BIOME_OCEAN || b == BIOME_WARM_OCEAN || b == BIOME_COLD_OCEAN) {
                        oceanColumns[id]++;
                    }
                    for (int n = 0; n < 4; n++) {
                        int ni = qi + (n == 0 ? 1 : n == 1 ? -1 : 0);
                        int nj = qj + (n == 2 ? 1 : n == 3 ? -1 : 0);
                        if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                            open[id] = true;
                            rim[id]++;
                            continue;
                        }
                        int nx = minX + ni;
                        int nz = minZ + nj;
                        int nidx = index(nx, nz);
                        if (!slotLoaded[((nz >> 4) & SLOT_MASK) << 6 | ((nx >> 4) & SLOT_MASK)]) {
                            // The body runs into unloaded land; its true size is unknown.
                            open[id] = true;
                            rim[id]++;
                            continue;
                        }
                        if (top[nidx] == 0 || component[nidx] >= 0 || (flags[nidx] & FLAG_FALLING) != 0
                            || Math.abs(top[nidx] - top[qidx]) > 1) {
                            continue;
                        }
                        component[nidx] = id;
                        queue[tail++] = (nj << 10) | ni;
                    }
                }
            }
        }

        // Rim of the loaded area: chunk edges that face unloaded land or the
        // edge of the map.
        int loadedRim = 0;
        for (int sz = 0; sz < SLOTS; sz++) {
            for (int sx = 0; sx < SLOTS; sx++) {
                int cx = ccx - SLOTS / 2 + sx;
                int cz = ccz - SLOTS / 2 + sz;
                if (!slotLoaded[((cz & SLOT_MASK) << 6) | (cx & SLOT_MASK)]) {
                    continue;
                }
                for (int n = 0; n < 4; n++) {
                    int nx = sx + (n == 0 ? 1 : n == 1 ? -1 : 0);
                    int nz = sz + (n == 2 ? 1 : n == 3 ? -1 : 0);
                    if (nx < 0 || nz < 0 || nx >= SLOTS || nz >= SLOTS
                        || !slotLoaded[(((cz + nz - sz) & SLOT_MASK) << 6) | ((cx + nx - sx) & SLOT_MASK)]) {
                        loadedRim += 16;
                    }
                }
            }
        }
        int seaRim = Math.max(OPEN_SEA_RIM, Math.round(loadedRim * OPEN_SEA_SHARE));

        // The sea proper: large or unbounded, mostly in ocean biomes. Pockets
        // along its shore (behind a sand bar, between rocks, touching only
        // diagonally) and bodies at sea level inside ocean biomes join it,
        // so a coast never shows strips of pond.
        boolean[] ocean = new boolean[nextId];
        for (int id = 0; id < nextId; id++) {
            ocean[id] = (open[id] || area[id] >= 4000) && oceanColumns[id] * 2 >= area[id];
        }
        Arrays.fill(coastDist, (byte) -1);
        int head = 0;
        int tail = 0;
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                int id = component[idx];
                if (top[idx] != 0 && id >= 0 && ocean[id]) {
                    coastDist[idx] = 0;
                    coastTop[idx] = top[idx];
                    queue[tail++] = (j << 10) | i;
                }
            }
        }
        boolean[] coastal = new boolean[nextId];
        while (head < tail) {
            int q = queue[head++];
            int qi = q & MASK;
            int qj = q >> 10;
            int qidx = index(minX + qi, minZ + qj);
            int d = coastDist[qidx];
            if (d >= COAST_REACH) {
                continue;
            }
            for (int n = 0; n < 8; n++) {
                int ni = qi + (n == 0 || n == 4 || n == 5 ? 1 : n == 1 || n == 6 || n == 7 ? -1 : 0);
                int nj = qj + (n == 2 || n == 4 || n == 6 ? 1 : n == 3 || n == 5 || n == 7 ? -1 : 0);
                if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                    continue;
                }
                int nidx = index(minX + ni, minZ + nj);
                if (coastDist[nidx] >= 0) {
                    continue;
                }
                coastDist[nidx] = (byte) (d + 1);
                coastTop[nidx] = coastTop[qidx];
                queue[tail++] = (nj << 10) | ni;
                int id = component[nidx];
                if (top[nidx] != 0 && id >= 0 && Math.abs(top[nidx] - coastTop[qidx]) <= 1) {
                    coastal[id] = true;
                }
            }
        }
        int sea = seaTop;
        boolean[] seaBiome = new boolean[nextId];
        for (int id = 0; id < nextId; id++) {
            int bo = id * 6;
            boolean atSeaLevel = box[bo + 4] >= sea - 1 && box[bo + 5] <= sea + 1;
            coastal[id] &= !ocean[id];
            seaBiome[id] = !ocean[id] && atSeaLevel && oceanColumns[id] * 2 >= area[id];
        }

        // Bodies with water falling into them, for telling fountains apart.
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (top[idx] == 0 || (flags[idx] & FLAG_FALLING) == 0) {
                    continue;
                }
                for (int dz = -SPLASH_REACH; dz <= SPLASH_REACH; dz++) {
                    for (int dx = -SPLASH_REACH; dx <= SPLASH_REACH; dx++) {
                        int ni = i + dx;
                        int nj = j + dz;
                        if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                            continue;
                        }
                        int nidx = index(minX + ni, minZ + nj);
                        if (top[nidx] != 0 && component[nidx] >= 0) {
                            fed[component[nidx]] = true;
                        }
                    }
                }
            }
        }
        int inflowColumns = mapInflow(minX, minZ);
        StringBuilder report = new StringBuilder("id area oceanColumns open rim ocean coastal seaBiome box(x0 z0 x1 z1) top(min max) sea=" + sea + " loadedRim=" + loadedRim + " seaRim=" + seaRim + "\n");
        for (int id = 0; id < nextId; id++) {
            if (area[id] >= 300 && (ocean[id] || coastal[id] || seaBiome[id])) {
                int bo = id * 6;
                report.append(id).append(' ').append(area[id]).append(' ').append(oceanColumns[id]).append(' ').append(open[id]).append(' ').append(rim[id])
                    .append(' ').append(ocean[id]).append(' ').append(coastal[id]).append(' ').append(seaBiome[id])
                    .append(' ').append(minX + box[bo]).append(' ').append(minZ + box[bo + 2]).append(' ')
                    .append(minX + box[bo + 1]).append(' ').append(minZ + box[bo + 3]).append(' ')
                    .append(box[bo + 4] - 129).append(' ').append(box[bo + 5] - 129).append('\n');
            }
        }
        bodyReport = report.toString();

        packed.clear();
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                // Texel order is the toroidal index, not the window order.
                int x = minX + i;
                int z = minZ + j;
                int idx = index(x, z);
                int t = top[idx] & 0xFFFF;
                int r = 0;
                int g = 0;
                int b = 0;
                int a = 0;
                if (t != 0) {
                    waterColumns++;
                    int id = component[idx];
                    int bodyArea = id >= 0 ? area[id] : 1;
                    boolean bodyOpen = id >= 0 && open[id];
                    int kind = biome[idx];
                    boolean falling = (flags[idx] & FLAG_FALLING) != 0;
                    // Only a large or unbounded body counts as sea, and only if
                    // most of it lies in ocean biomes; water beside it at its
                    // height joins it. Elsewhere shape decides first: a pool
                    // dug in an ocean biome is still a pool.
                    boolean oceanBody = id >= 0 && (ocean[id] || seaBiome[id]);
                    boolean shore = id >= 0 && coastal[id];
                    int cls;
                    if (falling) {
                        cls = CLASS_FOUNTAIN;
                    } else if (shore && kind != BIOME_RIVER) {
                        // Next to the sea and level with it: that is the sea.
                        cls = CLASS_OCEAN;
                    } else if (!bodyOpen && bodyArea <= 64 && fed[id]) {
                        // Small basin with water falling into it.
                        cls = CLASS_FOUNTAIN;
                    } else if (!bodyOpen && isPool(box, id, bodyArea)) {
                        cls = CLASS_POOL;
                    } else if (oceanBody && kind != BIOME_RIVER) {
                        cls = CLASS_OCEAN;
                    } else if (!bodyOpen && bodyArea <= 24) {
                        cls = CLASS_FOUNTAIN;
                    } else if (!bodyOpen && bodyArea <= 600) {
                        cls = CLASS_POND;
                    } else {
                        cls = CLASS_LAKE;
                    }
                    int optical = opticalType(cls, kind);
                    type[idx] = (byte) optical;
                    bodyClass[idx] = (byte) cls;
                    seaKind[idx] = (byte) (cls != CLASS_OCEAN ? 0 : id >= 0 && ocean[id] ? 1 : 2);
                    openSea[idx] = seaKind[idx] == 1 && !falling && rim[id] >= seaRim;
                    counts[cls]++;
                    int size = bodyOpen || cls == CLASS_OCEAN ? 255 : Math.min(255, (int) Math.round(Math.log(bodyArea) / Math.log(2.0) * 16.0));
                    float inflow = inflowDist[idx];
                    boolean hasInflow = inflow <= INFLOW_REACH && !falling;
                    r = t | ((height[idx] & 15) << 9) | (falling ? 1 << 13 : 0)
                        | ((flags[idx] & FLAG_FLOWING) != 0 ? 1 << 14 : 0) | (hasInflow ? 1 << 15 : 0);
                    g = (depth[idx] & 0xFF) | (size << 8);
                    b = ((flowX[idx] + 128) & 0xFF) | (((flowZ[idx] + 128) & 0xFF) << 8);
                    int quarter = hasInflow ? Math.min(255, Math.round(inflow * 4.0F)) : 255;
                    a = (optical & 15) | ((cls & 3) << 4) | (quarter << 6) | ((cls >> 2) << 14);
                    // Swell needs room to stand: none in the shallows.
                    swellRaw[idx] = cls == CLASS_OCEAN ? smoothstep(0.5F, 5.0F, depth[idx] & 0xFF) : 0.0F;
                }
                if (t == 0) {
                    swellRaw[idx] = 0.0F;
                    openSea[idx] = false;
                }
                rainPacked.putShort(idx * 2, rain[idx]);
                int o = idx * 8;
                packed.putShort(o, (short) r);
                packed.putShort(o + 2, (short) g);
                packed.putShort(o + 4, (short) b);
                packed.putShort(o + 6, (short) a);
            }
        }
        markShelter(minX, minZ);
        packed.clear();
        int surfColumns = mapSurf(minX, minZ);
        packSwell(minX, minZ);
        lastWaterColumns = waterColumns;
        lastInflowColumns = inflowColumns;
        lastSurfColumns = surfColumns;
        classCounts = counts;
    }

    /**
     * How open the sea is around each of its columns: the share of sea in the
     * square of OPEN_RADIUS around it. A one block channel through a village
     * or a harbour between piers scores low and gets neither swell nor
     * whitecaps; open water and a straight beach keep them. The value goes
     * into the size byte of the packed column (unused for the sea, which is
     * always "large") and scales the raw swell before it is blurred.
     */
    private void markShelter(int minX, int minZ) {
        Arrays.fill(shelter, 1.0F);
        int w = SIZE + 1;
        for (int j = 0; j < SIZE; j++) {
            int row = 0;
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                row += top[idx] != 0 && bodyClass[idx] == CLASS_OCEAN ? 1 : 0;
                seaSum[(j + 1) * w + i + 1] = seaSum[j * w + i + 1] + row;
            }
        }
        for (int j = 0; j < SIZE; j++) {
            int j0 = Math.max(0, j - OPEN_RADIUS);
            int j1 = Math.min(SIZE, j + OPEN_RADIUS + 1);
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (top[idx] == 0 || bodyClass[idx] != CLASS_OCEAN) {
                    continue;
                }
                int i0 = Math.max(0, i - OPEN_RADIUS);
                int i1 = Math.min(SIZE, i + OPEN_RADIUS + 1);
                int sea = seaSum[j1 * w + i1] - seaSum[j0 * w + i1] - seaSum[j1 * w + i0] + seaSum[j0 * w + i0];
                float open = sea / (float) ((i1 - i0) * (j1 - j0));
                float calm = smoothstep(0.25F, 0.7F, open);
                shelter[idx] = calm;
                swellRaw[idx] *= calm;
                packed.putShort(idx * 8 + 2, (short) ((depth[idx] & 0xFF) | (Math.round(calm * 255.0F) << 8)));
            }
        }
    }

    /**
     * Distance, through each body, from every column to the nearest point
     * where water enters it: the foot of falling water, or the mouth where a
     * current runs into still water (counted from a block and a half up
     * stream, so a quiet inflow starts with lower rings than a fall). Each
     * column keeps the entry point it was reached from and measures the
     * straight line to it, so the rings stay round instead of taking the
     * octagon shape of a grid walk.
     */
    private int mapInflow(int minX, int minZ) {
        Arrays.fill(inflowDist, Float.MAX_VALUE);
        surfHeapSize = 0;
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (top[idx] == 0) {
                    continue;
                }
                if ((flags[idx] & FLAG_FALLING) != 0) {
                    for (int dz = -1; dz <= 1; dz++) {
                        for (int dx = -1; dx <= 1; dx++) {
                            seedInflow(minX, minZ, i + dx, j + dz, i + 0.5F, j + 0.5F);
                        }
                    }
                } else if ((flags[idx] & FLAG_FLOWING) != 0 && component[idx] >= 0) {
                    float fx = flowX[idx] / 127.0F;
                    float fz = flowZ[idx] / 127.0F;
                    float fl = (float) Math.sqrt(fx * fx + fz * fz);
                    if (fl < 0.2F) {
                        continue;
                    }
                    fx /= fl;
                    fz /= fl;
                    for (int n = 0; n < 4; n++) {
                        int dx = n == 0 ? 1 : n == 1 ? -1 : 0;
                        int dz = n == 2 ? 1 : n == 3 ? -1 : 0;
                        int ni = i + dx;
                        int nj = j + dz;
                        if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE || dx * fx + dz * fz < 0.3F) {
                            continue;
                        }
                        int nidx = index(minX + ni, minZ + nj);
                        if (component[nidx] == component[idx] && (flags[nidx] & FLAG_FLOWING) == 0) {
                            seedInflow(minX, minZ, ni, nj, i + 0.5F - fx * 1.5F, j + 0.5F - fz * 1.5F);
                        }
                    }
                }
            }
        }
        int reached = 0;
        while (surfHeapSize > 0) {
            long entry = heapPop();
            int w = (int) (entry & 0xFFFFF);
            float d = (entry >>> 20) / 256.0F;
            int i = w & MASK;
            int j = w >> 10;
            int idx = index(minX + i, minZ + j);
            if (d > inflowDist[idx] + 1.0e-3F) {
                continue;
            }
            reached++;
            int id = component[idx];
            float si = inflowSrcI[idx];
            float sj = inflowSrcJ[idx];
            for (int dz = -1; dz <= 1; dz++) {
                for (int dx = -1; dx <= 1; dx++) {
                    int ni = i + dx;
                    int nj = j + dz;
                    if ((dx | dz) == 0 || ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                        continue;
                    }
                    int nidx = index(minX + ni, minZ + nj);
                    if (component[nidx] != id || (flags[nidx] & FLAG_FALLING) != 0) {
                        continue;
                    }
                    float ex = ni + 0.5F - si;
                    float ez = nj + 0.5F - sj;
                    float cand = (float) Math.sqrt(ex * ex + ez * ez);
                    if (cand < inflowDist[nidx] - 1.0e-3F && cand <= INFLOW_REACH) {
                        inflowDist[nidx] = cand;
                        inflowSrcI[nidx] = si;
                        inflowSrcJ[nidx] = sj;
                        heapPush(((long) Math.round(cand * 256.0F) << 20) | ((long) nj << 10) | ni);
                    }
                }
            }
        }
        return reached;
    }

    private void seedInflow(int minX, int minZ, int i, int j, float si, float sj) {
        if (i < 0 || j < 0 || i >= SIZE || j >= SIZE) {
            return;
        }
        int idx = index(minX + i, minZ + j);
        if (top[idx] == 0 || component[idx] < 0) {
            return;
        }
        float ex = i + 0.5F - si;
        float ez = j + 0.5F - sj;
        float d = (float) Math.sqrt(ex * ex + ez * ez);
        if (d < inflowDist[idx] - 1.0e-3F) {
            inflowDist[idx] = d;
            inflowSrcI[idx] = si;
            inflowSrcJ[idx] = sj;
            heapPush(((long) Math.round(d * 256.0F) << 20) | ((long) j << 10) | i);
        }
    }

    /**
     * Blurs the swell over five blocks each way and keeps it on sea columns
     * only, so crests fade toward the beach instead of stepping at each
     * change of depth.
     */
    private void packSwell(int minX, int minZ) {
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                float sum = 0.0F;
                for (int d = -2; d <= 2; d++) {
                    int ni = Math.max(0, Math.min(SIZE - 1, i + d));
                    sum += swellRaw[index(minX + ni, minZ + j)];
                }
                swellTmp[index(minX + i, minZ + j)] = sum / 5.0F;
            }
        }
        swell.clear();
        boolean anySea = false;
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                float v = 0.0F;
                if (top[idx] != 0 && bodyClass[idx] == CLASS_OCEAN && (flags[idx] & FLAG_FALLING) == 0) {
                    float sum = 0.0F;
                    for (int d = -2; d <= 2; d++) {
                        int nj = Math.max(0, Math.min(SIZE - 1, j + d));
                        sum += swellTmp[index(minX + i, minZ + nj)];
                    }
                    v = sum / 5.0F;
                }
                boolean sea = isSea(idx);
                float t = surfTime[idx];
                // No surf sets in a channel or harbour: breakers need open
                // water to build in (they rolled through a village's canals).
                boolean surf = openSea[idx] && t <= SURF_REACH && shelter[idx] > 0.5F;
                surfMask[idx] = surf;
                anySea |= surf || v >= 0.004F;
                // Sea: seconds to the shore and depth. Land near the sea:
                // minus the blocks inland (so the value crosses zero at the
                // water line) and how high its top stands over the sea.
                float g;
                float b;
                if (sea) {
                    g = Math.min(t, SURF_REACH);
                    b = surfDepth[idx];
                } else {
                    g = -Math.max(landDist[idx] - 0.5F, 0.05F);
                    int r = rain[idx] & 0x3FF;
                    b = r == 0 ? 0.0F : Math.max(-4.0F, Math.min(16.0F, r - 129 + 1 - seaSurface()));
                    // Land that only a lake or a bay of the sea reaches gets
                    // no swash: the shader skips it below -8.
                    if (surfLandDist[idx] > LAND_REACH) {
                        b = -16.0F;
                    }
                }
                int o = idx * 8;
                swell.putShort(o, Float.floatToFloat16(Math.max(0.0F, Math.min(1.0F, v))));
                swell.putShort(o + 2, Float.floatToFloat16(g));
                swell.putShort(o + 4, Float.floatToFloat16(b));
                // Surf mask; a column right in front of a wall or cliff adds
                // the wall's height, for the spray of waves slamming into it.
                float a = 0.0F;
                if (surf) {
                    a = 1.0F + wallHeight(minX, minZ, i, j);
                }
                swell.putShort(o + 6, Float.floatToFloat16(a));
            }
        }
        pendingSea = anySea;
        swell.clear();
    }

    /**
     * Height over the sea of the land a sea column faces, when it stands at
     * least 1.2 blocks out of the water (a beach step is not a wall), capped
     * at 8. It falls off over four blocks from the wall, so the surf eases
     * from the beach model into the wall model instead of stepping.
     */
    private float wallHeight(int minX, int minZ, int i, int j) {
        float best = 0.0F;
        float sea = seaSurface();
        // face counts from the block at sea level, whose bottom is seaTop - 128.
        float level0 = seaTop - 128;
        for (int dz = -4; dz <= 4; dz++) {
            for (int dx = -4; dx <= 4; dx++) {
                int ni = i + dx;
                int nj = j + dz;
                if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                    continue;
                }
                int nidx = index(minX + ni, minZ + nj);
                if (top[nidx] != 0) {
                    continue;
                }
                float h = face[nidx] + level0 - sea;
                if (h < 1.2F) {
                    continue;
                }
                int d = Math.max(Math.abs(dx), Math.abs(dz));
                best = Math.max(best, Math.min(h, 8.0F) * Math.max(0.0F, 1.25F - d * 0.25F));
            }
        }
        return best;
    }

    /** Compass directions rim() reports on, counted from +x toward +z. */
    public static final int RIM = 32;
    /** Directions to either side that count toward one of them, about 50 degrees. */
    private static final int RIM_SPREAD = 5;
    private final float[] rimRaw = new float[RIM];
    private final float[] rimSea = new float[RIM];
    private double rimX;
    private double rimZ;
    private long rimNanos;
    private float rimType = 3.0F;

    /**
     * Where the loaded world ends in open sea, for the sea past its edge: 0
     * land to 1 sea for each of RIM directions, then the optical type most of
     * that sea has. Wide windows keep a small island at the edge from cutting
     * a slot into the sea behind it, and changes fade in over a second.
     */
    public void rim(double camX, double camZ, float reach, float[] out, int at) {
        float edge = Math.min(reach, (builtRadius - 0.5F) * 16.0F);
        int[] types = new int[8];
        for (int i = 0; i < RIM; i++) {
            int sea = 0;
            for (int k = 0; k < 6; k++) {
                double angle = (i + (k % 3 - 1) / 3.0) * 2.0 * Math.PI / RIM;
                float r = edge * (k < 3 ? 0.95F : 0.75F);
                int idx = index((int) Math.floor(camX + Math.cos(angle) * r), (int) Math.floor(camZ + Math.sin(angle) * r));
                if (ready && isSea(idx)) {
                    sea++;
                    types[type[idx] & 7]++;
                }
            }
            rimRaw[i] = sea / 6.0F;
        }
        long now = System.nanoTime();
        double dx = camX - rimX;
        double dz = camZ - rimZ;
        boolean jump = dx * dx + dz * dz > 64.0 * 64.0;
        float keep = jump ? 0.0F : (float) Math.exp(-(now - rimNanos) / 0.6e9);
        rimX = camX;
        rimZ = camZ;
        rimNanos = now;
        int most = 0;
        for (int i = 1; i < types.length; i++) {
            if (types[i] > types[most]) {
                most = i;
            }
        }
        if (types[most] > 0) {
            rimType = most;
        }
        for (int i = 0; i < RIM; i++) {
            float sum = 0.0F;
            float weights = 0.0F;
            for (int d = -RIM_SPREAD; d <= RIM_SPREAD; d++) {
                float w = 1.0F - Math.abs(d) / (RIM_SPREAD + 1.0F);
                sum += w * rimRaw[(i + d + RIM) % RIM];
                weights += w;
            }
            float open = Math.max(0.0F, Math.min(1.0F, (sum / weights - 0.2F) / 0.4F));
            open = open * open * (3.0F - 2.0F * open);
            rimSea[i] = open + (rimSea[i] - open) * keep;
            out[at + i] = rimSea[i];
        }
        out[at + RIM] = rimType;
    }

    /** Whether the map holds any sea that swell or surf raises. */
    public boolean hasSea() {
        return ready && hasSea;
    }

    private boolean isSea(int idx) {
        return top[idx] != 0 && bodyClass[idx] == CLASS_OCEAN && (flags[idx] & FLAG_FALLING) == 0;
    }

    /** Distance of the ring sinkMounds looks at, straight and diagonal, blocks. */
    private static final int MOUND_RING = 12;
    private static final int MOUND_RING_DIAGONAL = 9;

    /**
     * Takes small mounds out of the smoothed depth. A swell many times longer
     * than a mound passes over it; read as shallow water it threw a lip a few
     * blocks long in the middle of the bay. A column with deep water all around
     * counts as nearly that deep. Anything close to the surface stays a reef.
     */
    private void sinkMounds(int minX, int minZ) {
        System.arraycopy(surfDepth, 0, surfTmp, 0, surfTmp.length);
        for (int j = MOUND_RING; j < SIZE - MOUND_RING; j++) {
            for (int i = MOUND_RING; i < SIZE - MOUND_RING; i++) {
                int idx = index(minX + i, minZ + j);
                float d = surfTmp[idx];
                if (d < 2.0F || d > 20.0F) {
                    continue;
                }
                float ring = Float.MAX_VALUE;
                for (int n = 0; n < 8 && ring * 0.75F > d; n++) {
                    int r = n < 4 ? MOUND_RING : MOUND_RING_DIAGONAL;
                    ring = Math.min(ring, surfTmp[index(minX + i + SURF_STEPS[n * 2] * r, minZ + j + SURF_STEPS[n * 2 + 1] * r)]);
                }
                if (ring * 0.75F > d) {
                    surfDepth[idx] = d + (ring * 0.75F - d) * Math.min(1.0F, (d - 2.0F) / 2.0F);
                }
            }
        }
    }

    /**
     * Seconds a surf wave needs from each sea column to the shore. Waves slow
     * down as the water gets shallow (c from the dispersion relation at the
     * smoothed depth), so the march from the shore outwards bends the fronts
     * the way refraction does: crests turn to meet the beach and bunch up
     * in the shallows. Also leaves the smoothed depth in {@link #surfDepth}.
     * Returns how many columns the surf reaches.
     */
    private int mapSurf(int minX, int minZ) {
        // Depth over nine blocks each way; land and other water count as dry,
        // so the depth runs down to the shore instead of stepping there.
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                float sum = 0.0F;
                for (int d = -4; d <= 4; d++) {
                    int ni = Math.max(0, Math.min(SIZE - 1, i + d));
                    int nidx = index(minX + ni, minZ + j);
                    sum += isSea(nidx) ? (depth[nidx] & 0xFF) : 0.0F;
                }
                surfTmp[index(minX + i, minZ + j)] = sum / 9.0F;
            }
        }
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                float sum = 0.0F;
                for (int d = -4; d <= 4; d++) {
                    int nj = Math.max(0, Math.min(SIZE - 1, j + d));
                    sum += surfTmp[index(minX + i, minZ + nj)];
                }
                surfDepth[index(minX + i, minZ + j)] = sum / 9.0F;
            }
        }
        sinkMounds(minX, minZ);

        labelLand(minX, minZ);
        Arrays.fill(surfTime, Float.MAX_VALUE);
        surfHeapSize = 0;
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (!isSea(idx)) {
                    continue;
                }
                for (int n = 0; n < 4; n++) {
                    int ni = i + SURF_STEPS[n * 2];
                    int nj = j + SURF_STEPS[n * 2 + 1];
                    if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                        continue;
                    }
                    int nx = minX + ni;
                    int nz = minZ + nj;
                    int nidx = index(nx, nz);
                    if (isSea(nidx) || !slotLoaded[((nz >> 4) & SLOT_MASK) << 6 | ((nx >> 4) & SLOT_MASK)]) {
                        continue;
                    }
                    // A rock or a pillar in the sea is no shore: the waves run
                    // past it (and slam into it) instead of ringing in on it.
                    if (landSize[nidx] < SMALL_LAND) {
                        continue;
                    }
                    // The shore runs along the block edge, half a block out.
                    float t = 0.5F * slowness(surfDepth[idx]);
                    if (t < surfTime[idx]) {
                        surfTime[idx] = t;
                        surfPush(t, i, j);
                    }
                }
            }
        }
        int reached = 0;
        while (surfHeapSize > 0) {
            long e = heapPop();
            int qi = (int) (e & MASK);
            int qj = (int) ((e >> 10) & MASK);
            int qidx = index(minX + qi, minZ + qj);
            float t = surfTime[qidx];
            if ((e >>> 20) > (long) (t * 4096.0F) + 1L) {
                continue;
            }
            reached++;
            float sq = slowness(surfDepth[qidx]);
            for (int n = 0; n < SURF_STEPS.length / 2; n++) {
                int dx = SURF_STEPS[n * 2];
                int dz = SURF_STEPS[n * 2 + 1];
                int ni = qi + dx;
                int nj = qj + dz;
                if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                    continue;
                }
                int nidx = index(minX + ni, minZ + nj);
                if (!isSea(nidx)) {
                    continue;
                }
                float len = (float) Math.sqrt(dx * dx + dz * dz);
                float nt = t + len * 0.5F * (sq + slowness(surfDepth[nidx]));
                if (nt < surfTime[nidx] - 1.0e-4F && nt <= SURF_REACH + 1.0F) {
                    surfTime[nidx] = nt;
                    surfPush(nt, ni, nj);
                }
            }
        }

        // The grid march leaves small kinks along the fronts; one 3 x 3 pass
        // over the reached sea columns rounds them off.
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                float t = surfTime[idx];
                if (t > SURF_REACH + 1.0F) {
                    surfTmp[idx] = t;
                    continue;
                }
                float sum = 0.0F;
                int count = 0;
                for (int dz = -1; dz <= 1; dz++) {
                    for (int dx = -1; dx <= 1; dx++) {
                        int ni = i + dx;
                        int nj = j + dz;
                        if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                            continue;
                        }
                        float nt = surfTime[index(minX + ni, minZ + nj)];
                        if (nt <= SURF_REACH + 1.0F) {
                            sum += nt;
                            count++;
                        }
                    }
                }
                surfTmp[idx] = sum / count;
            }
        }
        System.arraycopy(surfTmp, 0, surfTime, 0, surfTime.length);

        // Distance inland from the sea, for swash running up a beach and
        // spray against walls, and from the open sea alone.
        chamfer(landDist, minX, minZ, false, LAND_FAR);
        chamfer(surfLandDist, minX, minZ, true, LAND_REACH + 2.0F);
        return reached;
    }

    /**
     * Chamfer distance (1 and sqrt 2) from the sea, or from the open sea
     * only, no longer than {@code far}.
     */
    private void chamfer(float[] dist, int minX, int minZ, boolean openOnly, float far) {
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                dist[idx] = isSea(idx) && (!openOnly || openSea[idx]) ? 0.0F : far;
            }
        }
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                float d = dist[idx];
                if (d == 0.0F) {
                    continue;
                }
                if (i > 0) d = Math.min(d, dist[index(minX + i - 1, minZ + j)] + 1.0F);
                if (j > 0) d = Math.min(d, dist[index(minX + i, minZ + j - 1)] + 1.0F);
                if (i > 0 && j > 0) d = Math.min(d, dist[index(minX + i - 1, minZ + j - 1)] + 1.4142F);
                if (i < SIZE - 1 && j > 0) d = Math.min(d, dist[index(minX + i + 1, minZ + j - 1)] + 1.4142F);
                dist[idx] = d;
            }
        }
        for (int j = SIZE - 1; j >= 0; j--) {
            for (int i = SIZE - 1; i >= 0; i--) {
                int idx = index(minX + i, minZ + j);
                float d = dist[idx];
                if (d == 0.0F) {
                    continue;
                }
                if (i < SIZE - 1) d = Math.min(d, dist[index(minX + i + 1, minZ + j)] + 1.0F);
                if (j < SIZE - 1) d = Math.min(d, dist[index(minX + i, minZ + j + 1)] + 1.0F);
                if (i < SIZE - 1 && j < SIZE - 1) d = Math.min(d, dist[index(minX + i + 1, minZ + j + 1)] + 1.4142F);
                if (i > 0 && j < SIZE - 1) d = Math.min(d, dist[index(minX + i - 1, minZ + j + 1)] + 1.4142F);
                dist[idx] = d;
            }
        }
    }

    /**
     * Size of the piece of land each non-sea column belongs to (4-connected,
     * loaded columns only), in {@link #landSize}; 0 on the sea.
     */
    private void labelLand(int minX, int minZ) {
        Arrays.fill(landSize, -1);
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (isSea(idx)) {
                    landSize[idx] = 0;
                }
            }
        }
        for (int j = 0; j < SIZE; j++) {
            for (int i = 0; i < SIZE; i++) {
                int idx = index(minX + i, minZ + j);
                if (landSize[idx] != -1) {
                    continue;
                }
                int head = 0;
                int tail = 0;
                queue[tail++] = (j << 10) | i;
                landSize[idx] = -2;
                boolean open = false;
                while (head < tail) {
                    int q = queue[head++];
                    int qi = q & MASK;
                    int qj = q >> 10;
                    for (int n = 0; n < 4; n++) {
                        int ni = qi + SURF_STEPS[n * 2];
                        int nj = qj + SURF_STEPS[n * 2 + 1];
                        if (ni < 0 || nj < 0 || ni >= SIZE || nj >= SIZE) {
                            open = true;
                            continue;
                        }
                        int nx = minX + ni;
                        int nz = minZ + nj;
                        int nidx = index(nx, nz);
                        if (landSize[nidx] != -1) {
                            continue;
                        }
                        if (!slotLoaded[((nz >> 4) & SLOT_MASK) << 6 | ((nx >> 4) & SLOT_MASK)]) {
                            open = true;
                            continue;
                        }
                        landSize[nidx] = -2;
                        queue[tail++] = (nj << 10) | ni;
                    }
                }
                // Land running off the loaded map is taken as large.
                int size = open ? Integer.MAX_VALUE : tail;
                for (int k = 0; k < tail; k++) {
                    int q = queue[k];
                    landSize[index(minX + (q & MASK), minZ + (q >> 10))] = size;
                }
            }
        }
    }

    private float slowness(float depthBlocks) {
        int i = Math.round(depthBlocks * 8.0F);
        return surfSlowness[Math.max(0, Math.min(surfSlowness.length - 1, i))];
    }

    /**
     * Seconds per block of a wave of the given period at each depth, from
     * the dispersion relation w^2 = g k tanh(k h), one block to the metre.
     */
    private static float[] buildSlowness(float period) {
        float[] out = new float[64 * 8 + 1];
        double omega = 2.0 * Math.PI / period;
        for (int i = 0; i < out.length; i++) {
            double h = Math.max(i / 8.0, 0.25);
            double lo = 0.0;
            double hi = Math.max(omega * omega / 9.81, omega / Math.sqrt(9.81 * h)) * 2.0;
            for (int it = 0; it < 40; it++) {
                double mid = (lo + hi) * 0.5;
                if (9.81 * mid * Math.tanh(mid * h) > omega * omega) {
                    hi = mid;
                } else {
                    lo = mid;
                }
            }
            double k = (lo + hi) * 0.5;
            out[i] = (float) (k / omega);
        }
        return out;
    }

    private void surfPush(float t, int i, int j) {
        heapPush(((long) (t * 4096.0F) << 20) | ((long) j << 10) | i);
    }

    /** Min-heap of keyed grid cells, shared by the inflow and the surf march. */
    private void heapPush(long e) {
        if (surfHeapSize == surfHeap.length) {
            surfHeap = Arrays.copyOf(surfHeap, surfHeap.length * 2);
        }
        int c = surfHeapSize++;
        while (c > 0) {
            int parent = (c - 1) >> 1;
            if (surfHeap[parent] <= e) {
                break;
            }
            surfHeap[c] = surfHeap[parent];
            c = parent;
        }
        surfHeap[c] = e;
    }

    private long heapPop() {
        long first = surfHeap[0];
        long last = surfHeap[--surfHeapSize];
        int c = 0;
        while (true) {
            int l = c * 2 + 1;
            if (l >= surfHeapSize) {
                break;
            }
            int m = l + 1 < surfHeapSize && surfHeap[l + 1] < surfHeap[l] ? l + 1 : l;
            if (surfHeap[m] >= last) {
                break;
            }
            surfHeap[c] = surfHeap[m];
            c = m;
        }
        surfHeap[c] = last;
        return first;
    }

    private static float smoothstep(float a, float b, float x) {
        float t = Math.max(0.0F, Math.min(1.0F, (x - a) / (b - a)));
        return t * t * (3.0F - 2.0F * t);
    }

    /**
     * A pool is a built basin: one flat surface that fills (nearly) all of its
     * bounding rectangle, so the rim seen from above is square. Natural ponds
     * are ragged; even a round one only fills about 79 percent of its box.
     */
    private static boolean isPool(int[] box, int id, int bodyArea) {
        int bo = id * 6;
        int w = box[bo + 1] - box[bo] + 1;
        int h = box[bo + 3] - box[bo + 2] + 1;
        if (w < 2 || h < 2 || bodyArea < 4 || box[bo + 4] != box[bo + 5]) {
            return false;
        }
        int rect = w * h;
        // Small basins must be exact; larger ones may have a corner step or
        // a ladder cut into the rim.
        return rect <= 16 ? bodyArea == rect : bodyArea >= rect * 0.92;
    }

    private static int opticalType(int cls, int kind) {
        if (cls == CLASS_POOL || cls == CLASS_FOUNTAIN) {
            // Built water is kept clean whatever biome it stands in.
            return WaterOptics.CLEAR;
        }
        if (kind == BIOME_MANGROVE) {
            return WaterOptics.MANGROVE;
        }
        if (kind == BIOME_SWAMP) {
            return WaterOptics.SWAMP;
        }
        return switch (cls) {
            case CLASS_POND -> WaterOptics.POND;
            case CLASS_OCEAN -> kind == BIOME_WARM_OCEAN ? WaterOptics.CLEAR
                : kind == BIOME_COLD_OCEAN ? WaterOptics.COLD_OCEAN : WaterOptics.OCEAN;
            default -> kind == BIOME_RIVER ? WaterOptics.RIVER : WaterOptics.LAKE;
        };
    }

    private static int index(int x, int z) {
        return ((z & MASK) << 10) | (x & MASK);
    }

    private static long chunkKey(int cx, int cz) {
        return ((long) cx << 32) ^ (cz & 0xFFFFFFFFL);
    }

    private static int[] buildRing() {
        int r = SLOTS / 2;
        java.util.List<int[]> offsets = new java.util.ArrayList<>();
        for (int dz = -r; dz < r; dz++) {
            for (int dx = -r; dx < r; dx++) {
                offsets.add(new int[] {dx, dz});
            }
        }
        offsets.sort((p, q) -> Integer.compare(p[0] * p[0] + p[1] * p[1], q[0] * q[0] + q[1] * q[1]));
        int[] out = new int[offsets.size() * 2];
        for (int i = 0; i < offsets.size(); i++) {
            out[i * 2] = offsets.get(i)[0];
            out[i * 2 + 1] = offsets.get(i)[1];
        }
        return out;
    }
}
