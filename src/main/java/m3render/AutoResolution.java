package m3render;

import net.minecraft.client.Minecraft;

/**
 * Holds a target frame rate by lowering the render scale while the game is
 * slower than that, and raising it again up to the player's own Render Scale
 * once there is room. Off (target 0) the scale is simply the setting.
 *
 * <p>Works on averages over {@link #WINDOW} and moves in steps of 0.05, so the
 * picture does not pump. A step up that has to be taken back makes the next
 * attempt wait twice as long. A drop that gains nothing is taken back as well:
 * then the processor or the game itself is the limit, not the lighting.
 */
final class AutoResolution {
    private static final long WINDOW = 750_000_000L;
    /** Longer gaps are loading, saving or a paused game, not the frame rate. */
    private static final long PAUSE = 200_000_000L;
    private static final long SECOND = 1_000_000_000L;
    private static final float STEP = 0.05F;
    private static final float LOWEST = 0.5F;
    /** The game's frame limit slider at "Unlimited". */
    private static final int UNLIMITED = 260;

    private static float scale = 1.0F;
    private static long lastFrame;
    private static long windowTime;
    private static int windowFrames;
    /** The window right after a change holds the new textures being made. */
    private static boolean skipWindow;
    private static float scaleBefore;
    private static float millisBefore;
    private static long raisedAt;
    private static long steadySince;
    private static long patience = 4L * SECOND;
    private static long holdUntil;

    private AutoResolution() {
    }

    /** Called once per frame; the render scale to use for it. */
    static float frame(Minecraft client) {
        float highest = M3Settings.renderScale;
        long now = System.nanoTime();
        long gap = now - lastFrame;
        lastFrame = now;
        if (M3Settings.targetFps <= 0 || highest <= LOWEST) {
            scale = highest;
            restartWindow();
            return highest;
        }
        scale = Math.min(scale, highest);
        if (gap > PAUSE) {
            restartWindow();
            return scale;
        }
        windowTime += gap;
        windowFrames++;
        if (windowTime >= WINDOW) {
            float millis = windowTime / 1.0e6F / windowFrames;
            restartWindow();
            if (skipWindow) {
                skipWindow = false;
            } else {
                adjust(now, millis, 1000.0F / reachableFps(client), highest);
            }
        }
        return scale;
    }

    private static void adjust(long now, float millis, float goal, float highest) {
        if (millis > goal * 1.05F) {
            steadySince = 0L;
            // Judged only over a large drop: the frame rate wanders by more
            // than one small step gains.
            if (scaleBefore - scale > 0.18F && millis > millisBefore * 0.95F) {
                scale = Math.min(scaleBefore, highest);
                scaleBefore = 0.0F;
                skipWindow = true;
                holdUntil = now + 30L * SECOND;
                return;
            }
            if (scale <= LOWEST || now < holdUntil) {
                return;
            }
            if (raisedAt != 0L && now - raisedAt < 4L * SECOND) {
                patience = Math.min(patience * 2L, 64L * SECOND);
            }
            raisedAt = 0L;
            if (scaleBefore <= 0.0F) {
                scaleBefore = scale;
                millisBefore = millis;
            }
            // The cost goes with the pixels, the square of the scale.
            float wanted = scale * (float) Math.sqrt(goal / millis);
            set(Math.min(wanted, scale - 2.0F * STEP), highest);
            return;
        }
        scaleBefore = 0.0F;
        if (scale >= highest) {
            patience = 4L * SECOND;
            return;
        }
        if (steadySince == 0L) {
            steadySince = now;
        }
        // Far under the goal there is no doubt that a step up fits.
        if (millis < goal * 0.85F || now - steadySince > patience) {
            set(scale + STEP, highest);
            raisedAt = now;
            steadySince = 0L;
        }
    }

    private static void set(float wanted, float highest) {
        float stepped = Math.round(wanted / STEP) * STEP;
        scale = Math.max(LOWEST, Math.min(highest, stepped));
        skipWindow = true;
    }

    private static void restartWindow() {
        windowTime = 0L;
        windowFrames = 0;
    }

    /** The target, or less where the game or the display allows no more. */
    private static float reachableFps(Minecraft client) {
        int fps = M3Settings.targetFps;
        int limit = client.getFramerateLimitTracker().getFramerateLimit();
        if (limit > 0 && limit < UNLIMITED) {
            fps = Math.min(fps, limit);
        }
        var monitor = client.getWindow().findBestMonitor();
        int refresh = monitor == null ? 0 : Math.round(monitor.currentMode().getRefreshRate());
        if (client.options.enableVsync().get() && refresh > 0) {
            fps = Math.min(fps, refresh);
        }
        return Math.max(fps, 10);
    }
}
