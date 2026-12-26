package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.SpriteUploads;
import net.minecraft.client.renderer.texture.TextureAtlas;

/** Marks the animation step of an atlas, see {@link SpriteUploads}. */
@Mixin(TextureAtlas.class)
public class TextureAtlasMixin {
    @Inject(method = "cycleAnimationFrames", at = @At("HEAD"), require = 0)
    private void m3render$cycleStart(CallbackInfo info) {
        SpriteUploads.cycling(true);
    }

    @Inject(method = "cycleAnimationFrames", at = @At("RETURN"), require = 0)
    private void m3render$cycleEnd(CallbackInfo info) {
        SpriteUploads.cycling(false);
    }
}
