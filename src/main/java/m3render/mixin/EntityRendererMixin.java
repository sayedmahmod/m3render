package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.llamalad7.mixinextras.sugar.Local;

import m3render.M3RenderMod;
import m3render.M3Settings;
import net.minecraft.client.renderer.entity.EntityRenderer;
import net.minecraft.client.renderer.entity.state.EntityRenderState;

/**
 * Leaves out vanilla's round blob shadow under entities.
 *
 * <p>The sun shadow map already throws a real shadow with the right shape and
 * direction. The blob is a flat circle that ignores the sun, so leaving it on
 * puts a cheap dark disc underneath every proper shadow.
 */
@Mixin(EntityRenderer.class)
public class EntityRendererMixin {
    @Inject(method = "extractShadow", at = @At("HEAD"), cancellable = true)
    private void m3render$noBlobShadow(CallbackInfo info, @Local(argsOnly = true) EntityRenderState state) {
        if (M3RenderMod.active() && M3Settings.relight && M3Settings.shadows > 0.01F) {
            state.shadowPieces.clear();
            state.shadowRadius = 0.0F;
            info.cancel();
        }
    }
}
