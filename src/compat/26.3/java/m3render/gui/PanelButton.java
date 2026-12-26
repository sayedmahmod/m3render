package m3render.gui;

import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.components.AbstractButton;
import net.minecraft.network.chat.Component;

/** A button that draws itself, in the shape Minecraft 26.3 wants it. */
abstract class PanelButton extends AbstractButton {
    PanelButton(int x, int y, int width, int height, Component message) {
        super(x, y, width, height, message);
    }

    abstract void draw(GuiGraphicsExtractor graphics);

    @Override
    protected void extractContents(GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        draw(graphics);
    }
}
