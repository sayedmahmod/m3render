package m3render;

/**
 * When the surf sets come in, on the CPU. The schedule is the one surfSet in
 * the shader reads (same hash, same set index), so the shader can skip the
 * surf entirely between sets. A set can also be sent in by hand: it shows up
 * {@link #TRIGGER_REACH} seconds of travel out and runs in from there.
 */
public final class Surf {
    /** Seconds of travel from the shore where a set sent in by hand first stands; kSurfTrigger. */
    public static final float TRIGGER_REACH = 0.6F * WaterMap.SURF_REACH;

    private static long triggerTick = Long.MIN_VALUE;

    private Surf() {
    }

    /** Sends a set in now, at full height. */
    public static void trigger(long gameTime) {
        triggerTick = gameTime;
    }

    /** Seconds since the set sent in by hand, or -1 when there is none or it has run out. */
    public static float triggerElapsed(long gameTime, float partialTick) {
        if (triggerTick == Long.MIN_VALUE) {
            return -1.0F;
        }
        float elapsed = (gameTime - triggerTick + partialTick) / 20.0F;
        float end = TRIGGER_REACH + (M3Settings.surfWaves + 0.5F) * M3Settings.surfPeriod + 18.0F;
        if (elapsed < 0.0F || elapsed > end) {
            triggerTick = Long.MIN_VALUE;
            return -1.0F;
        }
        return elapsed;
    }

    /** Seconds between two sets, long enough for the biggest set and its swash. */
    public static float every() {
        float least = (M3Settings.surfWaves + 2) * M3Settings.surfPeriod + WaterMap.SURF_REACH + 16.0F;
        return Math.max(M3Settings.surfEvery, least);
    }

    /** Waves in set jm: the setting, give or take one. */
    public static float waves(int jm) {
        float n = M3Settings.surfWaves - 1.0F + (float) Math.floor(hash(jm * 4 + 1) * 2.999F);
        return Math.max(1.0F, Math.min(9.0F, n));
    }

    /** Seconds into its slot when set jm begins at the shore. */
    public static float start(int jm, float every, float n) {
        return hash(jm * 4) * Math.max(every - n * M3Settings.surfPeriod - WaterMap.SURF_REACH - 2.0F, 0.0F);
    }

    /**
     * Whether a set is anywhere on its way in at this clock: every column up
     * to the reach of the surf map, with a little margin.
     */
    public static boolean setNear(float clock, float every) {
        float tp = M3Settings.surfPeriod;
        long j0 = (long) Math.floor((clock - every) / every);
        long j1 = (long) Math.floor((clock + WaterMap.SURF_REACH) / every);
        for (long j = j0; j <= j1; j++) {
            int jm = (int) Math.floorMod(j, 64L);
            float n = waves(jm);
            // Seconds since the set began at the shore; a column T seconds out adds T.
            float base = clock - j * every - start(jm, every, n);
            if (base + WaterMap.SURF_REACH >= -tp - 2.0F && base <= n * tp + 17.0F) {
                return true;
            }
        }
        return false;
    }

    /** Integer hash to 0..1, the shader's {@code surfHash}. */
    public static float hash(int x) {
        x ^= x >>> 16;
        x *= 0x7feb352d;
        x ^= x >>> 15;
        x *= 0x846ca68b;
        x ^= x >>> 16;
        return (x >>> 8) * (1.0F / 16777216.0F);
    }
}
