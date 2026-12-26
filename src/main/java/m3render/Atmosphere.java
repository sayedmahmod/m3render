package m3render;

import net.minecraft.client.Minecraft;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.client.renderer.fog.FogData;
import net.minecraft.world.attribute.EnvironmentAttributes;

/**
 * What hangs over the world. The overworld has sun, clouds and weather; the
 * Nether has nothing but its haze and the End its own dark sky. Datapack
 * dimensions follow the sky they ask for in their dimension type.
 *
 * <p>Vanilla bakes its haze into the colour buffer. The mixin on FogRenderer
 * pushes it out of sight and leaves its colour and reach here; the shader puts
 * its own over the lit scene, in the colour of the sky behind it.
 */
public final class Atmosphere {
    public static final int OVERWORLD = 0;
    public static final int NETHER = 1;
    public static final int END = 2;

    /** Below this base temperature a biome is cold enough for northern lights. */
    private static final float AURORA_TEMPERATURE = 0.15F;

    private static float hazeR;
    private static float hazeG;
    private static float hazeB;
    private static float hazeEnd = 96.0F;
    private static float aurora;
    private static long auroraNanos;

    private Atmosphere() {
    }

    public static int kind(ClientLevel level) {
        if (level == null) {
            return OVERWORLD;
        }
        return switch (level.dimensionType().skybox()) {
            case NONE -> NETHER;
            case END -> END;
            default -> OVERWORLD;
        };
    }

    /** Vanilla's terrain fog of this frame, before it is pushed out. */
    public static void remember(FogData fog) {
        hazeR = fog.color.x;
        hazeG = fog.color.y;
        hazeB = fog.color.z;
        hazeEnd = Math.max(16.0F, Math.min(fog.renderDistanceEnd, fog.environmentalEnd));
    }

    /** Parameters 488..492 and 524..527, see the Uniforms struct in Shaders.metal. */
    static void fill(Minecraft client, float[] params) {
        int kind = kind(client.level);
        params[524] = kind;
        params[525] = hazeR;
        params[526] = hazeG;
        params[527] = hazeB;
        params[488] = hazeEnd;
        params[489] = client.gameRenderer.mainCamera().attributeProbe()
            .getValue(EnvironmentAttributes.MOON_PHASE, 1.0F).index();
        params[490] = M3Settings.stars;
        params[491] = kind == OVERWORLD ? aurora(client) : 0.0F;
        params[492] = kind == OVERWORLD ? RainPuddles.rainbow(client) * M3Settings.rainbow : 0.0F;
        if (kind != OVERWORLD) {
            // Clouds, cirrus and cloud shadows stay in the overworld.
            params[108] = 0.0F;
            params[485] = 0.0F;
            params[523] = 0.0F;
        }
    }

    /** Fades in and out over some seconds when the player crosses into a cold biome. */
    private static float aurora(Minecraft client) {
        var camera = client.gameRenderer.mainCamera();
        boolean cold = M3Settings.auroraEverywhere
            || client.level.getBiome(camera.blockPosition()).value().getBaseTemperature() < AURORA_TEMPERATURE;
        long now = System.nanoTime();
        float step = Math.min(0.1F, (now - auroraNanos) / 1.0e9F) / 6.0F;
        auroraNanos = now;
        aurora = cold ? Math.min(1.0F, aurora + step) : Math.max(0.0F, aurora - step);
        return aurora * M3Settings.aurora;
    }
}
