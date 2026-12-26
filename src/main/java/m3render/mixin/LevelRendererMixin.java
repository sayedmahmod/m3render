package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import org.joml.Matrix4f;

import m3render.M3RenderMod;
import m3render.M3Settings;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.LevelRenderer;
import net.minecraft.client.renderer.RenderType;

/**
 * Suppresses vanilla's cloud quads while our volumetric clouds are on.
 *
 * <p>They would otherwise sit in front of ours, and because the lightmap is
 * flattened for the world pass they also come out over-bright and then get lit
 * a second time by the Metal pass.
 */
@Mixin(LevelRenderer.class)
public class LevelRendererMixin {
    // 1.21.4 routes clouds through addCloudsPass and a CloudRenderer; there is
    // no renderClouds on LevelRenderer any more.
    @Inject(method = "addCloudsPass", at = @At("HEAD"), cancellable = true)
    private void m3render$hideVanillaClouds(CallbackInfo info) {
        if (M3Settings.enabled && M3Settings.relight && M3Settings.clouds > 0.01F) {
            info.cancel();
        }
    }

    /**
     * Grabs the frame just before water and other translucent terrain land on
     * it. Sodium overwrites this method's body, but the call site and the
     * injected head stay, so this works with and without Sodium.
     */
    @Inject(method = "renderSectionLayer", at = @At("HEAD"))
    private void m3render$beforeTranslucent(
        RenderType type, double x, double y, double z, Matrix4f view, Matrix4f projection, CallbackInfo info
    ) {
        if (type == RenderType.translucent()) {
            M3RenderMod.captureOpaque(Minecraft.getInstance());
        }
    }
}
