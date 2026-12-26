package m3render;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import net.minecraft.client.CameraType;
import net.minecraft.client.Minecraft;
import net.minecraft.client.Screenshot;
import m3render.gui.M3ShaderOptionsScreen;

/**
 * A repeatable, local shader test plot driven by m3render-debug/shader-lab.request.
 *
 * <p>The request's first line is the run id. Optional {@code key=value} lines
 * after it narrow the run: {@code stages=water_ocean,water_surface} captures
 * only those stations, {@code settings={"oceanHeight":2}} overrides settings
 * for the run and restores them after, {@code images=auto|all|final|water|shadow} picks the
 * diagnostic images per capture, and {@code rebuild=false} keeps the plot from
 * the previous run instead of rebuilding it.
 */
public final class DebugScene {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static final Pattern SAFE_RUN_ID = Pattern.compile("[A-Za-z0-9_-]{1,64}");
    private static final int COMMAND_INTERVAL_TICKS = 4;
    private static final int CAPTURE_TIMEOUT_TICKS = 1_200;
    /**
     * At "time set day" the sun stands about 28 degrees above the east (+X)
     * horizon, so shadows fall west. The plant views look north across the
     * plant rows: the sun comes from the right and every shadow lies sideways
     * next to its plant instead of behind it or across the next one.
     */
    private static final String PLANT_VIEW = "tp @s -314.0 87.0 511.5 180 14";
    private static final List<Stage> STAGES = List.of(
        new Stage("blocks", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -317.0 87.0 489.0 0 20"
        )),
        new Stage("flowers", List.of(
            "time set day", "weather clear 1000000",
            PLANT_VIEW
        )),
        new Stage("rose_closeup", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -314.0 87.0 505.6 180 44"
        )),
        new Stage("long_shadow", List.of(
            // Low evening sun from the west: the same rows, mirrored shadows.
            "time set 11500", "weather clear 1000000",
            PLANT_VIEW
        )),
        new Stage("water_surface", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -292.0 87.0 516.5 180 16"
        )),
        new Stage("water_fountain", List.of(
            // Side view of the fountain: falling water, splash rings and foam.
            "time set day", "weather clear 1000000",
            "tp @s -310.0 88.2 537.5 180 24"
        )),
        new Stage("water_steps", List.of(
            // Downstream of the stepped channel: the fronts of flowing water
            // spilling one block down per step.
            "time set day", "weather clear 1000000",
            "tp @s -298.5 89.5 536.5 180 16"
        )),
        new Stage("water_lake", List.of(
            // A closed basin of about a thousand blocks: lake chop, no swell.
            "time set day", "weather clear 1000000",
            "tp @s -253.0 87.0 520.5 180 12"
        )),
        new Stage("water_ocean", List.of(
            // From a single block at sea level north of the plot, across the
            // open sea with the morning sun from the right.
            "time set day", "weather clear 1000000",
            "tp @s -300.5 64.0 470.5 180 6"
        )),
        new Stage("ocean_glitter", List.of(
            // Toward the sun: the glitter path and the far water distance.
            "time set day", "weather clear 1000000",
            "tp @s -300.5 64.0 470.5 -90 3"
        )),
        new Stage("underwater", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -299.5 84.0 504.5 -90 4"
        )),
        // A kelp forest on a sand floor eighteen blocks under the sea north of
        // the plot, with fish: plants and fish must keep their textures, the
        // light must fade with depth and the surface above must show Snell's
        // window.
        new Stage("reef_a", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -316.5 51.0 459.5 180 2"
        )),
        new Stage("reef_b", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -316.5 51.0 459.5 180 -55"
        )),
        new Stage("reef_c", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -313.5 47.0 452.5 160 12"
        )),
        new Stage("reef_d", List.of(
            // Near the surface, looking across: bright water, the mirror
            // underside of the surface further out.
            "time set day", "weather clear 1000000",
            "tp @s -316.5 59.0 459.5 200 -8"
        )),
        // A sand beach running into the sea north-east of the plot, shallow
        // for a dozen blocks, with a rock off it. "#surfhand" pins a set sent
        // in by hand (seconds after the key; its first crest reaches the
        // shore 12 s after the key), so each stop shows a known
        // moment of the same set.
        new Stage("surf_a", List.of(
            // The rock's reef breaks first: the lip pitching out and peeling both ways.
            "#surfhand 9.5", "time set day", "weather clear 1000000",
            "tp @s -274.5 65.0 471.5 180 9"
        )),
        new Stage("surf_b", List.of(
            // The same moment from the side, along the crest: the tube.
            "#surfhand 9.5", "time set day", "weather clear 1000000",
            "tp @s -257.5 64.2 455.5 90 5"
        )),
        new Stage("surf_c", List.of(
            // From the sea: the backs of the waves.
            "#surfhand 8", "time set day", "weather clear 1000000",
            "tp @s -274.5 64.5 430.5 0 4"
        )),
        new Stage("surf_d", List.of(
            // The lip landed: white water and the burst where it hit.
            "#surfhand 11", "time set day", "weather clear 1000000",
            "tp @s -274.5 65.0 471.5 180 9"
        )),
        new Stage("surf_e", List.of(
            "#surfhand 11", "time set day", "weather clear 1000000",
            "tp @s -257.5 64.2 455.5 90 5"
        )),
        new Stage("surf_f", List.of(
            // Low on the sand: the swash running up.
            "#surfhand 14", "time set day", "weather clear 1000000",
            "tp @s -274.5 65.5 473.5 180 16"
        )),
        new Stage("surf_g", List.of(
            // The rock off the beach: spray as the waves slam into it.
            "#surfhand 9", "time set day", "weather clear 1000000",
            "tp @s -266.5 65.0 468.5 200 6"
        )),
        new Stage("surf_h", List.of(
            "#surfhand 9.5", "time set day", "weather clear 1000000",
            "tp @s -259.5 64.6 455.5 125 4"
        )),
        new Stage("surf_i", List.of(
            "#surfhand 10.5", "time set day", "weather clear 1000000",
            "tp @s -266.5 65.0 468.5 200 6"
        )),
        new Stage("surf_j", List.of(
            // The swash sliding back, the sand left wet.
            "#surfhand 19", "time set day", "weather clear 1000000",
            "tp @s -274.5 65.5 473.5 180 16"
        )),
        new Stage("surf_k", List.of(
            // From up the beach: the set rising out at sea before it breaks.
            "#surfhand 6", "time set day", "weather clear 1000000",
            "tp @s -274.5 70.0 476.5 180 10"
        )),
        new Stage("surf_l", List.of(
            // From high above: the set lines running in over the whole bay.
            "#surfhand 5", "time set day", "weather clear 1000000",
            "tp @s -274.5 120.0 470.5 180 60"
        )),
        new Stage("cobble", List.of(
            // Cobblestone floor and wall south of the fountain. The morning
            // sun from the east grazes the floor, so the stones cast short
            // shadows into the grout.
            "time set day", "weather clear 1000000",
            "tp @s -313.5 87.0 532.0 50 30"
        )),
        new Stage("relief", List.of(
            // Carved blocks on the platform south of the cobblestone patch:
            // a sand field on the right, bricks, wood and a dirt path ahead.
            "time set day", "weather clear 1000000",
            "tp @s -311.5 99.0 536.5 25 42"
        )),
        new Stage("puddles", List.of(
            // The relief platform after rain: cobblestone and stone brick
            // floors, planks, path and sand, and a slab roof over part of
            // the cobblestone that has to stay dry, seen from about eye
            // height, where puddles show their mirror. Test with
            // --set puddleForce=0.4 (joints) or 1 (large puddles).
            "time set day", "weather clear 1000000",
            "tp @s -304.5 96.0 538.5 30 14"
        )),
        // Real time: dry ground, one and five minutes of rain, then three
        // minutes of sun. Needs about eleven minutes.
        new Stage("rain_0s", List.of(
            "#puddles-reset", "time set day", "weather rain 1000000",
            "tp @s -304.5 96.0 538.5 30 14"
        )),
        new Stage("rain_1min", List.of(
            "#wait 1160", "time set day", "tp @s -304.5 96.0 538.5 30 14"
        )),
        new Stage("rain_5min", List.of(
            "#wait 4760", "time set day", "tp @s -304.5 96.0 538.5 30 14"
        )),
        new Stage("sun_3min", List.of(
            "weather clear 1000000", "#wait 3560", "time set day", "tp @s -304.5 96.0 538.5 30 14"
        )),
        // A waterfall in front of the open sea, from four spots a few steps
        // apart: the sheet must look the same while walking past, and the
        // sea behind it must still read as water, not as a clear floor.
        new Stage("waterfall_a", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -300.5 64 468.5 180 8"
        )),
        new Stage("waterfall_b", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -300.2 64 468.5 180 8"
        )),
        new Stage("waterfall_c", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -299.4 64 468.5 172 8"
        )),
        new Stage("waterfall_d", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -296.5 64 468.5 145 6"
        )),
        // A fall of fifteen blocks into a pool with a chicken behind it: what
        // shows through the sheet must be lit like the rest of the frame,
        // and the foot must boil.
        new Stage("tallfall_a", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -351.0 88 499.5 180 4"
        )),
        new Stage("tallfall_b", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -351.0 96 501.5 180 32"
        )),
        new Stage("tallfall_c", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -345.5 89 497.5 150 8"
        )),
        // A closed hut in the rain with standing water forced: the floor
        // inside and the ground hidden behind the hut must stay dry or
        // hidden. Test with --set puddleForce=1.
        new Stage("house_out", List.of(
            "time set day", "weather rain 1000000",
            "tp @s -334.5 87 486.5 0 18"
        )),
        new Stage("house_in", List.of(
            "time set day", "weather rain 1000000",
            "tp @s -333.5 87 495.5 150 30"
        )),
        // Close views of block edges: cobblestone wall corner, the carved
        // wall row on the relief platform and the plain material samples.
        new Stage("edges_a", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -318.3 87 533.2 50 22"
        )),
        new Stage("edges_b", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -312.2 95 538.3 10 28"
        )),
        new Stage("edges_c", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -316.6 87 490.4 20 30"
        )),
        new Stage("mobs", List.of(
            "time set day", "weather clear 1000000",
            "tp @s -314.0 87.0 514.5 0 14"
        )),
        new Stage("night", List.of(
            "time set midnight", "weather clear 1000000",
            PLANT_VIEW
        )),
        new Stage("rain", List.of(
            "time set day", "weather rain 1000000",
            PLANT_VIEW
        ))
    );

    private static boolean active;
    private static boolean restoreCommands;
    private static boolean previousHideGui;
    private static boolean previousRain;
    private static boolean previousThunder;
    private static long previousDayTime;
    private static double previousX;
    private static double previousY;
    private static double previousZ;
    private static float previousYaw;
    private static float previousPitch;
    private static CameraType previousCameraType;
    private static String runId = "";
    private static int stageIndex = -1;
    private static List<Stage> plan = STAGES;
    private static String images = "auto";
    /** The player's settings while a run overrides some of them. */
    private static com.google.gson.JsonObject savedSettings;
    /** Surf pins a run starts with (from a settings override); each stage starts from them. */
    private static float runSurfTime = -1.0F;
    private static float runSurfTrigger = -1.0F;
    private static double flySpeed;
    private static float turnSpeed;
    private static float lens;
    private static int commandIndex;
    private static int cadence;
    private static int delayTicks;
    private static int captureTicks;
    private static List<String> commands = List.of();
    private static final List<String> errors = new ArrayList<>();
    private static Phase phase = Phase.IDLE;
    private static int uiTab = -1;
    private static int uiWait;

    private DebugScene() {
    }

    public static void tick(Minecraft client) {
        if (!active && tickMenuShots(client)) {
            return;
        }
        if (!active) {
            if (client.player == null || client.player.connection == null || client.level == null) {
                return;
            }
            Path request = DebugDump.dir(client).resolve("shader-lab.request");
            if (!Files.isRegularFile(request)) {
                // Keep the original one-shot scene trigger usable for quick checks.
                Path legacy = DebugDump.dir(client).resolve("scene.request");
                if (!Files.isRegularFile(legacy)) {
                    return;
                }
                begin(client, legacy, "manual");
                return;
            }
            begin(client, request, null);
            return;
        }

        if (client.player == null || client.player.connection == null || client.level == null) {
            return;
        }

        fly(client);
        switch (phase) {
            case COMMANDS -> tickCommands(client);
            case SETTLE_SETUP, SETTLE_STAGE -> tickDelay(client);
            case WAIT_CAPTURE -> tickCapture(client);
            case IDLE -> { }
        }
    }

    /**
     * On {@code ui.request}, opens the shader menu on each tab in turn and
     * saves a screenshot of it to {@code screenshots/m3ui_<tab>.png}, so the
     * panel can be checked without a person clicking through it.
     */
    private static boolean tickMenuShots(Minecraft client) {
        if (uiTab < 0) {
            Path request = DebugDump.dir(client).resolve("ui.request");
            if (client.level == null || !Files.isRegularFile(request)) {
                return false;
            }
            try {
                Files.deleteIfExists(request);
            } catch (IOException error) {
                LOGGER.error("could not consume ui request", error);
                return false;
            }
            uiTab = 0;
            M3ShaderOptionsScreen.openTab(client, uiTab);
            uiWait = 10;
            return true;
        }
        if (--uiWait > 0) {
            return true;
        }
        String name = "m3ui_" + M3ShaderOptionsScreen.tabName(uiTab).toLowerCase(Locale.ROOT) + ".png";
        Screenshot.grab(client.gameDirectory, name, client.gameRenderer.mainRenderTarget(), 1, message -> { });
        uiTab++;
        if (uiTab >= M3ShaderOptionsScreen.tabCount()) {
            uiTab = -1;
            client.gui.setScreen(null);
            LOGGER.info("shader menu screenshots written");
            return true;
        }
        M3ShaderOptionsScreen.openTab(client, uiTab);
        uiWait = 10;
        return true;
    }

    private static void begin(Minecraft client, Path request, String forcedRunId) {
        Map<String, String> options = new HashMap<>();
        List<Stage> scenes = new ArrayList<>();
        try {
            List<String> lines = forcedRunId == null ? Files.readAllLines(request) : List.of(forcedRunId);
            if (lines.isEmpty()) {
                // Still being written; without its lines this would be a full
                // lab run in whatever world is open. Try again next tick.
                return;
            }
            Files.deleteIfExists(request);
            String requestedId = lines.isEmpty() ? "" : lines.get(0).trim();
            runId = SAFE_RUN_ID.matcher(requestedId).matches() ? requestedId : "manual";
            for (String line : lines.subList(Math.min(1, lines.size()), lines.size())) {
                if (line.startsWith("scene=")) {
                    // Free station from the request: "scene=name|cmd;cmd;...".
                    // Used for tours through normal worlds instead of the plot.
                    String[] parts = line.substring(6).split("\\|", 2);
                    if (parts.length == 2 && SAFE_RUN_ID.matcher(parts[0].trim()).matches()) {
                        List<String> sceneCommands = new ArrayList<>();
                        for (String command : parts[1].split(";")) {
                            if (!command.isBlank()) {
                                sceneCommands.add(command.trim());
                            }
                        }
                        scenes.add(new Stage(parts[0].trim(), List.copyOf(sceneCommands)));
                    }
                    continue;
                }
                int eq = line.indexOf('=');
                if (eq > 0) {
                    options.put(line.substring(0, eq).trim(), line.substring(eq + 1).trim());
                }
            }
        } catch (IOException error) {
            LOGGER.error("could not consume shader-lab request", error);
            return;
        }
        plan = scenes.isEmpty() ? selectStages(options.getOrDefault("stages", "")) : List.copyOf(scenes);
        images = options.getOrDefault("images", "auto").toLowerCase(Locale.ROOT);
        boolean rebuild = !"false".equalsIgnoreCase(options.getOrDefault("rebuild", "true"));
        savedSettings = null;
        runSurfTrigger = -1.0F;
        String override = options.getOrDefault("settings", "");
        if (!override.isBlank()) {
            try {
                com.google.gson.JsonObject json = com.google.gson.JsonParser.parseString(override).getAsJsonObject();
                savedSettings = M3Settings.toJson();
                // {"preset":"FAST"} starts from a built-in preset; the other keys go on top.
                if (json.has("preset")) {
                    M3Settings.applyProfile(json.get("preset").getAsString());
                }
                M3Settings.applyJson(json, false);
                runSurfTrigger = M3Settings.surfDebugTrigger;
                LOGGER.info("shader lab settings override {}", json);
            } catch (RuntimeException error) {
                LOGGER.warn("shader lab: bad settings override {}", override, error);
            }
        }

        previousHideGui = client.gui.hud.isHidden();
        previousCameraType = client.options.getCameraType();
        previousRain = client.level.isRaining();
        previousThunder = client.level.isThundering();
        previousDayTime = client.level.getDefaultClockTime();
        previousX = client.player.getX();
        previousY = client.player.getY();
        previousZ = client.player.getZ();
        previousYaw = client.player.getYRot();
        previousPitch = client.player.getXRot();

        client.gui.setScreen(null);
        client.options.setCameraType(CameraType.FIRST_PERSON);
        hideHud(client, true);
        errors.clear();
        active = true;
        restoreCommands = false;
        stageIndex = -1;
        phase = Phase.COMMANDS;
        // A tour never builds the plot: it runs in someone's normal world.
        commands = rebuild && scenes.isEmpty() ? buildSetupCommands()
            : List.of("gamerule advance_time false", "gamerule advance_weather false");
        commandIndex = 0;
        cadence = COMMAND_INTERVAL_TICKS - 1;
        LOGGER.info("starting shader lab run {} with {} stages, images {}, rebuild {}",
            runId, plan.size(), images, rebuild);
    }

    private static void tickCommands(Minecraft client) {
        if (cadence < 0) {
            // A "#wait" still running; this also holds when it was the last command.
            cadence++;
            return;
        }
        if (commandIndex < commands.size()) {
            if (++cadence < COMMAND_INTERVAL_TICKS) {
                return;
            }
            cadence = 0;
            String command = commands.get(commandIndex++);
            if (command.startsWith("#wait ")) {
                // Pseudo command: hold the queue for this many ticks.
                cadence = -Integer.parseInt(command.substring(6).trim());
                return;
            }
            if (command.startsWith("#surfhand ")) {
                // Pseudo command: pin a set sent in by hand, seconds after the
                // key. A pin from the run's settings override wins.
                if (runSurfTrigger < 0.0F) {
                    M3Settings.surfDebugTrigger = Float.parseFloat(command.substring(10).trim());
                }
                return;
            }
            if (command.startsWith("#surf ")) {
                // Pseudo command: pin the surf clock, seconds since the
                // first set began at the shore (negative: run freely).
                M3Settings.surfDebugTime = Float.parseFloat(command.substring(6).trim());
                return;
            }
            if (command.startsWith("#set ")) {
                // Pseudo command: shader settings from here to the end of the
                // run, "#set preset=LOW" or "#set renderScale=0.7,bloom=0".
                override(command.substring(5));
                return;
            }
            if (command.startsWith("#fly ")) {
                // Pseudo command: fly ahead at this many blocks per second
                // until the stage is captured, for hitches and stale data.
                flySpeed = Double.parseDouble(command.substring(5).trim());
                return;
            }
            if (command.startsWith("#turn ")) {
                // Pseudo command: turn the head at this many degrees per
                // second until the stage is captured, for smears and ghosts.
                turnSpeed = Float.parseFloat(command.substring(6).trim());
                return;
            }
            if (command.startsWith("#window ")) {
                // Pseudo command: "#window width height", as if the window had
                // been dragged to that size; it stays for the rest of the run.
                String[] part = command.substring(8).trim().split(" ");
                client.getWindow().setWindowed(Integer.parseInt(part[0]), Integer.parseInt(part[1]));
                client.framebufferSizeChanged();
                return;
            }
            if (command.startsWith("#lens ")) {
                // Pseudo command: the focal length for this stage in
                // millimetres on a full-frame camera; 17 is FOV 70.
                lens = Float.parseFloat(command.substring(6).trim());
                return;
            }
            if (command.startsWith("#blast ")) {
                // Pseudo command: "#blast x y z power age", an explosion that
                // stays at that age in seconds; "~" counts from the player.
                String[] part = command.substring(7).trim().split(" +");
                ExplosionFx.pin(place(part[0], client.player.getX()), place(part[1], client.player.getY()),
                    place(part[2], client.player.getZ()), Float.parseFloat(part[3]), Float.parseFloat(part[4]));
                return;
            }
            if (command.startsWith("#bolt ")) {
                // Pseudo command: "#bolt x y z age seed [cloud]", lightning
                // that stays at that age; "cloud" keeps it inside the clouds.
                String[] part = command.substring(6).trim().split(" +");
                LightningFx.pin(place(part[0], client.player.getX()), place(part[1], client.player.getY()),
                    place(part[2], client.player.getZ()), Long.parseLong(part[4]), part.length > 5, Float.parseFloat(part[3]));
                return;
            }
            if (command.equals("#puddles-reset")) {
                // Pseudo command: every column dry again.
                RainPuddles.resetAll();
                return;
            }
            client.player.connection.sendCommand(command);
            return;
        }

        if (restoreCommands) {
            complete(client);
        } else if (stageIndex < 0) {
            phase = Phase.SETTLE_SETUP;
            delayTicks = commands.size() > 2 ? 80 : 5;
        } else {
            phase = Phase.SETTLE_STAGE;
            delayTicks = 45;
        }
    }

    private static double place(String text, double from) {
        return text.startsWith("~") ? from + (text.length() > 1 ? Double.parseDouble(text.substring(1)) : 0.0) : Double.parseDouble(text);
    }

    private static void override(String assignments) {
        com.google.gson.JsonObject json = new com.google.gson.JsonObject();
        for (String assignment : assignments.split(",")) {
            String[] parts = assignment.split("=", 2);
            if (parts.length == 2) {
                json.add(parts[0].trim(), com.google.gson.JsonParser.parseString(parts[1].trim()));
            }
        }
        if (savedSettings == null) {
            savedSettings = M3Settings.toJson();
        }
        if (json.has("preset")) {
            M3Settings.applyProfile(json.get("preset").getAsString());
        }
        M3Settings.applyJson(json, false);
    }

    /** The field of view a "#lens" stage asks for in degrees, 0 when none does. */
    public static float fieldOfView() {
        return lens > 0.0F ? (float) Math.toDegrees(2.0 * Math.atan(12.0 / lens)) : 0.0F;
    }

    /** Keeps the player moving along their view while a "#fly" stage runs. */
    private static void fly(Minecraft client) {
        if (turnSpeed != 0.0F) {
            client.player.turn(turnSpeed / 20.0 / 0.15, 0.0);
        }
        if (flySpeed <= 0.0) {
            return;
        }
        client.player.getAbilities().flying = true;
        net.minecraft.world.phys.Vec3 ahead = net.minecraft.world.phys.Vec3.directionFromRotation(0.0F, client.player.getYRot());
        client.player.setDeltaMovement(ahead.scale(flySpeed / 20.0));
    }

    private static void tickDelay(Minecraft client) {
        if (--delayTicks > 0) {
            return;
        }
        if (phase == Phase.SETTLE_SETUP) {
            startStage(client, 0);
        } else {
            Stage stage = plan.get(stageIndex);
            String prefix = prefix(stage);
            DebugDump.request(prefix, "auto".equals(images) ? stage.images() : images);
            phase = Phase.WAIT_CAPTURE;
            captureTicks = 0;
            LOGGER.info("shader lab capture requested: {}", stage.name());
        }
    }

    private static void tickCapture(Minecraft client) {
        Stage stage = plan.get(stageIndex);
        Path done = DebugDump.dir(client).resolve(prefix(stage) + "done");
        if (Files.isRegularFile(done)) {
            LOGGER.info("shader lab capture finished: {}", stage.name());
            if (stageIndex + 1 < plan.size()) {
                startStage(client, stageIndex + 1);
            } else {
                startRestore(client);
            }
            return;
        }
        if (++captureTicks > CAPTURE_TIMEOUT_TICKS) {
            String message = "Timed out waiting for capture: " + stage.name();
            errors.add(message);
            LOGGER.error(message);
            if (stageIndex + 1 < plan.size()) {
                startStage(client, stageIndex + 1);
            } else {
                startRestore(client);
            }
        }
    }

    private static void startStage(Minecraft client, int index) {
        stageIndex = index;
        flySpeed = 0.0;
        turnSpeed = 0.0F;
        lens = 0.0F;
        ExplosionFx.clearPinned();
        LightningFx.clearPinned();
        // A surf pin belongs to its stage; the next one starts clean.
        M3Settings.surfDebugTime = runSurfTime;
        M3Settings.surfDebugTrigger = runSurfTrigger;
        Stage stage = plan.get(index);
        commands = stage.commands();
        commandIndex = 0;
        cadence = COMMAND_INTERVAL_TICKS - 1;
        phase = Phase.COMMANDS;
        LOGGER.info("shader lab stage {}/{}: {}", index + 1, plan.size(), stage.name());
    }

    private static void startRestore(Minecraft client) {
        restoreCommands = true;
        flySpeed = 0.0;
        turnSpeed = 0.0F;
        lens = 0.0F;
        ExplosionFx.clearPinned();
        LightningFx.clearPinned();
        commands = List.of(
            "time set " + previousDayTime,
            "weather " + (previousThunder ? "thunder" : previousRain ? "rain" : "clear") + " 1000000",
            String.format(Locale.ROOT, "tp @s %.3f %.3f %.3f %.2f %.2f", previousX, previousY, previousZ, previousYaw, previousPitch)
        );
        commandIndex = 0;
        cadence = COMMAND_INTERVAL_TICKS - 1;
        phase = Phase.COMMANDS;
        M3Settings.surfDebugTime = -1.0F;
        M3Settings.surfDebugTrigger = -1.0F;
        LOGGER.info("restoring player and world settings after shader lab");
    }

    private static void hideHud(Minecraft client, boolean hidden) {
        if (client.gui.hud.isHidden() != hidden) {
            client.gui.hud.toggle();
        }
    }

    private static void complete(Minecraft client) {
        Path output = DebugDump.dir(client).resolve("shader-lab").resolve(runId);
        try {
            Files.createDirectories(output);
            StringBuilder summary = new StringBuilder("status=")
                .append(errors.isEmpty() ? "complete" : "complete_with_errors")
                .append("\nrun=").append(runId)
                .append("\nworld=").append(client.level.dimension().identifier())
                .append("\nstages=");
            for (Stage stage : plan) {
                summary.append(stage.name()).append(' ');
            }
            summary.append("\n");
            for (String error : errors) {
                summary.append("error=").append(error).append('\n');
            }
            Files.writeString(output.resolve("complete.txt"), summary.toString());
        } catch (IOException error) {
            LOGGER.error("could not write shader-lab completion marker", error);
        }
        hideHud(client, previousHideGui);
        client.options.setCameraType(previousCameraType);
        if (savedSettings != null) {
            // Back to the player's own settings; the override is never saved.
            M3Settings.applyJson(savedSettings, true);
            savedSettings = null;
        }
        active = false;
        restoreCommands = false;
        phase = Phase.IDLE;
        commands = List.of();
        LOGGER.info("shader lab run {} complete at {}", runId, output);
    }

    /**
     * The stations named in a comma separated list, in lab order. Unknown
     * names are logged and skipped; an empty or fully unknown list runs all.
     */
    private static List<Stage> selectStages(String names) {
        List<String> wanted = new ArrayList<>();
        for (String name : names.split(",")) {
            if (!name.isBlank()) {
                wanted.add(name.trim().toLowerCase(Locale.ROOT));
            }
        }
        List<Stage> result = new ArrayList<>();
        for (Stage stage : STAGES) {
            if (wanted.remove(stage.name())) {
                result.add(stage);
            }
        }
        if (!wanted.isEmpty()) {
            LOGGER.warn("shader lab: unknown stages {}", wanted);
        }
        return result.isEmpty() ? STAGES : List.copyOf(result);
    }

    private static String prefix(Stage stage) {
        return "shader-lab/" + runId + "/" + stage.name() + "_";
    }

    private static List<String> buildSetupCommands() {
        List<String> result = new ArrayList<>();
        // The player may start far away; the plot's chunks have to be loaded
        // before anything can be built on them.
        result.add("tp @s -290 100 505");
        result.add("#wait 60");
        result.add("gamerule advance_time false");
        result.add("gamerule advance_weather false");
        result.add("time set day");
        result.add("weather clear 1000000");
        result.add("kill @e[type=minecraft:item,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        result.add("kill @e[type=minecraft:cow,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        result.add("kill @e[type=minecraft:pig,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        result.add("kill @e[type=minecraft:sheep,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        result.add("kill @e[type=minecraft:chicken,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        result.add("kill @e[type=minecraft:zombie,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        result.add("kill @e[type=minecraft:armor_stand,x=-324,y=80,z=488,dx=46,dy=40,dz=50]");
        // Two fills stay below vanilla's per-command 32,768-block limit.
        result.add("fill -324 87 488 -278 94 538 minecraft:air");
        result.add("fill -324 95 488 -278 102 538 minecraft:air");
        result.add("fill -324 84 488 -278 84 538 minecraft:stone");
        result.add("fill -324 85 488 -278 85 538 minecraft:dirt");
        result.add("fill -324 86 488 -278 86 538 minecraft:grass_block");

        addMaterialSamples(result);
        addPlantSamples(result);
        addWaterPool(result);
        addFountain(result);
        addSteps(result);
        addLake(result);
        addCobble(result);
        addRelief(result);
        addEntities(result);
        addWaterfall(result);
        addHouse(result);
        addReef(result);
        addBeach(result);
        return result;
    }

    private static void addMaterialSamples(List<String> commands) {
        String[] blocks = {
            "stone", "polished_andesite", "quartz_block", "emerald_block", "redstone_lamp[lit=true]",
            "glass", "ice", "obsidian", "copper_block", "glowstone", "sea_lantern"
        };
        for (int i = 0; i < blocks.length; i++) {
            int x = -322 + i * 1;
            commands.add("setblock " + x + " 87 493 minecraft:" + blocks[i]);
        }
        // The tree stands in the far corner, where its morning shadow cannot
        // fall across the plant rows or the pool.
        commands.add("fill -290 87 530 -290 90 530 minecraft:oak_log[axis=y]");
        commands.add("fill -292 90 528 -288 92 532 minecraft:oak_leaves[persistent=true]");
        commands.add("fill -291 91 529 -289 93 531 minecraft:oak_leaves[persistent=true]");
    }

    /**
     * Three rows running east-west, four blocks apart, so a 2-block plant's
     * morning shadow (about 3.8 blocks long) ends before the next plant.
     * Far row: double-height plants. Middle row: small flowers and grass,
     * with the poppy in the centre for the close-up. Near row: crops on
     * farmland plus a berry bush and a sapling.
     */
    private static void addPlantSamples(List<String> commands) {
        int[] xs = {-322, -318, -314, -310, -306};
        String[] tall = {"sunflower", "rose_bush", "lilac", "peony", "tall_grass"};
        String[] small = {"dandelion", "cornflower", "poppy", "short_grass", "fern"};
        String[] near = {
            "wheat[age=7]", "carrots[age=7]", "potatoes[age=7]", "sweet_berry_bush[age=3]", "oak_sapling"
        };
        for (int i = 0; i < xs.length; i++) {
            commands.add("setblock " + xs[i] + " 87 499 minecraft:" + tall[i] + "[half=lower]");
            commands.add("setblock " + xs[i] + " 88 499 minecraft:" + tall[i] + "[half=upper]");
            commands.add("setblock " + xs[i] + " 87 503 minecraft:" + small[i]);
            if (near[i].contains("age=7")) {
                commands.add("setblock " + xs[i] + " 86 507 minecraft:farmland[moisture=7]");
            }
            commands.add("setblock " + xs[i] + " 87 507 minecraft:" + near[i]);
        }
    }

    /**
     * The pool is sunk into the ground: the water surface is level with the
     * grass and a quartz rim encloses it on every side and below, so no source
     * block sits above its walls and nothing can run out onto the test field.
     */
    private static void addWaterPool(List<String> commands) {
        commands.add("fill -302 83 496 -282 86 513 minecraft:quartz_block");
        commands.add("fill -301 84 497 -283 86 512 minecraft:water");
        commands.add("setblock -296 83 501 minecraft:sea_lantern");
        commands.add("setblock -289 83 501 minecraft:sea_lantern");
        commands.add("setblock -296 83 508 minecraft:sea_lantern");
        commands.add("setblock -289 83 508 minecraft:sea_lantern");
        // A spout at the far end: a source on a quartz block over the water
        // spills off it and falls into the pool, which sends rings across it.
        commands.add("setblock -292 88 498 minecraft:quartz_block");
        commands.add("setblock -292 89 498 minecraft:water");
    }

    /**
     * A 5 x 5 basin with a pillar in the middle and a source on top. The
     * source spills one block out on every side and falls into the basin,
     * which leaves 20 still columns: small enough to count as a fountain.
     */
    private static void addFountain(List<String> commands) {
        commands.add("fill -313 84 527 -307 86 533 minecraft:stone_bricks");
        commands.add("fill -312 85 528 -308 86 532 minecraft:water");
        commands.add("fill -310 85 530 -310 88 530 minecraft:stone_bricks");
        commands.add("setblock -310 89 530 minecraft:water");
    }

    /**
     * A walled channel running south down four steps of one block into a
     * sunken basin. A source at the top feeds it, so every step front is
     * flowing water spilling over an edge, as on a hillside stream.
     */
    private static void addSteps(List<String> commands) {
        commands.add("fill -301 87 516 -296 92 524 minecraft:stone_bricks");
        commands.add("fill -301 83 524 -296 87 529 minecraft:stone_bricks");
        commands.add("fill -300 84 525 -297 86 528 minecraft:water");
        commands.add("fill -300 87 525 -297 87 528 minecraft:air");
        for (int step = 0; step < 4; step++) {
            int z = 517 + step * 2;
            int floor = 90 - step;
            commands.add("fill -300 " + (floor + 1) + " " + z + " -297 92 " + (z + 1) + " minecraft:air");
        }
        commands.add("fill -300 91 517 -297 91 517 minecraft:water");
    }

    /**
     * The plot is a platform above the open sea, so the lake sits on its own
     * stone basin east of it: 33 x 31 still columns, closed on every side.
     * The single stone block north of the plot is the sea-level viewpoint.
     */
    private static void addLake(List<String> commands) {
        commands.add("fill -270 87 488 -236 94 520 minecraft:air");
        commands.add("fill -270 82 488 -236 86 520 minecraft:stone");
        commands.add("fill -269 83 489 -237 86 519 minecraft:water");
        // Ragged shore: a straight rectangular rim would read as a pool.
        commands.add("fill -269 83 489 -262 86 494 minecraft:stone");
        commands.add("fill -244 83 489 -237 86 492 minecraft:stone");
        commands.add("fill -269 83 513 -264 86 519 minecraft:stone");
        commands.add("fill -241 83 510 -237 86 519 minecraft:stone");
        commands.add("fill -269 83 500 -267 86 506 minecraft:stone");
        commands.add("fill -239 83 498 -237 86 504 minecraft:stone");
        commands.add("fill -254 83 496 -252 86 498 minecraft:stone");
        // The ocean views stand at x -300.5: the player's box straddles
        // blocks -301 and -300, so both carry it.
        commands.add("fill -301 63 470 -300 63 470 minecraft:stone");
    }

    /**
     * Cobblestone test patch south of the fountain, out of its morning shadow:
     * a floor, a low wall whose east face takes the sun, plus mossy
     * cobblestone, a slab and stairs. The camera looks south-west at them.
     */
    private static void addCobble(List<String> commands) {
        commands.add("fill -324 86 534 -303 86 538 minecraft:cobblestone");
        commands.add("fill -322 87 535 -320 89 538 minecraft:cobblestone");
        commands.add("setblock -319 87 538 minecraft:mossy_cobblestone");
        commands.add("setblock -317 87 537 minecraft:cobblestone_slab");
        commands.add("setblock -316 87 535 minecraft:cobblestone_stairs[facing=west]");
    }

    /**
     * Carved block test patch on a stone platform above the lake south of the
     * cobblestone, clear of its water: a sand field wide enough for dunes, a
     * stone brick and a brick wall, logs in both orientations, a plank floor
     * and a dirt path, all flush with the platform.
     */
    private static void addRelief(List<String> commands) {
        commands.add("fill -327 95 535 -303 100 551 minecraft:air");
        commands.add("fill -327 93 535 -303 94 551 minecraft:stone");
        commands.add("fill -326 94 540 -317 94 549 minecraft:sand");
        commands.add("fill -315 95 541 -313 96 541 minecraft:stone_bricks");
        commands.add("fill -312 95 541 -310 96 541 minecraft:bricks");
        commands.add("setblock -308 95 541 minecraft:oak_log");
        commands.add("fill -308 95 543 -306 95 543 minecraft:spruce_log[axis=x]");
        commands.add("fill -315 94 543 -309 94 545 minecraft:oak_planks");
        commands.add("fill -315 94 547 -309 94 548 minecraft:dirt_path");
        commands.add("fill -308 94 546 -304 94 550 minecraft:cobblestone");
        commands.add("fill -316 94 549 -309 94 551 minecraft:stone_bricks");
        commands.add("fill -306 97 548 -304 97 550 minecraft:smooth_stone_slab");
    }

    /**
     * A floating stone block over the sea north of the plot with a source on
     * top: the source spills one block out on every side and falls eight
     * blocks into the sea. A stone strip at sea level carries the viewers.
     */
    private static void addWaterfall(List<String> commands) {
        commands.add("fill -304 64 459 -296 72 467 minecraft:air");
        commands.add("setblock -300 70 462 minecraft:stone");
        commands.add("setblock -300 71 462 minecraft:water");
        commands.add("fill -303 63 468 -296 63 468 minecraft:stone");
        // Fifteen blocks down into a pool west of the hut.
        commands.add("fill -358 87 479 -344 104 500 minecraft:air");
        commands.add("fill -358 82 479 -344 86 500 minecraft:stone");
        commands.add("fill -355 84 486 -347 86 494 minecraft:water");
        commands.add("setblock -351 101 490 minecraft:stone");
        commands.add("setblock -351 102 490 minecraft:water");
        commands.add("kill @e[type=minecraft:chicken,x=-351,y=87,z=483,distance=..3]");
        commands.add("summon minecraft:chicken -351.0 87 483.0 {NoAI:1b,PersistenceRequired:1b,Rotation:[0f,0f]}");
    }

    /**
     * A closed plank hut with a door gap and a window on a cobblestone yard
     * west of the plot, for rain that must not reach under the roof.
     */
    private static void addHouse(List<String> commands) {
        commands.add("fill -341 87 484 -327 95 502 minecraft:air");
        commands.add("fill -341 84 484 -327 85 502 minecraft:stone");
        commands.add("fill -341 86 484 -327 86 502 minecraft:cobblestone");
        commands.add("fill -337 87 490 -331 90 497 minecraft:oak_planks");
        commands.add("fill -336 87 491 -332 90 496 minecraft:air");
        commands.add("fill -337 91 490 -331 91 497 minecraft:oak_planks");
        commands.add("fill -334 87 490 -334 88 490 minecraft:air");
        commands.add("setblock -331 88 493 minecraft:glass");
    }

    private static void addReef(List<String> commands) {
        commands.add("fill -326 44 436 -306 62 460 minecraft:water");
        commands.add("fill -326 40 436 -306 43 460 minecraft:sand");
        commands.add("fill -322 43 440 -317 43 446 minecraft:gravel");
        commands.add("fill -312 43 449 -309 43 455 minecraft:gravel");
        commands.add("fill -319 43 452 -315 43 457 minecraft:clay");
        // Rocks.
        commands.add("fill -310 44 440 -308 46 442 minecraft:stone");
        commands.add("fill -309 47 441 -309 47 441 minecraft:andesite");
        commands.add("fill -324 44 452 -323 45 453 minecraft:mossy_cobblestone");
        commands.add("setblock -318 44 447 minecraft:granite");
        // Seagrass meadow.
        commands.add("fill -325 44 437 -307 44 459 minecraft:seagrass replace minecraft:water");
        commands.add("fill -318 44 441 -314 44 445 minecraft:water replace minecraft:seagrass");
        commands.add("fill -312 44 452 -310 44 456 minecraft:water replace minecraft:seagrass");
        for (int i = 0; i < 6; i++) {
            int x = -324 + i * 3;
            commands.add("setblock " + x + " 44 " + (443 + (i % 3)) + " minecraft:tall_seagrass[half=lower]");
            commands.add("setblock " + x + " 45 " + (443 + (i % 3)) + " minecraft:tall_seagrass[half=upper]");
        }
        // Kelp of different heights.
        int[][] kelp = {
            {-322, 440, 58}, {-320, 444, 55}, {-317, 439, 60}, {-313, 442, 54},
            {-311, 446, 59}, {-323, 449, 52}, {-315, 450, 57}, {-308, 447, 56},
            {-320, 454, 50}, {-312, 438, 61}, {-325, 445, 60}, {-307, 452, 53}
        };
        for (int[] k : kelp) {
            commands.add("fill " + k[0] + " 44 " + k[1] + " " + k[0] + " " + (k[2] - 1) + " " + k[1] + " minecraft:kelp_plant");
            commands.add("setblock " + k[0] + " " + k[2] + " " + k[1] + " minecraft:kelp[age=25]");
        }
        // A small coral patch on the rocks.
        commands.add("setblock -310 47 440 minecraft:brain_coral");
        commands.add("setblock -308 47 442 minecraft:tube_coral_fan");
        commands.add("setblock -310 47 442 minecraft:fire_coral");
        commands.add("setblock -311 44 441 minecraft:horn_coral_block");
        commands.add("setblock -311 45 441 minecraft:bubble_coral");
        String box = "x=-326,y=40,z=436,dx=20,dy=24,dz=24";
        commands.add("kill @e[type=minecraft:cod," + box + "]");
        commands.add("kill @e[type=minecraft:salmon," + box + "]");
        commands.add("kill @e[type=minecraft:tropical_fish," + box + "]");
        commands.add("kill @e[type=minecraft:squid," + box + "]");
        String still = "NoAI:1b,NoGravity:1b,PersistenceRequired:1b,Invulnerable:1b";
        commands.add("summon minecraft:cod -313.5 48.2 448.5 {" + still + ",Rotation:[70f,0f]}");
        commands.add("summon minecraft:cod -312.8 48.6 449.4 {" + still + ",Rotation:[80f,0f]}");
        commands.add("summon minecraft:cod -314.2 47.7 449.9 {" + still + ",Rotation:[65f,0f]}");
        commands.add("summon minecraft:salmon -316.0 49.5 446.0 {" + still + ",Rotation:[100f,0f]}");
        commands.add("summon minecraft:tropical_fish -311.5 47.5 444.5 {" + still + ",Variant:65536,Rotation:[120f,0f]}");
        commands.add("summon minecraft:tropical_fish -310.6 48.1 445.2 {" + still + ",Variant:917504,Rotation:[140f,0f]}");
        commands.add("summon minecraft:tropical_fish -312.2 46.8 446.0 {" + still + ",Variant:50660352,Rotation:[90f,0f]}");
        commands.add("summon minecraft:squid -318.5 52.0 444.5 {" + still + ",Rotation:[30f,0f]}");
    }

    /**
     * A beach north-east of the plot: dry sand flat at the water line from
     * z 463 for six rows, then a step. Under water the floor slopes one
     * block down per three blocks to five blocks deep, then one per block to
     * sixteen.
     */
    private static void addBeach(List<String> commands) {
        for (int z = 420; z <= 476; z++) {
            String row = " " + z + " ";
            if (z >= 463) {
                // Flat at the water line for six rows, like a real beach,
                // then one block up.
                int top = z < 469 ? 62 : 63;
                commands.add("fill -292 40" + row + "-256 " + top + row + "minecraft:sand");
                commands.add("fill -292 " + (top + 1) + row + "-256 80" + row + "minecraft:air");
                continue;
            }
            int d = 463 - z <= 15 ? (463 - z + 2) / 3 : 5 + (463 - z - 15);
            d = Math.min(d, 16);
            commands.add("fill -292 40" + row + "-256 " + (62 - d) + row + "minecraft:sand");
            commands.add("fill -292 " + (63 - d) + row + "-256 62" + row + "minecraft:water");
            commands.add("fill -292 63" + row + "-256 80" + row + "minecraft:air");
        }
        // A rock standing four blocks out of deep water off the beach.
        commands.add("fill -273 40 444 -269 66 448 minecraft:stone");
        commands.add("fill -272 67 445 -270 67 447 minecraft:stone");
    }

    private static void addEntities(List<String> commands) {
        commands.add("summon minecraft:cow -321.5 87 520.5 {NoAI:1b,PersistenceRequired:1b}");
        commands.add("summon minecraft:sheep -318.5 87 520.5 {NoAI:1b,PersistenceRequired:1b,Color:14b}");
        commands.add("summon minecraft:pig -315.5 87 520.5 {NoAI:1b,PersistenceRequired:1b}");
        commands.add("summon minecraft:chicken -312.5 87 520.5 {NoAI:1b,PersistenceRequired:1b}");
        commands.add("summon minecraft:zombie -309.5 87 520.5 {NoAI:1b,PersistenceRequired:1b}");
        commands.add("summon minecraft:armor_stand -306.5 87 520.5 {NoGravity:1b,PersistenceRequired:1b}");
        commands.add("summon minecraft:item -321.5 88 525.5 {Item:{id:\"minecraft:diamond\",count:1},PickupDelay:32767,Age:-32768}");
        commands.add("summon minecraft:item -318.5 88 525.5 {Item:{id:\"minecraft:apple\",count:1},PickupDelay:32767,Age:-32768}");
        commands.add("summon minecraft:item -315.5 88 525.5 {Item:{id:\"minecraft:iron_sword\",count:1},PickupDelay:32767,Age:-32768}");
    }

    private enum Phase {
        IDLE,
        COMMANDS,
        SETTLE_SETUP,
        SETTLE_STAGE,
        WAIT_CAPTURE
    }

    private record Stage(String name, List<String> commands) {
        /** The diagnostic images worth writing for this station by default. */
        String images() {
            if (name.startsWith("water_") || name.equals("ocean_glitter") || name.equals("underwater")) {
                return "water";
            }
            if (name.equals("night") || name.equals("rain")) {
                return "final";
            }
            if (name.startsWith("waterfall_") || name.startsWith("tallfall_") || name.startsWith("reef_")
                || name.startsWith("surf_")) {
                return "water";
            }
            if (name.startsWith("edges_")) {
                return "all";
            }
            if (name.equals("puddles") || name.startsWith("rain_") || name.startsWith("sun_") || name.startsWith("house_")) {
                return "rain";
            }
            return "shadow";
        }
    }
}
