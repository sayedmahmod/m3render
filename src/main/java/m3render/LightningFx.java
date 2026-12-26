package m3render;

import java.util.ArrayList;
import java.util.List;

import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientEntityEvents;
import net.minecraft.client.Minecraft;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.util.Mth;
import net.minecraft.util.RandomSource;
import net.minecraft.world.entity.LightningBolt;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.levelgen.Heightmap;
import net.minecraft.world.phys.Vec3;

/**
 * Lightning. A strike is a channel from the clouds to the ground with branches
 * that point down, lit by two to five return strokes within half a second.
 * The channel is drawn as lines of light; how bright it is now and where it
 * stands goes to the shaders, which light the land, the clouds and the rain.
 *
 * <p>During thunderstorms there is also lightning far off, mostly as a glow
 * inside the clouds.
 */
public final class LightningFx {
    /** Strikes that light the scene at a time; Uniforms.boltData in Shaders.metal. */
    private static final int LIT = 2;
    private static final int PARAMS = 585;
    /** Seconds the leader takes to come down before the first stroke. */
    private static final float LEADER = 0.055F;
    private static final float LIFE = 1.6F;
    /** Pieces of a main channel, a power of two; kBoltPieces in Shaders.metal. */
    private static final int PIECES = 256;

    private static final List<Strike> STRIKES = new ArrayList<>();
    private static final RandomSource RANDOM = RandomSource.create();
    private static long nextFar;

    private LightningFx() {
    }

    public static void register() {
        ClientEntityEvents.ENTITY_LOAD.register((entity, level) -> {
            if (entity instanceof LightningBolt bolt && replaces()) {
                STRIKES.add(new Strike(level, bolt.position(), bolt.seed, false, 1.0F, -1.0F));
            }
        });
    }

    /** Whether Minecraft's own bolts are hidden. */
    public static boolean replaces() {
        return M3Settings.enabled && M3Settings.relight && M3Settings.lightning > 0.01F;
    }

    /** Shader lab: a strike that stays at one age until {@link #clearPinned}. */
    public static void pin(double x, double y, double z, long seed, boolean inCloud, float age) {
        ClientLevel level = Minecraft.getInstance().level;
        if (level != null) {
            STRIKES.add(new Strike(level, new Vec3(x, y, z), seed, inCloud, 1.0F, Math.max(age, 0.0F)));
        }
    }

    public static void clearPinned() {
        STRIKES.removeIf(strike -> strike.pinned >= 0.0F);
    }

    /** Height at which a channel leaves the clouds, in rain as in cloudLayer (Shaders.metal). */
    private static double cloudBase(ClientLevel level) {
        double lift = Math.max(M3Settings.cloudHeight - 64.0F, 60.0F);
        return M3Settings.cloudHeight - 0.15 * lift * level.getRainLevel(1.0F);
    }

    /** Fills the light of the strikes into the frame's parameters and adds their channels. */
    public static void write(float[] params, GlowLines lines) {
        java.util.Arrays.fill(params, PARAMS, PARAMS + LIT * 5, 0.0F);
        Minecraft client = Minecraft.getInstance();
        ClientLevel level = client.level;
        if (level == null || !replaces()) {
            STRIKES.clear();
            return;
        }
        long now = System.nanoTime();
        STRIKES.removeIf(strike -> strike.level != level || strike.age(now) > LIFE);
        Vec3 cam = client.gameRenderer.mainCamera().position();
        farOff(level, cam, now);
        if (STRIKES.isEmpty()) {
            return;
        }
        boolean calm = client.options.hideLightningFlash().get();
        float[] best = new float[LIT];
        for (Strike strike : STRIKES) {
            float age = strike.age(now);
            float light = strike.light(age, calm) * strike.power * M3Settings.lightning;
            int channel = lines.count();
            if (!strike.inCloud) {
                strike.draw(age, calm, lines);
                if (light >= 0.004F && lines.count() < channel + PIECES) {
                    continue;
                }
            }
            if (calm) {
                light *= 0.30F;
            }
            double away = Math.sqrt(cam.distanceToSqr(strike.foot));
            float weight = light / (float) (1.0 + away * 0.01);
            int slot = best[0] <= best[1] ? 0 : 1;
            if (light < 0.004F || weight <= best[slot]) {
                continue;
            }
            best[slot] = weight;
            int at = PARAMS + slot * 4;
            params[at] = (float) strike.foot.x;
            params[at + 1] = (float) strike.foot.y;
            params[at + 2] = (float) strike.foot.z;
            params[at + 3] = light;
            params[PARAMS + LIT * 4 + slot] = strike.inCloud ? -1.0F : channel;
        }
    }

    /** Now and then a flash somewhere else in the storm. */
    private static void farOff(ClientLevel level, Vec3 cam, long now) {
        if (M3Settings.lightningFar < 0.01F || level.dimension() != Level.OVERWORLD || level.getThunderLevel(1.0F) < 0.6F) {
            nextFar = 0L;
            return;
        }
        if (nextFar == 0L) {
            nextFar = now + (long) (2.0e9 * RANDOM.nextDouble());
        }
        if (now < nextFar) {
            return;
        }
        nextFar = now + (long) ((1.5 + 8.0 * RANDOM.nextDouble()) * 1.0e9 / M3Settings.lightningFar);
        boolean inCloud = RANDOM.nextFloat() < 0.66F;
        double yaw = RANDOM.nextDouble() * Math.PI * 2.0;
        double away = 240.0 + 760.0 * RANDOM.nextDouble();
        int x = Mth.floor(cam.x + Math.cos(yaw) * away);
        int z = Mth.floor(cam.z + Math.sin(yaw) * away);
        double y = level.hasChunk(x >> 4, z >> 4) ? level.getHeight(Heightmap.Types.MOTION_BLOCKING, x, z) : level.getSeaLevel();
        STRIKES.add(new Strike(level, new Vec3(x + 0.5, y, z + 0.5), RANDOM.nextLong(), inCloud, 0.55F + 0.45F * RANDOM.nextFloat(), -1.0F));
    }

    /** One straight piece of a channel. */
    private record Piece(Vec3 a, Vec3 b, float radiusA, float radiusB, float bright, boolean main, float depth) {
    }

    private static final class Strike {
        final ClientLevel level;
        final Vec3 foot;
        final boolean inCloud;
        final float power;
        final float pinned;
        final long start = System.nanoTime();
        final float[] strokeTime;
        final float[] strokeForce;
        final List<Piece> pieces = new ArrayList<>();

        Strike(ClientLevel level, Vec3 foot, long seed, boolean inCloud, float power, float pinned) {
            this.level = level;
            this.foot = foot;
            this.inCloud = inCloud;
            this.power = power;
            this.pinned = pinned;
            RandomSource random = RandomSource.create(seed);
            int strokes = inCloud ? 3 + random.nextInt(4) : 2 + random.nextInt(4);
            strokeTime = new float[strokes];
            strokeForce = new float[strokes];
            float at = inCloud ? 0.0F : LEADER;
            for (int i = 0; i < strokes; i++) {
                strokeTime[i] = at;
                strokeForce[i] = i == 0 && !inCloud ? 1.0F : 0.30F + 0.55F * random.nextFloat();
                at += 0.045F + 0.13F * random.nextFloat() * random.nextFloat() + (inCloud ? 0.03F : 0.0F);
            }
            if (!inCloud) {
                grow(random);
            }
        }

        private void grow(RandomSource random) {
            double top = Math.max(cloudBase(level) + 45.0, foot.y + 60.0);
            double height = Math.min(top - foot.y, 420.0);
            double yaw = random.nextDouble() * Math.PI * 2.0;
            double lean = height * (0.05 + 0.20 * random.nextDouble());
            Vec3 head = new Vec3(foot.x + Math.cos(yaw) * lean, foot.y + height, foot.z + Math.sin(yaw) * lean);
            Vec3[] path = wander(head, foot, Integer.numberOfTrailingZeros(PIECES), 0.115, random);
            int n = path.length - 1;
            for (int i = 0; i < n; i++) {
                float s = i / (float) n;
                pieces.add(new Piece(path[i], path[i + 1], 0.085F, 0.085F, 1.0F, true, s));
            }
            int branches = 9 + random.nextInt(8);
            for (int i = 0; i < branches; i++) {
                float s = 0.10F + 0.80F * (i + random.nextFloat()) / branches;
                int from = Math.clamp(Math.round(s * n), 1, n - 4);
                double length = height * (0.07 + 0.34 * Math.pow(random.nextDouble(), 1.7)) * (1.05 - 0.55 * s);
                branch(path[from], path[Math.min(from + 6, n)].subtract(path[from - 1]).normalize(), length, 0.050F,
                    0.34F + 0.22F * random.nextFloat(), s, 1, random);
            }
        }

        private void branch(Vec3 from, Vec3 parent, double length, float radius, float bright, float depth, int order, RandomSource random) {
            double angle = Math.toRadians(22.0 + 36.0 * random.nextDouble());
            double yaw = random.nextDouble() * Math.PI * 2.0;
            Vec3 side = parent.cross(Math.abs(parent.y) > 0.9 ? new Vec3(1.0, 0.0, 0.0) : new Vec3(0.0, 1.0, 0.0)).normalize();
            Vec3 other = parent.cross(side);
            Vec3 dir = parent.scale(Math.cos(angle)).add(side.scale(Math.sin(angle) * Math.cos(yaw))).add(other.scale(Math.sin(angle) * Math.sin(yaw)));
            // Leaders grow toward the ground, even the ones that never get there.
            dir = new Vec3(dir.x, Math.min(dir.y, -0.12) - 0.10, dir.z).normalize();
            double room = from.y - foot.y - 7.0;
            if (room < 4.0) {
                return;
            }
            length = Math.min(length, room / -dir.y);
            int levels = Math.clamp((int) Math.ceil(Math.log(length / 1.3) / Math.log(2.0)), 2, 6);
            Vec3[] path = wander(from, from.add(dir.scale(length)), levels, 0.13, random);
            int n = path.length - 1;
            for (int i = 0; i < n; i++) {
                float s = i / (float) n;
                float next = (i + 1) / (float) n;
                pieces.add(new Piece(path[i], path[i + 1], radius * (1.0F - 0.7F * s), radius * (1.0F - 0.7F * next),
                    bright * (1.0F - 0.85F * s * s), false, depth + s * (float) (length / 260.0)));
            }
            if (order >= 3 || length < 9.0) {
                return;
            }
            int more = 1 + random.nextInt(order == 1 ? 4 : 2);
            for (int i = 0; i < more; i++) {
                int at = Math.clamp((int) (n * (0.15 + 0.7 * random.nextDouble())), 1, n - 1);
                branch(path[at], path[at + 1].subtract(path[at - 1]).normalize(), length * (0.22 + 0.36 * random.nextDouble()),
                    radius * 0.62F, bright * 0.55F, depth + at / (float) n * (float) (length / 260.0), order + 1, random);
            }
        }

        /** A jagged line: every half is moved aside in the same proportion, at every scale. */
        private static Vec3[] wander(Vec3 a, Vec3 b, int levels, double rough, RandomSource random) {
            Vec3[] path = new Vec3[(1 << levels) + 1];
            path[0] = a;
            path[path.length - 1] = b;
            for (int step = 1 << levels; step > 1; step >>= 1) {
                for (int i = 0; i + step < path.length; i += step) {
                    Vec3 from = path[i];
                    Vec3 to = path[i + step];
                    double far = from.distanceTo(to) * rough;
                    path[i + step / 2] = from.lerp(to, 0.40 + 0.20 * random.nextDouble()).add(
                        far * Math.clamp(random.nextGaussian(), -1.7, 1.7),
                        0.35 * far * Math.clamp(random.nextGaussian(), -1.7, 1.7),
                        far * Math.clamp(random.nextGaussian(), -1.7, 1.7));
                }
            }
            return path;
        }

        float age(long now) {
            return pinned >= 0.0F ? pinned : (now - start) * 1.0e-9F;
        }

        /** How bright the channel is: every stroke flashes up and fades, a weak current goes on for a while. */
        float light(float age, boolean calm) {
            if (calm) {
                float t = age - strokeTime[0];
                return t < 0.0F ? 0.0F : Math.min(t / 0.15F, 1.0F) * (float) Math.exp(-t / 0.35F);
            }
            float sum = 0.0F;
            for (int i = 0; i < strokeTime.length; i++) {
                float t = age - strokeTime[i];
                if (t < 0.0F) {
                    continue;
                }
                sum += inCloud
                    ? strokeForce[i] * Math.min(t / 0.025F, 1.0F) * (float) Math.exp(-t / 0.075F)
                    : strokeForce[i] * (0.88F * (float) Math.exp(-t / 0.036F) + 0.12F * (float) Math.exp(-t / 0.16F));
            }
            return sum;
        }

        void draw(float age, boolean calm, GlowLines lines) {
            float main = light(age, calm);
            float first = age - strokeTime[0];
            // Later strokes run down the channel only; the branches just fade.
            float side = calm ? main : first < 0.0F ? 0.0F
                : 0.85F * (float) Math.exp(-first / 0.042F) + 0.15F * (float) Math.exp(-first / 0.11F) + 0.02F * main;
            float front = age / LEADER;
            // From blue white at the peak to a duller violet as the channel cools.
            float cool = Math.clamp((float) Math.exp(-main * 3.5F), 0.0F, 1.0F);
            float red = Mth.lerp(cool, 0.52F, 0.78F);
            float green = Mth.lerp(cool, 0.71F, 0.66F);
            for (Piece piece : pieces) {
                float force;
                if (first < 0.0F) {
                    if (piece.depth > front) {
                        continue;
                    }
                    force = (calm ? 0.0F : 0.006F + 0.05F * (float) Math.exp(-(front - piece.depth) * 22.0F)) * (piece.main ? 1.0F : 0.6F);
                } else {
                    force = piece.bright * (piece.main ? main : side);
                }
                force *= 24.0F * power * Math.min(M3Settings.lightning, 1.6F);
                if (force < 0.01F && !(piece.main && first >= 0.0F)) {
                    continue;
                }
                float wide = 0.75F + 0.25F * Math.min(force / 12.0F, 1.0F);
                lines.add(piece.a.x, piece.a.y, piece.a.z, piece.radiusA * wide, piece.b.x, piece.b.y, piece.b.z, piece.radiusB * wide,
                    force * red, force * green, force, 1.0F);
            }
        }
    }
}
