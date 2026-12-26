package m3render.mixin;

import org.spongepowered.asm.mixin.Final;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Redirect;

import com.mojang.blaze3d.platform.NativeImage;

import m3render.SpriteUploads;

@Mixin(NativeImage.class)
public abstract class NativeImageMixin {
    @Shadow
    @Final
    private NativeImage.Format format;

    @Shadow
    public abstract int getWidth();

    @Redirect(
        method = "_upload",
        at = @At(value = "INVOKE", target = "Lcom/mojang/blaze3d/platform/GlStateManager;_texSubImage2D(IIIIIIIIJ)V"),
        require = 0
    )
    private void m3render$spriteUpload(int target, int level, int x, int y, int w, int h, int glFormat, int type, long pixels,
        int argLevel, int argX, int argY, int skipPixels, int skipRows, int argW, int argH, boolean autoClose) {
        SpriteUploads.upload(target, level, x, y, w, h, glFormat, type, pixels,
            getWidth(), skipPixels, skipRows, format.components());
    }
}
