package m3render;

import org.joml.Quaternionf;
import org.joml.Vector3f;

import net.minecraft.client.Camera;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.client.particle.TerrainParticle;
import net.minecraft.client.renderer.state.level.QuadParticleRenderState;
import net.minecraft.core.BlockPos;
import net.minecraft.util.Mth;
import net.minecraft.util.ARGB;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.Vec3;

/** A chunk of a broken block: a small cube that tumbles, bounces and comes to rest. */
public final class ExplosionDebrisParticle extends TerrainParticle {
    /** Turns a quad that looks along +z onto each of the six sides. */
    private static final Quaternionf[] SIDES = {
        new Quaternionf(),
        new Quaternionf().rotationY((float) Math.PI),
        new Quaternionf().rotationY((float) (0.5 * Math.PI)),
        new Quaternionf().rotationY((float) (-0.5 * Math.PI)),
        new Quaternionf().rotationX((float) (-0.5 * Math.PI)),
        new Quaternionf().rotationX((float) (0.5 * Math.PI)),
    };
    private static int pinnedRun;

    private final float half;
    private final Vector3f axis;
    /** Where the second, smaller cube sits; no chunk is a perfect cube. */
    private final Vector3f shape;
    private final int run = pinnedRun;
    private boolean frozen;
    private float spin;
    private float angle;
    private float oldAngle;

    public ExplosionDebrisParticle(ClientLevel level, Vec3 at, Vec3 speed, BlockState state, BlockPos pos, float half, int life,
                                   RandomSource random, float pinned) {
        super(level, at.x, at.y, at.z, 0.0, 0.0, 0.0, state, pos);
        this.xd = speed.x;
        this.yd = speed.y;
        this.zd = speed.z;
        this.half = half;
        this.gravity = 0.80F;
        this.friction = 0.985F;
        this.lifetime = life;
        this.hasPhysics = true;
        this.setSize(half * 1.6F, half * 1.6F);
        this.setPos(at.x, at.y, at.z);
        this.axis = new Vector3f((float) random.nextGaussian(), (float) random.nextGaussian(), (float) random.nextGaussian());
        if (this.axis.lengthSquared() < 1.0e-4F) {
            this.axis.set(0.0F, 1.0F, 0.0F);
        }
        this.axis.normalize();
        this.shape = new Vector3f(0.65F + 0.55F * random.nextFloat(), 0.65F + 0.55F * random.nextFloat(), 0.65F + 0.55F * random.nextFloat());
        this.spin = 0.2F + 0.9F * random.nextFloat();
        this.angle = random.nextFloat() * 6.28F;
        if (pinned >= 0.0F) {
            // For the lab: straight to where it is at that age, and stay.
            int ticks = Math.round(pinned * 20.0F);
            for (int i = 0; i < ticks && this.isAlive(); i++) {
                tick();
            }
            this.frozen = true;
            this.xo = this.x;
            this.yo = this.y;
            this.zo = this.z;
            this.oldAngle = this.angle;
        }
    }

    /** Removes the chunks of a frozen blast. */
    static void dropPinned() {
        pinnedRun++;
    }

    @Override
    public void tick() {
        if (this.frozen) {
            if (this.run != pinnedRun) {
                this.remove();
            }
            return;
        }
        this.xo = this.x;
        this.yo = this.y;
        this.zo = this.z;
        this.oldAngle = this.angle;
        if (this.age++ >= this.lifetime) {
            this.remove();
            return;
        }
        this.yd -= 0.04 * this.gravity;
        double vx = this.xd;
        double vy = this.yd;
        double vz = this.zd;
        double wasX = this.x;
        double wasZ = this.z;
        this.move(vx, vy, vz);
        this.xd *= this.friction;
        this.yd *= this.friction;
        this.zd *= this.friction;
        if (Math.abs(vx) > 0.02 && Math.abs(this.x - wasX) < 0.5 * Math.abs(vx)) {
            this.xd = -vx * 0.35;
        }
        if (Math.abs(vz) > 0.02 && Math.abs(this.z - wasZ) < 0.5 * Math.abs(vz)) {
            this.zd = -vz * 0.35;
        }
        if (this.onGround) {
            this.yd = vy < -0.12 ? -vy * 0.32 : 0.0;
            this.xd *= 0.62;
            this.zd *= 0.62;
            this.spin *= vy < -0.12 ? 0.7F : 0.35F;
        }
        this.angle += this.spin;
    }

    /**
     * Particle quads are square, so a chunk is two cubes of different size that
     * stick into each other: rubble, not dice.
     */
    @Override
    public void extract(QuadParticleRenderState out, Camera camera, float partial) {
        Vec3 eye = camera.position();
        float x = (float) (Mth.lerp(partial, this.xo, this.x) - eye.x);
        float y = (float) (Mth.lerp(partial, this.yo, this.y) - eye.y) + this.half * 0.8F;
        float z = (float) (Mth.lerp(partial, this.zo, this.z) - eye.z);
        // At the end of its time a chunk shrinks away.
        float size = this.half * Math.clamp((this.lifetime - this.age - partial) / 12.0F, 0.0F, 1.0F);
        Quaternionf turn = new Quaternionf().rotationAxis(Mth.lerp(partial, this.oldAngle, this.angle), this.axis);
        int light = this.getLightCoords(partial);
        int color = ARGB.colorFromFloat(this.alpha, this.rCol, this.gCol, this.bCol);
        cube(out, turn, x, y, z, size * 0.85F, color, light);
        Vector3f off = new Vector3f(this.shape).sub(0.92F, 0.92F, 0.92F).mul(2.2F * size).rotate(turn);
        cube(out, turn, x + off.x, y + off.y, z + off.z, size * 0.62F, color, light);
    }

    private void cube(QuadParticleRenderState out, Quaternionf turn, float x, float y, float z, float size, int color, int light) {
        Quaternionf face = new Quaternionf();
        Vector3f normal = new Vector3f();
        for (Quaternionf side : SIDES) {
            turn.mul(side, face);
            normal.set(0.0F, 0.0F, size).rotate(face);
            out.add(this.getLayer(), x + normal.x, y + normal.y, z + normal.z, face.x, face.y, face.z, face.w,
                size, this.getU0(), this.getU1(), this.getV0(), this.getV1(), color, light);
        }
    }
}
