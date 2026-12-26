package m3render;

import org.joml.Vector4f;

import com.mojang.blaze3d.systems.RenderSystem;
import com.mojang.renderpearl.api.GpuFormat;
import com.mojang.renderpearl.api.textures.GpuTexture;
import com.mojang.renderpearl.api.textures.GpuTextureView;

/**
 * An all-white lightmap for the world pass.
 *
 * <p>With it the colour buffer carries plain albedo, which is what lets the
 * Metal pass light the scene itself instead of tinting an already-lit image.
 * Only the world gets it: the held item and the menus are drawn later and keep
 * the game's own lightmap. GameRendererMixin hands it out.
 */
public final class FlatLightmap {
    private static GpuTexture texture;
    private static GpuTextureView view;

    private FlatLightmap() {
    }

    /** Clearing is not allowed inside a render pass, so this runs ahead of the first use. */
    static void create() {
        if (view != null) {
            return;
        }
        texture = RenderSystem.getDevice().createTexture("m3render flat lightmap",
            GpuTexture.USAGE_COPY_DST | GpuTexture.USAGE_TEXTURE_BINDING | GpuTexture.USAGE_RENDER_ATTACHMENT,
            GpuFormat.RGBA8_UNORM, 16, 16, 1, 1);
        RenderSystem.getDevice().createCommandEncoder().clearColorTexture(texture, new Vector4f(1.0F, 1.0F, 1.0F, 1.0F));
        view = RenderSystem.getDevice().createTextureView(texture);
    }

    /** The white map while the world is being drawn for the Metal pass, else null. */
    public static GpuTextureView current() {
        return RenderSystem.isRenderingLevel && M3Settings.relight && M3RenderMod.active() ? view : null;
    }
}
