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

public final class MetalBackend {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static boolean attempted;
    private static boolean ready;
    private static int lastW;
    private static int lastH;

    private MetalBackend() {
    }

    public static boolean init() {
        if (ready) {
            return true;
        }
        if (attempted) {
            return false;
        }
        attempted = true;
        try {
            Path dir = Files.createTempDirectory("m3render-native");
            Path dylib = extract(dir, "libm3metal.dylib");
            System.load(dylib.toAbsolutePath().toString());
            String source = readMetalSource();
            ready = nInit(source);
            if (ready) {
                LOGGER.info("metal backend ready device compile");
            } else {
                LOGGER.error("metal init failed: {}", nLastError());
            }
        } catch (Throwable error) {
            LOGGER.error("metal backend failed", error);
            ready = false;
        }
        return ready;
    }

    public static void process(int gameFbo, int depthTex, int colorTex, int width, int height, float[] params, boolean copyColor) {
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
        nProcess(gameFbo, depthTex, colorTex, width, height, params, copyColor);
    }

    public static String lastError() {
        if (!ready) {
            return nLastError();
        }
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

    /** Copies the block atlas alpha to Metal so plant shadows can alpha test it. */
    public static void uploadAtlas(int glTex) {
        if (!ready || glTex <= 0) {
            return;
        }
        try {
            nUploadAtlas(glTex);
        } catch (Throwable ignored) {
            // Without an atlas plant cells fall back to the plane approximation.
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

    /**
     * Copies colour and depth of the frame as it stands before translucent
     * terrain is drawn: the sea floor under the water and the true depth of
     * the water column.
     */
    public static void captureOpaque(int gameFbo, int depthTex, int colorTex, int width, int height) {
        if (!ready || width != lastW || height != lastH || depthTex == 0 || colorTex == 0) {
            return;
        }
        try {
            nCaptureOpaque(gameFbo, depthTex, colorTex, width, height);
        } catch (Throwable ignored) {
            // The water falls back to the voxel depth estimate for this frame.
        }
    }

    /** Packs the sun shadow map's depth texture into a surface Metal can read. */
    public static void packShadowDepth(int depthTex, int size) {
        if (!ready || depthTex == 0 || size <= 0) {
            return;
        }
        try {
            nPackShadowDepth(depthTex, size);
        } catch (Throwable ignored) {
            // Losing one shadow map costs a frame of entity shadows, nothing more.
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

    private static native boolean nInit(String metalSource);

    private static native void nResize(int width, int height);

    private static native String nLastError();

    private static native String nDebugStats();

    private static native String nPixelStats();

    private static native String nTimings();

    private static native void nPackShadowDepth(int depthTex, int size);

    private static native ByteBuffer nSharedBuffer(int slot, int bytes);

    private static native boolean nUploadBusy(int slot);

    private static native void nUploadVoxels(int dimXZ, int dimY, int x, int y, int z, int w, int h, int d);

    private static native void nUploadAtlas(int glTex);

    private static native void nUploadPlantModels(float[] table);

    private static native void nUploadWaterMap(int size);

    private static native void nUploadOceanSpectrum(float[] data);

    private static native void nCaptureOpaque(int gameFbo, int depthTex, int colorTex, int width, int height);

    private static native void nEffects(float[] blasts, int boxes, int parts, float[] lines, int lineCount);

    private static native void nProcess(int gameFbo, int depthTex, int colorTex, int width, int height, float[] params, boolean copyColor);
}
