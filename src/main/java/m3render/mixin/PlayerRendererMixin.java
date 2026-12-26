package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import m3render.SunShadowMap;
import net.minecraft.client.renderer.entity.player.PlayerRenderer;
import net.minecraft.client.renderer.entity.state.PlayerRenderState;

@Mixin(PlayerRenderer.class)
public class PlayerRendererMixin {
    @Inject(method = "renderNameTag", at = @At("HEAD"), cancellable = true)
    private void m3render$skipNameInShadow(CallbackInfo info) {
        if (SunShadowMap.redirectTarget() != null) {
            info.cancel();
        }
    }

    @Inject(method = "shouldRenderLayers", at = @At("HEAD"), cancellable = true)
    private void m3render$shadowLayers(PlayerRenderState state, CallbackInfoReturnable<Boolean> info) {
        if (SunShadowMap.redirectTarget() != null) {
            info.setReturnValue(true);
        }
    }
}
