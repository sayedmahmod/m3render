package m3render.gui;

import java.util.Locale;
import java.util.function.DoubleConsumer;

import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.components.AbstractSliderButton;
import net.minecraft.network.chat.Component;

/**
 * A flat slider that reads as one row of a grading panel: label on the left,
 * value on the right, a filled bar behind both. Vanilla's slider draws a raised
 * button with a separate handle, which at panel width looks like a control
 * strip rather than a scale.
 */
public final class M3Slider extends AbstractSliderButton {
    private static final int TRACK = 0xFF1A1D21;
    private static final int FILL = 0xFF3C6E8F;
    private static final int FILL_HOVER = 0xFF4E8CB4;
    private static final int BORDER = 0xFF2E3338;

    private final String label;
    private final double min;
    private final double max;
    private final DoubleConsumer apply;
    private String[] names;

    public M3Slider(int x, int y, int width, int height, String label, double min, double max, double current, DoubleConsumer apply) {
        super(x, y, width, height, Component.empty(), (current - min) / (max - min));
        this.label = label;
        this.min = min;
        this.max = max;
        this.apply = apply;
        updateMessage();
    }

    /** Shows one of these names instead of the number; the value is the index. */
    public M3Slider names(String[] value) {
        this.names = value;
        return this;
    }

    /** Re-reads the backing value, for when a preset changed it underneath. */
    public void sync(double current) {
        this.value = (current - min) / (max - min);
        updateMessage();
    }

    @Override
    protected void updateMessage() {
        setMessage(Component.literal(label));
    }

    @Override
    protected void applyValue() {
        apply.accept(actual());
    }

    @Override
    public void renderWidget(GuiGraphics graphics, int mouseX, int mouseY, float delta) {
        int x = getX();
        int y = getY();
        int w = getWidth();
        int h = getHeight();
        graphics.fill(x, y, x + w, y + h, TRACK);
        int filled = (int) Math.round(value * (w - 2));
        graphics.fill(x + 1, y + 1, x + 1 + filled, y + h - 1, isHovered() ? FILL_HOVER : FILL);
        graphics.fill(x, y, x + w, y + 1, BORDER);
        graphics.fill(x, y + h - 1, x + w, y + h, BORDER);
        graphics.fill(x, y, x + 1, y + h, BORDER);
        graphics.fill(x + w - 1, y, x + w, y + h, BORDER);
        var font = net.minecraft.client.Minecraft.getInstance().font;
        int textY = y + (h - font.lineHeight) / 2 + 1;
        graphics.drawString(font, label, x + 5, textY, 0xFFE8EAEC, false);
        String value = names != null
            ? names[Math.max(0, Math.min(names.length - 1, (int) Math.round(actual())))]
            : String.format(Locale.ROOT, "%.2f", actual());
        graphics.drawString(font, value, x + w - 5 - font.width(value), textY, 0xFFB6BDC4, false);
    }

    /** The value the slider currently represents, in its own units. */
    public double actual() {
        return min + value * (max - min);
    }
}
