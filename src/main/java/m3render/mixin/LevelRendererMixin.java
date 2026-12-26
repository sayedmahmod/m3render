package m3render.mixin;

import org.spongepowered.asm.mixin.Final;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.ModifyVariable;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.mojang.renderpearl.api.commands.RenderPass;

import m3render.M3RenderMod;
import m3render.M3Settings;
import net.minecraft.client.renderer.LevelRenderer;
import net.minecraft.client.renderer.LevelTargetBundle;
import net.minecraft.client.renderer.state.level.LevelRenderState;

@Mixin(LevelRenderer.class)
public class LevelRendererMixin {
    @Shadow
    @Final
    private LevelRenderState levelRenderState;
    @Shadow
    @Final
    private LevelTargetBundle targets;

    /** The pass water and glass are drawn in when the frame was grabbed before them. */
    @Unique
    private RenderPass m3render$translucentPass;

    /**
     * Takes vanilla's flat clouds away while our volumetric ones are on. They
     * would sit in front of ours and be lit a second time by the Metal pass.
     */
    @Inject(method = "render", at = @At("HEAD"))
    private void m3render$hideVanillaClouds(CallbackInfo info) {
        if (M3RenderMod.active() && M3Settings.relight && M3Settings.clouds > 0.01F) {
            this.levelRenderState.cloudColor = 0;
        }
    }

    /**
     * Grabs the frame just before water and other translucent things land on
     * it. A texture cannot be copied while a pass draws into it, so the main
     * pass ends here and a second one goes on from where it stood.
     */
    @ModifyVariable(method = "executeClassicTransparency", at = @At("HEAD"), argsOnly = true)
    private RenderPass m3render$beforeTranslucent(RenderPass pass) {
        this.m3render$translucentPass = M3RenderMod.splitForWater(pass, this.targets);
        return this.m3render$translucentPass == null ? pass : this.m3render$translucentPass;
    }

    @Inject(method = "executeClassicTransparency", at = @At("RETURN"))
    private void m3render$afterTranslucent(CallbackInfo info) {
        if (this.m3render$translucentPass != null) {
            this.m3render$translucentPass.close();
            this.m3render$translucentPass = null;
        }
    }

    /** With improved transparency the solid pass is already closed here. */
    @Inject(method = "executeOit", at = @At("HEAD"))
    private void m3render$beforeOit(CallbackInfo info) {
        M3RenderMod.captureOpaque();
    }
}
