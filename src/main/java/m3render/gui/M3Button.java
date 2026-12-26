package m3render.gui;

import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.components.AbstractButton;
import net.minecraft.client.gui.narration.NarrationElementOutput;
import net.minecraft.network.chat.Component;

/**
 * Flat panel button. Optionally drawn as selected, and optionally as a tab: no
 * box, readable text, and an accent bar under the open one.
 */
public final class M3Button extends AbstractButton {
    private final Runnable action;
    private boolean selected;
    private boolean tab;
    private int accent = 0xFF3C6E8F;

    public M3Button(int x, int y, int width, int height, String label, Runnable action) {
        super(x, y, width, height, Component.literal(label));
        this.action = action;
    }

    public M3Button selected(boolean value) {
        this.selected = value;
        return this;
    }

    public M3Button tab() {
        this.tab = true;
        return this;
    }

    public M3Button accent(int argb) {
        this.accent = argb;
        return this;
    }

    @Override
    public void onPress() {
        action.run();
    }

    @Override
    protected void renderWidget(GuiGraphics graphics, int mouseX, int mouseY, float delta) {
        int x = getX();
        int y = getY();
        int w = getWidth();
        int h = getHeight();
        var font = net.minecraft.client.Minecraft.getInstance().font;
        String text = getMessage().getString();
        int textY = y + (h - font.lineHeight) / 2 + 1;
        if (tab) {
            boolean hot = isHovered() && active;
            if (selected || hot) {
                graphics.fill(x, y, x + w, y + h, selected ? 0xFF223544 : 0xFF1E2226);
            }
            graphics.fill(x, y + h - 1, x + w, y + h, 0xFF2E3338);
            if (selected) {
                graphics.fill(x, y + h - 2, x + w, y + h, 0xFF6FA8C8);
            }
            int color = selected || hot ? 0xFFFFFFFF : 0xFFB4BCC4;
            graphics.drawString(font, text, x + (w - font.width(text)) / 2, textY - 1, color, true);
            return;
        }
        int base = selected ? accent : (isHovered() && active ? 0xFF2C3238 : 0xFF1A1D21);
        graphics.fill(x, y, x + w, y + h, base);
        graphics.fill(x, y, x + w, y + 1, 0xFF2E3338);
        graphics.fill(x, y + h - 1, x + w, y + h, 0xFF2E3338);
        graphics.fill(x, y, x + 1, y + h, 0xFF2E3338);
        graphics.fill(x + w - 1, y, x + w, y + h, 0xFF2E3338);
        int color = active ? (selected ? 0xFFFFFFFF : 0xFFCFD5DB) : 0xFF6A7076;
        graphics.drawString(font, text, x + (w - font.width(text)) / 2, textY, color, false);
    }

    @Override
    protected void updateWidgetNarration(NarrationElementOutput output) {
        defaultButtonNarrationText(output);
    }
}
