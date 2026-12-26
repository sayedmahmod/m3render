package m3render.gui;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.function.Consumer;
import java.util.function.DoubleConsumer;
import java.util.function.IntConsumer;

import m3render.ColorGrade;
import m3render.ExplosionFx;
import m3render.M3Settings;
import m3render.WaterMap;
import m3render.WaterOptics;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.components.AbstractWidget;
import net.minecraft.client.gui.components.EditBox;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.network.chat.Component;

/**
 * The shader menu.
 *
 * <p>It is a grading bay, not a settings page: a panel down the left edge and
 * the live world to the right of it as the monitor. Nothing is dimmed and the
 * game is not paused, so every slider is judged against the picture it changes
 * rather than against a darkened copy of it. Tabs group the panel by what is
 * being graded, and each tab scrolls on its own.
 */
public class M3ShaderOptionsScreen extends Screen {
    private static final int PANEL_W = 218;
    private static final int ROW_H = 16;
    private static final int GAP = 3;
    private static final int PAD = 8;
    private static final int HEADER_H = 44;
    private static final int TAB_H = 18;
    /** Tabs per row; the names no longer fit on one. */
    private static final int TABS_PER_ROW = 4;
    private static final int FOOTER_H = 26;

    private static final int BG = 0xF0121417;
    private static final int EDGE = 0xFF2E3338;
    private static final int TEXT = 0xFFE8EAEC;
    private static final int DIM = 0xFF8A9198;
    private static final int SECTION = 0xFF6FA8C8;

    private static final String[] TABS = {"Grade", "Light", "Sky", "Water", "Surf", "Blast", "Blocks", "Looks"};
    private static final String[] QUALITY = {"Fast", "Balanced", "High"};
    /** Body colour choices: auto, the eight WaterOptics types, custom. */
    private static final String[] BODY_COLOURS = {
        "Auto", "Clear", "Deep Blue", "Cold Sea", "Lake", "Silty", "Green", "Swamp", "Muddy", "Custom"
    };
    private static final String[] COMPASS = {
        "N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"
    };
    /** Body sub-tabs in menu order, as WaterMap classes. */
    private static final int[] BODY_ORDER = {
        WaterMap.CLASS_OCEAN, WaterMap.CLASS_LAKE, WaterMap.CLASS_POND, WaterMap.CLASS_POOL, WaterMap.CLASS_FOUNTAIN
    };
    private static final String[] WAVE_COUNTS = {"1", "2", "3", "4", "5", "6", "7", "8"};
    private static final String[] BODY_LABELS = {"Ocean", "Lake", "Pond", "Pool", "Fountain"};
    private static final String[] BODY_NOTES = {
        "Open water in ocean biomes: swell up to two blocks high, whitecaps and surf where it breaks on the shore.",
        "Large inland water: short wind chop, no swell.",
        "Closed natural water up to 600 blocks: no wind, it moves where water falls or flows in. Green by default.",
        "Flat water filling a square rim: still and clear until water falls or flows in.",
        "Small basins fed by falling water: rings from the fall.",
    };
    private static int activeBody;
    private static final String[] CHUNKS = chunkNames();
    private static int activeTab;
    private static String presetStatus = "";

    private static String[] chunkNames() {
        String[] names = new String[32];
        for (int i = 0; i < names.length; i++) {
            names[i] = (i + 1) + (i == 0 ? " chunk" : " chunks");
        }
        return names;
    }

    private final Screen parent;
    private final List<AbstractWidget> content = new ArrayList<>();
    private final List<Integer> contentBaseY = new ArrayList<>();
    private final List<String> labels = new ArrayList<>();
    private final List<Integer> labelBaseY = new ArrayList<>();
    /** Tabs and footer: drawn outside the scrolling view's scissor. */
    private final List<AbstractWidget> chrome = new ArrayList<>();
    /** The look buttons of the Grade tab, to mark Custom while a slider moves. */
    private final List<M3Button> lookButtons = new ArrayList<>();
    private int scroll;
    private int contentHeight;
    private int cursorY;
    private EditBox presetName;
    private int swatchBaseY = -1;

    /** Opens the menu on the given tab; the shader lab uses it for screenshots. */
    public static void openTab(net.minecraft.client.Minecraft client, int tab) {
        activeTab = tab;
        client.setScreen(new M3ShaderOptionsScreen(null));
    }

    public static int tabCount() {
        return TABS.length;
    }

    public static String tabName(int tab) {
        return TABS[tab];
    }

    public M3ShaderOptionsScreen(Screen parent) {
        super(Component.literal("M3 Metal"));
        this.parent = parent;
    }

    private int viewTop() {
        return HEADER_H + TAB_H * tabRows() + 4;
    }

    private int viewBottom() {
        return this.height - FOOTER_H;
    }

    private static int tabRows() {
        return (TABS.length + TABS_PER_ROW - 1) / TABS_PER_ROW;
    }

    private int rowWidth() {
        return PANEL_W - PAD * 2;
    }

    @Override
    protected void init() {
        content.clear();
        contentBaseY.clear();
        labels.clear();
        labelBaseY.clear();
        chrome.clear();
        swatchBaseY = -1;

        // Two rows of tabs. In each row a tab is as wide as its name plus an
        // equal share of the spare width, so the gaps between the names are
        // even and the bar ends flush with the rows below.
        for (int row = 0; row < tabRows(); row++) {
            int first = row * TABS_PER_ROW;
            int last = Math.min(TABS.length, first + TABS_PER_ROW);
            int textTotal = 0;
            for (int i = first; i < last; i++) {
                textTotal += this.font.width(TABS[i]);
            }
            int spare = Math.max(0, rowWidth() - textTotal);
            int x0 = PAD;
            int textSoFar = 0;
            for (int i = first; i < last; i++) {
                int index = i;
                textSoFar += this.font.width(TABS[i]);
                int x1 = PAD + textSoFar + spare * (i - first + 1) / (last - first);
                addChrome(new M3Button(x0, HEADER_H + row * TAB_H, x1 - x0, TAB_H, TABS[i], () -> {
                    activeTab = index;
                    scroll = 0;
                    this.rebuildWidgets();
                }).tab().selected(activeTab == i));
                x0 = x1;
            }
        }

        cursorY = 0;
        switch (activeTab) {
            case 0 -> buildGrade();
            case 1 -> buildLight();
            case 2 -> buildSky();
            case 3 -> buildWater();
            case 4 -> buildSurf();
            case 5 -> buildBlast();
            case 6 -> buildBlocks();
            default -> buildPresets();
        }
        contentHeight = cursorY;
        scroll = Math.max(0, Math.min(scroll, Math.max(0, contentHeight - (viewBottom() - viewTop()))));

        int footY = this.height - FOOTER_H + 4;
        int halfW = (rowWidth() - 4) / 2;
        addChrome(new M3Toggle(PAD, footY, halfW, 18, "Shaders", M3Settings.enabled, value -> {
            M3Settings.setEnabled(value);
            M3Settings.save();
            this.rebuildWidgets();
        }));
        addChrome(new M3Button(PAD + halfW + 4, footY, halfW, 18, "Close", this::onClose));
        layout();
    }

    // ---------------------------------------------------------------- builders

    private void section(String title) {
        if (cursorY > 0) {
            cursorY += 6;
        }
        labels.add(title);
        labelBaseY.add(cursorY);
        cursorY += 11;
    }

    /** A line of explanatory text; leading space marks it as a note, not a heading. */
    private void note(String text) {
        // Wrapped to the row width: the view is scissored to the panel, so a
        // long line would be cut off mid word.
        StringBuilder line = new StringBuilder();
        for (String word : text.split(" ")) {
            String next = line.length() == 0 ? word : line + " " + word;
            if (line.length() > 0 && this.font.width(next) > rowWidth()) {
                noteLine(line.toString());
                line.setLength(0);
                line.append(word);
            } else {
                line.setLength(0);
                line.append(next);
            }
        }
        if (line.length() > 0) {
            noteLine(line.toString());
        }
    }

    private void noteLine(String text) {
        labels.add(" " + text);
        labelBaseY.add(cursorY);
        cursorY += 10;
    }

    private M3Slider slider(String label, double min, double max, double current, DoubleConsumer apply) {
        M3Slider widget = new M3Slider(PAD, 0, rowWidth(), ROW_H, label, min, max, current, value -> {
            apply.accept(value);
            M3Settings.markCustom();
        });
        add(widget);
        return widget;
    }

    private void toggle(String label, boolean state, Consumer<Boolean> apply) {
        add(new M3Toggle(PAD, 0, rowWidth(), ROW_H, label, state, value -> {
            apply.accept(value);
            M3Settings.markCustom();
            M3Settings.save();
        }));
    }

    /** A slider over a small set of named steps, for the quality knobs. */
    private void steps(String label, String[] names, int current, IntConsumer apply) {
        slider(label, 0.0, names.length - 1, current, value -> apply.accept((int) Math.round(value))).names(names);
    }

    private void add(AbstractWidget widget) {
        content.add(widget);
        contentBaseY.add(cursorY);
        this.addRenderableWidget(widget);
        cursorY += ROW_H + GAP;
    }

    private void buildGrade() {
        section("Look");
        int rowW = rowWidth();
        lookButtons.clear();
        for (int i = 0; i < ColorGrade.LOOKS.length; i += 2) {
            int y = cursorY;
            for (int col = 0; col < 2 && i + col < ColorGrade.LOOKS.length; col++) {
                int look = i + col;
                int x0 = PAD + (rowW + 2) * col / 2;
                int x1 = PAD + (rowW + 2) * (col + 1) / 2 - 2;
                M3Button button = new M3Button(x0, 0, x1 - x0, ROW_H, ColorGrade.LOOKS[look], () -> {
                    M3Settings.gradeLook = look;
                    M3Settings.save();
                    this.rebuildWidgets();
                }).selected(M3Settings.gradeLook == look);
                lookButtons.add(button);
                addAt(button, y);
            }
            cursorY += ROW_H + GAP;
        }
        slider("Look Strength", 0.00, 1.00, M3Settings.gradeAmount, v -> M3Settings.gradeAmount = (float) v);
        note("Natural is the everyday look. The others are moods; Look Strength blends any of them with the plain frame.");

        section("Adjust");
        note("The sliders start from the look above. Moving one makes it your Custom look.");
        float[] shown = ColorGrade.current();
        gradeSlider("Temperature", ColorGrade.TEMP, shown);
        gradeSlider("Tint", ColorGrade.TINT, shown);
        gradeSlider("Saturation", ColorGrade.SAT, shown);
        gradeSlider("Vibrance", ColorGrade.VIBRANCE, shown);
        gradeSlider("Contrast", ColorGrade.CONTRAST, shown);
        gradeSlider("Mid Tones", ColorGrade.MID, shown);
        gradeSlider("Blacks", ColorGrade.BLACK, shown);
        gradeSlider("Highlights", ColorGrade.HIGH, shown);
        note("Temperature: blue to amber. Tint: green to magenta. Vibrance lifts muted colours more than strong ones. Blacks above 0 fade them like film, below 0 crush them.");
        gradeSlider("Shadow Hue", ColorGrade.SHADOW_HUE, shown);
        gradeSlider("Shadow Tint", ColorGrade.SHADOW_AMT, shown);
        gradeSlider("Highlight Hue", ColorGrade.LIGHT_HUE, shown);
        gradeSlider("Highlight Tint", ColorGrade.LIGHT_AMT, shown);
        note("Split toning: a colour for the shade and one for the light. Hue in degrees: 30 orange, 60 yellow, 120 green, 190 cyan, 220 blue, 300 magenta.");

        section("Tone");
        slider("Exposure", 0.60, 1.60, M3Settings.exposure, v -> M3Settings.exposure = (float) v);
        toggle("ACES Tonemap", M3Settings.aces, v -> M3Settings.aces = v);
        section("Bloom");
        slider("Bloom", 0.00, 2.00, M3Settings.bloom, v -> M3Settings.bloom = (float) v);
        slider("Lamp Glow", 0.00, 2.00, M3Settings.lampGlow, v -> M3Settings.lampGlow = (float) v);
        slider("Threshold", 0.40, 0.95, M3Settings.bloomThreshold, v -> M3Settings.bloomThreshold = (float) v);
        section("Depth of Field");
        slider("Strength", 0.00, 8.00, M3Settings.dof, v -> M3Settings.dof = v < 0.05 ? 0.0F : (float) v);
        note("1 blurs as much as a real full-frame lens with your field of view, 0 turns it off. A narrow field of view blurs more, as a telephoto lens does.");
        slider("Aperture (f/)", 0.95, 16.0, M3Settings.dofAperture, v -> M3Settings.dofAperture = (float) v);
        slider("Focus Distance", 0.0, 64.0, M3Settings.dofFocus, v -> M3Settings.dofFocus = v < 0.2 ? 0.0F : (float) v);
        note("0 focuses on whatever is in the crosshair.");
        slider("Aperture Blades", 0.0, 9.0, M3Settings.dofBlades, v -> M3Settings.dofBlades = v < 2.5 ? 0 : (int) Math.round(v));
        slider("Blur Samples", 32.0, 400.0, M3Settings.dofSamples, v -> M3Settings.dofSamples = (float) Math.round(v));
        note("Blades turn bright spots into polygons, 0 keeps them round. More samples allow wider blur; use the maximum for screenshots.");
        section("Lens");
        slider("Vignette", 0.00, 0.40, M3Settings.vignette, v -> M3Settings.vignette = (float) v);
        slider("Sun Glare", 0.00, 2.00, M3Settings.glare, v -> M3Settings.glare = (float) v);
        toggle("FXAA", M3Settings.fxaa, v -> M3Settings.fxaa = v);
    }

    /** A slider over one value of the colour look; moving it switches to Custom. */
    private void gradeSlider(String label, int index, float[] shown) {
        slider(label, ColorGrade.MIN[index], ColorGrade.MAX[index], shown[index], v -> {
            if (M3Settings.gradeLook != ColorGrade.CUSTOM) {
                System.arraycopy(ColorGrade.current(), 0, M3Settings.gradeCustom, 0, ColorGrade.COUNT);
                M3Settings.gradeLook = ColorGrade.CUSTOM;
                for (int i = 0; i < lookButtons.size(); i++) {
                    lookButtons.get(i).selected(i == ColorGrade.CUSTOM);
                }
            }
            M3Settings.gradeCustom[index] = (float) v;
        });
    }

    private void buildLight() {
        section("Shadows");
        slider("Shadows", 0.00, 2.00, M3Settings.shadows, v -> M3Settings.shadows = (float) v);
        slider("Softness", 0.00, 1.00, M3Settings.shadowSoftness, v -> M3Settings.shadowSoftness = (float) v);
        note("0 gives hard edges. Soft edges widen with the distance to what casts them: sharp at a post's foot, soft far out.");
        steps("Shadow Rays", QUALITY, M3Settings.shadowQuality, v -> M3Settings.shadowQuality = v);
        slider("Shadow Distance", 16.0, 128.0, M3Settings.shadowDistance,
            v -> M3Settings.shadowDistance = Math.round(v / 8.0) * 8.0F);
        steps("Light Resolution", M3Settings.LIGHT_RESOLUTIONS, M3Settings.lightResolution,
            v -> M3Settings.lightResolution = v);
        note("For frame rate: fewer Shadow Rays and a shorter Shadow Distance cost less; Light Resolution Quarter traces shadows, occlusion and bounce for a quarter as many probes. Full is the sharpest and the most expensive.");
        section("Occlusion and bounce");
        slider("Ambient Occlusion", 0.00, 2.00, M3Settings.ssao, v -> M3Settings.ssao = (float) v);
        steps("AO Rays", QUALITY, M3Settings.aoQuality, v -> M3Settings.aoQuality = v);
        slider("Indirect Light", 0.00, 2.00, M3Settings.gi, v -> M3Settings.gi = (float) v);
        note("Bounce light rides the AO rays, so it is nearly free.");
        section("Sun");
        slider("Sun Rays", 0.00, 2.00, M3Settings.godRays, v -> M3Settings.godRays = (float) v);
        section("Ray Tracing");
        toggle("Ray Tracing", M3Settings.rayTracing, v -> M3Settings.rayTracing = v);
        slider("RT Indirect Light", 0.00, 2.00, M3Settings.rtGi, v -> M3Settings.rtGi = (float) v);
        steps("RT Rays", M3Settings.RT_RAYS, M3Settings.rtRays, v -> M3Settings.rtRays = v);
        slider("RT Reach (blocks)", 8.0, 48.0, M3Settings.rtDistance, v -> M3Settings.rtDistance = Math.round(v));
        slider("RT Reflections", 0.00, 1.00, M3Settings.rtReflections, v -> M3Settings.rtReflections = (float) v);
        note("Rays through the voxel world for sky light, bounce light and reflections: rooms are lit only through their openings, colour bleeds from sunlit walls, quartz, polished stone, concrete and metal blocks mirror their surroundings. Costs frame rate: more rays and a longer reach cost more. Quality presets leave it as it is.");
        section("Pipeline");
        toggle("Replace Lighting", M3Settings.relight, v -> M3Settings.relight = v);
        toggle("Remove Face Tint", M3Settings.deshade, v -> M3Settings.deshade = v);
        toggle("Detailed Mob Shadows", M3Settings.meshShadows, v -> M3Settings.meshShadows = v);
        note("Animated limbs and held items. LOW disables these.");
    }

    private void buildBlocks() {
        section("Relief");
        slider("Cobblestone", 0.00, 2.00, M3Settings.stoneRelief, v -> M3Settings.stoneRelief = (float) v);
        slider("Stone Bricks", 0.00, 2.00, M3Settings.reliefStoneBricks, v -> M3Settings.reliefStoneBricks = (float) v);
        slider("Bricks", 0.00, 2.00, M3Settings.reliefBricks, v -> M3Settings.reliefBricks = (float) v);
        slider("Wood", 0.00, 2.00, M3Settings.reliefWood, v -> M3Settings.reliefWood = (float) v);
        slider("Dirt Path", 0.00, 2.00, M3Settings.reliefPath, v -> M3Settings.reliefPath = (float) v);
        note("Groove depth in texels. The blocks are carved for real.");
        slider("Relief Distance", 16.0, 88.0, M3Settings.reliefDistance,
            v -> M3Settings.reliefDistance = Math.round(v / 8.0) * 8.0F);
        note("Blocks farther away stay flat. A shorter distance saves a lot of triangles.");
        section("Sand");
        slider("Dune Height", 0.00, 0.50, M3Settings.sandDunes, v -> M3Settings.sandDunes = (float) v);
        slider("Dune Size", 4.00, 32.00, M3Settings.sandDuneSize, v -> M3Settings.sandDuneSize = (float) v);
        slider("Ripples", 0.00, 1.00, M3Settings.sandRipples, v -> M3Settings.sandRipples = (float) v);
        note("Dunes run across the wind and fade out at the edge of the sand.");
        note("Chunks rebuild once the menu closes.");
        section("Rain");
        slider("Puddles", 0.00, 2.00, M3Settings.puddles, v -> M3Settings.puddles = (float) v);
        slider("Puddle Size", 2.00, 16.00, M3Settings.puddleSize, v -> M3Settings.puddleSize = (float) v);
        slider("Fill Speed", 0.25, 4.00, M3Settings.puddleFill, v -> M3Settings.puddleFill = (float) v);
        slider("Drying Speed", 0.25, 4.00, M3Settings.puddleDrying, v -> M3Settings.puddleDrying = (float) v);
        slider("Wetness", 0.00, 1.00, M3Settings.wetness, v -> M3Settings.wetness = (float) v);
        note("Rain fills joints first, puddles after a few minutes. They dry fast in sun, slowly in shade.");
        slider("Rain Haze", 0.00, 2.00, M3Settings.rainHaze, v -> M3Settings.rainHaze = (float) v);
        section("Raindrops");
        toggle("Vanilla Rain", M3Settings.vanillaRain, v -> M3Settings.vanillaRain = v);
        slider("Drops", 0.00, 2.00, M3Settings.rainDrops, v -> M3Settings.rainDrops = (float) v);
        slider("Drop Length", 0.25, 2.00, M3Settings.rainDropLength, v -> M3Settings.rainDropLength = (float) v);
        slider("Drop Visibility", 0.00, 1.00, M3Settings.rainDropOpacity, v -> M3Settings.rainDropOpacity = (float) v);
        slider("Drop Water Tint", 0.00, 1.00, M3Settings.rainDropTint, v -> M3Settings.rainDropTint = (float) v);
        note("Clear drops that bend the light behind them and catch the sky. Vanilla Rain brings back Minecraft's streaks.");
    }

    private void buildSky() {
        section("Clouds");
        slider("Coverage", 0.00, 1.50, M3Settings.clouds, v -> M3Settings.clouds = (float) v);
        slider("Cloud Type", 0.00, 1.00, M3Settings.cloudType, v -> M3Settings.cloudType = (float) v);
        note("0 flat stratocumulus, 1 towering cumulus.");
        slider("Base Height", 160.0, 1500.0, M3Settings.cloudHeight, v -> M3Settings.cloudHeight = (float) v);
        slider("Thickness", 100.0, 1500.0, M3Settings.cloudThickness, v -> M3Settings.cloudThickness = (float) v);
        note("Height of the clouds' base in blocks. You can fly up to them, through them and above them.");
        slider("Detail", 0.00, 1.00, M3Settings.cloudDetail, v -> M3Settings.cloudDetail = (float) v);
        slider("Drift Speed", 0.0, 40.0, M3Settings.cloudSpeed, v -> M3Settings.cloudSpeed = (float) v);
        note("Clouds drift with the wind direction from the Water tab.");
        slider("Cirrus", 0.00, 1.00, M3Settings.cirrus, v -> M3Settings.cirrus = (float) v);
        slider("Cloud Shadows", 0.00, 1.00, M3Settings.cloudShadows, v -> M3Settings.cloudShadows = (float) v);
        note("Clouds drag their shadows over the land. 0 lets the sun through everywhere.");
        slider("Quality (steps)", 24.0, 96.0, M3Settings.cloudSteps, v -> M3Settings.cloudSteps = (float) Math.round(v));
        note("Vanilla cloud quads are hidden while this is on. Rain closes the deck and grows the towers.");
        section("Night and Weather");
        slider("Stars", 0.00, 2.00, M3Settings.stars, v -> M3Settings.stars = (float) v);
        slider("Northern Lights", 0.00, 2.00, M3Settings.aurora, v -> M3Settings.aurora = (float) v);
        toggle("Lights Everywhere", M3Settings.auroraEverywhere, v -> M3Settings.auroraEverywhere = v);
        note("Northern lights stand over cold biomes at night. Lights Everywhere brings them to all of them.");
        slider("Rainbow", 0.00, 1.50, M3Settings.rainbow, v -> M3Settings.rainbow = (float) v);
        note("After rain, opposite a sun that stands low. It fades within about two minutes.");
        slider("Lightning", 0.00, 2.00, M3Settings.lightning, v -> M3Settings.lightning = (float) v);
        slider("Distant Lightning", 0.00, 2.00, M3Settings.lightningFar, v -> M3Settings.lightningFar = (float) v);
        note("Strikes light the land and the clouds. Distant Lightning sets how often a storm flashes far off.");
    }

    private void buildSurf() {
        section("Sea Between Sets");
        steps("Sea State", M3Settings.SEA_STATES, M3Settings.seaState(), M3Settings::applySeaState);
        note("Sets the wind and the height of the everyday sea (Water tab). Sets stand out best over a Calm sea: a rougher sea hides them until they break, and Storm covers everything in white.");

        section("Surf Sets");
        toggle("Surf", M3Settings.surf, v -> M3Settings.surf = v);
        slider("Breaker Height (blocks)", 1.0, 8.0, M3Settings.surfHeight, v -> M3Settings.surfHeight = Math.round(v * 4.0) / 4.0F);
        slider("Height Spread", 0.0, 0.8, M3Settings.surfSpread, v -> M3Settings.surfSpread = (float) v);
        slider("Breaks at Height/Depth", 0.55, 1.10, M3Settings.surfBreak, v -> M3Settings.surfBreak = (float) v);
        note("Breaker Height is how tall the biggest waves stand when they break; a set can come in up to Height Spread smaller. A wave breaks once it is Breaks at Height/Depth times as tall as the water under it is deep: low values break early and gently further out, high values hold on into the shallows and plunge.");
        slider("Every (s)", 30.0, 1200.0, M3Settings.surfEvery, v -> M3Settings.surfEvery = Math.round(v / 5.0) * 5.0F);
        steps("Waves per Set", WAVE_COUNTS, M3Settings.surfWaves - 1, v -> M3Settings.surfWaves = v + 1);
        slider("Period (s)", 6.0, 14.0, M3Settings.surfPeriod, v -> M3Settings.surfPeriod = Math.round(v * 2.0) / 2.0F);
        note("Every is the average time between two sets, each of Waves per Set give or take one. Period is the time from crest to crest: long period swell runs in faster, feels the bottom sooner and grows more before it breaks.");

        section("Send One In");
        add(new M3Button(PAD, 0, rowWidth(), ROW_H, "Send In a Set Now", () -> {
            net.minecraft.client.Minecraft mc = net.minecraft.client.Minecraft.getInstance();
            if (mc.level != null && M3Settings.surf) {
                m3render.Surf.trigger(mc.level.getGameTime());
                this.onClose();
            }
        }));
        note("Or press K in game (Controls: Send In a Surf Set). The set rises far out and reaches the shore about twelve seconds later, at full Breaker Height.");
    }

    private void buildWater() {
        section("Surface");
        slider("Quality", 0.00, 1.50, M3Settings.waterQuality, v -> M3Settings.waterQuality = (float) v);
        slider("Reflections", 0.00, 1.50, M3Settings.reflections, v -> M3Settings.reflections = (float) v);
        slider("All Waves", 0.00, 2.00, M3Settings.waves, v -> M3Settings.waves = (float) v);
        slider("Foam", 0.00, 2.00, M3Settings.foam, v -> M3Settings.foam = (float) v);
        steps("Water Distance", CHUNKS, M3Settings.waterDistance - 1, v -> M3Settings.waterDistance = v + 1);
        slider("Tint Strength", 0.00, 1.00, M3Settings.waterTint, v -> M3Settings.waterTint = (float) v);
        section("Waterfalls");
        slider("Refraction", 0.00, 2.00, M3Settings.fallWobble, v -> M3Settings.fallWobble = (float) v);
        slider("White Streaks", 0.00, 1.00, M3Settings.fallStreaks, v -> M3Settings.fallStreaks = (float) v);
        slider("Impact", 0.00, 2.00, M3Settings.fallImpact, v -> M3Settings.fallImpact = (float) v);
        note("The side of falling water is clear water that bends what lies behind it. Streaks add air bubbles.");

        section("Wind");
        slider("Wind m/s", 1.00, 20.00, M3Settings.wind, v -> M3Settings.wind = (float) v);
        steps("Wind From", COMPASS, Math.round(M3Settings.windFrom / 22.5F) % COMPASS.length,
            v -> M3Settings.windFrom = v * 22.5F);
        note("Wind shapes the sea and lakes: which way every wave runs and how long the swell is. 7 m/s is a fresh breeze, 15 a gale. Ponds, pools and fountains ignore it.");

        section("Water Bodies");
        int rowY = cursorY;
        int rowW = rowWidth();
        for (int i = 0; i < BODY_ORDER.length; i++) {
            int index = i;
            int x0 = PAD + rowW * i / BODY_ORDER.length;
            int x1 = PAD + rowW * (i + 1) / BODY_ORDER.length;
            addAt(new M3Button(x0, 0, x1 - x0 - (i + 1 < BODY_ORDER.length ? 2 : 0), ROW_H, BODY_LABELS[i], () -> {
                activeBody = index;
                this.rebuildWidgets();
            }).selected(activeBody == i), rowY);
        }
        cursorY += ROW_H + GAP;
        int body = BODY_ORDER[activeBody];
        note(BODY_NOTES[activeBody]);
        if (body == WaterMap.CLASS_OCEAN) {
            slider("Wave Height (blocks)", 0.00, 2.00, M3Settings.oceanHeight, v -> M3Settings.oceanHeight = (float) v);
            slider("Breaking", 0.00, 2.00, M3Settings.breaking, v -> M3Settings.breaking = (float) v);
            note("Wave Height is the significant height of the swell; single crests reach a little higher. Breaking sharpens the crests and makes them fold into whitecaps and surf sooner.");
            note("Big breaking waves on the shore: see the Surf tab.");
        } else if (body == WaterMap.CLASS_LAKE) {
            slider("Wind Waves", 0.00, 3.00, M3Settings.bodyWaves[body], v -> M3Settings.bodyWaves[body] = (float) v);
        }
        slider("Inflow Waves (blocks)", 0.00, 0.50, M3Settings.bodyInflow[body], v -> M3Settings.bodyInflow[body] = (float) v);
        slider("Inflow Reach (blocks)", 1.00, 48.00, M3Settings.bodyReach[body], v -> M3Settings.bodyReach[body] = (float) v);
        note("Rings run out from where a waterfall, fountain or stream enters and die out over the reach.");
        M3Slider colour = slider("Colour", 0.0, BODY_COLOURS.length - 1, M3Settings.bodyColour[body] + 1,
            v -> M3Settings.bodyColour[body] = (int) Math.round(v) - 1).names(BODY_COLOURS);
        swatchBaseY = cursorY;
        cursorY += 20;
        for (int ch = 0; ch < 3; ch++) {
            int channel = ch;
            slider(ch == 0 ? "Red" : ch == 1 ? "Green" : "Blue", 0.00, 1.00, M3Settings.bodyRgb[body][ch], v -> {
                M3Settings.bodyRgb[body][channel] = (float) v;
                // Mixing a colour means wanting it: switch the body to Custom.
                if (M3Settings.bodyColour[body] != M3Settings.COLOUR_CUSTOM) {
                    M3Settings.bodyColour[body] = M3Settings.COLOUR_CUSTOM;
                    colour.sync(M3Settings.COLOUR_CUSTOM + 1);
                }
            });
        }
        slider("Clarity", 0.25, 4.00, M3Settings.bodyClarity[body], v -> M3Settings.bodyClarity[body] = (float) v);
        note("Auto picks the colour from biome and size. Red, Green and Blue switch to Custom. Clarity 2 sees twice as far.");

        section("Submerged");
        slider("Underwater", 0.00, 1.50, M3Settings.underwater, v -> M3Settings.underwater = (float) v);
        slider("Light Beams", 0.00, 2.00, M3Settings.underwaterRays, v -> M3Settings.underwaterRays = (float) v);
        note("Vanilla water fog is disabled while this is on, so colour comes from the water, not from the fog.");
    }

    private void buildBlast() {
        section("Blast");
        slider("Strength", 0.00, 1.50, M3Settings.explosions, v -> M3Settings.explosions = (float) v);
        slider("Fireball Size", 0.20, 2.00, M3Settings.explodeFireball, v -> M3Settings.explodeFireball = (float) v);
        slider("Smoke Linger", 0.20, 2.00, M3Settings.explodeSmoke, v -> M3Settings.explodeSmoke = (float) v);
        section("Particles");
        slider("Debris", 0.00, 2.00, M3Settings.explodeDebris, v -> M3Settings.explodeDebris = (float) v);
        slider("Dust", 0.00, 2.00, M3Settings.explodeDust, v -> M3Settings.explodeDust = (float) v);
        slider("Sparks", 0.00, 2.00, M3Settings.explodeSparks, v -> M3Settings.explodeSparks = (float) v);
        section("Camera");
        slider("Shake", 0.00, 2.00, M3Settings.explodeShake, v -> M3Settings.explodeShake = (float) v);
        section("Preview");
        add(new M3Button(PAD, 0, rowWidth(), ROW_H, "Test blast", ExplosionFx::preview));
        note("Fires ahead of the camera. No blocks are broken.");
    }

    private void buildPresets() {
        section("Built in");
        note("Click a preset to switch instantly. LOW is built for frame rate, ULTRA for looks.");
        for (String name : M3Settings.BUILTIN_PRESETS) {
            add(new M3Button(PAD, 0, rowWidth(), ROW_H, name, () -> {
                M3Settings.applyProfile(name);
                M3Settings.save();
                presetStatus = "Loaded " + name;
                this.rebuildWidgets();
            }).selected(name.equals(M3Settings.profile)));
        }
        section("Performance");
        slider("Render Scale", 0.50, 1.00, M3Settings.renderScale,
            v -> M3Settings.renderScale = Math.round(v * 20.0) / 20.0F);
        note("Lighting is computed for this share of each screen axis and scaled back up with the full texture detail. 0.5 lights a quarter of the pixels and nearly doubles the frame rate; edges of water and far detail get a little softer.");
        int[] targets = {0, 60, 75, 90, 120, 144};
        String[] targetNames = {"Off", "60 fps", "75 fps", "90 fps", "120 fps", "144 fps"};
        int target = 0;
        for (int k = 1; k < targets.length; k++) {
            if (M3Settings.targetFps >= targets[k]) {
                target = k;
            }
        }
        steps("Target FPS", targetNames, target, v -> M3Settings.targetFps = targets[v]);
        note("When the game falls below the target, the Render Scale drops on its own, down to 0.5 at most, and comes back once there is room. Render Scale above is the most it uses.");
        List<String> saved = M3Settings.listPresets();
        section("Your looks");
        if (saved.isEmpty()) {
            note("None yet. Name one below and save.");
        }
        int rowW = rowWidth();
        for (String name : saved) {
            int y = cursorY;
            M3Button load = new M3Button(PAD, 0, rowW - 40, ROW_H, name, () -> {
                if (M3Settings.loadPreset(name)) {
                    presetStatus = "Loaded " + name;
                }
                this.rebuildWidgets();
            }).selected(name.equals(M3Settings.profile));
            addAt(load, y);
            addAt(new M3Button(PAD + rowW - 36, 0, 36, ROW_H, "Delete", () -> {
                M3Settings.deletePreset(name);
                presetStatus = "Deleted " + name;
                this.rebuildWidgets();
            }), y);
            cursorY += ROW_H + GAP;
        }
        section("Save current");
        int boxY = cursorY;
        presetName = new EditBox(this.font, PAD + 1, 0, rowW - 46, ROW_H - 2, Component.literal("Name"));
        presetName.setMaxLength(32);
        presetName.setHint(Component.literal("Look name"));
        addAt(presetName, boxY + 1);
        addAt(new M3Button(PAD + rowW - 42, 0, 42, ROW_H, "Save", () -> {
            String name = presetName.getValue();
            if (M3Settings.savePreset(name)) {
                presetStatus = "Saved " + M3Settings.sanitize(name);
            } else {
                presetStatus = "Give it a name first";
            }
            this.rebuildWidgets();
        }), boxY);
        cursorY += ROW_H + GAP;
        if (!presetStatus.isEmpty()) {
            note(presetStatus);
        }
    }

    private void addChrome(AbstractWidget widget) {
        chrome.add(widget);
        this.addRenderableWidget(widget);
    }

    /** Adds a widget on a row that already exists, without advancing the cursor. */
    private void addAt(AbstractWidget widget, int baseY) {
        content.add(widget);
        contentBaseY.add(baseY);
        this.addRenderableWidget(widget);
    }

    // ------------------------------------------------------------------ layout

    /**
     * Places every content widget at its base position minus the scroll, and
     * deactivates what falls outside the view so a scrolled-away slider cannot
     * still be dragged.
     */
    private void layout() {
        int top = viewTop();
        int bottom = viewBottom();
        for (int i = 0; i < content.size(); i++) {
            AbstractWidget widget = content.get(i);
            int y = top + contentBaseY.get(i) - scroll;
            widget.setY(y);
            boolean visible = y + widget.getHeight() > top && y < bottom;
            widget.visible = visible;
            widget.active = visible;
        }
    }

    private int scrollMax() {
        return Math.max(0, contentHeight - (viewBottom() - viewTop()));
    }

    @Override
    public boolean mouseScrolled(double mouseX, double mouseY, double deltaX, double deltaY) {
        if (mouseX < PANEL_W && mouseY >= viewTop() && mouseY < viewBottom()) {
            int next = Math.max(0, Math.min(scrollMax(), scroll - (int) Math.round(deltaY * 18.0)));
            if (next != scroll) {
                scroll = next;
                layout();
            }
            return true;
        }
        return super.mouseScrolled(mouseX, mouseY, deltaX, deltaY);
    }

    @Override
    public boolean mouseClicked(double mouseX, double mouseY, int button) {
        if (mouseX >= PANEL_W) {
            // The world half is a monitor, not a control surface.
            this.setFocused(null);
            return false;
        }
        return super.mouseClicked(mouseX, mouseY, button);
    }

    // ------------------------------------------------------------------ render

    @Override
    public void render(GuiGraphics graphics, int mouseX, int mouseY, float delta) {
        // Background first: on the title screen it blurs, and it must not blur
        // the panel drawn over it.
        this.renderBackground(graphics, mouseX, mouseY, delta);
        graphics.fill(0, 0, PANEL_W, this.height, BG);
        graphics.fill(PANEL_W, 0, PANEL_W + 1, this.height, EDGE);

        graphics.drawString(this.font, "M3 METAL", PAD, 10, TEXT, false);
        graphics.drawString(this.font, "Apple Silicon compute", PAD, 21, DIM, false);
        String profile = M3Settings.enabled ? M3Settings.profile : "OFF";
        graphics.drawString(this.font, profile, PANEL_W - PAD - this.font.width(profile), 10, SECTION, false);
        String fpsText = this.minecraft.getFps() + " fps";
        graphics.drawString(this.font, fpsText, PANEL_W - PAD - this.font.width(fpsText), 21, DIM, false);
        graphics.fill(PAD, 33, PANEL_W - PAD, 34, EDGE);

        int top = viewTop();
        int bottom = viewBottom();
        graphics.enableScissor(0, top, PANEL_W, bottom);
        for (int i = 0; i < labels.size(); i++) {
            String text = labels.get(i);
            int y = top + labelBaseY.get(i) - scroll;
            if (y < top - 12 || y > bottom) {
                continue;
            }
            if (text.startsWith(" ")) {
                graphics.drawString(this.font, text.substring(1), PAD, y, DIM, false);
            } else {
                graphics.drawString(this.font, text.toUpperCase(Locale.ROOT), PAD, y, SECTION, false);
            }
        }
        if (swatchBaseY >= 0) {
            int y = top + swatchBaseY - scroll;
            if (y > top - 20 && y < bottom) {
                float[] rgb = bodySwatch(BODY_ORDER[activeBody]);
                int argb = 0xFF000000
                    | (Math.round(rgb[0] * 255.0F) << 16)
                    | (Math.round(rgb[1] * 255.0F) << 8)
                    | Math.round(rgb[2] * 255.0F);
                graphics.fill(PAD, y, PANEL_W - PAD, y + 16, EDGE);
                graphics.fill(PAD + 1, y + 1, PANEL_W - PAD - 1, y + 15, argb);
            }
        }
        // Only the scrolling rows go through the scissor. The tabs and footer
        // sit outside the view and would be clipped away with them.
        for (AbstractWidget widget : content) {
            widget.render(graphics, mouseX, mouseY, delta);
        }
        graphics.disableScissor();

        int max = scrollMax();
        if (max > 0) {
            int trackH = bottom - top;
            int barH = Math.max(20, trackH * trackH / Math.max(contentHeight, 1));
            int barY = top + (trackH - barH) * scroll / max;
            graphics.fill(PANEL_W - 3, barY, PANEL_W - 1, barY + barH, 0xFF3C6E8F);
        }
        graphics.fill(PAD, this.height - FOOTER_H, PANEL_W - PAD, this.height - FOOTER_H + 1, EDGE);
        for (AbstractWidget widget : chrome) {
            widget.render(graphics, mouseX, mouseY, delta);
        }
    }

    /** What the selected body's deep water looks like with its colour setting. */
    private static float[] bodySwatch(int body) {
        int choice = M3Settings.bodyColour[body];
        if (choice == M3Settings.COLOUR_CUSTOM) {
            return M3Settings.bodyRgb[body];
        }
        if (choice == M3Settings.COLOUR_AUTO) {
            // Auto depends on the biome; show the usual pick for the class.
            choice = switch (body) {
                case WaterMap.CLASS_OCEAN -> WaterOptics.OCEAN;
                case WaterMap.CLASS_LAKE -> WaterOptics.LAKE;
                case WaterMap.CLASS_POND -> WaterOptics.POND;
                default -> WaterOptics.CLEAR;
            };
        }
        return WaterOptics.displayColour(choice);
    }

    @Override
    public void renderBackground(GuiGraphics graphics, int mouseX, int mouseY, float delta) {
        // Deliberately nothing over the world: the panel is opaque on its own,
        // and a dimmed world cannot be graded.
        if (this.minecraft.level == null) {
            super.renderBackground(graphics, mouseX, mouseY, delta);
        }
    }

    @Override
    public void onClose() {
        M3Settings.save();
        this.minecraft.setScreen(this.parent);
    }

    @Override
    public boolean isPauseScreen() {
        return false;
    }
}
