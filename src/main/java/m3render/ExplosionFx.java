package m3render;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

import net.minecraft.client.Minecraft;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.core.BlockPos;
import net.minecraft.core.particles.ParticleOptions;
import net.minecraft.core.particles.ParticleTypes;
import net.minecraft.tags.BlockTags;
import net.minecraft.tags.FluidTags;
import net.minecraft.util.Mth;
import net.minecraft.util.RandomSource;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.boss.enderdragon.EndCrystal;
import net.minecraft.world.entity.item.PrimedTnt;
import net.minecraft.world.entity.monster.Creeper;
import net.minecraft.world.level.ClipContext;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.RenderShape;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.material.MapColor;
import net.minecraft.world.phys.AABB;
import net.minecraft.world.phys.BlockHitResult;
import net.minecraft.world.phys.HitResult;
import net.minecraft.world.phys.Vec3;
import net.minecraft.world.phys.shapes.CollisionContext;

/**
 * Explosions: a fireball that turns into smoke, a ring of dust along the
 * ground, jets of thrown earth, sparks and chunks of the blocks around.
 *
 * <p>A blast is a set of round parts whose paths are fixed when it goes off.
 * Every frame their positions follow from its age, and the Metal side turns
 * them into one volume per blast (blastField in Shaders.metal). Nothing is
 * simulated step by step, so the same age always gives the same picture.
 */
public final class ExplosionFx {
    /** Blasts drawn at a time; kBlastSlots in Shaders.metal. */
    public static final int MAX = 4;
    /** Floats per blast in the frame's parameters. */
    private static final int STRIDE = 8;
    private static final int BOX_FLOATS = 20;
    private static final int PART_FLOATS = 12;
    private static final int MAX_PARTS = MAX * 48;
    private static final float BASE_LIFE = 16.0F;
    /** Blasts of a chain closer together than this grow into one. */
    private static final float MERGE_SECONDS = 0.30F;

    private static final List<Blast> BLASTS = new ArrayList<>();
    private static final float[] DATA = new float[MAX * BOX_FLOATS + MAX_PARTS * PART_FLOATS];
    private static int boxes;
    private static int parts;
    private static boolean suppressVanilla;

    private ExplosionFx() {
    }

    /** Smoke lifetime in seconds. */
    private static float life() {
        return BASE_LIFE * Math.max(M3Settings.explodeSmoke, 0.15F);
    }

    public static boolean shouldReplace(ParticleOptions options) {
        return M3Settings.enabled && M3Settings.explosions > 0.01F && isExplosionParticle(options);
    }

    public static void onExplosion(ParticleOptions options, double x, double y, double z) {
        if (!shouldReplace(options)) {
            return;
        }
        suppressVanilla = true;
        spawn(x, y, z, powerOf(options, x, y, z), -1.0F);
    }

    /** The packet does not say how strong a blast is, but what went off is still there. */
    private static float powerOf(ParticleOptions options, double x, double y, double z) {
        boolean large = options.getType() == ParticleTypes.EXPLOSION_EMITTER;
        ClientLevel level = Minecraft.getInstance().level;
        if (level != null) {
            AABB near = new AABB(x - 1.2, y - 2.2, z - 1.2, x + 1.2, y + 1.2, z + 1.2);
            for (Entity entity : level.getEntities((Entity) null, near, e -> true)) {
                if (entity instanceof PrimedTnt) {
                    return 4.0F;
                }
                if (entity instanceof Creeper creeper) {
                    return creeper.isPowered() ? 6.0F : 3.0F;
                }
                if (entity instanceof EndCrystal) {
                    return 6.0F;
                }
            }
        }
        return large ? 4.0F : 1.6F;
    }

    /**
     * A synthetic blast a few metres in front of the camera: the full FX with
     * no block damage, for tuning fireball, smoke and particles in the menu.
     */
    public static void preview() {
        Minecraft client = Minecraft.getInstance();
        if (client.level == null || client.player == null || !M3Settings.enabled) {
            return;
        }
        var camera = client.gameRenderer.mainCamera();
        var look = camera.forwardVector();
        Vec3 cam = camera.position();
        Vec3 target = cam.add(look.x() * 14.0, look.y() * 14.0, look.z() * 14.0);
        BlockHitResult hit = client.level.clip(new ClipContext(
            cam, target, ClipContext.Block.COLLIDER, ClipContext.Fluid.NONE, CollisionContext.empty()));
        Vec3 at = hit.getType() == HitResult.Type.BLOCK
            ? hit.getLocation().add(hit.getDirection().getStepX() * 0.6, hit.getDirection().getStepY() * 0.6, hit.getDirection().getStepZ() * 0.6)
            : target;
        spawn(at.x, at.y, at.z, 4.0F, -1.0F);
    }

    /** Shader lab: a blast that stays at one age until {@link #clearPinned}. */
    public static void pin(double x, double y, double z, float power, float age) {
        spawn(x, y, z, power, Math.max(age, 0.0F));
    }

    public static void clearPinned() {
        BLASTS.removeIf(blast -> blast.pinned >= 0.0F);
        ExplosionDebrisParticle.dropPinned();
    }

    private static void spawn(double x, double y, double z, float power, float pinned) {
        Minecraft client = Minecraft.getInstance();
        ClientLevel level = client.level;
        if (level == null) {
            return;
        }
        long now = System.nanoTime();
        if (pinned < 0.0F) {
            for (Blast blast : BLASTS) {
                double reach = 0.9 * (blast.power + power);
                if (blast.pinned < 0.0F && blast.age(now) < MERGE_SECONDS
                    && blast.origin.distanceToSqr(x, y, z) < reach * reach) {
                    // Two charges at once: one ball with the energy of both.
                    float both = (float) Math.cbrt(Math.pow(blast.power, 3.0) + Math.pow(power, 3.0));
                    double share = Math.pow(power, 3.0) / Math.pow(both, 3.0);
                    Vec3 middle = blast.origin.lerp(new Vec3(x, y, z), share);
                    if (both < 11.0F) {
                        BLASTS.set(BLASTS.indexOf(blast), new Blast(level, middle, both, blast.start, -1.0F));
                    }
                    spawnDebris(client, level, new Vec3(x, y, z), power, 0.4F, -1.0F);
                    return;
                }
            }
        }
        if (BLASTS.size() >= MAX) {
            BLASTS.sort(Comparator.comparingLong(blast -> blast.start));
            BLASTS.remove(0);
        }
        BLASTS.add(new Blast(level, new Vec3(x, y, z), power, now, pinned));
        BlockPos origin = BlockPos.containing(x, y, z);
        // Light/block hooks normally mark every changed cell.  Marking the
        // centre as well covers packet ordering without forcing a full 19 MB
        // volume rebuild (and keeps the synthetic preview cheap).
        VoxelGrid.markBlockDirty(origin.getX(), origin.getY(), origin.getZ());
        spawnDebris(client, level, new Vec3(x, y, z), power, 1.0F, pinned);
    }

    public static boolean consumeSuppressed(ParticleOptions options) {
        if (!suppressVanilla || !isExplosionParticle(options)) {
            return false;
        }
        suppressVanilla = false;
        return true;
    }

    /** Writes this frame's blasts; {@link #data}, {@link #boxes} and {@link #parts} hold their volumes. */
    public static int write(float[] params, int offset, GlowLines lines) {
        boxes = 0;
        parts = 0;
        java.util.Arrays.fill(params, offset, offset + MAX * STRIDE, 0.0F);
        Minecraft client = Minecraft.getInstance();
        if (client.level == null || M3Settings.explosions < 0.01F) {
            BLASTS.clear();
            return 0;
        }
        long now = System.nanoTime();
        BLASTS.removeIf(blast -> blast.level != client.level || blast.age(now) > life());
        if (BLASTS.isEmpty()) {
            return 0;
        }
        Vec3 cam = client.gameRenderer.mainCamera().position();
        float travel = OceanSpectrum.travelAngle(M3Settings.windFrom);
        float wind = 0.45F + 0.10F * Math.min(M3Settings.wind, 14.0F);
        float windX = (float) Math.cos(travel) * wind;
        float windZ = (float) Math.sin(travel) * wind;
        // Farthest first: later parts of the buffer are cheap to skip, and the
        // march adds them up without an order anyway.
        BLASTS.sort(Comparator.comparingDouble(blast -> blast.origin.distanceToSqr(cam)));
        for (Blast blast : BLASTS) {
            float age = blast.age(now);
            int base = offset + boxes * STRIDE;
            if (!blast.write(age, windX, windZ)) {
                continue;
            }
            float flash = 34.0F * (float) Math.exp(-age / 0.040F);
            float fire = 8.0F * (float) Math.exp(-age / 0.30F) + 1.6F * (float) Math.exp(-age / 0.85F);
            params[base] = (float) blast.origin.x;
            params[base + 1] = (float) blast.origin.y + 0.5F * blast.rise(age, 1.0F);
            params[base + 2] = (float) blast.origin.z;
            params[base + 3] = age;
            params[base + 4] = blast.size;
            params[base + 5] = (flash + fire) * Math.min(M3Settings.explosions, 1.5F) * (blast.water ? 0.25F : 1.0F);
            params[base + 6] = (float) Math.exp(-age / 0.07F);
            params[base + 7] = blast.shade(age);
            blast.sparks(age, lines);
            boxes++;
        }
        return boxes;
    }

    public static float[] data() {
        return DATA;
    }

    public static int boxes() {
        return boxes;
    }

    public static int parts() {
        return parts;
    }

    public static boolean applyCameraShake(Vec3 cam, double[] out) {
        out[0] = 0.0;
        out[1] = 0.0;
        out[2] = 0.0;
        if (!M3Settings.enabled || M3Settings.explosions < 0.01F || BLASTS.isEmpty()) {
            return false;
        }
        long now = System.nanoTime();
        for (Blast blast : BLASTS) {
            // The push arrives with the shock, not with the light.
            float age = blast.age(now) - (float) Math.sqrt(blast.origin.distanceToSqr(cam)) / 340.0F;
            if (age < 0.0F || age > 0.6F || blast.pinned >= 0.0F) {
                continue;
            }
            float falloff = (float) (1.0 / (1.0 + blast.origin.distanceToSqr(cam) * 0.012));
            float amp = blast.power * 0.040F * M3Settings.explosions * M3Settings.explodeShake
                * (float) Math.exp(-age / 0.20) * falloff;
            double phase = age * 58.0 + blast.seed * 6.28;
            out[0] += amp * Math.sin(phase);
            out[1] += amp * 0.55 * Math.sin(phase * 1.31 + 1.7);
            out[2] += amp * Math.cos(phase * 0.87);
        }
        return out[0] != 0.0 || out[1] != 0.0 || out[2] != 0.0;
    }

    private static boolean isExplosionParticle(ParticleOptions options) {
        return options.getType() == ParticleTypes.EXPLOSION
            || options.getType() == ParticleTypes.EXPLOSION_EMITTER;
    }

    // ------------------------------------------------------------ the world

    /**
     * How far something flies from a point before a block stops it. Blocks the
     * blast is about to break do not count: the packet comes before they go.
     */
    private static float clear(ClientLevel level, Vec3 from, Vec3 dir, float most, float crater) {
        BlockPos.MutableBlockPos cell = new BlockPos.MutableBlockPos();
        for (float t = 0.25F; t < most; t += 0.25F) {
            cell.set(Mth.floor(from.x + dir.x * t), Mth.floor(from.y + dir.y * t), Mth.floor(from.z + dir.z * t));
            BlockState state = level.getBlockState(cell);
            if (!state.canOcclude()) {
                continue;
            }
            if (t < crater && state.getBlock().getExplosionResistance() < 7.0F) {
                continue;
            }
            return t;
        }
        return most;
    }

    /** Height of the ground near a point, NaN when there is none within a few blocks. */
    private static float ground(ClientLevel level, double x, double y, double z, int up, int down) {
        BlockPos.MutableBlockPos cell = new BlockPos.MutableBlockPos();
        int top = Mth.floor(y) + up;
        for (int at = top; at >= top - up - down; at--) {
            cell.set(Mth.floor(x), at, Mth.floor(z));
            BlockState state = level.getBlockState(cell);
            if (state.canOcclude() || !state.getFluidState().isEmpty()) {
                return at + 1.0F;
            }
        }
        return Float.NaN;
    }

    private static int dustRgb(ClientLevel level, BlockPos origin) {
        int r = 0;
        int g = 0;
        int b = 0;
        int n = 0;
        for (int dy = -3; dy <= 2; dy++) {
            for (int dx = -3; dx <= 3; dx++) {
                for (int dz = -3; dz <= 3; dz++) {
                    BlockPos pos = origin.offset(dx, dy, dz);
                    BlockState state = level.getBlockState(pos);
                    if (!state.canOcclude() || !state.getFluidState().isEmpty()) {
                        continue;
                    }
                    int col = dustRgb(state, level, pos);
                    r += (col >> 16) & 255;
                    g += (col >> 8) & 255;
                    b += col & 255;
                    n++;
                }
            }
        }
        if (n == 0) {
            return 0x6E5A46;
        }
        // Ground to powder every material is paler and greyer than the block.
        int grey = (r + g + b) / (3 * n);
        return mute(r / n, grey) << 16 | mute(g / n, grey) << 8 | mute(b / n, grey);
    }

    private static int mute(int channel, int grey) {
        return Math.clamp(Math.round(0.55F * channel + 0.45F * grey + 8.0F), 0, 255);
    }

    private static int dustRgb(BlockState state, ClientLevel level, BlockPos pos) {
        if (state.is(Blocks.GRASS_BLOCK) || state.is(BlockTags.DIRT) || state.is(Blocks.FARMLAND)
            || state.is(Blocks.DIRT_PATH) || state.is(BlockTags.LEAVES) || state.is(BlockTags.REPLACEABLE)) {
            return MapColor.DIRT.col;
        }
        return state.getMapColor(level, pos).col;
    }

    private static float linear(int channel) {
        return (float) Math.pow((channel & 255) / 255.0, 2.2);
    }

    // ------------------------------------------------------------- the chunks

    private static void spawnDebris(Minecraft client, ClientLevel level, Vec3 origin, float power, float share, float pinned) {
        RandomSource random = pinned >= 0.0F ? RandomSource.create(BlockPos.containing(origin).asLong()) : level.getRandom();
        int count = Math.clamp(Math.round(9.0F * power * share * M3Settings.explosions * M3Settings.explodeDebris), 0, 110);
        BlockPos centre = BlockPos.containing(origin);
        for (int i = 0; i < count; i++) {
            BlockPos source = null;
            for (int attempt = 0; attempt < 8 && source == null; attempt++) {
                BlockPos pos = centre.offset(random.nextInt(7) - 3, random.nextInt(5) - 3, random.nextInt(7) - 3);
                BlockState state = level.getBlockState(pos);
                if (!state.isAir() && state.getRenderShape() != RenderShape.INVISIBLE && state.getFluidState().isEmpty()) {
                    source = pos;
                }
            }
            if (source == null) {
                continue;
            }
            // Mostly steep, as from a crater, and the small ones fly fastest.
            double yaw = random.nextDouble() * Math.PI * 2.0;
            double pitch = Math.toRadians(18.0 + 64.0 * Math.sqrt(random.nextDouble()));
            Vec3 dir = new Vec3(Math.cos(yaw) * Math.cos(pitch), Math.sin(pitch), Math.sin(yaw) * Math.cos(pitch));
            float half = 0.030F + 0.085F * (float) Math.pow(random.nextDouble(), 2.2);
            double speed = (0.34 + 0.62 * random.nextDouble()) * Math.sqrt(power / 4.0) * (1.15 - 2.2 * half);
            Vec3 start = origin.add(dir.x * 0.7, 0.35 + dir.y * 0.7, dir.z * 0.7);
            if (clear(level, origin.add(0.0, 0.3, 0.0), dir, 1.6F, 0.0F) < 1.5F) {
                dir = new Vec3(dir.x * 0.25, 1.0, dir.z * 0.25).normalize();
                start = origin.add(0.0, 0.9, 0.0);
            }
            client.particleEngine.add(new ExplosionDebrisParticle(level, start, dir.scale(speed),
                level.getBlockState(source), source, half, 70 + random.nextInt(90), random, pinned));
        }
    }

    // -------------------------------------------------------------- one blast

    /** A ball of fire that becomes smoke. */
    private record Ball(Vec3 dir, float reach, float radius, float heat, float cooling, float lift, float dust) {
    }

    /** A cloud of dust running along the ground. */
    private record Dust(float x, float z, float reach, float near, float far, float radius) {
    }

    /** A jet of thrown earth, drawn between where it is and where it was. */
    private record Jet(Vec3 speed, float lag, float radius, float fade, float hit) {
    }

    private record Spark(Vec3 speed, float life, float heat, float radius) {
    }

    private static final class Blast {
        final ClientLevel level;
        final Vec3 origin;
        final long start;
        final float power;
        final float pinned;
        final float seed;
        /** Radius of the fireball in blocks. */
        final float size;
        final float ceiling;
        final float floor;
        final boolean water;
        final float[] colour = new float[3];
        final List<Ball> balls = new ArrayList<>();
        final List<Dust> dust = new ArrayList<>();
        final List<Jet> jets = new ArrayList<>();
        final List<Spark> sparks = new ArrayList<>();

        Blast(ClientLevel level, Vec3 at, float power, long start, float pinned) {
            this.level = level;
            this.power = power;
            this.start = start;
            this.pinned = pinned;
            BlockPos cell = BlockPos.containing(at);
            RandomSource random = RandomSource.create(cell.asLong() * 31L + Float.floatToIntBits(power));
            seed = random.nextFloat();
            boolean wet = level.getFluidState(cell).is(FluidTags.WATER) || level.getFluidState(cell.below()).is(FluidTags.WATER)
                || level.getBlockState(cell.below()).isAir() && level.getFluidState(cell.below(2)).is(FluidTags.WATER);
            if (wet) {
                // A charge under water throws up a column of spray where it breaks through.
                double top = at.y;
                for (int i = 0; i < 24 && level.getFluidState(BlockPos.containing(at.x, top, at.z)).is(FluidTags.WATER); i++) {
                    top = Math.floor(top) + 1.0;
                }
                at = new Vec3(at.x, top, at.z);
            }
            water = wet;
            origin = at;
            size = (0.35F + 0.68F * power) * Math.clamp(M3Settings.explodeFireball, 0.2F, 2.0F);
            float crater = wet ? 0.0F : 0.62F * power;
            float below = ground(level, at.x, at.y, at.z, 0, Math.round(size + 2.0F));
            floor = below;
            boolean grounded = !Float.isNaN(below) && at.y - below < size * 0.8F;
            Vec3 up = new Vec3(0.0, 1.0, 0.0);
            Vec3 middle = at.add(0.0, 0.3, 0.0);
            ceiling = clear(level, middle, up, 26.0F, crater);
            int rgb = wet ? 0xF2F6F8 : dustRgb(level, cell);
            colour[0] = linear(rgb >> 16);
            colour[1] = linear(rgb >> 8);
            colour[2] = linear(rgb);

            int fires = 17;
            for (int i = 0; i < fires; i++) {
                // Spread evenly over a ball, squashed upward where there is ground.
                double y = 1.0 - 2.0 * (i + 0.5) / fires;
                double yaw = i * 2.39996 + seed * 6.28 + 0.5 * random.nextDouble();
                if (grounded) {
                    y = -0.12 + 1.12 * (y * 0.5 + 0.5);
                }
                double flat = Math.sqrt(Math.max(1.0 - y * y, 0.0));
                Vec3 dir = new Vec3(Math.cos(yaw) * flat, y, Math.sin(yaw) * flat).normalize();
                // A few lobes shoot ahead, so no two fireballs are round alike.
                boolean lobe = random.nextFloat() < 0.35F;
                float radius = size * (lobe ? 0.24F + 0.14F * random.nextFloat() : 0.36F + 0.22F * random.nextFloat());
                float reach = size * (lobe ? 0.80F + 0.45F * random.nextFloat() : 0.34F + 0.38F * random.nextFloat());
                reach = Math.min(reach, Math.max(clear(level, middle, dir, reach + radius, crater) - 0.55F * radius, 0.0F));
                boolean hot = !wet && random.nextFloat() < 0.90F;
                balls.add(new Ball(dir, reach, radius, hot ? 0.80F + 0.22F * random.nextFloat() : 0.30F,
                    0.60F + 1.05F * random.nextFloat(), 0.55F + 0.75F * random.nextFloat(),
                    wet ? 0.95F : (float) Math.max(0.0, 0.42 - 0.7 * y) * (grounded ? 1.0F : 0.0F)));
            }
            // The stem: earth and smoke drawn up under the rising cloud.
            if (grounded) {
                for (int i = 0; i < 4; i++) {
                    balls.add(new Ball(new Vec3(random.nextGaussian() * 0.3, 0.05, random.nextGaussian() * 0.3), size * 0.25F,
                        size * (0.34F - 0.03F * i), 0.0F, 1.0F, 0.12F + 0.17F * i, 0.85F));
                }
            }
            float dustiness = M3Settings.explodeDust;
            int ring = grounded && dustiness > 0.02F ? 11 : 0;
            for (int i = 0; i < ring; i++) {
                double yaw = (i + 0.7 * random.nextDouble()) * Math.PI * 2.0 / ring;
                float x = (float) Math.cos(yaw);
                float z = (float) Math.sin(yaw);
                float radius = size * (0.22F + 0.16F * random.nextFloat());
                float reach = size * (1.25F + 0.75F * random.nextFloat());
                Vec3 low = new Vec3(at.x, below + 0.6, at.z);
                reach = Math.min(reach, Math.max(clear(level, low, new Vec3(x, 0.0, z), reach + radius, crater) - 0.4F * radius, 0.0F));
                float near = ground(level, at.x + x * size * 0.7, at.y, at.z + z * size * 0.7, 2, 4);
                float far = ground(level, at.x + x * reach, at.y, at.z + z * reach, 3, 6);
                near = Float.isNaN(near) ? below : near;
                dust.add(new Dust(x, z, reach, near, Float.isNaN(far) ? near - 2.0F : far, radius));
            }
            int thrown = grounded ? Math.round(14.0F * Math.min(dustiness, 1.3F)) : 0;
            for (int i = 0; i < thrown; i++) {
                double yaw = (i + random.nextDouble()) * Math.PI * 2.0 / thrown;
                double pitch = Math.toRadians(wet ? 58.0 + 28.0 * random.nextDouble() : 30.0 + 48.0 * random.nextDouble());
                double speed = (wet ? 13.0 : 15.0) + 13.0 * random.nextDouble();
                speed *= Math.sqrt(power / 4.0);
                Vec3 dir = new Vec3(Math.cos(yaw) * Math.cos(pitch), Math.sin(pitch), Math.sin(yaw) * Math.cos(pitch));
                if (clear(level, middle, dir, 4.0F, crater) < 3.9F) {
                    continue;
                }
                jets.add(new Jet(dir.scale(speed), 0.20F + 0.16F * random.nextFloat(),
                    size * (0.075F + 0.055F * random.nextFloat()), 0.7F + 0.6F * random.nextFloat(),
                    impact(middle, dir.scale(speed), 1.7F, 3.0F, crater)));
            }
            int glowing = wet ? 0 : Math.clamp(Math.round(22.0F * power * M3Settings.explodeSparks * Math.min(M3Settings.explosions, 1.5F)), 0, 260);
            for (int i = 0; i < glowing; i++) {
                double y = grounded ? random.nextDouble() * 1.05 - 0.05 : random.nextDouble() * 2.0 - 1.0;
                double yaw = random.nextDouble() * Math.PI * 2.0;
                double flat = Math.sqrt(Math.max(1.0 - y * y, 0.0));
                Vec3 dir = new Vec3(Math.cos(yaw) * flat, y, Math.sin(yaw) * flat);
                Vec3 speed = dir.scale((9.0 + 26.0 * Math.pow(random.nextDouble(), 1.6)) * Math.sqrt(power / 4.0));
                float life = impact(middle, speed, 1.5F, 0.35F + 1.5F * (float) Math.pow(random.nextDouble(), 1.8), crater);
                sparks.add(new Spark(speed, life, 0.62F + 0.30F * random.nextFloat(), 0.010F + 0.016F * random.nextFloat()));
            }
        }

        float age(long now) {
            return pinned >= 0.0F ? pinned : (now - start) * 1.0e-9F;
        }

        /** When something thrown meets a block, or the given time if it does not before. */
        private float impact(Vec3 from, Vec3 speed, float drag, float most, float crater) {
            for (float t = 0.05F; t < most; t += 0.05F) {
                Vec3 p = from.add(flight(speed, t, drag));
                if (level.getBlockState(BlockPos.containing(p)).canOcclude() && p.distanceToSqr(from) > crater * crater) {
                    return t;
                }
            }
            return most;
        }

        /** Where something thrown is after a while, slowed by the air. */
        private static Vec3 flight(Vec3 speed, float t, float drag) {
            double gone = (1.0 - Math.exp(-drag * t)) / drag;
            return new Vec3(speed.x * gone, speed.y * gone - 9.81 * (t - gone) / drag, speed.z * gone);
        }

        /** How high the hot cloud has climbed: quick at first, slower as it mixes with air. */
        float rise(float age, float lift) {
            float height = size * (0.28F * (1.0F - (float) Math.exp(-age / 0.5F)) + 1.9F * (1.0F - (float) Math.exp(-age / 3.4F)))
                + 0.16F * age;
            return height * lift * (water ? 0.35F : 1.0F);
        }

        /** How much of the sun the smoke takes from the ground under it. */
        float shade(float age) {
            float smoke = Math.max(M3Settings.explodeSmoke, 0.15F);
            return (water ? 0.5F : 2.2F) * Math.clamp(age / 0.4F, 0.0F, 1.0F) * (float) Math.exp(-age / (7.0F * smoke))
                * Math.clamp((life() - age) / (0.45F * life()), 0.0F, 1.0F);
        }

        /** Adds this blast's parts and its box to {@link #DATA}; false when nothing of it is left. */
        boolean write(float age, float windX, float windZ) {
            int first = parts;
            float smoke = Math.max(M3Settings.explodeSmoke, 0.15F);
            float grow = 1.0F - (float) Math.exp(-age / 0.10F);
            float spread = 1.0F + 0.50F * (1.0F - (float) Math.exp(-age / 3.0F)) + 0.035F * age;
            float tail = Math.clamp((life() - age) / (0.45F * life()), 0.0F, 1.0F);
            float thick = (water ? 3.0F : 12.0F) / size * tail * (float) Math.exp(-age / ((water ? 1.5F : 8.0F) * smoke)) / (spread * spread);
            // The wind takes hold of the smoke slowly.
            float blown = age * age / (age + 2.0F);
            for (Ball ball : balls) {
                float radius = ball.radius * (0.30F + 0.70F * grow) * spread;
                float up = rise(age, ball.lift);
                float room = Math.max(ceiling - 0.6F * radius - (float) ball.dir.y * ball.reach, 0.0F);
                // Under a ceiling the smoke runs out sideways instead.
                float pressed = Math.max(up - room, 0.0F);
                up -= pressed;
                float out = ball.reach * grow * (0.75F + 0.25F * spread) + 0.45F * pressed;
                double x = origin.x + ball.dir.x * out + windX * blown * (0.5F + 0.5F * ball.lift);
                double y = origin.y + 0.3 + ball.dir.y * ball.reach * grow + up;
                double z = origin.z + ball.dir.z * out + windZ * blown * (0.5F + 0.5F * ball.lift);
                float heat = ball.heat * (float) Math.exp(-age / ball.cooling);
                float from = ball.heat > 0.0F || water ? 1.0F : Math.clamp((age - 0.05F) / 0.5F, 0.0F, 1.0F);
                add(x, y, z, radius, x, y, z, radius, heat, thick * from, ball.dust, 1.0F);
            }
            float out = 0.55F * grow + 0.45F * (1.0F - (float) Math.exp(-age / 0.9F));
            float haze = (water ? 1.4F : 4.5F) / size * M3Settings.explodeDust * tail * (float) Math.exp(-age / (3.2F * smoke));
            for (Dust puff : dust) {
                float radius = puff.radius * (0.35F + 0.65F * grow) * (1.0F + 0.9F * (1.0F - (float) Math.exp(-age / 2.0F)));
                float along = puff.reach * out;
                float bottom = Mth.lerp(Math.clamp((along - 0.7F * size) / Math.max(puff.reach - 0.7F * size, 0.1F), 0.0F, 1.0F), puff.near, puff.far);
                double x = origin.x + puff.x * along + windX * blown * 0.35F;
                double y = bottom + 0.45F * radius + 0.10F * age;
                double z = origin.z + puff.z * along + windZ * blown * 0.35F;
                add(x, y, z, radius, x - puff.x * radius * 0.9F, y, z - puff.z * radius * 0.9F, radius * 0.8F,
                    0.0F, haze / (1.0F + 0.25F * age), 1.0F, 0.8F);
            }
            for (Jet jet : jets) {
                float strength = Math.clamp(age / 0.03F, 0.0F, 1.0F) * (float) Math.exp(-Math.max(age - 0.25F, 0.0F) / (0.34F * jet.fade)
                    - Math.max(age - jet.hit, 0.0F) / 0.12F);
                if (strength < 0.03F) {
                    continue;
                }
                Vec3 head = flight(jet.speed, Math.min(age, jet.hit), 1.7F);
                Vec3 end = flight(jet.speed, Math.max(age - jet.lag - 0.32F * age, 0.0F), 1.7F);
                if (!Float.isNaN(floor) && origin.y + head.y < floor - 1.5F) {
                    continue;
                }
                float radius = Math.max(jet.radius * (0.7F + 1.1F * age), 0.16F);
                add(origin.x + head.x, origin.y + 0.2 + head.y, origin.z + head.z, radius * 0.75F,
                    origin.x + end.x, origin.y + 0.2 + end.y, origin.z + end.z, radius * 2.1F,
                    0.0F, 4.0F * strength * (water ? 0.6F : 1.0F), 2.0F, 0.8F);
            }
            if (parts == first || thick < 0.004F && haze < 0.004F) {
                parts = first;
                return false;
            }
            float[] low = {Float.MAX_VALUE, Float.MAX_VALUE, Float.MAX_VALUE};
            float[] high = {-Float.MAX_VALUE, -Float.MAX_VALUE, -Float.MAX_VALUE};
            for (int i = first; i < parts; i++) {
                int at = MAX * BOX_FLOATS + i * PART_FLOATS;
                for (int side = 0; side < 8; side += 4) {
                    for (int axis = 0; axis < 3; axis++) {
                        float middle = DATA[at + side + axis];
                        float radius = DATA[at + side + 3] * 1.12F + 0.15F;
                        low[axis] = Math.min(low[axis], middle - radius);
                        high[axis] = Math.max(high[axis], middle + radius);
                    }
                }
            }
            int box = boxes * BOX_FLOATS;
            for (int axis = 0; axis < 3; axis++) {
                DATA[box + axis] = 0.5F * (low[axis] + high[axis]);
                DATA[box + 4 + axis] = 0.5F * (high[axis] - low[axis]);
                DATA[box + 12 + axis] = Math.clamp(colour[axis], 0.03F, 0.85F);
            }
            DATA[box + 3] = age;
            // The billows grow with the cloud and hang on to it.
            DATA[box + 7] = size * (0.35F + 0.65F * grow) * (0.6F + 0.4F * spread) * 0.95F;
            DATA[box + 8] = (float) origin.x + windX * blown;
            DATA[box + 9] = (float) origin.y + rise(age, 1.0F);
            DATA[box + 10] = (float) origin.z + windZ * blown;
            DATA[box + 11] = seed;
            DATA[box + 15] = size * (0.018F + 0.018F * Math.min(age, 8.0F)) + 0.02F;
            DATA[box + 16] = first;
            DATA[box + 17] = parts - first;
            DATA[box + 18] = size * 0.26F * (0.4F + 0.6F * grow) * spread;
            DATA[box + 19] = water ? 0.0F : 0.5F * Math.min(M3Settings.explosions, 1.4F);
            return true;
        }

        private static void add(double ax, double ay, double az, float ar, double bx, double by, double bz, float br,
                                float heat, float density, float dust, float weight) {
            if (parts >= MAX_PARTS || density < 0.002F) {
                return;
            }
            int at = MAX * BOX_FLOATS + parts++ * PART_FLOATS;
            DATA[at] = (float) ax;
            DATA[at + 1] = (float) ay;
            DATA[at + 2] = (float) az;
            DATA[at + 3] = ar;
            DATA[at + 4] = (float) bx;
            DATA[at + 5] = (float) by;
            DATA[at + 6] = (float) bz;
            DATA[at + 7] = br;
            DATA[at + 8] = heat;
            DATA[at + 9] = density;
            DATA[at + 10] = dust;
            DATA[at + 11] = weight;
        }

        /** Glowing splinters, each as long as it flies while a shutter is open. */
        void sparks(float age, GlowLines lines) {
            for (Spark spark : sparks) {
                if (age >= spark.life || age < 0.012F) {
                    continue;
                }
                Vec3 head = flight(spark.speed, age, 1.5F);
                Vec3 end = flight(spark.speed, age - Math.min(0.020F, age), 1.5F);
                float left = 1.0F - age / spark.life;
                float heat = spark.heat * (0.55F + 0.45F * left) - 0.10F * (1.0F - left);
                double kelvin = 900.0 + 2500.0 * Math.clamp(heat, 0.0F, 1.0F);
                float bright = 2.2F * Math.min(left * 5.0F, 1.0F);
                lines.add(origin.x + head.x, origin.y + 0.3 + head.y, origin.z + head.z, spark.radius,
                    origin.x + end.x, origin.y + 0.3 + end.y, origin.z + end.z, spark.radius * 0.6F,
                    bright * (float) Math.exp(10.45 - 14388.0 / (0.610 * kelvin)),
                    bright * (float) Math.exp(10.25 - 14388.0 / (0.549 * kelvin)),
                    bright * (float) Math.exp(10.00 - 14388.0 / (0.468 * kelvin)), 0.0F);
            }
        }
    }
}
