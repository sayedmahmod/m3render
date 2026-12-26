package m3render;

import net.minecraft.client.Minecraft;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.LeavesBlock;
import net.minecraft.world.level.block.state.BlockState;

/**
 * Rain that soaks the ground and gathers into puddles.
 *
 * <p>The water lives on the GPU, one cell per world column in a 1024 x 1024
 * buffer addressed like {@link WaterMap} ({@code puddleUpdate} in
 * Shaders.metal). Each cell holds:
 * <ul>
 * <li>level: the height of standing water relative to the top of the
 * column's block, in blocks. {@link #DRY} is bone dry. Water first fills the
 * joints and grooves of carved blocks ({@link BlockRelief}), whose floors lie
 * up to a texel below the top, then spreads over the top in the low spots of
 * a gentle noise field, the way a real pavement is never perfectly flat.</li>
 * <li>film: how wet the surface itself is, 0..1.</li>
 * <li>sun: how much sun reached the column the last time it was traced.</li>
 * </ul>
 *
 * <p>Rain raises the level toward the maximum with a time constant of 80 s:
 * joints hold small puddles after a minute, and the low spots on the top
 * hold large ones after about five. Without rain the water evaporates,
 * over some ten minutes in full sun, slowly in shade and at night, so puddles in the sun
 * shrink from their edges while those under a wall last. Only columns the
 * rain actually reaches get wet: the rain map from the water map scan holds
 * the top block of every column and whether it rains, snows or stays dry
 * in its biome there.
 *
 * <p>This class keeps the game clock and the level a column starts from
 * when it first enters the simulated window: the same model run for open
 * ground in average light.
 */
public final class RainPuddles {
    /** Level of a dry column, below the floor of the deepest joint. */
    public static final float DRY = -0.10F;
    /** Time constant of filling at full rain, in seconds. */
    private static final float FILL_SECONDS = 80.0F;

    /** Voxel materials of uncarved surfaces, see {@link #surfaceMaterial}. Clear of the plant range 56..71. */
    public static final int MATERIAL_SOIL = 80;
    public static final int MATERIAL_POROUS = 88;
    public static final int MATERIAL_FILM = 96;
    public static final int MATERIAL_DRY = 104;
    /** Quartz, polished stone, concrete, glazed terracotta, obsidian: mirror under ray tracing. */
    public static final int MATERIAL_POLISHED = 112;
    /** Metal and gem blocks: coloured mirror under ray tracing. */
    public static final int MATERIAL_METAL = 120;

    private static ClientLevel lastLevel;
    private static double lastSeconds = -1.0;
    private static float dt;
    private static boolean reset = true;
    private static int frame;
    private static float level = DRY;
    private static float film;
    /**
     * The wettest any column can be: fills like the open ones, dries like one
     * in the shade. Once both are gone the shader skips the wet ground.
     */
    private static float wettestLevel = DRY;
    private static float wettestFilm;

    private RainPuddles() {
    }

    /**
     * Voxel material of a block that is not carved: soil takes water in and
     * only floods in deep hollows, gravel and snow never hold puddles.
     */
    public static int surfaceMaterial(BlockState state) {
        Block block = state.getBlock();
        if (block instanceof LeavesBlock) {
            return MATERIAL_FILM;
        }
        String name = BuiltInRegistries.BLOCK.getKey(block).getPath();
        return switch (name) {
            case "grass_block", "dirt", "coarse_dirt", "rooted_dirt", "podzol", "mycelium", "mud",
                "farmland", "moss_block", "muddy_mangrove_roots", "clay" -> MATERIAL_SOIL;
            case "gravel", "suspicious_gravel", "soul_sand", "soul_soil" -> MATERIAL_POROUS;
            case "snow", "snow_block", "powder_snow", "ice", "packed_ice", "blue_ice", "frosted_ice" -> MATERIAL_DRY;
            case "iron_block", "gold_block", "netherite_block", "diamond_block", "emerald_block" -> MATERIAL_METAL;
            case "obsidian", "crying_obsidian" -> MATERIAL_POLISHED;
            default -> name.endsWith("_carpet") || name.endsWith("_wool") ? MATERIAL_FILM
                : polishedName(name) ? MATERIAL_POLISHED
                : name.contains("copper") && !name.contains("ore") && !name.contains("raw") ? MATERIAL_METAL
                : 0;
        };
    }

    private static boolean polishedName(String name) {
        return name.contains("quartz") && !name.contains("ore")
            || name.startsWith("polished_")
            || name.endsWith("_concrete")
            || name.endsWith("_glazed_terracotta");
    }

    /** Highest level the water reaches in a lasting rain, from the Puddles setting. */
    static float maxLevel(float rain) {
        float amount = M3Settings.puddles;
        float top = amount <= 1.0F ? DRY + 0.135F * amount : 0.035F + 0.035F * (amount - 1.0F);
        // A thunderstorm brings more water than the drains take.
        return top + (amount > 0.0F ? 0.01F * Math.max(0.0F, rain - 1.0F) * 2.0F : 0.0F);
    }

    /** Advances the clock once per rendered frame, before the parameters are filled. */
    public static void advance(Minecraft client) {
        ClientLevel world = client.level;
        if (world == null) {
            return;
        }
        float partial = client.getDeltaTracker().getGameTimeDeltaPartialTick(true);
        double now = (world.getGameTime() + partial) / 20.0;
        if (world != lastLevel) {
            // Another world or dimension: its ground starts dry.
            lastLevel = world;
            lastSeconds = now;
            reset = true;
            level = DRY;
            film = 0.0F;
            wettestLevel = DRY;
            wettestFilm = 0.0F;
            dt = 0.0F;
            return;
        }
        // The game clock stands still while paused; a jump is a reload, not weather.
        dt = (float) Math.max(0.0, Math.min(0.5, now - lastSeconds));
        lastSeconds = now;
        frame++;
        float rain = rainRate(world, partial);
        float sunY = PostPipeline.sunWorld(client).y;
        float max = maxLevel(rain);
        if (M3Settings.puddleForce >= 0.0F) {
            level = DRY + (max - DRY) * M3Settings.puddleForce;
            film = M3Settings.puddleForce > 0.0F ? 1.0F : 0.0F;
        } else if (rain > 0.001F) {
            float fill = 1.0F - (float) Math.exp(-dt * rain * M3Settings.puddleFill / FILL_SECONDS);
            float soak = 1.0F - (float) Math.exp(-dt * rain / 6.0F);
            level += (max - level) * fill;
            film += (1.0F - film) * soak;
            wettestLevel = Math.max(level, wettestLevel + (max - wettestLevel) * fill);
            wettestFilm = Math.max(film, wettestFilm + (1.0F - wettestFilm) * soak);
        } else {
            float sun = Math.max(0.0F, Math.min(1.0F, sunY * 2.5F)) * 0.6F;
            level = Math.max(DRY, level - dt * evaporation(sunY, sun));
            film = Math.max(0.0F, film - dt * filmDrying(sunY, sun));
            wettestLevel = Math.max(DRY, wettestLevel - dt * evaporation(sunY, 0.0F));
            wettestFilm = Math.max(0.0F, wettestFilm - dt * filmDrying(sunY, 0.0F));
        }
    }

    /** How strong a rainbow stands after rain: full right after it, gone after some two minutes. */
    static float rainbow(Minecraft client) {
        if (M3Settings.puddleForce >= 0.0F) {
            return 0.0F;
        }
        float dry = 1.0F - Math.min(1.0F, client.level.getRainLevel(1.0F));
        float fresh = Math.max(0.0F, Math.min(1.0F, (film - 0.70F) / 0.20F));
        return fresh * dry * dry;
    }

    /** Rain reaching open ground now: 1 in rain, up to 1.5 in a thunderstorm. */
    private static float rainRate(ClientLevel world, float partial) {
        if (!M3Settings.enabled) {
            return 0.0F;
        }
        return world.getRainLevel(partial) * (1.0F + 0.5F * world.getThunderLevel(partial));
    }

    /**
     * Water lost per second in blocks. Full sun takes a large puddle
     * (0.035 above the top) in about ten minutes, shrinking it from the edge,
     * shade in about half an hour; joints hold their water for longer.
     */
    private static float evaporation(float sunY, float sun) {
        float day = Math.max(0.0F, Math.min(1.0F, sunY * 4.0F + 0.3F));
        return (1.0e-5F + 1.5e-5F * day + 5.0e-5F * sun) * M3Settings.puddleDrying;
    }

    /** Film wetness lost per second: about eight minutes in full sun, forty in shade. */
    private static float filmDrying(float sunY, float sun) {
        float day = Math.max(0.0F, Math.min(1.0F, sunY * 4.0F + 0.3F));
        return (1.0F / 3600.0F + day / 2400.0F + sun / 480.0F) * M3Settings.puddleDrying;
    }

    /** Whether any column may be wet or hold water; if not, the shader skips the wet ground. */
    public static boolean wetPossible() {
        return M3Settings.puddleForce >= 0.0F || wettestLevel > DRY + 1.0e-4F || wettestFilm > 0.01F;
    }

    /** Parameters 445..463, see the Uniforms struct in Shaders.metal. */
    public static void fill(Minecraft client, float[] params) {
        ClientLevel world = client.level;
        float partial = client.getDeltaTracker().getGameTimeDeltaPartialTick(true);
        float rain = world != null ? rainRate(world, partial) : 0.0F;
        params[445] = dt;
        params[446] = rain;
        params[447] = maxLevel(rain);
        params[448] = FILL_SECONDS / M3Settings.puddleFill;
        params[449] = M3Settings.puddleDrying;
        params[450] = level;
        params[451] = film;
        params[452] = M3Settings.puddleSize;
        params[453] = M3Settings.enabled ? M3Settings.wetness : 0.0F;
        params[454] = M3Settings.puddleForce;
        params[455] = 0.0F;
        params[456] = reset ? 1.0F : 0.0F;
        params[457] = frame;
        params[458] = M3Settings.fallWobble;
        params[459] = M3Settings.fallStreaks;
        params[464] = M3Settings.fallImpact;
        params[460] = M3Settings.vanillaRain ? 0.0F : M3Settings.rainDrops;
        params[461] = M3Settings.rainDropLength;
        params[462] = M3Settings.rainDropOpacity;
        params[463] = M3Settings.rainDropTint;
    }

    /** Dries every column at once (shader lab). */
    public static void resetAll() {
        reset = true;
        level = DRY;
        film = 0.0F;
        wettestLevel = DRY;
        wettestFilm = 0.0F;
    }

    /** The main frame ran the simulation; a reset is done. */
    public static void simulated() {
        reset = false;
        dt = 0.0F;
    }
}
