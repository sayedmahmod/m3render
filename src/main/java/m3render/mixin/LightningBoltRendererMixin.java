package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.mojang.blaze3d.vertex.PoseStack;

import m3render.LightningFx;
import net.minecraft.client.renderer.MultiBufferSource;
import net.minecraft.client.renderer.entity.LightningBoltRenderer;
import net.minecraft.client.renderer.entity.state.LightningBoltRenderState;

/** Hides Minecraft's bolt of stacked boxes; LightningFx draws the channel. */
@Mixin(LightningBoltRenderer.class)
public class LightningBoltRendererMixin {
    @Inject(
        method = "render(Lnet/minecraft/client/renderer/entity/state/LightningBoltRenderState;Lcom/mojang/blaze3d/vertex/PoseStack;Lnet/minecraft/client/renderer/MultiBufferSource;I)V",
        at = @At("HEAD"),
        cancellable = true
    )
    private void m3render$hide(LightningBoltRenderState state, PoseStack pose, MultiBufferSource buffers, int light, CallbackInfo info) {
        if (LightningFx.replaces()) {
            info.cancel();
        }
    }
}
