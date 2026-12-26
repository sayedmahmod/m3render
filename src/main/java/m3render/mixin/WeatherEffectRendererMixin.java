package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.llamalad7.mixinextras.sugar.Local;

import m3render.M3RenderMod;
import m3render.M3Settings;
import net.minecraft.client.renderer.WeatherEffectRenderer;
import net.minecraft.client.renderer.state.level.WeatherRenderState;

/**
 * Drops vanilla's rain streaks while the Metal pass draws its own drops.
 *
 * <p>The streak quads land in the colour buffer the Metal pass treats as
 * albedo, so they were lit as if they were the ground behind them and came
 * out as dark blue lines. Snow keeps vanilla's flakes.
 */
@Mixin(WeatherEffectRenderer.class)
public class WeatherEffectRendererMixin {
    @Inject(method = "extractRenderState", at = @At("RETURN"))
    private void m3render$hideRain(CallbackInfo info, @Local(argsOnly = true) WeatherRenderState state) {
        if (M3RenderMod.active() && M3Settings.relight && !M3Settings.vanillaRain) {
            state.rainColumns.clear();
        }
    }
}
