package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.LightmapControl;
import net.minecraft.client.renderer.LightTexture;

/**
 * Takes vanilla's lightmap out of the picture for the world pass.
 *
 * <p>With the lightmap flat, terrain renders as close to plain albedo as this
 * mod can get without replacing the terrain shaders, which is what lets the
 * Metal pass light the scene itself instead of tinting an already-lit image.
 * PostPipeline restores the real lightmap right after the world pass so the
 * held item and the GUI keep vanilla lighting.
 */
@Mixin(LightTexture.class)
public class LightTextureMixin {
    @Inject(method = "updateLightTexture", at = @At("RETURN"))
    private void m3render$flatten(float partialTick, CallbackInfo info) {
        LightmapControl.onLightTextureUpdated((LightTexture) (Object) this);
    }
}
