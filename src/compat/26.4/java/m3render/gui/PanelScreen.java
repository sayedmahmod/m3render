package m3render.gui;

import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.components.AbstractWidget;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.network.chat.Component;

/** A screen that draws itself and its widgets, in the shape Minecraft 26.4 wants it. */
abstract class PanelScreen extends Screen {
    PanelScreen(Component title) {
        super(title);
    }

    abstract void draw(GuiGraphicsExtractor graphics);

    /** Whether the game may draw its own background behind the panel. */
    abstract boolean background();

    void drawWidget(GuiGraphicsExtractor graphics, AbstractWidget widget) {
        widget.extractRenderState(graphics);
    }

    static void show(AbstractWidget widget, boolean visible) {
        widget.setVisible(visible);
    }

    @Override
    public void extractRenderState(GuiGraphicsExtractor graphics) {
        draw(graphics);
    }

    @Override
    public void extractBackground(GuiGraphicsExtractor graphics) {
        if (background()) {
            super.extractBackground(graphics);
        }
    }
}
