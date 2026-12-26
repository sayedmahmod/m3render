package m3render;

import com.mojang.blaze3d.pipeline.TextureTarget;

import m3render.mixin.LightTextureAccessor;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.LightTexture;

/**
 * Owns the swap between vanilla's lightmap and a flat one.
 *
 * <p>Flat during the world pass so the colour buffer carries albedo, real again
 * before the held item and the GUI are drawn. Both states go through vanilla's
 * own RenderTarget calls, so the GlStateManager cache stays truthful — binding
 * the texture by hand is what made every debug screenshot black earlier.
 */
public final class LightmapControl {
    private static boolean flattened;
    private static boolean restoring;

    private LightmapControl() {
    }

    public static boolean flattened() {
        return flattened;
    }

    /** Called from the LightTexture mixin once vanilla has rebuilt the map. */
    public static void onLightTextureUpdated(LightTexture texture) {
        if (restoring || !M3Settings.enabled || !M3Settings.relight) {
            return;
        }
        flatten(texture);
    }

    private static void flatten(LightTexture texture) {
        TextureTarget target = ((LightTextureAccessor) texture).m3render$target();
        if (target == null) {
            return;
        }
        target.setClearColor(1.0F, 1.0F, 1.0F, 1.0F);
        target.clear();
        // RenderTarget.clear() also leaves framebuffer 0 bound.
        Minecraft.getInstance().getMainRenderTarget().bindWrite(true);
        flattened = true;
    }

    /**
     * Puts vanilla's lightmap back. The real one is recomputed rather than
     * snapshotted, so this stays correct when the dimension, weather or night
     * vision changes between frames.
     */
    public static void restore(Minecraft client, float partialTick) {
        if (!flattened) {
            return;
        }
        flattened = false;
        LightTexture texture = client.gameRenderer.lightTexture();
        if (texture == null) {
            return;
        }
        restoring = true;
        try {
            ((LightTextureAccessor) texture).m3render$setDirty(true);
            texture.updateLightTexture(partialTick);
        } catch (Throwable ignored) {
            // A failed restore only costs one frame of flat held-item lighting.
        } finally {
            restoring = false;
            // updateLightTexture renders into the lightmap's own RenderTarget and
            // ends with unbindWrite(), which binds framebuffer 0 rather than the
            // main target. We run in the middle of renderLevel, so without this
            // the depth clear and the first person hand go to the default
            // framebuffer and never appear on screen.
            client.getMainRenderTarget().bindWrite(true);
        }
    }
}
