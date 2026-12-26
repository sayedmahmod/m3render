package m3render;

/** Lines of light for the coming frame: channels of lightning and sparks (GlowLine in Shaders.metal). */
public final class GlowLines {
    private static final int FLOATS = 12;
    private static final int MOST = 4096;
    private float[] data = new float[256 * FLOATS];
    private int count;

    public void clear() {
        count = 0;
    }

    public int count() {
        return count;
    }

    public float[] data() {
        return data;
    }

    public void add(double ax, double ay, double az, float ar, double bx, double by, double bz, float br,
                    float red, float green, float blue, float bolt) {
        if (count >= MOST) {
            return;
        }
        int at = count++ * FLOATS;
        if (at + FLOATS > data.length) {
            data = java.util.Arrays.copyOf(data, data.length * 2);
        }
        data[at] = (float) ax;
        data[at + 1] = (float) ay;
        data[at + 2] = (float) az;
        data[at + 3] = ar;
        data[at + 4] = (float) bx;
        data[at + 5] = (float) by;
        data[at + 6] = (float) bz;
        data[at + 7] = br;
        data[at + 8] = red;
        data[at + 9] = green;
        data[at + 10] = blue;
        data[at + 11] = bolt;
    }
}
