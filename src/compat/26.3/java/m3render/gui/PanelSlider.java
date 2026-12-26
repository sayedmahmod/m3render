package m3render.gui;

import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.components.AbstractSliderButton;
import net.minecraft.network.chat.Component;

/** A slider that draws itself, in the shape Minecraft 26.3 wants it. */
abstract class PanelSlider extends AbstractSliderButton {
    PanelSlider(int x, int y, int width, int height, Component message, double value) {
        super(x, y, width, height, message, value);
    }

    abstract void draw(GuiGraphicsExtractor graphics);

    @Override
    public void extractWidgetRenderState(GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        draw(graphics);
    }
}
