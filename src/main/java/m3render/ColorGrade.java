package m3render;

/**
 * Colour looks for the final grade (Grade tab). A look is a set of grading
 * values that {@code gradeColour} in Shaders.metal applies to the finished
 * frame: white balance, tone, colour and split toning.
 *
 * <p>The built-in looks are fixed here. Custom holds its own values in
 * {@link M3Settings#gradeCustom}; moving any slider in the menu copies the
 * current look into Custom first, so a look is always a starting point.
 */
public final class ColorGrade {
    public static final String[] LOOKS = {
        "Natural", "Golden Hour", "Cinematic", "Nordic", "Resident Evil", "Cyberpunk", "Custom"
    };
    public static final int NATURAL = 0;
    public static final int CUSTOM = LOOKS.length - 1;

    public static final int TEMP = 0;
    public static final int TINT = 1;
    public static final int SAT = 2;
    public static final int VIBRANCE = 3;
    public static final int CONTRAST = 4;
    public static final int MID = 5;
    public static final int BLACK = 6;
    public static final int HIGH = 7;
    public static final int SHADOW_HUE = 8;
    public static final int SHADOW_AMT = 9;
    public static final int LIGHT_HUE = 10;
    public static final int LIGHT_AMT = 11;
    public static final int COUNT = 12;

    /** Config keys of the Custom values, in the order above. */
    public static final String[] KEYS = {
        "gradeTemp", "gradeTint", "gradeSat", "gradeVibrance", "gradeContrast", "gradeMid",
        "gradeBlack", "gradeHigh", "gradeShadowHue", "gradeShadowTint", "gradeLightHue", "gradeLightTint"
    };
    /** Slider ranges, in the order above. */
    public static final float[] MIN = {-1.0F, -1.0F, 0.0F, -1.0F, 0.6F, -1.0F, -0.10F, -1.0F, 0.0F, 0.0F, 0.0F, 0.0F};
    public static final float[] MAX = {1.0F, 1.0F, 2.0F, 1.0F, 1.6F, 1.0F, 0.10F, 1.0F, 360.0F, 0.20F, 360.0F, 0.20F};

    // temp, tint, saturation, vibrance, contrast, mid tones, blacks,
    // highlights, shadow hue, shadow tint, light hue, light tint
    private static final float[][] LOOK_VALUES = {
        // Natural: warm daylight, colour back in the grass and the wood,
        // light contrast. Not dark, not neon.
        {0.12F, 0.0F, 1.12F, 0.25F, 1.10F, 0.04F, 0.0F, 0.05F, 215.0F, 0.020F, 40.0F, 0.035F},
        // Golden Hour: late sun all day, honey light, soft blue shade.
        {0.38F, 0.05F, 1.10F, 0.20F, 1.06F, 0.06F, 0.010F, 0.0F, 225.0F, 0.030F, 35.0F, 0.080F},
        // Cinematic: teal shade against orange light, film blacks, soft top end.
        {0.06F, 0.0F, 1.02F, 0.12F, 1.18F, 0.0F, 0.015F, -0.15F, 195.0F, 0.090F, 30.0F, 0.070F},
        // Nordic: cool, airy, low colour, lifted shade.
        {-0.22F, 0.0F, 0.92F, 0.10F, 0.96F, 0.08F, 0.020F, 0.0F, 210.0F, 0.050F, 50.0F, 0.020F},
        // Resident Evil: drained colour, green-cyan shade, sickly yellow light,
        // hard contrast and deep blacks.
        {-0.12F, -0.18F, 0.70F, -0.10F, 1.25F, -0.06F, -0.020F, -0.10F, 165.0F, 0.070F, 60.0F, 0.045F},
        // Cyberpunk: neon. Cyan shade, magenta light, strong colour and contrast.
        {-0.06F, 0.28F, 1.25F, 0.30F, 1.22F, 0.0F, 0.0F, 0.10F, 190.0F, 0.110F, 315.0F, 0.090F},
    };

    private ColorGrade() {
    }

    /** A fresh copy of a built-in look's values; Custom and unknown give Natural. */
    public static float[] defaults(int look) {
        int i = look >= 0 && look < LOOK_VALUES.length ? look : NATURAL;
        return LOOK_VALUES[i].clone();
    }

    /** The values the grade uses now: the picked look, or Custom's own. */
    public static float[] current() {
        return M3Settings.gradeLook == CUSTOM ? M3Settings.gradeCustom.clone() : defaults(M3Settings.gradeLook);
    }

    public static int lookIndex(String name) {
        for (int i = 0; i < LOOKS.length; i++) {
            if (LOOKS[i].equalsIgnoreCase(name)) {
                return i;
            }
        }
        return NATURAL;
    }

    /** Writes the 16 shader values from {@code at}: see Uniforms.gradeTemp. */
    public static void write(float[] params, int at) {
        float[] v = current();
        for (int i = 0; i < 8; i++) {
            params[at + i] = v[i];
        }
        float[] shade = tint(v[SHADOW_HUE], v[SHADOW_AMT]);
        float[] light = tint(v[LIGHT_HUE], v[LIGHT_AMT]);
        System.arraycopy(shade, 0, params, at + 8, 3);
        System.arraycopy(light, 0, params, at + 11, 3);
        params[at + 14] = M3Settings.gradeAmount;
        params[at + 15] = 0.0F;
    }

    /**
     * A colour offset of the given hue with no luminance of its own, scaled so
     * its strongest channel moves by {@code amount}.
     */
    static float[] tint(float hueDeg, float amount) {
        float[] rgb = hueColour(hueDeg);
        float luma = 0.2126F * rgb[0] + 0.7152F * rgb[1] + 0.0722F * rgb[2];
        float peak = 0.0F;
        for (int i = 0; i < 3; i++) {
            rgb[i] -= luma;
            peak = Math.max(peak, Math.abs(rgb[i]));
        }
        float scale = peak > 1.0e-4F ? amount / peak : 0.0F;
        for (int i = 0; i < 3; i++) {
            rgb[i] *= scale;
        }
        return rgb;
    }

    /** Fully saturated colour of a hue in degrees (HSV with S = V = 1). */
    public static float[] hueColour(float hueDeg) {
        float h = ((hueDeg % 360.0F) + 360.0F) % 360.0F / 60.0F;
        float x = 1.0F - Math.abs(h % 2.0F - 1.0F);
        return switch ((int) h) {
            case 0 -> new float[] {1.0F, x, 0.0F};
            case 1 -> new float[] {x, 1.0F, 0.0F};
            case 2 -> new float[] {0.0F, 1.0F, x};
            case 3 -> new float[] {0.0F, x, 1.0F};
            case 4 -> new float[] {x, 0.0F, 1.0F};
            default -> new float[] {1.0F, 0.0F, x};
        };
    }
}
