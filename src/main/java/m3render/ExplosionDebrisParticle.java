package m3render;

import com.mojang.blaze3d.vertex.VertexConsumer;

import org.joml.Quaternionf;
import org.joml.Vector3f;

import net.minecraft.client.Camera;
import net.minecraft.client.multiplayer.ClientLevel;
import net.minecraft.client.particle.TerrainParticle;
import net.minecraft.core.BlockPos;
import net.minecraft.util.Mth;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.Vec3;

/** A chunk of a broken block: a small cube that tumbles, bounces and comes to rest. */
public final class ExplosionDebrisParticle extends TerrainParticle {
    /** Corners of the six sides, counterclockwise seen from outside. */
    private static final float[][] SIDES = {
        {1, -1, 1, 1, -1, -1, 1, 1, -1, 1, 1, 1},
        {-1, -1, -1, -1, -1, 1, -1, 1, 1, -1, 1, -1},
        {-1, 1, 1, 1, 1, 1, 1, 1, -1, -1, 1, -1},
        {-1, -1, -1, 1, -1, -1, 1, -1, 1, -1, -1, 1},
        {-1, -1, 1, 1, -1, 1, 1, 1, 1, -1, 1, 1},
        {1, -1, -1, -1, -1, -1, -1, 1, -1, 1, 1, -1},
    };
    private static int pinnedRun;

    private final float half;
    private final Vector3f axis;
    /** No chunk is a perfect cube. */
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

    @Override
    public void render(VertexConsumer buffer, Camera camera, float partial) {
        Vec3 eye = camera.getPosition();
        float x = (float) (Mth.lerp(partial, this.xo, this.x) - eye.x);
        float y = (float) (Mth.lerp(partial, this.yo, this.y) - eye.y) + this.half * 0.8F;
        float z = (float) (Mth.lerp(partial, this.zo, this.z) - eye.z);
        // At the end of its time a chunk shrinks away.
        float size = this.half * Mth.clamp((this.lifetime - this.age - partial) / 12.0F, 0.0F, 1.0F);
        Quaternionf turn = new Quaternionf().rotationAxis(Mth.lerp(partial, this.oldAngle, this.angle), this.axis);
        int light = this.getLightColor(partial);
        float u0 = this.getU0();
        float u1 = this.getU1();
        float v0 = this.getV0();
        float v1 = this.getV1();
        Vector3f corner = new Vector3f();
        for (float[] side : SIDES) {
            for (int i = 0; i < 4; i++) {
                corner.set(side[i * 3], side[i * 3 + 1], side[i * 3 + 2]).mul(this.shape).mul(size).rotate(turn);
                buffer.addVertex(x + corner.x, y + corner.y, z + corner.z)
                    .setUv(i == 0 || i == 3 ? u0 : u1, i < 2 ? v1 : v0)
                    .setColor(this.rCol, this.gCol, this.bCol, this.alpha)
                    .setLight(light);
            }
        }
    }
}
