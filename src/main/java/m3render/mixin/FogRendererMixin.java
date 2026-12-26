package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.llamalad7.mixinextras.sugar.Local;

import m3render.Atmosphere;
import m3render.Compat;
import m3render.M3RenderMod;
import m3render.M3Settings;
import net.minecraft.client.Camera;
import net.minecraft.client.renderer.fog.FogData;
import net.minecraft.client.renderer.fog.FogRenderer;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.level.material.FogType;

/**
 * Removes vanilla's fog while the Metal pass is lighting the scene.
 *
 * <p>Vanilla fogs the world pass toward a flat blue within a few blocks when the
 * camera is submerged. That fog is baked into the colour buffer the Metal pass
 * receives, so every mob, plant and block had already lost its colour before
 * absorption and scattering were applied a second time on top. With the fog
 * pushed out past the render distance the buffer keeps its albedo and the
 * shader's own water model decides what the distance does to it. The haze at the
 * edge of the loaded world and in the Nether goes the same way, see
 * {@link Atmosphere}: vanilla's is sky blue and stood as a blue wall in front of
 * the shader's own horizon.
 */
@Mixin(FogRenderer.class)
public class FogRendererMixin {
    @Inject(method = "setupFog", at = @At("RETURN"))
    private void m3render$noFog(CallbackInfoReturnable<FogData> info, @Local(argsOnly = true) Camera camera) {
        if (!M3RenderMod.active() || !M3Settings.relight) {
            return;
        }
        FogData fog = info.getReturnValue();
        FogType fluid = Compat.fluid(camera);
        if (fluid == FogType.NONE) {
            Atmosphere.remember(fog);
            // Blindness and darkness close in as in vanilla.
            if (camera.entity() instanceof LivingEntity living
                && (living.hasEffect(MobEffects.BLINDNESS) || living.hasEffect(MobEffects.DARKNESS))) {
                return;
            }
        } else if (fluid != FogType.WATER || M3Settings.underwater < 0.01F) {
            return;
        }
        float far = Math.max(fog.renderDistanceEnd, 32.0F) * 4.0F;
        fog.environmentalStart = far * 0.9F;
        fog.environmentalEnd = far;
        fog.renderDistanceStart = far * 0.9F;
        fog.renderDistanceEnd = far;
    }
}
