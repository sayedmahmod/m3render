package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import m3render.ExplosionFx;
import m3render.M3Settings;
import net.minecraft.client.particle.Particle;
import net.minecraft.client.particle.ParticleEngine;
import net.minecraft.core.particles.ParticleOptions;
import net.minecraft.core.particles.ParticleTypes;

@Mixin(ParticleEngine.class)
public class ParticleEngineMixin {
    @Inject(
        method = "createParticle(Lnet/minecraft/core/particles/ParticleOptions;DDDDDD)Lnet/minecraft/client/particle/Particle;",
        at = @At("HEAD"),
        cancellable = true
    )
    private void m3render$skipVanillaExplosion(
        ParticleOptions options,
        double x,
        double y,
        double z,
        double xSpeed,
        double ySpeed,
        double zSpeed,
        CallbackInfoReturnable<Particle> info
    ) {
        if (ExplosionFx.consumeSuppressed(options)) {
            info.setReturnValue(null);
            return;
        }
        // Vanilla's rain splashes are blue sprites; lit as albedo they show
        // as blue dots on the ground. They go with vanilla's streaks.
        if (options.getType() == ParticleTypes.RAIN
            && M3Settings.enabled && M3Settings.relight && !M3Settings.vanillaRain) {
            info.setReturnValue(null);
            return;
        }
        // Vanilla's underwater specks are dark square sprites. The Metal pass
        // draws its own suspended particles, lit by the light in the water.
        if (options.getType() == ParticleTypes.UNDERWATER
            && M3Settings.enabled && M3Settings.relight && M3Settings.underwater >= 0.01F) {
            info.setReturnValue(null);
        }
    }
}
