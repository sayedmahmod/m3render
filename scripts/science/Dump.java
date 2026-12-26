import java.io.DataOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import m3render.OceanSpectrum;
import m3render.WaterOptics;

/** Writes the mod's own ocean amplitudes and water table as big endian floats for make_plots.py. */
public final class Dump {
    public static void main(String[] args) throws Exception {
        Path dir = Path.of(args[0]);
        float wind = Float.parseFloat(args[1]);
        float height = Float.parseFloat(args[2]);
        write(dir.resolve("ocean.f32"), OceanSpectrum.build(wind, OceanSpectrum.travelAngle(315.0F), height));
        write(dir.resolve("water.f32"), WaterOptics.table());
        float[] colours = new float[WaterOptics.TYPES * 3];
        for (int t = 0; t < WaterOptics.TYPES; t++) {
            System.arraycopy(WaterOptics.displayColour(t), 0, colours, t * 3, 3);
        }
        write(dir.resolve("colours.f32"), colours);
    }

    private static void write(Path path, float[] data) throws Exception {
        try (DataOutputStream out = new DataOutputStream(new java.io.BufferedOutputStream(Files.newOutputStream(path)))) {
            for (float v : data) {
                out.writeFloat(v);
            }
        }
    }
}
