package m3render.gui;

import java.util.function.Consumer;

import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.components.AbstractButton;
import net.minecraft.client.gui.narration.NarrationElementOutput;
import net.minecraft.network.chat.Component;

/** On/off row styled like {@link M3Slider}, so a panel column stays uniform. */
public final class M3Toggle extends AbstractButton {
    private static final int TRACK = 0xFF1A1D21;
    private static final int BORDER = 0xFF2E3338;
    private static final int ON = 0xFF3C6E8F;
    private static final int ON_HOVER = 0xFF4E8CB4;

    private final String label;
    private final Consumer<Boolean> apply;
    private boolean state;

    public M3Toggle(int x, int y, int width, int height, String label, boolean state, Consumer<Boolean> apply) {
        super(x, y, width, height, Component.literal(label));
        this.label = label;
        this.state = state;
        this.apply = apply;
    }

    @Override
    public void onPress() {
        state = !state;
        apply.accept(state);
    }

    public void sync(boolean value) {
        state = value;
    }

    @Override
    protected void renderWidget(GuiGraphics graphics, int mouseX, int mouseY, float delta) {
        int x = getX();
        int y = getY();
        int w = getWidth();
        int h = getHeight();
        graphics.fill(x, y, x + w, y + h, TRACK);
        graphics.fill(x, y, x + w, y + 1, BORDER);
        graphics.fill(x, y + h - 1, x + w, y + h, BORDER);
        graphics.fill(x, y, x + 1, y + h, BORDER);
        graphics.fill(x + w - 1, y, x + w, y + h, BORDER);
        var font = net.minecraft.client.Minecraft.getInstance().font;
        int textY = y + (h - font.lineHeight) / 2 + 1;
        graphics.drawString(font, label, x + 5, textY, 0xFFE8EAEC, false);
        // A small pill on the right rather than the word "ON": at a glance the
        // column of pills reads as the current state of the whole tab.
        int pillW = 22;
        int px = x + w - 5 - pillW;
        int py = y + 4;
        int ph = h - 8;
        graphics.fill(px, py, px + pillW, py + ph, state ? (isHovered() ? ON_HOVER : ON) : 0xFF33383D);
        int knob = state ? px + pillW - ph : px;
        graphics.fill(knob, py, knob + ph, py + ph, 0xFFE8EAEC);
    }

    @Override
    protected void updateWidgetNarration(NarrationElementOutput output) {
        defaultButtonNarrationText(output);
    }
}
