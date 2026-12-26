package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import m3render.SunShadowMap;
import net.minecraft.client.renderer.entity.LivingEntityRenderer;
import net.minecraft.client.renderer.entity.state.LivingEntityRenderState;

@Mixin(LivingEntityRenderer.class)
public class LivingEntityRendererMixin {
    @Inject(method = "isBodyVisible", at = @At("HEAD"), cancellable = true)
    private void m3render$shadowBody(LivingEntityRenderState state, CallbackInfoReturnable<Boolean> info) {
        if (SunShadowMap.redirectTarget() != null) {
            info.setReturnValue(true);
        }
    }

    @Inject(method = "shouldRenderLayers", at = @At("HEAD"), cancellable = true)
    private void m3render$shadowLayers(LivingEntityRenderState state, CallbackInfoReturnable<Boolean> info) {
        if (SunShadowMap.redirectTarget() != null) {
            info.setReturnValue(true);
        }
    }
}
