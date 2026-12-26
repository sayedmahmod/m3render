package m3render;

import java.util.Random;

/**
 * The initial Fourier amplitudes of the wave field (Tessendorf, "Simulating
 * Ocean Water"), for the three FFT cascades the Metal pass animates.
 *
 * <p>Two wave systems run on top of each other, as on a real sea. The wind sea
 * is JONSWAP: the wind sets the peak wavelength and the energy (alpha), and
 * gamma 3.3 sharpens the peak. Its waves spread after Hasselmann: long crested
 * near the peak, ever more crossing the shorter they are. Under it runs an old
 * swell from somewhere else, long, low and almost in line, a little off the
 * wind; it gives the sea its slow large shape. Each cascade covers its own
 * band of wavenumbers, so the 256, 48 and 9 block patches add up to one
 * spectrum instead of counting the same waves three times.
 *
 * <p>The wind shapes the sea; its height is set on its own. The swell
 * cascades (256 and 48 blocks) are scaled so their significant wave height,
 * four standard deviations of the surface, matches the setting, and the peak
 * wavelength is kept between eleven and eighteen times that height. The
 * 9 block ripple cascade keeps its wind energy.
 *
 * <p>Per texel the output holds {@code h0(k)} and {@code conj(h0(-k))}; the
 * shader advances both with the deep water dispersion {@code w = sqrt(g k)}.
 * The last float of the output is the factor the wind sea in those cascades
 * was scaled by, which lakes divide back out.
 */
public final class OceanSpectrum {
    public static final int N = 256;
    public static final int CASCADES = 3;
    /** Patch sizes in blocks. Keep in step with oceanPatch() in Shaders.metal. */
    public static final float[] PATCH = {256.0F, 48.0F, 9.0F};
    private static final double G = 9.81;
    private static final double GAMMA = 3.3;
    /** Share of the swell in the variance of the surface. */
    private static final double SWELL_SHARE = 0.3;
    /** How far the swell runs off the wind, radians. */
    private static final double SWELL_TURN = 0.45;

    private OceanSpectrum() {
    }

    /**
     * Direction the waves travel, as an angle in the x/z plane, for wind that
     * blows from a compass bearing (0 north = -z, 90 east = +x).
     */
    public static float travelAngle(float fromDegrees) {
        double b = Math.toRadians(fromDegrees);
        return (float) Math.atan2(Math.cos(b), -Math.sin(b));
    }

    /** Length of {@link #build}'s output: the amplitudes plus the swell scale. */
    public static final int LENGTH = CASCADES * N * N * 4 + 1;

    public static float[] build(float windSpeed, float travelAngle, float heightBlocks) {
        double u = Math.max(windSpeed, 0.1);
        // Fetch limited seas peak well short of a fully developed sea; this
        // keeps a 7 m/s breeze at a ~20 block peak wavelength. The height
        // bounds it both ways, so a tall sea does not fold everywhere and a
        // gale's low sea still looks rough instead of turning into flat swell.
        double peakLength = clamp(clamp(0.6 * u * u, 11.0 * heightBlocks, 18.0 * heightBlocks), 5.0, 120.0);
        double kp = 2.0 * Math.PI / peakLength;
        double wp = Math.sqrt(G * kp);
        double alpha = 0.076 * Math.pow(u * wp / (22.0 * G), 0.66);
        double swellLength = clamp(2.3 * peakLength, 24.0, 128.0);
        double swellPeak = Math.sqrt(G * 2.0 * Math.PI / swellLength);
        double[] bandLow = {0.0, 2.0 * Math.PI / PATCH[1] * 6.0, 2.0 * Math.PI / PATCH[2] * 6.0};
        double[] bandHigh = {bandLow[1], bandLow[2], Double.MAX_VALUE};

        float[] out = new float[LENGTH];
        float[][] sea = new float[CASCADES][N * N * 2];
        float[] swell = new float[N * N * 2];
        Random random = new Random(1337L);
        double seaVariance = 0.0;
        double swellVariance = 0.0;
        for (int c = 0; c < CASCADES; c++) {
            double dk = 2.0 * Math.PI / PATCH[c];
            for (int y = 0; y < N; y++) {
                for (int x = 0; x < N; x++) {
                    double kx = (x - N / 2) * dk;
                    double kz = (y - N / 2) * dk;
                    double k = Math.hypot(kx, kz);
                    double g1 = random.nextGaussian();
                    double g2 = random.nextGaussian();
                    if (k <= 1.0e-6 || k <= bandLow[c] || k > bandHigh[c]) {
                        continue;
                    }
                    double w = Math.sqrt(G * k);
                    double theta = Math.atan2(kz, kx) - travelAngle;
                    double sigma = w <= wp ? 0.07 : 0.09;
                    double r = Math.exp(-sq(w - wp) / (2.0 * sigma * sigma * wp * wp));
                    double sw = alpha * G * G / Math.pow(w, 5.0)
                        * Math.exp(-1.25 * Math.pow(wp / w, 4.0)) * Math.pow(GAMMA, r);
                    double narrow = w <= wp ? 6.97 * Math.pow(w / wp, 4.06) : 9.77 * Math.pow(w / wp, -2.2);
                    double spread = 0.94 * spreading(theta, Math.max(narrow, 0.6)) + 0.06 / (2.0 * Math.PI);
                    int i = (y * N + x) * 2;
                    double amp = amplitude(sw * spread, k, dk);
                    sea[c][i] = (float) (g1 * amp);
                    sea[c][i + 1] = (float) (g2 * amp);
                    if (c == 0) {
                        double near = Math.exp(-sq((w - swellPeak) / (0.09 * swellPeak)) * 0.5);
                        double long_ = amplitude(near * spreading(theta - SWELL_TURN, 26.0), k, dk);
                        // Its own random phases, taken from the sea's by a quarter turn.
                        swell[i] = (float) (g2 * long_);
                        swell[i + 1] = (float) (-g1 * long_);
                        swellVariance += 2.0 * (sq(swell[i]) + sq(swell[i + 1]));
                    }
                    if (c < 2) {
                        seaVariance += 2.0 * (sq(sea[c][i]) + sq(sea[c][i + 1]));
                    }
                }
            }
        }
        // Both systems together stand as high as the setting asks.
        double variance = sq(heightBlocks / 4.0);
        double seaScale = seaVariance > 1.0e-12 ? Math.sqrt(variance * (1.0 - SWELL_SHARE) / seaVariance) : 0.0;
        double swellScale = swellVariance > 1.0e-12 ? Math.sqrt(variance * SWELL_SHARE / swellVariance) : 0.0;
        for (int c = 0; c < CASCADES; c++) {
            float[] h0 = sea[c];
            if (c < 2) {
                for (int i = 0; i < h0.length; i++) {
                    h0[i] = (float) (h0[i] * seaScale + (c == 0 ? swell[i] * swellScale : 0.0));
                }
            }
            int base = c * N * N * 4;
            for (int y = 0; y < N; y++) {
                for (int x = 0; x < N; x++) {
                    int i = (y * N + x) * 2;
                    int m = (((N - y) & (N - 1)) * N + ((N - x) & (N - 1))) * 2;
                    int o = base + (y * N + x) * 4;
                    out[o] = h0[i];
                    out[o + 1] = h0[i + 1];
                    out[o + 2] = h0[m];
                    out[o + 3] = -h0[m + 1];
                }
            }
        }
        out[LENGTH - 1] = (float) seaScale;
        return out;
    }

    /** Directional spreading cos^2s(theta / 2), normalised over the circle. */
    private static double spreading(double theta, double s) {
        double c = Math.abs(Math.cos(theta * 0.5));
        // Close to gamma(s + 1)^2 2^(2s-1) / (pi gamma(2s + 1)) from s = 0.5 up.
        double norm = 0.5 * Math.sqrt((s + 0.27) / Math.PI);
        return norm * Math.pow(c, 2.0 * s);
    }

    /** Fourier amplitude of a frequency spectrum's density at one grid wave. */
    private static double amplitude(double density, double k, double dk) {
        // Frequency to wavenumber, polar density to the cartesian grid, and a
        // soft cut below a centimetre where capillary waves take over.
        double s2 = density * 0.5 * Math.sqrt(G / k) / k * Math.exp(-sq(k * 0.01));
        return Math.sqrt(s2 * dk * dk * 0.5);
    }

    private static double clamp(double v, double lo, double hi) {
        return Math.max(lo, Math.min(hi, v));
    }

    private static double sq(double v) {
        return v * v;
    }
}
