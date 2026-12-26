package m3render;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;

import org.lwjgl.BufferUtils;
import org.lwjgl.opengl.GL11C;
import org.lwjgl.opengl.GL30C;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.blaze3d.pipeline.RenderTarget;
import com.mojang.blaze3d.platform.NativeImage;

import net.minecraft.client.Minecraft;

public final class DebugDump {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static boolean requested;
    private static boolean wantFinal;
    private static String pendingInfo;
    private static String filePrefix = "";
    private static String imageSet = "all";

    private DebugDump() {
    }

    public static void request() {
        request("");
    }

    /** Prefixes every image and info file from this capture, for scene batches. */
    public static void request(String prefix) {
        request(prefix, "all");
    }

    /**
     * Like {@link #request(String)}, but writes only one group of diagnostic
     * images next to the final frame: "all", "final" (none), "water",
     * "shadow" or "rain".
     */
    public static void request(String prefix, String images) {
        filePrefix = prefix == null ? "" : prefix;
        imageSet = images == null ? "all" : images;
        requested = true;
    }

    /** Whether the current capture writes the diagnostic image {@code name}. */
    public static boolean wants(String name) {
        return switch (imageSet) {
            case "final" -> false;
            case "rain" -> name.startsWith("27_") || name.startsWith("28_");
            case "water" -> name.startsWith("24_") || name.startsWith("25_") || name.startsWith("26_")
                || name.startsWith("29_");
            case "shadow" -> name.startsWith("06_") || name.startsWith("19_") || name.startsWith("21_")
                || name.startsWith("22_") || name.startsWith("23_") || name.startsWith("27_");
            default -> true;
        };
    }

    public static void poll(Minecraft client) {
        Path request = dir(client).resolve("request");
        if (Files.isRegularFile(request)) {
            request("");
            try {
                // Consume the disk trigger now. Leaving it until the final
                // frame re-arms the dump once per rendered frame.
                Files.deleteIfExists(request);
            } catch (IOException error) {
                LOGGER.warn("could not consume debug dump request", error);
            }
        }
    }

    public static boolean consume() {
        if (!requested) {
            return false;
        }
        requested = false;
        return true;
    }

    public static Path dir(Minecraft client) {
        return client.gameDirectory.toPath().resolve("m3render-debug");
    }

    /** Path of a file of the current capture, with its station prefix. */
    public static Path file(Minecraft client, String name) {
        return dir(client).resolve(filePrefix + name);
    }

    private static ByteBuffer scratch;

    /**
     * Reads the render target straight off the FBO with glReadPixels.
     * Screenshot.takeScreenshot goes through RenderSystem.bindTexture, whose
     * GlStateManager cache the native Metal pass invalidates, so it hands back
     * a stale texture instead of what we just blitted.
     */
    public static void saveShot(Minecraft client, String name) {
        RenderTarget target = client.getMainRenderTarget();
        int width = target.width;
        int height = target.height;
        if (width <= 0 || height <= 0) {
            return;
        }
        int bytes = width * height * 4;
        if (scratch == null || scratch.capacity() < bytes) {
            scratch = BufferUtils.createByteBuffer(bytes);
        }
        scratch.clear();
        int prevRead = GL11C.glGetInteger(GL30C.GL_READ_FRAMEBUFFER_BINDING);
        int prevPack = GL11C.glGetInteger(GL11C.GL_PACK_ALIGNMENT);
        GL30C.glBindFramebuffer(GL30C.GL_READ_FRAMEBUFFER, target.frameBufferId);
        GL11C.glReadBuffer(GL30C.GL_COLOR_ATTACHMENT0);
        GL11C.glPixelStorei(GL11C.GL_PACK_ALIGNMENT, 1);
        GL11C.glReadPixels(0, 0, width, height, GL11C.GL_RGBA, GL11C.GL_UNSIGNED_BYTE, scratch);
        GL11C.glPixelStorei(GL11C.GL_PACK_ALIGNMENT, prevPack);
        GL30C.glBindFramebuffer(GL30C.GL_READ_FRAMEBUFFER, prevRead);
        NativeImage image = new NativeImage(width, height, false);
        for (int y = 0; y < height; y++) {
            int row = y * width * 4;
            int dstY = height - 1 - y;
            for (int x = 0; x < width; x++) {
                int i = row + x * 4;
                int r = scratch.get(i) & 255;
                int g = scratch.get(i + 1) & 255;
                int b = scratch.get(i + 2) & 255;
                image.setPixel(x, dstY, 0xFF000000 | (r << 16) | (g << 8) | b);
            }
        }
        try {
            Path path = dir(client).resolve(filePrefix + name);
            Files.createDirectories(path.getParent());
            image.writeToFile(path);
            LOGGER.info("debug wrote {}", path.getFileName());
        } catch (IOException error) {
            LOGGER.error("debug save failed {}", name, error);
        } finally {
            image.close();
        }
    }

    /** Arms the end-of-frame capture; 'done' is written once that lands. */
    public static void requestFinal(String info) {
        pendingInfo = info + frameStats();
        wantFinal = true;
    }

    /** End times of the last frames, for the lab's frame rate over a window. */
    private static final long[] frameEnds = new long[4096];
    private static int frameCount;

    private static void markFrame() {
        frameEnds[frameCount++ % frameEnds.length] = System.nanoTime();
    }

    /**
     * Average fps, the median and the 99th percentile frame time and the 1 %
     * low (fps of the slowest hundredth, at least one frame) over the last
     * two and a half seconds. getFps() is one integer per second and jumps
     * around; this is steadier for comparing renderers. Taken when the capture
     * is requested: reading the frame back stalls and is not part of play.
     */
    private static String frameStats() {
        long now = System.nanoTime();
        int n = Math.min(frameCount, frameEnds.length);
        java.util.List<Long> gaps = new java.util.ArrayList<>();
        long oldest = now;
        for (int k = 1; k < n; k++) {
            long end = frameEnds[(frameCount - k) % frameEnds.length];
            long start = frameEnds[(frameCount - k - 1) % frameEnds.length];
            if (now - start > 2_500_000_000L) {
                break;
            }
            gaps.add(end - start);
            oldest = start;
        }
        if (gaps.isEmpty()) {
            return "";
        }
        long span = frameEnds[(frameCount - 1) % frameEnds.length] - oldest;
        java.util.Collections.sort(gaps);
        int count = gaps.size();
        long p99 = gaps.get(Math.min(count - 1, (int) (count * 0.99)));
        int slow = Math.max(1, count / 100);
        long slowest = 0L;
        for (int i = count - slow; i < count; i++) {
            slowest += gaps.get(i);
        }
        return format(
            "fpsAvg", count * 1.0e9F / Math.max(1L, span),
            "frameP50Ms", gaps.get(count / 2) / 1.0e6F,
            "frameP99Ms", p99 / 1.0e6F,
            "fpsLow1", slow * 1.0e9F / Math.max(1L, slowest));
    }

    public static void captureFinal(Minecraft client) {
        markFrame();
        if (!wantFinal) {
            return;
        }
        wantFinal = false;
        saveShot(client, "20_final.png");
        finish(client, pendingInfo == null ? "" : pendingInfo);
        pendingInfo = null;
    }

    public static void finish(Minecraft client, String info) {
        Path folder = dir(client);
        try {
            Path infoPath = folder.resolve(filePrefix + "info.txt");
            Path donePath = folder.resolve(filePrefix + "done");
            Files.createDirectories(infoPath.getParent());
            Files.writeString(infoPath, info);
            Files.deleteIfExists(folder.resolve("request"));
            Files.writeString(donePath, "ok");
        } catch (IOException error) {
            LOGGER.error("debug finish failed", error);
        }
    }

    public static String format(Object... values) {
        StringBuilder builder = new StringBuilder();
        for (int i = 0; i + 1 < values.length; i += 2) {
            builder.append(values[i]).append('=').append(formatValue(values[i + 1])).append('\n');
        }
        return builder.toString();
    }

    private static String formatValue(Object value) {
        if (value instanceof Float number) {
            return String.format(Locale.ROOT, "%.4f", number);
        }
        return String.valueOf(value);
    }
}
