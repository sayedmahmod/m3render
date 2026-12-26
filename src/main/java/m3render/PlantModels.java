package m3render;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.joml.Vector3fc;

import com.mojang.renderpearl.api.textures.GpuTexture;

import net.minecraft.client.Minecraft;
import net.minecraft.client.model.geom.builders.UVPair;
import net.minecraft.client.renderer.block.dispatch.BlockStateModel;
import net.minecraft.client.renderer.block.dispatch.BlockStateModelPart;
import net.minecraft.client.resources.model.geometry.BakedQuad;
import net.minecraft.core.Direction;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.state.BlockState;

/**
 * The real baked quads of plant models (flowers, grass, crops, saplings), so
 * sun rays can hit the textured geometry instead of two solid diagonal planes.
 *
 * <p>Every plant block state gets an id the first time the voxel builder sees
 * it. The id goes into the plant voxel volume; the shader looks up the quads of
 * that id and tests the ray against the block atlas alpha at the hit point. A
 * rose then casts the shadow of its petals and stem, and a wheat field casts
 * the shadow of its stalks, with the same texels Minecraft renders.
 *
 * <p>GPU layout, in float4 units: slot 0 holds the model count, slot {@code id}
 * holds {@code (firstQuadSlot, quadCount, 0, 0)}, and every quad takes four
 * slots: {@code (p0.xyz, uv0.u) (e1.xyz, uv0.v) (e2.xyz, du1.u) (du1.v, du2.uv, 0)}.
 * {@code e1} and {@code e2} are the quad's edges from vertex 0 to vertices 1
 * and 3, and {@code du1}/{@code du2} the matching atlas UV deltas.
 */
public final class PlantModels {
    /** Ids live in 12 bits of the plant voxel; the other 4 carry the Y offset. */
    public static final int MAX_MODELS = 4095;
    /** Flowerbeds and other busy models fall back to the plane approximation. */
    private static final int MAX_QUADS = 32;
    private static final int HEADER_CAPACITY = MAX_MODELS + 1;

    private static final Object LOCK = new Object();
    private static final Map<BlockState, Integer> IDS = new IdentityHashMap<>();
    private static final List<float[]> QUADS = new ArrayList<>();
    private static int quadCount;
    private static boolean tableDirty = true;
    private static BlockStateModel sentinel;
    private static GpuTexture atlas;
    private static int generation;

    private PlantModels() {
    }

    /**
     * Returns the plant id for a state, or 0 when the model cannot be used.
     * Runs on the voxel worker thread.
     */
    public static int idOf(BlockState state) {
        synchronized (LOCK) {
            Integer known = IDS.get(state);
            if (known != null) {
                return known;
            }
            int id = 0;
            float[] quads = bake(state);
            if (quads != null && IDS.size() < MAX_MODELS) {
                id = QUADS.size() + 1;
                QUADS.add(quads);
                quadCount += quads.length / 16;
                tableDirty = true;
            }
            IDS.put(state, id);
            return id;
        }
    }

    /** Bumped whenever resources reload; the voxel grid then rebuilds fully. */
    public static int generation() {
        return generation;
    }

    /**
     * Keeps the atlas and the model table in step with the loaded resources.
     * Runs on the render thread.
     */
    public static void update(Minecraft client) {
        if (client.gui.overlay() != null) {
            // A resource reload is in flight; models and atlas are half swapped.
            return;
        }
        BlockStateModel probe = client.getModelManager().getBlockStateModelSet().get(Blocks.POPPY.defaultBlockState());
        GpuTexture texture = Compat.blockAtlas(client);
        if (texture == null) {
            return;
        }
        if (probe != sentinel || texture != atlas) {
            boolean reload = sentinel != null;
            sentinel = probe;
            atlas = texture;
            MetalBackend.uploadAtlas(texture);
            if (reload) {
                synchronized (LOCK) {
                    IDS.clear();
                    QUADS.clear();
                    quadCount = 0;
                    tableDirty = true;
                }
                generation++;
            }
        }
        float[] table = null;
        synchronized (LOCK) {
            if (tableDirty) {
                tableDirty = false;
                table = pack();
            }
        }
        if (table != null) {
            MetalBackend.uploadPlantModels(table);
        }
    }

    public static String stats() {
        synchronized (LOCK) {
            return "models=" + QUADS.size() + " quads=" + quadCount + " states=" + IDS.size()
                + " atlas=" + (atlas == null ? "none" : atlas.getWidth(0) + "x" + atlas.getHeight(0)) + " generation=" + generation;
        }
    }

    private static float[] pack() {
        float[] out = new float[(HEADER_CAPACITY + quadCount * 4) * 4];
        out[0] = QUADS.size();
        int slot = HEADER_CAPACITY;
        for (int i = 0; i < QUADS.size(); i++) {
            float[] quads = QUADS.get(i);
            int header = (i + 1) * 4;
            out[header] = slot;
            out[header + 1] = quads.length / 16;
            System.arraycopy(quads, 0, out, slot * 4, quads.length);
            slot += quads.length / 4;
        }
        return out;
    }

    private static float[] bake(BlockState state) {
        BlockStateModel model = Minecraft.getInstance().getModelManager().getBlockStateModelSet().get(state);
        List<BlockStateModelPart> parts = new ArrayList<>();
        model.collectParts(RandomSource.create(42L), parts);
        List<BakedQuad> all = new ArrayList<>();
        for (BlockStateModelPart part : parts) {
            all.addAll(part.getQuads(null));
            for (Direction side : Direction.values()) {
                all.addAll(part.getQuads(side));
            }
        }
        // Crossed models draw every plane twice, once per facing. The alpha
        // test treats both the same, so keep one of each.
        Set<String> seen = new HashSet<>();
        List<float[]> kept = new ArrayList<>();
        for (BakedQuad quad : all) {
            float[][] pos = new float[4][];
            String[] keys = new String[4];
            for (int k = 0; k < 4; k++) {
                Vector3fc at = quad.position(k);
                pos[k] = new float[] {
                    at.x(), at.y(), at.z(), UVPair.unpackU(quad.packedUV(k)), UVPair.unpackV(quad.packedUV(k))
                };
                keys[k] = Math.round(pos[k][0] * 256) + "," + Math.round(pos[k][1] * 256) + ","
                    + Math.round(pos[k][2] * 256);
            }
            Arrays.sort(keys);
            if (!seen.add(String.join(";", keys))) {
                continue;
            }
            float[] p0 = pos[0];
            float[] p1 = pos[1];
            float[] p3 = pos[3];
            kept.add(new float[] {
                p0[0], p0[1], p0[2], p0[3],
                p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2], p0[4],
                p3[0] - p0[0], p3[1] - p0[1], p3[2] - p0[2], p1[3] - p0[3],
                p1[4] - p0[4], p3[3] - p0[3], p3[4] - p0[4], 0.0F
            });
        }
        if (kept.isEmpty() || kept.size() > MAX_QUADS) {
            return null;
        }
        float[] out = new float[kept.size() * 16];
        for (int i = 0; i < kept.size(); i++) {
            System.arraycopy(kept.get(i), 0, out, i * 16, 16);
        }
        return out;
    }
}
