package m3render;

import org.lwjgl.opengl.GL15C;
import org.lwjgl.opengl.GL21C;

import com.mojang.blaze3d.platform.GlStateManager;

/**
 * Sends the frames of animated block textures (water, lava, fire, portals)
 * through a pixel buffer.
 *
 * <p>Vanilla writes them straight into the block atlas 20 times a second.
 * Apple's OpenGL waits for the GPU to finish every frame that still samples
 * the atlas before it lets the CPU write to it, and with the Metal passes in
 * the queue that wait was more than half of the render thread's time. From a
 * pixel buffer the GPU makes the copy itself, in order, and nobody waits.
 */
public final class SpriteUploads {
    private static boolean cycling;
    private static int buffer;

    private SpriteUploads() {
    }

    /** Set around the atlas's animation step; other texture uploads stay as they are. */
    public static void cycling(boolean on) {
        cycling = on && M3Settings.enabled;
    }

    /**
     * Uploads like {@code GlStateManager._texSubImage2D}. The pixel store is
     * set up for the whole image: {@code rowPixels} wide, starting
     * {@code skipPixels} and {@code skipRows} in.
     */
    public static void upload(int target, int level, int x, int y, int w, int h, int format, int type, long pixels,
        int rowPixels, int skipPixels, int skipRows, int pixelBytes) {
        if (!cycling || w <= 0 || h <= 0) {
            GlStateManager._texSubImage2D(target, level, x, y, w, h, format, type, pixels);
            return;
        }
        if (buffer == 0) {
            buffer = GL15C.glGenBuffers();
        }
        long bytes = ((long) (skipRows + h - 1) * rowPixels + skipPixels + w) * pixelBytes;
        GL15C.glBindBuffer(GL21C.GL_PIXEL_UNPACK_BUFFER, buffer);
        // New storage every time: the copies before this one may still be queued.
        GL15C.nglBufferData(GL21C.GL_PIXEL_UNPACK_BUFFER, bytes, pixels, GL15C.GL_STREAM_DRAW);
        GlStateManager._texSubImage2D(target, level, x, y, w, h, format, type, 0L);
        GL15C.glBindBuffer(GL21C.GL_PIXEL_UNPACK_BUFFER, 0);
    }
}
