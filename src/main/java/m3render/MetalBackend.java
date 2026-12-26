package m3render;

import java.io.IOException;
import java.io.InputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.renderpearl.api.textures.GpuTexture;

public final class MetalBackend {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static boolean attempted;
    private static boolean ready;
    private static int lastW;
    private static int lastH;

    private MetalBackend() {
    }

    private static String failure;

    public static boolean init() {
        if (ready) {
            return true;
        }
        if (attempted) {
            return false;
        }
        attempted = true;
        failure = "See the game log for the reason.";
        try {
            VulkanBridge.init();
            Path dir = Files.createTempDirectory("m3render-native");
            Path dylib = extract(dir, "libm3metal.dylib");
            System.load(dylib.toAbsolutePath().toString());
            String source = readMetalSource();
            ready = nInit(source, VulkanBridge.metalDevice(), VulkanBridge.sharedEvent());
            if (ready) {
                failure = null;
                LOGGER.info("metal backend ready on the game's Vulkan device");
            } else {
                LOGGER.error("metal init failed: {}", nLastError());
            }
        } catch (IllegalStateException error) {
            failure = error.getMessage();
            LOGGER.error("metal backend off: {}", failure);
            ready = false;
        } catch (Throwable error) {
            LOGGER.error("metal backend failed", error);
            ready = false;
        }
        return ready;
    }

    /**
     * Lights the frame. The game's queue hands over here and takes back when
     * Metal is done, see {@link VulkanBridge}. {@code copyColor} is off while a
     * dump runs the same frame again. The opaque and shadow textures may be null.
     */
    public static void process(
        GpuTexture color, GpuTexture depth, GpuTexture opaqueColor, GpuTexture opaqueDepth, GpuTexture shadowDepth,
        int width, int height, float[] params, boolean copyColor
    ) {
        if (!ready || width <= 0 || height <= 0) {
            return;
        }
        if (lastW != width || lastH != height) {
            nResize(width, height);
            String err = nLastError();
            if (err != null && !err.isEmpty()) {
                LOGGER.error("metal resize failed: {}", err);
                ready = false;
                return;
            }
            lastW = width;
            lastH = height;
        }
        long colorPtr = VulkanBridge.metalTexture(color);
        long depthPtr = VulkanBridge.metalTexture(depth);
        if (colorPtr == 0L || depthPtr == 0L) {
            return;
        }
        long wait = VulkanBridge.handOver();
        if (nProcess(colorPtr, depthPtr, VulkanBridge.metalTexture(opaqueColor), VulkanBridge.metalTexture(opaqueDepth),
            VulkanBridge.metalTexture(shadowDepth), width, height, params, copyColor, wait, VulkanBridge.returnValue())) {
            VulkanBridge.takeBack();
        }
    }

    /** Why the light is off, in words for the player; null while it works. */
    static String failure() {
        return failure;
    }

    public static String lastError() {
        try {
            return nLastError();
        } catch (Throwable ignored) {
            return "";
        }
    }

    /** Buffers for {@link #sharedBuffer}, as in m3metal.mm. */
    public static final int BUFFER_VOXELS = 0;
    public static final int BUFFER_PLANTS = 1;
    public static final int BUFFER_WATER = 2;
    public static final int BUFFER_SWELL = 3;
    public static final int BUFFER_RAIN = 4;

    /**
     * A zeroed buffer the GPU copies from directly. A worker thread fills it,
     * then the render thread hands it over with one of the upload calls; the
     * copy into the texture runs at the head of the next frame's GPU work, so
     * no thread waits for it. Do not write while {@link #uploadBusy}. Null
     * without Metal.
     */
    public static ByteBuffer sharedBuffer(int slot, int bytes) {
        if (!ready) {
            return null;
        }
        ByteBuffer buffer = nSharedBuffer(slot, bytes);
        return buffer == null ? null : buffer.order(ByteOrder.nativeOrder());
    }

    /** Whether the GPU still has to read the buffer (the water buffers count as one). */
    public static boolean uploadBusy(int slot) {
        return ready && nUploadBusy(slot);
    }

    /** Hands over the whole voxel and plant volume. */
    public static void uploadVoxels(int dimXZ, int dimY) {
        uploadVoxelRegion(dimXZ, dimY, 0, 0, 0, dimXZ, dimY, dimXZ);
    }

    /** Hands over one box of the voxel and plant volume; coordinates and size in voxels. */
    public static void uploadVoxelRegion(int dimXZ, int dimY, int x, int y, int z, int w, int h, int d) {
        if (!ready || w <= 0 || h <= 0 || d <= 0) {
            return;
        }
        nUploadVoxels(dimXZ, dimY, x, y, z, w, h, d);
    }

    /** Lets Metal read the block atlas alpha so plant shadows can alpha test it. */
    public static void uploadAtlas(GpuTexture atlas) {
        long texture = ready ? VulkanBridge.metalTexture(atlas) : 0L;
        if (texture != 0L) {
            // Without an atlas plant cells fall back to the plane approximation.
            nUploadAtlas(texture);
        }
    }

    /** Uploads the {@link PlantModels} quad table. */
    public static void uploadPlantModels(float[] table) {
        if (!ready || table == null || table.length == 0) {
            return;
        }
        try {
            nUploadPlantModels(table);
        } catch (Throwable ignored) {
            // A stale table only costs shape accuracy until the next upload.
        }
    }

    /**
     * Hands over the packed {@link WaterMap} (size x size RGBA16Uint texels),
     * its swell and surf map (RGBA16Float) and the rain map (R16Uint).
     */
    public static void uploadWaterMap(int size) {
        if (ready && size > 0) {
            nUploadWaterMap(size);
        }
    }

    /** Uploads the {@link OceanSpectrum} initial amplitudes for every cascade. */
    public static void uploadOceanSpectrum(float[] data) {
        if (!ready || data == null || data.length == 0) {
            return;
        }
        try {
            nUploadOceanSpectrum(data);
        } catch (Throwable ignored) {
            // The previous spectrum keeps animating.
        }
    }

    /** GPU milliseconds for the Metal passes, averaged since the last read. */
    public static String timings() {
        if (!ready) {
            return "";
        }
        try {
            return nTimings();
        } catch (Throwable ignored) {
            return "";
        }
    }

    public static String pixelStats() {
        if (!ready) {
            return "";
        }
        try {
            return nPixelStats();
        } catch (Throwable ignored) {
            return "";
        }
    }

    public static String debugStats() {
        if (!ready) {
            return "";
        }
        try {
            return nDebugStats();
        } catch (Throwable ignored) {
            return "";
        }
    }

    private static Path extract(Path dir, String name) throws IOException {
        String resource = "/natives/darwin-aarch64/" + name;
        try (InputStream in = MetalBackend.class.getResourceAsStream(resource)) {
            if (in == null) {
                throw new IOException("missing " + resource);
            }
            Path out = dir.resolve(name);
            Files.copy(in, out, StandardCopyOption.REPLACE_EXISTING);
            return out;
        }
    }

    private static String readMetalSource() throws IOException {
        try (InputStream in = MetalBackend.class.getResourceAsStream("/natives/darwin-aarch64/Shaders.metal")) {
            if (in == null) {
                throw new IOException("missing Shaders.metal");
            }
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    /** Explosions and lines of light for the coming frame. */
    public static void effects(float[] blasts, int boxes, int parts, float[] lines, int lineCount) {
        nEffects(blasts, boxes, parts, lines, lineCount);
    }

    private static native boolean nInit(String metalSource, long device, long event);

    private static native void nResize(int width, int height);

    private static native String nLastError();

    private static native String nDebugStats();

    private static native String nPixelStats();

    private static native String nTimings();

    private static native ByteBuffer nSharedBuffer(int slot, int bytes);

    private static native boolean nUploadBusy(int slot);

    private static native void nUploadVoxels(int dimXZ, int dimY, int x, int y, int z, int w, int h, int d);

    private static native void nUploadAtlas(long texture);

    private static native void nUploadPlantModels(float[] table);

    private static native void nUploadWaterMap(int size);

    private static native void nUploadOceanSpectrum(float[] data);

    private static native void nEffects(float[] blasts, int boxes, int parts, float[] lines, int lineCount);

    private static native boolean nProcess(
        long color, long depth, long opaqueColor, long opaqueDepth, long shadowDepth,
        int width, int height, float[] params, boolean copyColor, long waitValue, long signalValue);
}
