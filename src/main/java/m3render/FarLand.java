package m3render;

import net.minecraft.client.Minecraft;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.core.BlockPos;
import net.minecraft.util.Mth;
import net.minecraft.world.level.block.LeavesBlock;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.levelgen.Heightmap;

/**
 * Average colour of the land around the camera in eight directions. From up
 * among the clouds the loaded world is a small disc; the shader goes on with
 * land of this colour past its edge (farLand in Shaders.metal).
 */
final class FarLand {
    /** Directions, counted from +x toward +z, three numbers each. */
    static final int DIRECTIONS = 8;
    /** Columns looked at per frame. */
    private static final int COLUMNS = 6;
    /** How much one column moves its direction's average. */
    private static final float SHARE = 0.03F;
    /** Tinted textures are grey; this is about how bright, leaves with the gaps between them. */
    private static final float GRASS = 0.60F;
    private static final float LEAVES = 0.46F;

    private static final float[] colour = new float[DIRECTIONS * 3];
    private static final float[] weight = new float[DIRECTIONS];
    private static final BlockPos.MutableBlockPos cursor = new BlockPos.MutableBlockPos();
    private static ClientLevel seen;
    private static double lastX;
    private static double lastZ;
    private static int turn;

    private FarLand() {
    }

    static void fill(Minecraft client, double camX, double camZ, float reach, float[] out, int at) {
        ClientLevel level = client.level;
        double dx = camX - lastX;
        double dz = camZ - lastZ;
        if (level != seen || dx * dx + dz * dz > 256.0 * 256.0) {
            java.util.Arrays.fill(weight, 0.0F);
        }
        seen = level;
        lastX = camX;
        lastZ = camZ;
        for (int n = 0; n < COLUMNS; n++) {
            turn++;
            // Golden angle and radical steps: every direction and distance in turn.
            double angle = turn * 2.399963229728653;
            double r = reach * (0.35 + 0.6 * ((turn * 0.618033988749895) % 1.0));
            look(client, level, Mth.floor(camX + Math.cos(angle) * r), Mth.floor(camZ + Math.sin(angle) * r), angle);
        }
        for (int i = 0; i < DIRECTIONS; i++) {
            // A direction without land yet takes what its neighbours have.
            int from = i;
            for (int d = 1; d <= DIRECTIONS / 2 && weight[from] <= 0.0F; d++) {
                from = weight[(i + d) % DIRECTIONS] > 0.0F ? (i + d) % DIRECTIONS : (i - d + DIRECTIONS) % DIRECTIONS;
            }
            for (int c = 0; c < 3; c++) {
                float normal = c == 0 ? 0.085F : c == 1 ? 0.13F : 0.035F;
                out[at + i * 3 + c] = weight[from] > 0.0F ? colour[from * 3 + c] / weight[from] : normal;
            }
        }
    }

    private static void look(Minecraft client, ClientLevel level, int x, int z, double angle) {
        if (!level.hasChunk(x >> 4, z >> 4)) {
            return;
        }
        cursor.set(x, level.getHeight(Heightmap.Types.WORLD_SURFACE, x, z) - 1, z);
        BlockState state = level.getBlockState(cursor);
        if (!state.getFluidState().isEmpty() || state.isAir()) {
            return;
        }
        var source = client.getBlockColors().getTintSource(state, 0);
        int tint = source == null ? -1 : source.colorInWorld(state, level, cursor);
        float bright = tint == -1 ? 0.86F : state.getBlock() instanceof LeavesBlock ? LEAVES : GRASS;
        int rgb = tint == -1 ? state.getMapColor(level, cursor).col : tint;
        if (rgb == 0) {
            return;
        }
        int i = Mth.floor(angle / (2.0 * Math.PI) * DIRECTIONS + 0.5) % DIRECTIONS;
        float keep = weight[i] > 0.0F ? 1.0F - SHARE : 0.0F;
        colour[i * 3] = colour[i * 3] * keep + linear(rgb >> 16, bright) * SHARE;
        colour[i * 3 + 1] = colour[i * 3 + 1] * keep + linear(rgb >> 8, bright) * SHARE;
        colour[i * 3 + 2] = colour[i * 3 + 2] * keep + linear(rgb, bright) * SHARE;
        weight[i] = weight[i] * keep + SHARE;
    }

    private static float linear(int channel, float bright) {
        return (float) Math.pow((channel & 255) / 255.0F * bright, 2.2);
    }
}
