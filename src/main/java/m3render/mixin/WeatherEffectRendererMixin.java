package m3render.mixin;

import java.util.List;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.M3Settings;
import net.minecraft.client.renderer.MultiBufferSource;
import net.minecraft.client.renderer.WeatherEffectRenderer;
import net.minecraft.world.phys.Vec3;

/**
 * Drops vanilla's rain streaks while the Metal pass draws its own drops.
 *
 * <p>The streak quads land in the colour buffer the Metal pass treats as
 * albedo, so they were lit as if they were the ground behind them and came
 * out as dark blue lines. Snow keeps vanilla's flakes.
 */
@Mixin(WeatherEffectRenderer.class)
public class WeatherEffectRendererMixin {
    @Inject(
        method = "render(Lnet/minecraft/client/renderer/MultiBufferSource;Lnet/minecraft/world/phys/Vec3;IFLjava/util/List;Ljava/util/List;)V",
        at = @At("HEAD")
    )
    private void m3render$hideRain(
        MultiBufferSource buffers,
        Vec3 camera,
        int radius,
        float rainLevel,
        List<?> rain,
        List<?> snow,
        CallbackInfo info
    ) {
        if (M3Settings.enabled && M3Settings.relight && !M3Settings.vanillaRain) {
            rain.clear();
        }
    }
}
