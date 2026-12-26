package m3render;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Predicate;

import org.joml.Vector3fc;

import net.fabricmc.fabric.api.client.model.loading.v1.ModelLoadingPlugin;
import net.fabricmc.fabric.api.client.model.loading.v1.wrapper.WrapperBlockStateModel;
import net.fabricmc.fabric.api.client.renderer.v1.mesh.QuadEmitter;
import net.minecraft.client.Minecraft;
import net.minecraft.client.model.geom.builders.UVPair;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.client.renderer.block.BlockAndTintGetter;
import net.minecraft.client.renderer.block.dispatch.BlockStateModel;
import net.minecraft.client.renderer.block.dispatch.BlockStateModelPart;
import net.minecraft.client.renderer.texture.TextureAtlasSprite;
import net.minecraft.client.resources.model.geometry.BakedQuad;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.SectionPos;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.Identifier;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.Vec3;

import m3render.gui.M3ShaderOptionsScreen;

/**
 * Real relief on the block meshes of cobblestone, bricks, wood, dirt paths and
 * sand.
 *
 * <p>Every carved face becomes a grid whose vertices sink into the block by a
 * height map made from the face's texture ({@code scripts/gen_relief_maps.py}),
 * or, on sand, by dunes and ripples that run across the whole sand surface.
 * The block keeps its full collision and occlusion shape.
 *
 * <p>A vertex on a block edge is shared by every face that meets there, in
 * this block and in its neighbours, and each of them computes the same
 * position from the world position alone: the sum of the sinks of all carved
 * faces through that point. So the mesh is closed without any filler strips.
 * Where a carved face meets a flat face, or a block that is carved another way,
 * the edge stays on the block boundary.
 *
 * <p>A carved face is up to 512 triangles, so only the sections around the
 * camera are carved ({@link Reach}); the shader has faded the relief out by
 * the distance where the meshes turn flat. Sand keeps its dunes everywhere, on
 * a coarser grid far out.
 */
public final class BlockRelief {
    /** Voxel materials the shader reads, see VoxelGrid. */
    public static final int MATERIAL_COBBLE = 32;
    public static final int MATERIAL_CARVED = 40;
    public static final int MATERIAL_WOOD = 42;
    /** Dirt path: carved, and its top sits at 15/16. */
    public static final int MATERIAL_PATH = 44;
    public static final int MATERIAL_SAND = 48;

    private static final int MAP = 64;
    private static final Direction[] DIRS = Direction.values();
    private static final float EDGE = 1.0e-4F;
    /** Grid of a sand face beyond the carved distance: the dunes without their ripples. */
    private static final int FAR_SAND_GRID = 4;
    /** How far the camera may move before the carved sections follow it, in blocks. */
    private static final float SLACK = 8.0F;
    /** Sections sent to the mesh builders per tick when the camera moves on. */
    private static final int REBUILDS_PER_TICK = 12;
    /** Ticks between two checks for sections whose mesh was built for an older reach. */
    private static final int RECHECK_TICKS = 40;

    /** What a block is carved with and which setting drives it. */
    private enum Profile {
        COBBLE(16, true, false),
        STONE_BRICKS(16, true, false),
        BRICKS(16, false, false),
        WOOD(16, false, false),
        PATH(16, false, false),
        SAND(12, true, true);

        final int grid;
        /** All blocks share one relief, so they join seamlessly with each other. */
        final boolean shared;
        /** Procedural dunes instead of a texture height map. */
        final boolean dunes;

        Profile(int grid, boolean shared, boolean dunes) {
            this.grid = grid;
            this.shared = shared;
            this.dunes = dunes;
        }

        boolean carves(Direction d) {
            return switch (this) {
                case PATH, SAND -> d == Direction.UP;
                default -> true;
            };
        }

        /** Groove depth in blocks, or dune height for sand. */
        float depth(Tuning t) {
            return switch (this) {
                case COBBLE -> t.cobble;
                case STONE_BRICKS -> t.stoneBricks;
                case BRICKS -> t.bricks;
                case WOOD -> t.wood;
                case PATH -> t.path;
                case SAND -> t.dunes + t.ripples;
            };
        }
    }

    /** The settings a mesh was built with. Build threads read one snapshot. */
    private record Tuning(float cobble, float stoneBricks, float bricks, float wood, float path,
                          float dunes, float duneSize, float ripples, float windFrom) {
        static Tuning current() {
            if (!M3Settings.enabled) {
                return new Tuning(0, 0, 0, 0, 0, 0, 1, 0, 0);
            }
            return new Tuning(M3Settings.stoneRelief / 16.0F, M3Settings.reliefStoneBricks / 16.0F,
                M3Settings.reliefBricks / 16.0F, M3Settings.reliefWood / 16.0F, M3Settings.reliefPath / 16.0F,
                M3Settings.sandDunes, M3Settings.sandDuneSize, M3Settings.sandRipples * 0.04F,
                M3Settings.sandDunes > 0.0F || M3Settings.sandRipples > 0.0F ? M3Settings.windFrom : 0.0F);
        }
    }

    /**
     * Where blocks are carved: the sections within a distance of a point near
     * the camera. A whole mesh is built with one snapshot of it.
     */
    private record Reach(double x, double y, double z, float radius) {
        /** Distance from the point to a section's box, in blocks. */
        double distance(int sx, int sy, int sz) {
            double dx = Math.max(Math.max(sx * 16.0 - x, x - (sx * 16.0 + 16.0)), 0.0);
            double dy = Math.max(Math.max(sy * 16.0 - y, y - (sy * 16.0 + 16.0)), 0.0);
            double dz = Math.max(Math.max(sz * 16.0 - z, z - (sz * 16.0 + 16.0)), 0.0);
            return Math.sqrt(dx * dx + dy * dy + dz * dz);
        }

        boolean carved(int sx, int sy, int sz) {
            return distance(sx, sy, sz) <= radius;
        }

        boolean carvedAt(BlockPos pos) {
            return carved(pos.getX() >> 4, pos.getY() >> 4, pos.getZ() >> 4);
        }

        /** Whether a section meshed for this reach looks different under another one. */
        boolean differs(Reach other, long section) {
            int sx = SectionPos.x(section);
            int sy = SectionPos.y(section);
            int sz = SectionPos.z(section);
            boolean now = other.carved(sx, sy, sz);
            if (carved(sx, sy, sz) != now) {
                return true;
            }
            if (!now) {
                return false;
            }
            // Edges toward a flat section are pinned, so the neighbours count too.
            if (distance(sx, sy, sz) < radius - 32.0F && other.distance(sx, sy, sz) < other.radius - 32.0F) {
                return false;
            }
            for (int ox = -1; ox <= 1; ox++) {
                for (int oy = -1; oy <= 1; oy++) {
                    for (int oz = -1; oz <= 1; oz++) {
                        if (carved(sx + ox, sy + oy, sz + oz) != other.carved(sx + ox, sy + oy, sz + oz)) {
                            return true;
                        }
                    }
                }
            }
            return false;
        }
    }

    /** The section a build thread is working on, so all of its blocks see the same reach. */
    private static final class Building {
        long section = Long.MIN_VALUE;
        int last;
        Reach reach;
    }

    private static final Map<Block, Profile> PROFILES = new HashMap<>();
    private static final Map<String, byte[]> MAPS = new ConcurrentHashMap<>();
    private static final byte[] NO_MAP = new byte[0];
    private static volatile Tuning tuning = Tuning.current();
    private static volatile Reach reach = new Reach(0.0, 0.0, 0.0, 0.0F);
    /** Sections with blocks that can be carved, and the reach their mesh was built for. */
    private static final Map<Long, Reach> SECTIONS = new ConcurrentHashMap<>();
    private static final ThreadLocal<Building> BUILDING = ThreadLocal.withInitial(Building::new);
    private static final ArrayDeque<Long> REBUILDS = new ArrayDeque<>();
    private static ClientLevel reachLevel;
    private static int recheck;

    private BlockRelief() {
    }

    public static void register() {
        for (Block block : BuiltInRegistries.BLOCK) {
            Identifier id = BuiltInRegistries.BLOCK.getKey(block);
            if ("minecraft".equals(id.getNamespace())) {
                Profile p = profileOf(id.getPath());
                if (p != null) {
                    PROFILES.put(block, p);
                }
            }
        }
        ModelLoadingPlugin.register(ctx -> ctx.modifyBlockModelAfterBake().register((model, context) -> {
            Profile p = PROFILES.get(context.state().getBlock());
            return p == null ? model : Model.wrap(model, p);
        }));
    }

    private static Profile profileOf(String name) {
        switch (name) {
            case "cobblestone", "mossy_cobblestone", "infested_cobblestone":
                return Profile.COBBLE;
            case "stone_bricks", "mossy_stone_bricks", "cracked_stone_bricks", "infested_stone_bricks",
                 "infested_mossy_stone_bricks", "infested_cracked_stone_bricks":
                return Profile.STONE_BRICKS;
            case "bricks", "deepslate_bricks", "cracked_deepslate_bricks", "deepslate_tiles",
                 "cracked_deepslate_tiles", "polished_blackstone_bricks", "cracked_polished_blackstone_bricks",
                 "end_stone_bricks", "mud_bricks", "nether_bricks":
                return Profile.BRICKS;
            case "dirt_path":
                return Profile.PATH;
            case "sand", "red_sand":
                return Profile.SAND;
            case "crimson_stem", "warped_stem", "crimson_hyphae", "warped_hyphae":
                return Profile.WOOD;
            default:
                break;
        }
        if (name.endsWith("_planks") || name.endsWith("_log") || name.endsWith("_wood")) {
            return Profile.WOOD;
        }
        return null;
    }

    /** Whether a voxel material belongs to a block with a carved surface. */
    public static boolean isCarved(int material) {
        return material >= MATERIAL_COBBLE && material <= MATERIAL_SAND;
    }

    /** Voxel material of a carved block, else the rain surface kind from {@link RainPuddles#surfaceMaterial}. */
    public static int voxelMaterial(BlockState state) {
        Profile p = PROFILES.get(state.getBlock());
        if (p == null) {
            return RainPuddles.surfaceMaterial(state);
        }
        return switch (p) {
            case COBBLE -> MATERIAL_COBBLE;
            case SAND -> MATERIAL_SAND;
            case WOOD -> MATERIAL_WOOD;
            case PATH -> MATERIAL_PATH;
            default -> MATERIAL_CARVED;
        };
    }

    /**
     * Rebuilds the chunk meshes when a relief setting changed. Waits while the
     * options screen is open so dragging a slider does not rebuild every frame.
     */
    public static void tick(Minecraft client) {
        followCamera(client);
        Tuning want = Tuning.current();
        if (want.equals(tuning) || client.gui.screen() instanceof M3ShaderOptionsScreen) {
            return;
        }
        tuning = want;
        if (client.level != null) {
            client.levelExtractor.allChanged();
        }
    }

    /** Moves the carved sections along with the camera and rebuilds those that change. */
    private static void followCamera(Minecraft client) {
        if (client.level != reachLevel) {
            reachLevel = client.level;
            SECTIONS.clear();
            REBUILDS.clear();
        }
        if (client.level == null || client.player == null || client.gui.screen() instanceof M3ShaderOptionsScreen) {
            return;
        }
        Vec3 eye = client.player.getEyePosition();
        float radius = M3Settings.reliefDistance + SLACK;
        Reach r = reach;
        if (r.radius != radius || eye.distanceToSqr(r.x, r.y, r.z) > SLACK * SLACK) {
            r = new Reach(eye.x, eye.y, eye.z, radius);
            reach = r;
            recheck = 0;
        }
        if (--recheck < 0) {
            recheck = RECHECK_TICKS;
            double loaded = client.options.getEffectiveRenderDistance() * 16.0 + 64.0;
            for (Map.Entry<Long, Reach> e : SECTIONS.entrySet()) {
                long section = e.getKey();
                Reach built = e.getValue();
                if (built == r) {
                    continue;
                }
                if (r.distance(SectionPos.x(section), SectionPos.y(section), SectionPos.z(section)) > loaded) {
                    SECTIONS.remove(section, built);
                } else if (built.differs(r, section)) {
                    // The build enters the section again if it still has such blocks.
                    SECTIONS.remove(section, built);
                    REBUILDS.add(section);
                } else {
                    SECTIONS.replace(section, built, r);
                }
            }
        }
        for (int i = 0; i < REBUILDS_PER_TICK && !REBUILDS.isEmpty(); i++) {
            long section = REBUILDS.poll();
            client.levelExtractor.setSectionDirty(SectionPos.x(section), SectionPos.y(section), SectionPos.z(section));
        }
    }

    /** The reach for the mesh this thread is building, and the note that the section can be carved. */
    private static Reach reachFor(BlockPos pos) {
        long section = SectionPos.asLong(pos);
        // Builders walk a section in rising y, z, x order; stepping back means a new build.
        int index = (pos.getY() & 15) << 8 | (pos.getZ() & 15) << 4 | (pos.getX() & 15);
        Building b = BUILDING.get();
        if (b.section != section || index <= b.last || b.reach == null) {
            b.section = section;
            b.reach = reach;
            SECTIONS.put(section, b.reach);
        }
        b.last = index;
        return b.reach;
    }

    /** Height map of a block texture, or null when it has none. */
    private static byte[] mapFor(Profile p, TextureAtlasSprite sprite) {
        String name;
        if (p == Profile.COBBLE) {
            name = "cobble";
        } else if (p == Profile.STONE_BRICKS) {
            name = "stone_bricks";
        } else {
            name = sprite.contents().name().getPath();
            name = name.substring(name.lastIndexOf('/') + 1);
            if (name.startsWith("cracked_")) {
                name = name.substring("cracked_".length());
            }
        }
        byte[] map = MAPS.computeIfAbsent(name, BlockRelief::loadMap);
        return map == NO_MAP ? null : map;
    }

    private static byte[] loadMap(String name) {
        String path = "cobble".equals(name) ? "/assets/m3render/cobble_height.bin"
            : "/assets/m3render/relief/" + name + ".bin";
        try (InputStream in = BlockRelief.class.getResourceAsStream(path)) {
            byte[] data = in == null ? null : in.readAllBytes();
            if (data != null && data.length == MAP * MAP) {
                return data;
            }
        } catch (IOException ignored) {
            // No relief for this texture.
        }
        return NO_MAP;
    }

    /** Bilinear, tiling lookup; the same sampling as cobbleHeight() in Shaders.metal. */
    private static float height(byte[] map, float u, float v) {
        float gx = u * MAP - 0.5F;
        float gy = v * MAP - 0.5F;
        int ix = (int) Math.floor(gx);
        int iy = (int) Math.floor(gy);
        float fx = gx - ix;
        float fy = gy - iy;
        int x0 = ix & (MAP - 1);
        int y0 = iy & (MAP - 1);
        int x1 = (x0 + 1) & (MAP - 1);
        int y1 = (y0 + 1) & (MAP - 1);
        float a = map[y0 * MAP + x0] & 0xFF;
        float b = map[y0 * MAP + x1] & 0xFF;
        float c = map[y1 * MAP + x0] & 0xFF;
        float d = map[y1 * MAP + x1] & 0xFF;
        return ((a + (b - a) * fx) * (1.0F - fy) + (c + (d - c) * fx) * fy) / 255.0F;
    }

    /**
     * How far a sand surface sinks at a world position: long dunes across the
     * wind and short ripples on them, both continuous over any number of blocks.
     */
    private static float duneSink(Tuning t, boolean near, double x, double z) {
        double from = Math.toRadians(t.windFrom);
        // Direction the wind blows toward; dune crests lie across it.
        double wx = -Math.sin(from);
        double wz = Math.cos(from);
        double along = x * wx + z * wz;
        double across = -x * wz + z * wx;
        double size = Math.max(t.duneSize, 1.0);
        double crest = along / size + 0.30 * Math.sin(across / (size * 2.3) * Math.PI * 2.0)
            + 0.12 * Math.sin((along * 0.37 + across * 0.83) / size * Math.PI * 2.0);
        // Gentle windward slope, steeper lee side.
        double f = crest - Math.floor(crest);
        double dune = f < 0.7 ? smooth(f / 0.7) : smooth((1.0 - f) / 0.3);
        dune *= 0.75 + 0.25 * Math.sin(across / (size * 3.1) * Math.PI * 2.0 + along / (size * 5.0));
        double ripple = near ? 0.5 + 0.5 * Math.sin((along / 0.85 + 0.2 * Math.sin(across / 2.7)) * Math.PI * 2.0) : 0.5;
        return (float) (t.dunes * (1.0 - dune) + t.ripples * ripple);
    }

    private static double smooth(double x) {
        return x * x * (3.0 - 2.0 * x);
    }

    private static Model reliefModel(BlockState state) {
        return Minecraft.getInstance().getModelManager().getBlockStateModelSet().get(state) instanceof Model m ? m : null;
    }

    /** One quad of a block model, read back from its vertex data. */
    private static final class Face {
        final BakedQuad quad;
        final Direction dir;
        final float[] pos = new float[12];
        final float[] uv = new float[8];
        final byte[] map;

        Face(BakedQuad quad, Profile profile) {
            this.quad = quad;
            this.dir = quad.direction();
            TextureAtlasSprite s = quad.materialInfo().sprite();
            float du = s.getU1() - s.getU0();
            float dv = s.getV1() - s.getV0();
            for (int k = 0; k < 4; k++) {
                Vector3fc corner = quad.position(k);
                for (int a = 0; a < 3; a++) {
                    pos[k * 3 + a] = snap(corner.get(a));
                }
                uv[k * 2] = (UVPair.unpackU(quad.packedUV(k)) - s.getU0()) / du;
                uv[k * 2 + 1] = (UVPair.unpackV(quad.packedUV(k)) - s.getV0()) / dv;
            }
            this.map = profile.dunes ? null : mapFor(profile, s);
        }

        float plane() {
            return pos[dir.getAxis().ordinal()];
        }

        /** A rectangle in its plane, covering the whole block face. */
        boolean fullRect() {
            int axis = dir.getAxis().ordinal();
            for (int a = 0; a < 3; a++) {
                if (a == axis) {
                    for (int k = 1; k < 4; k++) {
                        if (Math.abs(pos[k * 3 + a] - pos[a]) > EDGE) {
                            return false;
                        }
                    }
                    continue;
                }
                float lo = 1.0F;
                float hi = 0.0F;
                for (int k = 0; k < 4; k++) {
                    lo = Math.min(lo, pos[k * 3 + a]);
                    hi = Math.max(hi, pos[k * 3 + a]);
                }
                if (lo > EDGE || hi < 1.0F - EDGE) {
                    return false;
                }
            }
            // Corners 0 and 2 opposite, so the bilinear parametrisation is a rectangle.
            for (int a = 0; a < 3; a++) {
                float mid02 = pos[a] + pos[6 + a];
                float mid13 = pos[3 + a] + pos[9 + a];
                if (Math.abs(mid02 - mid13) > EDGE) {
                    return false;
                }
            }
            return true;
        }

        /** Block-local position at face parameters (s, t). */
        void point(float s, float t, float[] out) {
            for (int a = 0; a < 3; a++) {
                out[a] = snap(bilerp(pos, a, 3, s, t));
            }
        }

        void texture(float s, float t, float[] out) {
            out[0] = bilerp(uv, 0, 2, s, t);
            out[1] = bilerp(uv, 1, 2, s, t);
        }

        /** Face parameters of a block-local point in this face's plane. */
        void param(float[] p, float[] st) {
            float e1 = 0.0F;
            float e3 = 0.0F;
            float l1 = 0.0F;
            float l3 = 0.0F;
            for (int a = 0; a < 3; a++) {
                float d = p[a] - pos[a];
                float a1 = pos[3 + a] - pos[a];
                float a3 = pos[9 + a] - pos[a];
                e1 += d * a1;
                e3 += d * a3;
                l1 += a1 * a1;
                l3 += a3 * a3;
            }
            st[0] = e1 / l1;
            st[1] = e3 / l3;
        }

        private static float bilerp(float[] c, int off, int stride, float s, float t) {
            float a = c[off] + (c[stride + off] - c[off]) * s;
            float b = c[3 * stride + off] + (c[2 * stride + off] - c[3 * stride + off]) * s;
            return a + (b - a) * t;
        }
    }

    private static float snap(float x) {
        return Math.round(x * 4096.0F) / 4096.0F;
    }

    /** The quads of all parts of a block model that belong to one side, or to none (null). */
    private static List<BakedQuad> quads(List<BlockStateModelPart> parts, Direction side) {
        if (parts.size() == 1) {
            return parts.get(0).getQuads(side);
        }
        List<BakedQuad> all = new ArrayList<>();
        for (BlockStateModelPart part : parts) {
            all.addAll(part.getQuads(side));
        }
        return all;
    }

    private static List<BlockStateModelPart> parts(BlockStateModel model, RandomSource random) {
        List<BlockStateModelPart> parts = new ArrayList<>();
        model.collectParts(random, parts);
        return parts;
    }

    private static final class Model extends WrapperBlockStateModel {
        private final Profile profile;
        /** Blocks with equal keys continue each other's relief. */
        private final String family;
        /** Plane of each face in block coordinates, and whether it can be carved. */
        private final float[] plane = new float[6];
        private final boolean[] culled = new boolean[6];
        private final boolean[] carve = new boolean[6];
        /** Turned or mirrored at random per block, like the dirt path: neighbours do not share a height. */
        private boolean turned;

        private Model(BlockStateModel parent, Profile profile, String family) {
            super(parent);
            this.profile = profile;
            this.family = family;
        }

        /** Wraps a plain cube-like model, or returns it unchanged. */
        static BlockStateModel wrap(BlockStateModel parent, Profile profile) {
            List<BlockStateModelPart> parts = parts(parent, RandomSource.create(42L));
            Face[] faces = new Face[6];
            boolean[] culled = new boolean[6];
            boolean turned = false;
            StringBuilder key = new StringBuilder(profile.name());
            for (Direction d : DIRS) {
                List<BakedQuad> quads = quads(parts, d);
                if (quads.size() > 1 || (quads.size() == 1 && quads.get(0).direction() != d)) {
                    return parent;
                }
                if (quads.size() == 1) {
                    faces[d.ordinal()] = new Face(quads.get(0), profile);
                    culled[d.ordinal()] = true;
                }
            }
            for (BakedQuad q : quads(parts, null)) {
                int i = q.direction().ordinal();
                if (faces[i] != null) {
                    return parent;
                }
                faces[i] = new Face(q, profile);
            }
            float[] plane = new float[6];
            boolean[] carve = new boolean[6];
            for (long seed = 1L; seed <= 24L && !turned && !profile.dunes; seed++) {
                // Spread over all bits: the first draw from small seeds is always the same variant.
                Face[] other = faces(parent, profile, seed * 0x9E3779B97F4A7C15L);
                for (int i = 0; i < 6; i++) {
                    turned |= other[i] != null && faces[i] != null && !Arrays.equals(other[i].uv, faces[i].uv);
                }
            }
            for (Direction d : DIRS) {
                int i = d.ordinal();
                Face f = faces[i];
                boolean positive = d.getAxisDirection() == Direction.AxisDirection.POSITIVE;
                plane[i] = f == null ? (positive ? 1.0F : 0.0F) : f.plane();
                carve[i] = f != null && profile.carves(d) && f.fullRect() && (profile.dunes || f.map != null);
                if (f != null && !profile.shared && !turned) {
                    // Per texture relief: only the same texture in the same orientation continues.
                    key.append('|').append(f.quad.materialInfo().sprite().contents().name());
                    for (float c : f.uv) {
                        key.append(',').append(Math.round(c * 16.0F));
                    }
                }
            }
            if (turned && !profile.shared) {
                for (Face f : faces) {
                    key.append('|').append(f == null ? "" : f.quad.materialInfo().sprite().contents().name());
                }
            }
            Model m = new Model(parent, profile, key.toString());
            System.arraycopy(plane, 0, m.plane, 0, 6);
            System.arraycopy(culled, 0, m.culled, 0, 6);
            System.arraycopy(carve, 0, m.carve, 0, 6);
            m.turned = turned;
            return m;
        }

        Face[] facesAt(BlockState state, BlockPos pos) {
            return faces(wrapped, profile, state.getSeed(pos));
        }

        /** The faces a block shows for a random seed. */
        static Face[] faces(BlockStateModel parent, Profile profile, long seed) {
            return faces(parts(parent, RandomSource.create(seed)), profile);
        }

        static Face[] faces(List<BlockStateModelPart> parts, Profile profile) {
            Face[] faces = new Face[6];
            for (Direction d : DIRS) {
                List<BakedQuad> quads = quads(parts, d);
                if (quads.size() == 1) {
                    faces[d.ordinal()] = new Face(quads.get(0), profile);
                }
            }
            for (BakedQuad q : quads(parts, null)) {
                faces[q.direction().ordinal()] = new Face(q, profile);
            }
            return faces;
        }

        boolean sameFamily(Model other) {
            return other != null && other.family.equals(family);
        }

        /** The mesh depends on the world position and the neighbours, so no two blocks can share it. */
        @Override
        public Object createGeometryKey(BlockAndTintGetter level, BlockPos pos, BlockState state, RandomSource random) {
            return null;
        }

        @Override
        public void emitQuads(QuadEmitter emitter, BlockAndTintGetter level, BlockPos pos, BlockState state,
                              RandomSource random, Predicate<Direction> cullTest) {
            Tuning t = tuning;
            if (profile.depth(t) <= 0.0F) {
                wrapped.emitQuads(emitter, level, pos, state, random, cullTest);
                return;
            }
            boolean shown = false;
            for (Direction d : DIRS) {
                shown |= carve[d.ordinal()] && !(culled[d.ordinal()] && cullTest.test(d));
            }
            Reach reach = shown ? reachFor(pos) : null;
            boolean near = shown && reach.carvedAt(pos);
            if (!shown || (!near && !profile.dunes)) {
                wrapped.emitQuads(emitter, level, pos, state, random, cullTest);
                return;
            }
            Face[] faces = faces(parts(wrapped, random), profile);
            Mesher m = new Mesher(this, t, reach, near, emitter, level, state, pos, faces);
            for (Direction d : DIRS) {
                int i = d.ordinal();
                Face f = faces[i];
                if (f == null || (culled[i] && cullTest.test(d))) {
                    continue;
                }
                if (carve[i] && (profile.dunes || f.map != null)) {
                    m.face(f);
                } else {
                    emitter.fromBakedQuad(f.quad);
                    emitter.cullFace(culled[i] ? d : null);
                    emitter.emit();
                }
            }
        }
    }

    /**
     * Builds the carved faces of one block. The edge decisions are cached per
     * face and edge position; scratch arrays are per call, so build threads
     * never share them.
     */
    private static final class Mesher {
        private final Model model;
        private final Tuning tuning;
        private final Reach reach;
        private final boolean near;
        private final QuadEmitter emitter;
        private final BlockAndTintGetter level;
        private final BlockState state;
        private final BlockPos pos;
        private final Face[] faces;
        /** Per face and edge position: 0 unknown, else 1 | pinned << 1 | carved faces << 2. */
        private final int[][] edges = new int[6][27];
        /** Faces of the neighbours of a block that is turned at random. */
        private final Map<BlockPos, Face[]> turnedFaces = new HashMap<>();
        private final BlockPos.MutableBlockPos cursor = new BlockPos.MutableBlockPos();
        private final BlockPos.MutableBlockPos next = new BlockPos.MutableBlockPos();
        private final float[] point = new float[3];
        private final float[] st = new float[2];

        Mesher(Model model, Tuning tuning, Reach reach, boolean near, QuadEmitter emitter,
               BlockAndTintGetter level, BlockState state, BlockPos pos, Face[] faces) {
            this.model = model;
            this.tuning = tuning;
            this.reach = reach;
            this.near = near;
            this.emitter = emitter;
            this.level = level;
            this.state = state;
            this.pos = pos;
            this.faces = faces;
        }

        void face(Face f) {
            int n = near ? model.profile.grid : FAR_SAND_GRID;
            float[] grid = new float[(n + 1) * (n + 1) * 3];
            float[] tex = new float[(n + 1) * (n + 1) * 2];
            float[] taper = model.profile.dunes ? cornerTaper(f) : null;
            float[] sink = new float[3];
            float[] uv = new float[2];
            for (int j = 0; j <= n; j++) {
                for (int i = 0; i <= n; i++) {
                    float s = (float) i / n;
                    float t = (float) j / n;
                    f.point(s, t, point);
                    sink(f.dir, point, sink);
                    float k = 1.0F;
                    if (taper != null) {
                        k = (taper[0] * (1 - s) + taper[1] * s) * (1 - t) + (taper[3] * (1 - s) + taper[2] * s) * t;
                    }
                    int g = (j * (n + 1) + i) * 3;
                    grid[g] = point[0] - sink[0] * k;
                    grid[g + 1] = point[1] - sink[1] * k;
                    grid[g + 2] = point[2] - sink[2] * k;
                    f.texture(s, t, uv);
                    tex[(j * (n + 1) + i) * 2] = uv[0];
                    tex[(j * (n + 1) + i) * 2 + 1] = uv[1];
                }
            }
            TextureAtlasSprite sprite = f.quad.materialInfo().sprite();
            // The grid textures are 0..1 over the sprite; the mesh wants the atlas.
            float u0 = sprite.getU0();
            float v0 = sprite.getV0();
            float du = sprite.getU1() - u0;
            float dv = sprite.getV1() - v0;
            for (int k = 0; k < tex.length; k += 2) {
                tex[k] = u0 + tex[k] * du;
                tex[k + 1] = v0 + tex[k + 1] * dv;
            }
            // Boards and bricks are flat or evenly sloped over most lines of
            // the grid; those lines go, across the whole face so that no edge
            // ends in the middle of another.
            int[] cols = lines(grid, n, 3, (n + 1) * 3);
            int[] rows = lines(grid, n, (n + 1) * 3, 3);
            for (int b = 0; b + 1 < rows.length; b++) {
                int j0 = rows[b];
                int j1 = rows[b + 1];
                for (int a = 0; a + 1 < cols.length; a++) {
                    // Layer, atlas, tint and light of the original face.
                    emitter.fromBakedQuad(f.quad);
                    vertex(0, grid, tex, n, cols[a], j0);
                    vertex(1, grid, tex, n, cols[a + 1], j0);
                    vertex(2, grid, tex, n, cols[a + 1], j1);
                    vertex(3, grid, tex, n, cols[a], j1);
                    emitter.nominalFace(f.dir);
                    emitter.cullFace(null);
                    emitter.emit();
                }
            }
        }

        /**
         * The grid lines a face needs, first and last included: a line goes
         * when every point on it lies on the straight line between its
         * neighbours. step leads to the next line, along to the next point.
         */
        private static int[] lines(float[] grid, int n, int step, int along) {
            int[] keep = new int[n + 1];
            int count = 1;
            int from = 0;
            while (from < n) {
                int to = from + 1;
                while (to < n && straight(grid, n, from, to + 1, step, along)) {
                    to++;
                }
                keep[count++] = to;
                from = to;
            }
            return Arrays.copyOf(keep, count);
        }

        private static boolean straight(float[] grid, int n, int from, int to, int step, int along) {
            for (int line = from + 1; line < to; line++) {
                float w = (float) (line - from) / (to - from);
                for (int k = 0; k <= n; k++) {
                    int at = k * along;
                    for (int c = 0; c < 3; c++) {
                        float a = grid[from * step + at + c];
                        float b = grid[to * step + at + c];
                        if (Math.abs(a + (b - a) * w - grid[line * step + at + c]) > 2.0e-5F) {
                            return false;
                        }
                    }
                }
            }
            return true;
        }

        private void vertex(int k, float[] grid, float[] tex, int n, int i, int j) {
            int g = j * (n + 1) + i;
            emitter.pos(k, grid[g * 3], grid[g * 3 + 1], grid[g * 3 + 2]);
            emitter.uv(k, tex[g * 2], tex[g * 2 + 1]);
            emitter.color(k, -1);
        }

        /** 1 at corners that sink, 0 at pinned ones, in face corner order. */
        private float[] cornerTaper(Face f) {
            float[] out = new float[4];
            float[] c = new float[3];
            for (int k = 0; k < 4; k++) {
                System.arraycopy(f.pos, k * 3, c, 0, 3);
                out[k] = (edge(f.dir, c) & 2) != 0 ? 0.0F : 1.0F;
            }
            return out;
        }

        /** Offset of a surface point into the block: the sum over the carved faces through it. */
        private void sink(Direction face, float[] p, float[] out) {
            out[0] = 0.0F;
            out[1] = 0.0F;
            out[2] = 0.0F;
            int info = edge(face, p);
            if ((info & 2) != 0) {
                return;
            }
            int mask = info >> 2;
            for (Direction d : DIRS) {
                if ((mask & (1 << d.ordinal())) == 0) {
                    continue;
                }
                Face f = faces[d.ordinal()];
                if (f == null) {
                    continue;
                }
                float in;
                if (model.profile.dunes) {
                    in = duneSink(tuning, near, pos.getX() + (double) p[0], pos.getZ() + (double) p[2]);
                } else {
                    if (f.map == null) {
                        continue;
                    }
                    in = model.profile.depth(tuning) * (1.0F - (model.turned ? sharedHeight(d, p) : height(f, p)));
                }
                out[0] += d.getStepX() * in;
                out[1] += d.getStepY() * in;
                out[2] += d.getStepZ() * in;
            }
        }

        private float height(Face f, float[] p) {
            f.param(p, st);
            return BlockRelief.height(f.map, Face.bilerp(f.uv, 0, 2, st[0], st[1]), Face.bilerp(f.uv, 1, 2, st[0], st[1]));
        }

        /**
         * Height on a face whose texture is turned at random per block. The
         * blocks that meet in an edge point each have another height there;
         * all of them take the mean, so the mesh stays closed.
         */
        private float sharedHeight(Direction d, float[] p) {
            int[] sides = {side(p[0]), side(p[1]), side(p[2])};
            sides[d.getAxis().ordinal()] = 0;
            float sum = 0.0F;
            int count = 0;
            float[] local = new float[3];
            for (int ox = 0; ox <= Math.abs(sides[0]); ox++) {
                for (int oy = 0; oy <= Math.abs(sides[1]); oy++) {
                    for (int oz = 0; oz <= Math.abs(sides[2]); oz++) {
                        int x = ox * sides[0];
                        int y = oy * sides[1];
                        int z = oz * sides[2];
                        Face f = faces[d.ordinal()];
                        if (x != 0 || y != 0 || z != 0) {
                            BlockPos at = pos.offset(x, y, z);
                            BlockState there = level.getBlockState(at);
                            Model m = reliefModel(there);
                            if (!model.sameFamily(m)) {
                                continue;
                            }
                            f = turnedFaces.computeIfAbsent(at,
                                k -> m.facesAt(there, k))[d.ordinal()];
                        }
                        if (f == null || f.map == null) {
                            continue;
                        }
                        local[0] = p[0] - x;
                        local[1] = p[1] - y;
                        local[2] = p[2] - z;
                        sum += height(f, local);
                        count++;
                    }
                }
            }
            return count > 0 ? sum / count : 1.0F;
        }

        /**
         * Which carved faces pass through a point on face {@code face}, and
         * whether the point must stay on the block boundary. Every block that
         * touches the point reaches the same answer, so shared vertices match.
         * The point is pinned when a flat face passes through it, when a hidden
         * face there is covered by a block that is not carved the same way, or
         * when the touching blocks of this family disagree on which faces show.
         */
        private int edge(Direction face, float[] p) {
            int px = side(p[0]);
            int py = side(p[1]);
            int pz = side(p[2]);
            int key = (px + 1) * 9 + (py + 1) * 3 + (pz + 1);
            int cached = edges[face.ordinal()][key];
            if (cached != 0) {
                return cached;
            }
            boolean pinned = false;
            int first = -1;
            int[] sides = {px, py, pz};
            for (int ox = 0; ox <= Math.abs(px); ox++) {
                for (int oy = 0; oy <= Math.abs(py); oy++) {
                    for (int oz = 0; oz <= Math.abs(pz); oz++) {
                        int[] o = {ox * px, oy * py, oz * pz};
                        BlockState cs;
                        Model cm;
                        if (ox == 0 && oy == 0 && oz == 0) {
                            cs = state;
                            cm = model;
                        } else {
                            cursor.setWithOffset(pos, o[0], o[1], o[2]);
                            cs = level.getBlockState(cursor);
                            cm = reliefModel(cs);
                            if (!model.sameFamily(cm)) {
                                continue;
                            }
                            // Its section is flat: meet it on the block boundary.
                            pinned = !model.profile.dunes && !reach.carvedAt(cursor);
                        }
                        cursor.setWithOffset(pos, o[0], o[1], o[2]);
                        int shown = 0;
                        for (int a = 0; a < 3 && !pinned; a++) {
                            if (sides[a] != 0) {
                                int sign = o[a] == 0 ? sides[a] : -sides[a];
                                int r = look(cm, cs, axisDir(a, sign));
                                pinned = r < 0;
                                shown |= Math.max(r, 0);
                            }
                        }
                        int fa = face.getAxis().ordinal();
                        if (!pinned && sides[fa] == 0 && Math.abs(cm.plane[face.ordinal()] - p[fa]) < EDGE) {
                            // A face inside the block cell, like the top of a dirt path.
                            int r = look(cm, cs, face);
                            pinned = r < 0;
                            shown |= Math.max(r, 0);
                        }
                        if (first < 0) {
                            first = shown;
                        } else if (shown != first) {
                            pinned = true;
                        }
                        if (pinned) {
                            break;
                        }
                    }
                    if (pinned) {
                        break;
                    }
                }
                if (pinned) {
                    break;
                }
            }
            int info = 1 | (pinned ? 2 : 0) | (Math.max(first, 0) << 2);
            edges[face.ordinal()][key] = info;
            return info;
        }

        /**
         * Face d of the block at {@link #cursor}: its bit when drawn and carved,
         * 0 when hidden by a block that continues the relief, -1 when the point
         * must stay put.
         */
        private int look(Model cm, BlockState cs, Direction d) {
            int i = d.ordinal();
            boolean drawn = true;
            next.setWithOffset(cursor, d);
            BlockState across = level.getBlockState(next);
            if (cm.culled[i]) {
                drawn = Block.shouldRenderFace(cs, across, d);
            }
            if (drawn) {
                return cm.carve[i] ? 1 << i : -1;
            }
            return model.sameFamily(reliefModel(across)) ? 0 : -1;
        }

        private static int side(float c) {
            return c <= EDGE ? -1 : (c >= 1.0F - EDGE ? 1 : 0);
        }

        private static Direction axisDir(int axis, int sign) {
            return switch (axis) {
                case 0 -> sign > 0 ? Direction.EAST : Direction.WEST;
                case 1 -> sign > 0 ? Direction.UP : Direction.DOWN;
                default -> sign > 0 ? Direction.SOUTH : Direction.NORTH;
            };
        }
    }
}
