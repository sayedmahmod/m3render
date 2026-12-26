package m3render.mixin;

import org.joml.Matrix4f;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.llamalad7.mixinextras.sugar.Local;
import com.mojang.renderpearl.api.textures.GpuTextureView;

import m3render.DebugDump;
import m3render.FlatLightmap;
import m3render.M3RenderMod;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.GameRenderer;

@Mixin(GameRenderer.class)
public class GameRendererMixin {
    /**
     * Runs straight after the world is drawn, before the depth buffer is wiped
     * for the first-person hand. The projection is the one the world was drawn
     * with, view bobbing included.
     */
    @Inject(
        method = "renderLevel",
        at = @At(value = "INVOKE", target = "Lnet/minecraft/client/renderer/LevelRenderer;render", shift = At.Shift.AFTER)
    )
    private void m3render$afterLevel(CallbackInfo info, @Local Matrix4f projection) {
        M3RenderMod.apply(Minecraft.getInstance(), projection);
    }

    /**
     * The dump is taken inside renderLevel, before the held item and the HUD are
     * drawn, so it can never show them. This grabs the finished frame as well,
     * which is the only way to check the first person hand from a dump.
     */
    @Inject(method = "render()V", at = @At("RETURN"))
    private void m3render$finalFrame(CallbackInfo info) {
        DebugDump.captureFinal(Minecraft.getInstance());
    }

    @Inject(method = "lightmap", at = @At("HEAD"), cancellable = true)
    private void m3render$flatLight(CallbackInfoReturnable<GpuTextureView> info) {
        GpuTextureView flat = FlatLightmap.current();
        if (flat != null) {
            info.setReturnValue(flat);
        }
    }
}
