package m3render.gui;

import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.components.AbstractWidget;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.network.chat.Component;

/** A screen that draws itself and its widgets, in the shape Minecraft 26.3 wants it. */
abstract class PanelScreen extends Screen {
    private int mouseX;
    private int mouseY;
    private float delta;

    PanelScreen(Component title) {
        super(title);
    }

    abstract void draw(GuiGraphicsExtractor graphics);

    /** Whether the game may draw its own background behind the panel. */
    abstract boolean background();

    void drawWidget(GuiGraphicsExtractor graphics, AbstractWidget widget) {
        widget.extractRenderState(graphics, mouseX, mouseY, delta);
    }

    static void show(AbstractWidget widget, boolean visible) {
        widget.visible = visible;
    }

    @Override
    public void extractRenderState(GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        this.mouseX = mouseX;
        this.mouseY = mouseY;
        this.delta = delta;
        draw(graphics);
    }

    @Override
    public void extractBackground(GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        if (background()) {
            super.extractBackground(graphics, mouseX, mouseY, delta);
        }
    }
}
