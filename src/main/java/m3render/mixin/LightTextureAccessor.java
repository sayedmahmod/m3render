package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.gen.Accessor;

import com.mojang.blaze3d.pipeline.TextureTarget;

import net.minecraft.client.renderer.LightTexture;

@Mixin(LightTexture.class)
public interface LightTextureAccessor {
    @Accessor("target")
    TextureTarget m3render$target();

    @Accessor("updateLightTexture")
    void m3render$setDirty(boolean dirty);
}
