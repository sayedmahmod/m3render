package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.mojang.blaze3d.pipeline.RenderTarget;

import m3render.SunShadowMap;

@Mixin(RenderTarget.class)
public class RenderTargetMixin {
    @Inject(method = "bindWrite", at = @At("HEAD"), cancellable = true)
    private void m3render$redirectShadow(boolean setViewport, CallbackInfo info) {
        RenderTarget shadow = SunShadowMap.redirectTarget();
        if (shadow != null && (Object) this != shadow) {
            shadow.bindWrite(setViewport);
            info.cancel();
        }
    }

    @Inject(method = "unbindWrite", at = @At("HEAD"), cancellable = true)
    private void m3render$keepShadow(CallbackInfo info) {
        if (SunShadowMap.redirectTarget() != null) {
            info.cancel();
        }
    }
}
