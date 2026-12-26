package m3render;

/**
 * Inherent optical properties of the water types, reduced from a spectrum to
 * red, green and blue.
 *
 * <p>Absorption follows the model of the Three.js Water Pro demo: pure water
 * (Pope and Fry) plus algae with chlorophyll peaks at 440 and 675 nm, dissolved
 * dye (CDOM) falling off exponentially from blue, and suspended sediment:
 *
 * <pre>
 * a(l) = a_w(l) + A [0.24 G(l;440,28) + 0.15 G(l;675,22) + 0.018]
 *               + B exp(-0.014 (l - 440)) + S 0.195 exp(-0.011 (l - 440))
 * </pre>
 *
 * Scattering is pure water (Morel, l^-4.32) plus particles (l^-1). The shader
 * uses absorption and scattering for Beer-Lambert extinction and the
 * backscatter for the colour of deep water, R = 0.33 bb / (a + bb).
 *
 * <p>The eight profiles run from clear tropical sea (Jerlov oceanic I) to a
 * muddy mangrove (coastal 9C). {@link WaterMap} picks one per water column
 * from the body's size and its biome.
 */
public final class WaterOptics {
    public static final int TYPES = 8;
    /** Per type: absorption rgb, backscatter rgb, scattering rgb. */
    public static final int FLOATS_PER_TYPE = 9;

    public static final int CLEAR = 0;
    public static final int OCEAN = 1;
    public static final int COLD_OCEAN = 2;
    public static final int LAKE = 3;
    public static final int RIVER = 4;
    public static final int POND = 5;
    public static final int SWAMP = 6;
    public static final int MANGROVE = 7;

    /** Algae, dye and sediment concentration per type, in the model's units. */
    private static final float[][] CONCENTRATIONS = {
        {0.00F, 0.00F, 0.03F},  // clear: warm ocean, fountains, wells
        {0.05F, 0.03F, 0.15F},  // open ocean
        {0.20F, 0.05F, 0.25F},  // cold, plankton rich ocean
        {0.15F, 0.08F, 0.25F},  // lake
        {0.15F, 0.12F, 1.10F},  // river, silty
        {0.55F, 0.22F, 0.50F},  // pond, green
        {1.10F, 1.20F, 1.00F},  // swamp, tea coloured
        {0.60F, 0.70F, 2.60F},  // mangrove, muddy
    };

    /** Pure water absorption, 400 to 700 nm in 10 nm steps, per metre. */
    private static final float[] PURE_WATER = {
        0.00663F, 0.00473F, 0.00454F, 0.00495F, 0.00635F, 0.00922F, 0.00979F, 0.01060F,
        0.01270F, 0.01500F, 0.02040F, 0.03250F, 0.04090F, 0.04340F, 0.04740F, 0.05650F,
        0.06190F, 0.06950F, 0.08960F, 0.13510F, 0.22240F, 0.26440F, 0.27550F, 0.29160F,
        0.31080F, 0.34000F, 0.41000F, 0.43900F, 0.46500F, 0.51600F, 0.62400F
    };

    private static final float[] TABLE = build();

    private WaterOptics() {
    }

    /** The whole table, {@link #TYPES} x {@link #FLOATS_PER_TYPE} floats. */
    public static float[] table() {
        return TABLE;
    }

    private static float[] build() {
        float[] out = new float[TYPES * FLOATS_PER_TYPE];
        // Channel sensitivities, roughly the sRGB primaries' dominant bands.
        float[] centre = {605.0F, 545.0F, 460.0F};
        float[] width = {32.0F, 30.0F, 24.0F};
        for (int t = 0; t < TYPES; t++) {
            float algae = CONCENTRATIONS[t][0];
            float dye = CONCENTRATIONS[t][1];
            float silt = CONCENTRATIONS[t][2];
            for (int ch = 0; ch < 3; ch++) {
                double sumW = 0.0;
                double sumA = 0.0;
                double sumBb = 0.0;
                double sumB = 0.0;
                for (int i = 0; i < PURE_WATER.length; i++) {
                    double l = 400.0 + i * 10.0;
                    double w = Math.exp(-0.5 * sq((l - centre[ch]) / width[ch]));
                    double a = PURE_WATER[i]
                        + algae * (0.24 * gauss(l, 440.0, 28.0) + 0.15 * gauss(l, 675.0, 22.0) + 0.018)
                        + dye * Math.exp(-0.014 * (l - 440.0))
                        + silt * 0.195 * Math.exp(-0.011 * (l - 440.0));
                    double bw = 0.0058 * Math.pow(400.0 / l, 4.32);
                    double bp = (0.30 * silt + 0.12 * algae) * (550.0 / l);
                    sumW += w;
                    sumA += w * a;
                    sumB += w * (bw + bp);
                    sumBb += w * (0.5 * bw + 0.019 * bp);
                }
                out[t * FLOATS_PER_TYPE + ch] = (float) (sumA / sumW);
                out[t * FLOATS_PER_TYPE + 3 + ch] = (float) (sumBb / sumW);
                out[t * FLOATS_PER_TYPE + 6 + ch] = (float) (sumB / sumW);
            }
        }
        return out;
    }

    /**
     * The colour deep water of a type shows under daylight, as sRGB 0..1, for
     * the menu swatch. Uses R = 0.33 bb / (a + bb) like the shader, scaled
     * from real water's few percent up to screen brightness.
     */
    public static float[] displayColour(int type) {
        int o = Math.max(0, Math.min(TYPES - 1, type)) * FLOATS_PER_TYPE;
        float[] out = new float[3];
        for (int ch = 0; ch < 3; ch++) {
            float a = TABLE[o + ch];
            float bb = TABLE[o + 3 + ch];
            float r = 0.33F * bb / Math.max(a + bb, 1.0e-4F) * 20.0F;
            out[ch] = (float) Math.pow(Math.min(1.0F, r), 1.0 / 2.2);
        }
        return out;
    }

    private static double gauss(double l, double mu, double s) {
        return Math.exp(-0.5 * sq((l - mu) / s));
    }

    private static double sq(double v) {
        return v * v;
    }
}
