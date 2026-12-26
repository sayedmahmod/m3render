package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.M3Settings;
import m3render.SunShadowMap;
import net.minecraft.client.renderer.entity.EntityRenderDispatcher;

/**
 * Suppresses vanilla's round blob shadow under entities.
 *
 * <p>EntityShadows already throws a real traced shadow with the right shape
 * and direction. The blob is a flat circle that ignores the sun, so leaving it on
 * puts a cheap dark disc underneath every proper shadow.
 */
@Mixin(EntityRenderDispatcher.class)
public class EntityRenderDispatcherMixin {
    @Inject(method = "renderShadow", at = @At("HEAD"), cancellable = true)
    private static void m3render$noBlobShadow(CallbackInfo info) {
        if (M3Settings.enabled && M3Settings.relight && M3Settings.shadows > 0.01F) {
            info.cancel();
        }
    }

    @Inject(method = "renderFlame", at = @At("HEAD"), cancellable = true)
    private void m3render$noFlameInShadow(CallbackInfo info) {
        if (SunShadowMap.redirectTarget() != null) {
            info.cancel();
        }
    }
}
