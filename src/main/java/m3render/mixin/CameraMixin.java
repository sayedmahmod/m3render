package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.ExplosionFx;
import net.minecraft.client.Camera;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.level.BlockGetter;
import net.minecraft.world.phys.Vec3;

@Mixin(Camera.class)
public abstract class CameraMixin {
    @Unique
    private final double[] m3render$shake = new double[3];

    @Shadow
    protected abstract void setPosition(double x, double y, double z);

    @Inject(method = "setup", at = @At("RETURN"))
    private void m3render$shake(
        BlockGetter level,
        Entity entity,
        boolean detached,
        boolean reversed,
        float partialTick,
        CallbackInfo info
    ) {
        Camera camera = (Camera) (Object) this;
        Vec3 cam = camera.getPosition();
        if (ExplosionFx.applyCameraShake(cam, this.m3render$shake)) {
            this.setPosition(cam.x + this.m3render$shake[0], cam.y + this.m3render$shake[1], cam.z + this.m3render$shake[2]);
        }
    }
}
