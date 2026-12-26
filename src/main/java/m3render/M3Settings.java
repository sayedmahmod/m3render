package m3render;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.stream.Stream;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

import net.minecraft.client.Minecraft;

/**
 * The look. Every field is read live by the pipeline each frame, so a slider
 * shows its effect immediately; {@link #save()} persists the active state to
 * {@code config/m3render.json}.
 *
 * <p>Presets are complete snapshots of every field. Built-ins (LOW, MEDIUM,
 * HIGH, ULTRA) live in code; user presets are the same JSON as the config,
 * one file per look under {@code config/m3render-presets/}.
 */
public final class M3Settings {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static final Gson GSON = new GsonBuilder().setPrettyPrinting().create();
    public static final String[] BUILTIN_PRESETS = {"LOW", "MEDIUM", "HIGH", "ULTRA"};

    public static boolean enabled = true;
    public static String profile = "MEDIUM";
    /** Profile name from before the mod was switched off, for switching it back on. */
    private static String profileWhenOn = "MEDIUM";

    // Performance
    /**
     * Share of each screen axis the lighting is computed at (0.5..1). Below 1
     * it is brought back to full size with the texture detail of the frame.
     */
    public static float renderScale = 1.0F;
    /**
     * Frame rate to hold by lowering the render scale when it gets slower
     * (see {@link AutoResolution}); 0 never touches the scale.
     */
    public static int targetFps = 0;

    // Grade
    public static float exposure = 1.08F;
    public static float bloom = 1.0F;
    public static float bloomThreshold = 0.70F;
    public static boolean fxaa = true;
    public static boolean aces = true;
    public static float vignette = 0.12F;
    /** Depth of field: 0 off, 1 as strong as a real full-frame lens with this field of view. */
    public static float dof = 2.0F;
    /** F-number of the lens: small numbers open it wide and blur more. */
    public static float dofAperture = 2.0F;
    /** Distance in focus in blocks, 0 follows the crosshair. */
    public static float dofFocus = 0.0F;
    /** Blades of the opening: bright spots become polygons; 0 for round ones. */
    public static int dofBlades = 0;
    /** Samples per pixel: more fill wider blur without grain. */
    public static float dofSamples = 64.0F;
    /** Base saturation before the look; the looks carry their own. */
    public static float saturation = 1.0F;
    /**
     * Colour look, an index into {@link ColorGrade#LOOKS}. Kept when a
     * quality preset is picked: the look is taste, not cost.
     */
    public static int gradeLook = ColorGrade.NATURAL;
    /** How much of the look is applied (0..1). */
    public static float gradeAmount = 1.0F;
    /** The Custom look's values, in {@link ColorGrade}'s order. */
    public static final float[] gradeCustom = ColorGrade.defaults(ColorGrade.NATURAL);

    // Light
    public static float ssao = 1.0F;
    /** 0 = 4 rays, 1 = 6 rays, 2 = 9 rays per probe. */
    public static int aoQuality = 1;
    public static float shadows = 1.0F;
    /** 0 = 32 steps, 1 = 48, 2 = 64 for the sun march. */
    public static int shadowQuality = 1;
    /** Penumbra width (0..1): 0 hard edges, soft edges grow with the distance to the blocker. */
    public static float shadowSoftness = 0.5F;
    /** Blocks from the camera the sun is traced for (16..128); beyond it the ground is lit. */
    public static float shadowDistance = 128.0F;
    /** Grid of the shadow, occlusion and bounce probes: 0 quarter, 1 half, 2 full resolution. */
    public static int lightResolution = 1;
    /**
     * Ray tracing: real sky visibility, bounce light over a long reach and
     * mirror reflections on polished blocks. Off by default; kept when a
     * quality preset is picked.
     */
    public static boolean rayTracing = false;
    /** Strength of the ray traced bounce light (0..2). */
    public static float rtGi = 1.0F;
    /** Rays per probe: 0 = 2, 1 = 4, 2 = 8. */
    public static int rtRays = 1;
    /** How far the rays reach, in blocks (8..48). */
    public static float rtDistance = 24.0F;
    /** Strength of the reflections on polished stone, quartz, concrete and metal blocks (0..1). */
    public static float rtReflections = 1.0F;
    public static final String[] RT_RAYS = {"2", "4", "8"};
    public static final String[] LIGHT_RESOLUTIONS = {"Quarter", "Half", "Full"};
    /** One-bounce indirect light strength. */
    public static float gi = 1.0F;
    /** Take over lighting instead of tinting vanilla's already-lit image. */
    public static boolean relight = true;
    /** Divide vanilla's fixed per-face tint back out of the albedo. */
    public static boolean deshade = true;
    /** Real depth-map entity shadows with animated limb silhouettes. */
    public static boolean meshShadows = true;
    /** Volumetric sun shafts. */
    public static float godRays = 1.0F;
    /** Lens glare and ghosts around the sun. */
    public static float glare = 1.0F;

    // Sky
    /** Volumetric cloud coverage on top of the analytic sky. */
    public static float clouds = 1.0F;
    /**
     * World Y of the cloud deck's base. Low enough to fly up to; the clouds
     * shrink with it, so from the ground they look the same at any height.
     */
    public static float cloudHeight = 300.0F;
    /** Deck thickness in blocks: how tall the towers can grow. */
    public static float cloudThickness = 420.0F;
    /** 0 flat stratocumulus, 1 towering cumulus. */
    public static float cloudType = 0.65F;
    /** Edge erosion by the fine noise: 0 smooth, 1 wispy and billowy. */
    public static float cloudDetail = 0.75F;
    /**
     * Cloud drift toward where the wind blows, in metres per second of a real
     * sky: lower clouds are smaller and drift slower with it.
     */
    public static float cloudSpeed = 12.0F;
    /** High ice cloud streaks. */
    public static float cirrus = 0.45F;
    /** How much of the sun a cloud takes from the ground below it (0..1). */
    public static float cloudShadows = 0.6F;
    /** Brightness of the stars and the Milky Way, and of the stars in the End (0..2). */
    public static float stars = 1.0F;
    /** Northern lights at night in cold biomes (0..2). */
    public static float aurora = 1.0F;
    /** Northern lights over every biome. */
    public static boolean auroraEverywhere = false;
    /** Rainbow opposite a low sun for a while after rain (0..1.5). */
    public static float rainbow = 1.0F;
    /** Ray march steps through the deck (quality). */
    public static float cloudSteps = 48.0F;

    // Water
    /** Wave and reflection quality on water surfaces. */
    public static float waterQuality = 1.0F;
    /** Strength of traced reflections. */
    public static float reflections = 1.0F;
    /** Wave-normal strength on water, 0 for a dead flat mirror. */
    public static float waves = 1.0F;
    /** How strongly the picked water colour replaces what vanilla drew. */
    public static float waterTint = 0.85F;
    /** Water body colour, sRGB 0..1, set from the picker. */
    public static float waterColorR = 0.055F;
    public static float waterColorG = 0.290F;
    public static float waterColorB = 0.330F;
    /** Strength of the submerged look. */
    public static float underwater = 1.0F;
    /** Volumetric light beams while submerged. */
    public static float underwaterRays = 1.0F;
    /** How far out, in chunks, water gets the full surface treatment (1..32). */
    public static int waterDistance = 16;
    /** Wind over open water in m/s; drives the ocean wave spectrum. */
    public static float wind = 7.0F;
    /** Whitecap, shore and splash foam strength. */
    public static float foam = 1.0F;
    /** Compass bearing the wind blows from, in degrees: 0 north, 90 east. */
    public static float windFrom = 315.0F;
    /** Significant wave height of the open sea in blocks (0..2). */
    public static float oceanHeight = 0.7F;
    /** How readily sea crests fold over into whitecaps and surf (0..2). */
    public static float breaking = 1.0F;
    /** Rare sets of long waves that grow in the shallows and break on the shore. */
    public static boolean surf = true;
    /** Height of the biggest breakers at the shore, in blocks (1..8). */
    public static float surfHeight = 5.0F;
    /** How much smaller than the biggest a set may come in (0..0.8). */
    public static float surfSpread = 0.5F;
    /** A wave breaks once it stands this tall against the water depth (0.55..1.1). */
    public static float surfBreak = 0.78F;
    /** Mean seconds between two sets (30..1200). */
    public static float surfEvery = 240.0F;
    /** Waves in a set, give or take one (1..8). */
    public static int surfWaves = 4;
    /** Seconds from one crest to the next (6..14); longer swell runs faster and grows more. */
    public static float surfPeriod = 9.0F;
    /** Sea states for the menu, calm to storm: wind in m/s and wave height in blocks. */
    public static final String[] SEA_STATES = {"Glassy", "Calm", "Moderate", "Rough", "Storm"};
    private static final float[][] SEA_STATE_VALUES = {
        {2.0F, 0.10F}, {5.0F, 0.35F}, {8.0F, 0.75F}, {13.0F, 1.3F}, {20.0F, 2.0F}
    };

    /** The sea state closest to the current wind and wave height. */
    public static int seaState() {
        int best = 0;
        float bestD = Float.MAX_VALUE;
        for (int i = 0; i < SEA_STATE_VALUES.length; i++) {
            float dw = (wind - SEA_STATE_VALUES[i][0]) / 18.0F;
            float dh = (oceanHeight - SEA_STATE_VALUES[i][1]) / 1.9F;
            float d = dw * dw + dh * dh;
            if (d < bestD) {
                bestD = d;
                best = i;
            }
        }
        return best;
    }

    public static void applySeaState(int state) {
        int i = Math.max(0, Math.min(SEA_STATE_VALUES.length - 1, state));
        wind = SEA_STATE_VALUES[i][0];
        oceanHeight = SEA_STATE_VALUES[i][1];
    }

    /** Shader lab only, never saved: pins the surf clock (seconds into the first set), below 0 off. */
    public static float surfDebugTime = -1.0F;
    /** Shader lab only, never saved: pins a set sent in by hand to this many seconds after the key, below 0 off. */
    public static float surfDebugTrigger = -1.0F;
    /** Shader lab only, never saved: bit mask of passes and shader parts to skip, to time them. */
    public static int perfSkip = 0;
    /** Shader lab only, never saved: the old serial GL/Metal hand-off (glFinish, wait for completion), to compare. */
    public static boolean strictSync = false;
    /** Depth of the stone relief on cobblestone in texels (0..2). */
    public static float stoneRelief = 1.0F;
    /** Joint depth on stone bricks in texels (0..2). */
    public static float reliefStoneBricks = 1.0F;
    /** Joint depth on bricks, deepslate and nether bricks in texels (0..2). */
    public static float reliefBricks = 1.0F;
    /** Board and bark depth on planks and logs in texels (0..2). */
    public static float reliefWood = 0.6F;
    /** Rut depth on dirt paths in texels (0..2). */
    public static float reliefPath = 1.0F;
    /** How far from the camera blocks are carved, in blocks (16..88); beyond it they are flat. */
    public static float reliefDistance = 64.0F;
    /** Dune height on sand in blocks (0..0.5). */
    public static float sandDunes = 0.30F;
    /** Dune spacing on sand in blocks (4..32). */
    public static float sandDuneSize = 8.0F;
    /** Wind ripple strength on sand (0..1). */
    public static float sandRipples = 0.5F;
    /** How much water rain leaves standing on the ground (0..2, 0 = no puddles). */
    public static float puddles = 1.0F;
    /** Spacing of the low spots puddles gather in, in blocks (2..16). */
    public static float puddleSize = 5.0F;
    /** How fast rain fills joints and puddles (0.25..4, 1 = large puddles after about five minutes). */
    public static float puddleFill = 1.0F;
    /** How fast puddles and wet surfaces dry (0.25..4). */
    public static float puddleDrying = 1.0F;
    /** How dark and glossy wet surfaces get (0..1). */
    public static float wetness = 1.0F;
    /** Density of the shader's falling raindrops (0..2, 0 = none). */
    public static float rainDrops = 1.0F;
    /** Length of a raindrop streak (0.25..2). */
    public static float rainDropLength = 1.0F;
    /** How clearly the raindrops show (0..1). */
    public static float rainDropOpacity = 0.35F;
    /** How much of the water colour the drops carry (0..1). */
    public static float rainDropTint = 0.35F;
    /** How thick rain hangs in the air (0..2). */
    public static float rainHaze = 1.0F;
    /** How bright lamps, torches and fires look themselves (0..2). */
    public static float lampGlow = 1.0F;
    /** Draw Minecraft's own rain streaks instead of the shader's drops. */
    public static boolean vanillaRain = false;
    /** How strongly the side of falling water bends what lies behind it (0..2). */
    public static float fallWobble = 1.0F;
    /** White streaks in falling water (0..1, 0 = clear water only). */
    public static float fallStreaks = 0.1F;
    /** How hard a tall fall hits the water below: boil, white water, spray. */
    public static float fallImpact = 1.0F;
    /**
     * Test only, never saved: pins every column's water to this share of the
     * way from dry to full (0..1). -1 lets the rain decide.
     */
    public static float puddleForce = -1.0F;

    /**
     * Kinds of water body, indexed like {@code WaterMap.CLASS_*}. Each has its
     * own wave height, colour and clarity.
     */
    public static final String[] BODY_KEYS = {"fountain", "pond", "lake", "ocean", "pool"};
    public static final int BODIES = BODY_KEYS.length;
    /** Body colour: the water type picked from biome and size. */
    public static final int COLOUR_AUTO = -1;
    /** Body colour: the body's own red, green and blue. 0..7 are WaterOptics types. */
    public static final int COLOUR_CUSTOM = 8;
    /** Multiplier on the wind waves a lake holds; the sea uses {@link #oceanHeight}. */
    public static final float[] bodyWaves = new float[BODIES];
    /** Height in blocks of the rings where water falls or flows into the body. */
    public static final float[] bodyInflow = new float[BODIES];
    /** How far in blocks those rings run before they die out. */
    public static final float[] bodyReach = new float[BODIES];
    private static final float[] INFLOW_DEFAULT = {0.10F, 0.08F, 0.06F, 0.05F, 0.10F};
    private static final float[] REACH_DEFAULT = {4.0F, 10.0F, 12.0F, 8.0F, 12.0F};
    public static final int[] bodyColour = new int[BODIES];
    /** Colour of deep water for {@link #COLOUR_CUSTOM}, sRGB 0..1. */
    public static final float[][] bodyRgb = new float[BODIES][3];
    /** Divides absorption and scattering: 2 sees twice as far. */
    public static final float[] bodyClarity = new float[BODIES];
    private static final float[][] BODY_RGB_DEFAULT = {
        {0.18F, 0.62F, 0.66F},  // fountain
        {0.20F, 0.36F, 0.20F},  // pond
        {0.14F, 0.38F, 0.42F},  // lake
        {0.06F, 0.28F, 0.46F},  // ocean
        {0.22F, 0.70F, 0.80F},  // pool
    };

    static {
        resetBodies();
    }

    private static void resetBodies() {
        for (int i = 0; i < BODIES; i++) {
            bodyWaves[i] = 1.0F;
            bodyInflow[i] = INFLOW_DEFAULT[i];
            bodyReach[i] = REACH_DEFAULT[i];
            bodyColour[i] = COLOUR_AUTO;
            bodyRgb[i] = BODY_RGB_DEFAULT[i].clone();
            bodyClarity[i] = 1.0F;
        }
    }

    // Blast
    public static float explosions = 1.0F;
    public static float explodeFireball = 1.0F;
    public static float explodeSmoke = 1.0F;
    public static float explodeDebris = 1.0F;
    public static float explodeDust = 1.0F;
    public static float explodeSparks = 1.0F;
    public static float explodeShake = 1.0F;

    // Lightning
    /** Brightness of lightning; 0 brings Minecraft's own bolts back (0..2). */
    public static float lightning = 1.0F;
    /** How often it flashes far off during thunderstorms (0..2). */
    public static float lightningFar = 1.0F;

    private M3Settings() {
    }

    public static void load() {
        Path path = file();
        if (!Files.isRegularFile(path)) {
            applyProfile("MEDIUM");
            save();
            return;
        }
        try {
            JsonObject json = JsonParser.parseString(Files.readString(path)).getAsJsonObject();
            applyJson(json, true);
        } catch (Exception error) {
            LOGGER.warn("could not load m3render.json", error);
        }
    }

    public static void save() {
        try {
            Path path = file();
            Files.createDirectories(path.getParent());
            Files.writeString(path, GSON.toJson(toJson()));
        } catch (IOException error) {
            LOGGER.warn("could not save m3render.json", error);
        }
    }

    /** Every field, as the config file stores it. */
    public static JsonObject toJson() {
        JsonObject json = new JsonObject();
        json.addProperty("enabled", enabled);
        json.addProperty("profile", profile);
        json.addProperty("profileWhenOn", profileWhenOn);
        json.addProperty("exposure", exposure);
        json.addProperty("bloom", bloom);
        json.addProperty("bloomThreshold", bloomThreshold);
        json.addProperty("fxaa", fxaa);
        json.addProperty("aces", aces);
        json.addProperty("vignette", vignette);
        json.addProperty("dof", dof);
        json.addProperty("dofAperture", dofAperture);
        json.addProperty("dofFocus", dofFocus);
        json.addProperty("dofBlades", dofBlades);
        json.addProperty("dofSamples", dofSamples);
        json.addProperty("saturation", saturation);
        json.addProperty("gradeLook", ColorGrade.LOOKS[Math.max(0, Math.min(ColorGrade.CUSTOM, gradeLook))]);
        json.addProperty("gradeAmount", gradeAmount);
        for (int i = 0; i < ColorGrade.COUNT; i++) {
            json.addProperty(ColorGrade.KEYS[i], gradeCustom[i]);
        }
        json.addProperty("shadowSoftness", shadowSoftness);
        json.addProperty("shadowDistance", shadowDistance);
        json.addProperty("lightResolution", lightResolution);
        json.addProperty("rayTracing", rayTracing);
        json.addProperty("rtGi", rtGi);
        json.addProperty("rtRays", rtRays);
        json.addProperty("rtDistance", rtDistance);
        json.addProperty("rtReflections", rtReflections);
        json.addProperty("ssao", ssao);
        json.addProperty("aoQuality", aoQuality);
        json.addProperty("shadows", shadows);
        json.addProperty("shadowQuality", shadowQuality);
        json.addProperty("gi", gi);
        json.addProperty("relight", relight);
        json.addProperty("deshade", deshade);
        json.addProperty("meshShadows", meshShadows);
        json.addProperty("godRays", godRays);
        json.addProperty("glare", glare);
        json.addProperty("clouds", clouds);
        json.addProperty("cloudAltitude", cloudHeight);
        json.addProperty("cloudDepth", cloudThickness);
        json.addProperty("cloudType", cloudType);
        json.addProperty("cloudDetail", cloudDetail);
        json.addProperty("cloudSpeed", cloudSpeed);
        json.addProperty("cirrus", cirrus);
        json.addProperty("cloudShadows", cloudShadows);
        json.addProperty("stars", stars);
        json.addProperty("aurora", aurora);
        json.addProperty("auroraEverywhere", auroraEverywhere);
        json.addProperty("rainbow", rainbow);
        json.addProperty("cloudSteps", cloudSteps);
        json.addProperty("renderScale", renderScale);
        json.addProperty("targetFps", targetFps);
        json.addProperty("waterQuality", waterQuality);
        json.addProperty("reflections", reflections);
        json.addProperty("waves", waves);
        json.addProperty("waterTint", waterTint);
        json.addProperty("waterColorR", waterColorR);
        json.addProperty("waterColorG", waterColorG);
        json.addProperty("waterColorB", waterColorB);
        json.addProperty("underwater", underwater);
        json.addProperty("underwaterRays", underwaterRays);
        json.addProperty("waterDistance", waterDistance);
        json.addProperty("wind", wind);
        json.addProperty("foam", foam);
        json.addProperty("windFrom", windFrom);
        json.addProperty("oceanHeight", oceanHeight);
        json.addProperty("breaking", breaking);
        json.addProperty("surf", surf);
        json.addProperty("surfHeight", surfHeight);
        json.addProperty("surfSpread", surfSpread);
        json.addProperty("surfBreak", surfBreak);
        json.addProperty("surfEvery", surfEvery);
        json.addProperty("surfWaves", surfWaves);
        json.addProperty("surfPeriod", surfPeriod);
        json.addProperty("stoneRelief", stoneRelief);
        json.addProperty("reliefStoneBricks", reliefStoneBricks);
        json.addProperty("reliefBricks", reliefBricks);
        json.addProperty("reliefWood", reliefWood);
        json.addProperty("reliefPath", reliefPath);
        json.addProperty("reliefDistance", reliefDistance);
        json.addProperty("sandDunes", sandDunes);
        json.addProperty("sandDuneSize", sandDuneSize);
        json.addProperty("sandRipples", sandRipples);
        json.addProperty("puddles", puddles);
        json.addProperty("puddleSize", puddleSize);
        json.addProperty("puddleFill", puddleFill);
        json.addProperty("puddleDrying", puddleDrying);
        json.addProperty("wetness", wetness);
        json.addProperty("rainDrops", rainDrops);
        json.addProperty("rainDropLength", rainDropLength);
        json.addProperty("rainDropOpacity", rainDropOpacity);
        json.addProperty("rainDropTint", rainDropTint);
        json.addProperty("rainHaze", rainHaze);
        json.addProperty("lampGlow", lampGlow);
        json.addProperty("vanillaRain", vanillaRain);
        json.addProperty("fallWobble", fallWobble);
        json.addProperty("fallStreaks", fallStreaks);
        json.addProperty("fallImpact", fallImpact);
        for (int i = 0; i < BODIES; i++) {
            String k = BODY_KEYS[i];
            json.addProperty(k + "Waves", bodyWaves[i]);
            json.addProperty(k + "Inflow", bodyInflow[i]);
            json.addProperty(k + "Reach", bodyReach[i]);
            json.addProperty(k + "Colour", bodyColour[i]);
            json.addProperty(k + "R", bodyRgb[i][0]);
            json.addProperty(k + "G", bodyRgb[i][1]);
            json.addProperty(k + "B", bodyRgb[i][2]);
            json.addProperty(k + "Clarity", bodyClarity[i]);
        }
        json.addProperty("explosions", explosions);
        json.addProperty("explodeFireball", explodeFireball);
        json.addProperty("explodeSmoke", explodeSmoke);
        json.addProperty("explodeDebris", explodeDebris);
        json.addProperty("explodeDust", explodeDust);
        json.addProperty("explodeSparks", explodeSparks);
        json.addProperty("explodeShake", explodeShake);
        json.addProperty("lightning", lightning);
        json.addProperty("lightningFar", lightningFar);
        return json;
    }

    /**
     * Applies a snapshot. Missing keys keep their current value, so an older
     * preset file still loads; with {@code withMeta} the enabled flag and the
     * profile name are taken too (config load), otherwise only the look.
     */
    public static void applyJson(JsonObject json, boolean withMeta) {
        if (withMeta) {
            enabled = json.has("enabled") ? json.get("enabled").getAsBoolean() : true;
            profile = json.has("profile") ? builtinName(json.get("profile").getAsString()) : "MEDIUM";
            // Files from before this key only know "OFF"; the values in them
            // are still the player's, so they come back as a custom look.
            profileWhenOn = !"OFF".equals(profile) ? profile
                : json.has("profileWhenOn") ? json.get("profileWhenOn").getAsString() : "CUSTOM";
        }
        exposure = getFloat(json, "exposure", exposure);
        bloom = getFloat(json, "bloom", bloom);
        bloomThreshold = getFloat(json, "bloomThreshold", bloomThreshold);
        fxaa = getBool(json, "fxaa", fxaa);
        aces = getBool(json, "aces", aces);
        vignette = getFloat(json, "vignette", vignette);
        dof = Math.max(0.0F, getFloat(json, "dof", dof));
        dofAperture = Math.max(0.7F, getFloat(json, "dofAperture", dofAperture));
        dofFocus = Math.max(0.0F, getFloat(json, "dofFocus", dofFocus));
        dofBlades = Math.round(getFloat(json, "dofBlades", dofBlades));
        dofSamples = Math.max(16.0F, Math.min(512.0F, getFloat(json, "dofSamples", dofSamples)));
        saturation = Math.max(0.5F, Math.min(1.5F, getFloat(json, "saturation", saturation)));
        if (json.has("gradeLook")) {
            gradeLook = ColorGrade.lookIndex(json.get("gradeLook").getAsString());
        }
        gradeAmount = Math.max(0.0F, Math.min(1.0F, getFloat(json, "gradeAmount", gradeAmount)));
        for (int i = 0; i < ColorGrade.COUNT; i++) {
            float v = getFloat(json, ColorGrade.KEYS[i], gradeCustom[i]);
            gradeCustom[i] = Math.max(ColorGrade.MIN[i], Math.min(ColorGrade.MAX[i], v));
        }
        shadowSoftness = Math.max(0.0F, Math.min(1.0F, getFloat(json, "shadowSoftness", shadowSoftness)));
        shadowDistance = Math.max(16.0F, Math.min(128.0F, getFloat(json, "shadowDistance", shadowDistance)));
        lightResolution = Math.max(0, Math.min(2, getInt(json, "lightResolution", lightResolution)));
        rayTracing = getBool(json, "rayTracing", rayTracing);
        rtGi = Math.max(0.0F, Math.min(2.0F, getFloat(json, "rtGi", rtGi)));
        rtRays = Math.max(0, Math.min(2, getInt(json, "rtRays", rtRays)));
        rtDistance = Math.max(8.0F, Math.min(48.0F, getFloat(json, "rtDistance", rtDistance)));
        rtReflections = Math.max(0.0F, Math.min(1.0F, getFloat(json, "rtReflections", rtReflections)));
        ssao = getFloat(json, "ssao", ssao);
        aoQuality = getInt(json, "aoQuality", aoQuality);
        shadows = getFloat(json, "shadows", shadows);
        shadowQuality = getInt(json, "shadowQuality", shadowQuality);
        gi = getFloat(json, "gi", gi);
        relight = getBool(json, "relight", relight);
        deshade = getBool(json, "deshade", deshade);
        meshShadows = getBool(json, "meshShadows", meshShadows);
        godRays = getFloat(json, "godRays", godRays);
        glare = getFloat(json, "glare", glare);
        clouds = getFloat(json, "clouds", clouds);
        // New names since the clouds came within reach: the values saved under
        // cloudHeight and cloudThickness belong to a deck a kilometre up.
        cloudHeight = getFloat(json, "cloudAltitude", cloudHeight);
        cloudThickness = getFloat(json, "cloudDepth", cloudThickness);
        cloudType = getFloat(json, "cloudType", cloudType);
        cloudDetail = getFloat(json, "cloudDetail", cloudDetail);
        cloudSpeed = getFloat(json, "cloudSpeed", cloudSpeed);
        cirrus = getFloat(json, "cirrus", cirrus);
        cloudShadows = Math.max(0.0F, Math.min(1.0F, getFloat(json, "cloudShadows", cloudShadows)));
        stars = Math.max(0.0F, Math.min(2.0F, getFloat(json, "stars", stars)));
        aurora = Math.max(0.0F, Math.min(2.0F, getFloat(json, "aurora", aurora)));
        auroraEverywhere = getBool(json, "auroraEverywhere", auroraEverywhere);
        rainbow = Math.max(0.0F, Math.min(1.5F, getFloat(json, "rainbow", rainbow)));
        cloudSteps = getFloat(json, "cloudSteps", cloudSteps);
        renderScale = Math.max(0.5F, Math.min(1.0F, getFloat(json, "renderScale", renderScale)));
        targetFps = Math.max(0, Math.min(240, getInt(json, "targetFps", targetFps)));
        waterQuality = getFloat(json, "waterQuality", waterQuality);
        reflections = getFloat(json, "reflections", reflections);
        waves = getFloat(json, "waves", waves);
        waterTint = getFloat(json, "waterTint", waterTint);
        waterColorR = getFloat(json, "waterColorR", waterColorR);
        waterColorG = getFloat(json, "waterColorG", waterColorG);
        waterColorB = getFloat(json, "waterColorB", waterColorB);
        underwater = getFloat(json, "underwater", underwater);
        underwaterRays = getFloat(json, "underwaterRays", underwaterRays);
        waterDistance = Math.max(1, Math.min(32, getInt(json, "waterDistance", waterDistance)));
        wind = getFloat(json, "wind", wind);
        foam = getFloat(json, "foam", foam);
        windFrom = ((getFloat(json, "windFrom", windFrom) % 360.0F) + 360.0F) % 360.0F;
        oceanHeight = Math.max(0.0F, Math.min(2.0F, getFloat(json, "oceanHeight", oceanHeight)));
        breaking = Math.max(0.0F, Math.min(2.0F, getFloat(json, "breaking", breaking)));
        // The first surf setting was a height out at sea, 0 for none.
        if (!json.has("surf") && json.has("oceanSurf")) {
            surf = getFloat(json, "oceanSurf", 1.0F) > 0.01F;
        }
        surf = getBool(json, "surf", surf);
        surfHeight = Math.max(1.0F, Math.min(8.0F, getFloat(json, "surfHeight", surfHeight)));
        surfSpread = Math.max(0.0F, Math.min(0.8F, getFloat(json, "surfSpread", surfSpread)));
        surfBreak = Math.max(0.55F, Math.min(1.1F, getFloat(json, "surfBreak", surfBreak)));
        surfEvery = Math.max(30.0F, Math.min(1200.0F, getFloat(json, "surfEvery", surfEvery)));
        surfWaves = Math.max(1, Math.min(8, getInt(json, "surfWaves", surfWaves)));
        surfPeriod = Math.max(6.0F, Math.min(14.0F, getFloat(json, "surfPeriod", surfPeriod)));
        // Only a lab override carries this; the saved file never does.
        surfDebugTrigger = getFloat(json, "surfDebugTrigger", -1.0F);
        perfSkip = getInt(json, "perfSkip", 0);
        strictSync = getBool(json, "strictSync", false);
        stoneRelief = Math.max(0.0F, Math.min(2.0F, getFloat(json, "stoneRelief", stoneRelief)));
        reliefStoneBricks = Math.max(0.0F, Math.min(2.0F, getFloat(json, "reliefStoneBricks", reliefStoneBricks)));
        reliefBricks = Math.max(0.0F, Math.min(2.0F, getFloat(json, "reliefBricks", reliefBricks)));
        reliefWood = Math.max(0.0F, Math.min(2.0F, getFloat(json, "reliefWood", reliefWood)));
        reliefPath = Math.max(0.0F, Math.min(2.0F, getFloat(json, "reliefPath", reliefPath)));
        reliefDistance = Math.max(16.0F, Math.min(88.0F, getFloat(json, "reliefDistance", reliefDistance)));
        sandDunes = Math.max(0.0F, Math.min(0.5F, getFloat(json, "sandDunes", sandDunes)));
        sandDuneSize = Math.max(4.0F, Math.min(32.0F, getFloat(json, "sandDuneSize", sandDuneSize)));
        sandRipples = Math.max(0.0F, Math.min(1.0F, getFloat(json, "sandRipples", sandRipples)));
        puddles = Math.max(0.0F, Math.min(2.0F, getFloat(json, "puddles", puddles)));
        puddleSize = Math.max(2.0F, Math.min(16.0F, getFloat(json, "puddleSize", puddleSize)));
        puddleFill = Math.max(0.25F, Math.min(4.0F, getFloat(json, "puddleFill", puddleFill)));
        puddleDrying = Math.max(0.25F, Math.min(4.0F, getFloat(json, "puddleDrying", puddleDrying)));
        wetness = Math.max(0.0F, Math.min(1.0F, getFloat(json, "wetness", wetness)));
        rainDrops = Math.max(0.0F, Math.min(2.0F, getFloat(json, "rainDrops", rainDrops)));
        rainDropLength = Math.max(0.25F, Math.min(2.0F, getFloat(json, "rainDropLength", rainDropLength)));
        rainDropOpacity = Math.max(0.0F, Math.min(1.0F, getFloat(json, "rainDropOpacity", rainDropOpacity)));
        rainDropTint = Math.max(0.0F, Math.min(1.0F, getFloat(json, "rainDropTint", rainDropTint)));
        rainHaze = Math.max(0.0F, Math.min(2.0F, getFloat(json, "rainHaze", rainHaze)));
        lampGlow = Math.max(0.0F, Math.min(2.0F, getFloat(json, "lampGlow", lampGlow)));
        vanillaRain = json.has("vanillaRain") ? json.get("vanillaRain").getAsBoolean() : vanillaRain;
        fallWobble = Math.max(0.0F, Math.min(2.0F, getFloat(json, "fallWobble", fallWobble)));
        fallStreaks = Math.max(0.0F, Math.min(1.0F, getFloat(json, "fallStreaks", fallStreaks)));
        fallImpact = Math.max(0.0F, Math.min(2.0F, getFloat(json, "fallImpact", fallImpact)));
        // Not saved, so restoring the player's settings after a lab run clears it.
        puddleForce = Math.max(-1.0F, Math.min(1.0F, getFloat(json, "puddleForce", -1.0F)));
        if (!json.has("oceanColour") && getInt(json, "waterColorMode", 0) == 1) {
            // Older configs had one picked colour for all water.
            for (int i = 0; i < BODIES; i++) {
                bodyColour[i] = COLOUR_CUSTOM;
                bodyRgb[i] = new float[] {waterColorR, waterColorG, waterColorB};
            }
        }
        for (int i = 0; i < BODIES; i++) {
            String k = BODY_KEYS[i];
            bodyWaves[i] = Math.max(0.0F, Math.min(3.0F, getFloat(json, k + "Waves", bodyWaves[i])));
            bodyInflow[i] = Math.max(0.0F, Math.min(0.5F, getFloat(json, k + "Inflow", bodyInflow[i])));
            bodyReach[i] = Math.max(1.0F, Math.min(48.0F, getFloat(json, k + "Reach", bodyReach[i])));
            bodyColour[i] = Math.max(COLOUR_AUTO, Math.min(COLOUR_CUSTOM, getInt(json, k + "Colour", bodyColour[i])));
            bodyRgb[i][0] = getFloat(json, k + "R", bodyRgb[i][0]);
            bodyRgb[i][1] = getFloat(json, k + "G", bodyRgb[i][1]);
            bodyRgb[i][2] = getFloat(json, k + "B", bodyRgb[i][2]);
            bodyClarity[i] = Math.max(0.25F, Math.min(4.0F, getFloat(json, k + "Clarity", bodyClarity[i])));
        }
        explosions = getFloat(json, "explosions", explosions);
        explodeFireball = getFloat(json, "explodeFireball", explodeFireball);
        explodeSmoke = getFloat(json, "explodeSmoke", explodeSmoke);
        explodeDebris = getFloat(json, "explodeDebris", explodeDebris);
        explodeDust = getFloat(json, "explodeDust", explodeDust);
        explodeSparks = getFloat(json, "explodeSparks", explodeSparks);
        explodeShake = getFloat(json, "explodeShake", explodeShake);
        lightning = Math.max(0.0F, Math.min(2.0F, getFloat(json, "lightning", lightning)));
        lightningFar = Math.max(0.0F, Math.min(2.0F, getFloat(json, "lightningFar", lightningFar)));
    }

    /**
     * Built-in presets. Each one sets every field, so switching from HIGH to
     * LOW does not drag the fine water or the ultra grade along. They differ
     * in cost first: LOW lights a quarter of the pixels (render scale 0.5)
     * and drops bloom, sun rays, glare, mob mesh shadows, depth of field and
     * FXAA; MEDIUM lights at 0.75 without depth of field; HIGH and ULTRA at
     * full resolution with more rays.
     * Three things stay as the player set them: the colour look, ray
     * tracing and the target frame rate.
     */
    public static void applyProfile(String name) {
        name = builtinName(name.toUpperCase(Locale.ROOT));
        if (!List.of("OFF", "LOW", "MEDIUM", "HIGH", "ULTRA").contains(name)) {
            LOGGER.warn("unknown preset {}, using MEDIUM", name);
            name = "MEDIUM";
        }
        if ("OFF".equals(name)) {
            setEnabled(false);
            return;
        }
        enabled = true;
        // Neutral defaults first, then the preset overrides.
        renderScale = 1.0F;
        exposure = 1.08F;
        bloom = 1.0F;
        bloomThreshold = 0.70F;
        fxaa = true;
        aces = true;
        vignette = 0.12F;
        dof = 2.0F;
        dofAperture = 2.0F;
        dofFocus = 0.0F;
        dofBlades = 0;
        dofSamples = 64.0F;
        saturation = 1.0F;
        ssao = 1.0F;
        aoQuality = 1;
        shadows = 1.0F;
        shadowQuality = 1;
        shadowSoftness = 0.5F;
        shadowDistance = 128.0F;
        lightResolution = 1;
        gi = 1.0F;
        relight = true;
        deshade = true;
        meshShadows = true;
        godRays = 1.0F;
        glare = 1.0F;
        clouds = 0.85F;
        cloudHeight = 300.0F;
        cloudThickness = 420.0F;
        cloudType = 0.65F;
        cloudDetail = 0.75F;
        cloudSpeed = 12.0F;
        cirrus = 0.45F;
        cloudShadows = 0.6F;
        stars = 1.0F;
        aurora = 1.0F;
        auroraEverywhere = false;
        rainbow = 1.0F;
        cloudSteps = 48.0F;
        waterQuality = 1.0F;
        reflections = 1.0F;
        waves = 1.0F;
        waterTint = 0.85F;
        waterColorR = 0.055F;
        waterColorG = 0.290F;
        waterColorB = 0.330F;
        underwater = 1.0F;
        underwaterRays = 1.0F;
        waterDistance = 16;
        wind = 7.0F;
        foam = 1.0F;
        windFrom = 315.0F;
        oceanHeight = 0.7F;
        breaking = 1.0F;
        surf = true;
        surfHeight = 5.0F;
        surfSpread = 0.5F;
        surfBreak = 0.78F;
        surfEvery = 240.0F;
        surfWaves = 4;
        surfPeriod = 9.0F;
        stoneRelief = 1.0F;
        reliefStoneBricks = 1.0F;
        reliefBricks = 1.0F;
        reliefWood = 0.6F;
        reliefPath = 1.0F;
        reliefDistance = 64.0F;
        sandDunes = 0.30F;
        sandDuneSize = 8.0F;
        sandRipples = 0.5F;
        puddles = 1.0F;
        puddleSize = 5.0F;
        puddleFill = 1.0F;
        puddleDrying = 1.0F;
        wetness = 1.0F;
        rainDrops = 1.0F;
        rainDropLength = 1.0F;
        rainDropOpacity = 0.35F;
        rainDropTint = 0.35F;
        rainHaze = 1.0F;
        lampGlow = 1.0F;
        vanillaRain = false;
        fallWobble = 1.0F;
        fallStreaks = 0.1F;
        fallImpact = 1.0F;
        resetBodies();
        explosions = 1.0F;
        explodeFireball = 1.0F;
        explodeSmoke = 1.0F;
        explodeDebris = 1.0F;
        explodeDust = 1.0F;
        explodeSparks = 1.0F;
        explodeShake = 1.0F;
        lightning = 1.0F;
        lightningFar = 1.0F;
        switch (name) {
            case "LOW" -> {
                renderScale = 0.5F;
                bloom = 0.0F;
                fxaa = false;
                aoQuality = 0;
                shadowQuality = 0;
                shadowDistance = 64.0F;
                reliefDistance = 32.0F;
                meshShadows = false;
                godRays = 0.0F;
                glare = 0.0F;
                waterQuality = 0.60F;
                underwaterRays = 0.5F;
                waterDistance = 12;
                explosions = 0.8F;
                dof = 0.0F;
                cloudSteps = 32.0F;
                cloudDetail = 0.5F;
            }
            case "MEDIUM" -> {
                renderScale = 0.75F;
                dof = 0.0F;
                aoQuality = 0;
                reliefDistance = 48.0F;
            }
            case "HIGH" -> {
                exposure = 1.08F;
                bloom = 1.15F;
                bloomThreshold = 0.65F;
                vignette = 0.16F;
                ssao = 1.35F;
                aoQuality = 2;
                shadows = 1.25F;
                shadowQuality = 2;
                gi = 1.3F;
                godRays = 1.0F;
                clouds = 1.0F;
                cloudSteps = 64.0F;
                waterQuality = 1.25F;
                reflections = 1.15F;
                underwaterRays = 1.2F;
                waterDistance = 24;
                explosions = 1.25F;
            }
            case "ULTRA" -> {
                exposure = 1.05F;
                bloom = 1.10F;
                bloomThreshold = 0.65F;
                vignette = 0.20F;
                ssao = 1.5F;
                aoQuality = 2;
                reliefDistance = 88.0F;
                shadows = 1.4F;
                shadowQuality = 2;
                gi = 1.5F;
                godRays = 1.2F;
                glare = 1.1F;
                clouds = 1.1F;
                cloudSteps = 80.0F;
                waterQuality = 1.4F;
                reflections = 1.3F;
                waves = 0.8F;
                underwaterRays = 1.5F;
                waterDistance = 32;
                explosions = 1.4F;
                explodeSmoke = 1.4F;
                explodeShake = 1.3F;
            }
            default -> throw new IllegalStateException(name);
        }
        profile = name;
    }

    /** Built-in presets by their older names (FAST, BALANCED, FANCY, CINEMA), for saved configs. */
    private static String builtinName(String name) {
        return switch (name) {
            case "FAST" -> "LOW";
            case "BALANCED" -> "MEDIUM";
            case "FANCY" -> "HIGH";
            case "CINEMA" -> "ULTRA";
            default -> name;
        };
    }

    public static void markCustom() {
        if (!"OFF".equals(profile)) {
            profile = "CUSTOM";
        } else {
            profileWhenOn = "CUSTOM";
        }
    }

    /**
     * Switches the shader on or off without touching a single value of the
     * look, so a quick comparison with vanilla never costs the player their
     * settings.
     */
    public static void setEnabled(boolean on) {
        if (!on && !"OFF".equals(profile)) {
            profileWhenOn = profile;
        }
        enabled = on;
        profile = on ? ("OFF".equals(profile) ? profileWhenOn : profile) : "OFF";
    }

    // ------------------------------------------------------------ user presets

    public static List<String> listPresets() {
        List<String> names = new ArrayList<>();
        Path dir = presetDir();
        if (!Files.isDirectory(dir)) {
            return names;
        }
        try (Stream<Path> files = Files.list(dir)) {
            files.filter(p -> p.getFileName().toString().endsWith(".json"))
                .map(p -> p.getFileName().toString())
                .map(n -> n.substring(0, n.length() - 5))
                .sorted(String.CASE_INSENSITIVE_ORDER)
                .forEach(names::add);
        } catch (IOException error) {
            LOGGER.warn("could not list presets", error);
        }
        return names;
    }

    public static boolean savePreset(String rawName) {
        String name = sanitize(rawName);
        if (name.isEmpty()) {
            return false;
        }
        try {
            Files.createDirectories(presetDir());
            JsonObject json = toJson();
            json.remove("enabled");
            json.remove("profileWhenOn");
            json.addProperty("profile", name);
            Files.writeString(presetDir().resolve(name + ".json"), GSON.toJson(json));
            profile = name;
            save();
            return true;
        } catch (IOException error) {
            LOGGER.warn("could not save preset {}", name, error);
            return false;
        }
    }

    public static boolean loadPreset(String name) {
        Path path = presetDir().resolve(sanitize(name) + ".json");
        if (!Files.isRegularFile(path)) {
            return false;
        }
        try {
            JsonObject json = JsonParser.parseString(Files.readString(path)).getAsJsonObject();
            applyJson(json, false);
            enabled = true;
            profile = sanitize(name);
            save();
            return true;
        } catch (Exception error) {
            LOGGER.warn("could not load preset {}", name, error);
            return false;
        }
    }

    public static boolean deletePreset(String name) {
        try {
            boolean gone = Files.deleteIfExists(presetDir().resolve(sanitize(name) + ".json"));
            if (gone && profile.equals(sanitize(name))) {
                profile = "CUSTOM";
                save();
            }
            return gone;
        } catch (IOException error) {
            LOGGER.warn("could not delete preset {}", name, error);
            return false;
        }
    }

    public static boolean isBuiltin(String name) {
        for (String builtin : BUILTIN_PRESETS) {
            if (builtin.equals(name)) {
                return true;
            }
        }
        return "OFF".equals(name) || "CUSTOM".equals(name);
    }

    /** File-system safe, and never colliding with a built-in name. */
    public static String sanitize(String raw) {
        String name = raw == null ? "" : raw.trim().replaceAll("[^A-Za-z0-9 _\\-]", "").trim();
        if (name.length() > 32) {
            name = name.substring(0, 32).trim();
        }
        if (isBuiltin(name.toUpperCase(Locale.ROOT))) {
            name = name + "-2";
        }
        return name;
    }

    private static float getFloat(JsonObject json, String key, float fallback) {
        return json.has(key) ? json.get(key).getAsFloat() : fallback;
    }

    private static int getInt(JsonObject json, String key, int fallback) {
        return json.has(key) ? json.get(key).getAsInt() : fallback;
    }

    private static boolean getBool(JsonObject json, String key, boolean fallback) {
        return json.has(key) ? json.get(key).getAsBoolean() : fallback;
    }

    private static Path file() {
        return Minecraft.getInstance().gameDirectory.toPath().resolve("config").resolve("m3render.json");
    }

    private static Path presetDir() {
        return Minecraft.getInstance().gameDirectory.toPath().resolve("config").resolve("m3render-presets");
    }
}
