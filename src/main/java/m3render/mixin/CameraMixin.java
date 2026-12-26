package m3render.mixin;

import org.objectweb.asm.Opcodes;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.ModifyArg;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import m3render.DebugScene;
import m3render.ExplosionFx;
import net.minecraft.client.Camera;
import net.minecraft.client.Minecraft;
import net.minecraft.world.phys.Vec3;

@Mixin(Camera.class)
public abstract class CameraMixin {
    @Unique
    private final double[] m3render$shake = new double[3];

    @Shadow
    private float depthFar;

    @Shadow
    protected abstract void setPosition(double x, double y, double z);

    @Inject(method = "alignWithEntity", at = @At("RETURN"))
    private void m3render$shake(CallbackInfo info) {
        Vec3 cam = ((Camera) (Object) this).position();
        if (ExplosionFx.applyCameraShake(cam, this.m3render$shake)) {
            this.setPosition(cam.x + this.m3render$shake[0], cam.y + this.m3render$shake[1], cam.z + this.m3render$shake[2]);
        }
    }

    /** The shader lab photographs with lenses the options do not offer. */
    @Inject(method = "calculateFov", at = @At("RETURN"), cancellable = true)
    private void m3render$lens(CallbackInfoReturnable<Float> info) {
        float lens = DebugScene.fieldOfView();
        if (lens > 0.0F) {
            info.setReturnValue(lens);
        }
    }

    /**
     * A near plane at 5 cm leaves depth steps of half a block for ground 600
     * blocks away: flat land came out in stripes. Above the highest block
     * nothing comes that close.
     */
    @ModifyArg(
        method = "update",
        at = @At(value = "INVOKE", target = "Lnet/minecraft/client/Camera;setupPerspective(FFFFF)V"),
        index = 0
    )
    private float m3render$nearPlane(float near) {
        Minecraft client = Minecraft.getInstance();
        return client.level != null
            && ((Camera) (Object) this).position().y > client.level.getMaxY() + 8.0 ? 0.5F : near;
    }

    /**
     * Vanilla sees four render distances far. With a small render distance that
     * is not enough to reach the ground from up among the clouds.
     */
    @Inject(
        method = "update",
        at = @At(value = "FIELD", target = "Lnet/minecraft/client/Camera;depthFar:F", opcode = Opcodes.PUTFIELD, shift = At.Shift.AFTER)
    )
    private void m3render$seeTheGround(CallbackInfo info) {
        Minecraft client = Minecraft.getInstance();
        if (client.level == null) {
            return;
        }
        float height = (float) ((Camera) (Object) this).position().y - client.level.getMinY();
        float across = client.options.getEffectiveRenderDistance() * 16.0F;
        float reach = (float) Math.sqrt(height * height + across * across) + 32.0F;
        if (height > 0.0F && reach > this.depthFar) {
            this.depthFar = Math.min(reach, 4096.0F);
        }
    }
}
