package m3render;

import java.util.List;

import org.lwjgl.sdl.SDLHints;


import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.BackupConfirmScreen;
import net.minecraft.client.gui.screens.ConfirmScreen;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.input.MouseButtonEvent;
import net.minecraft.client.input.MouseButtonInfo;

/**
 * Runs a test client without a window on screen.
 *
 * <p>{@code -Dm3render.hidden=true} (set by {@code launch_client.py --hidden})
 * never shows the game window, which Minecraft creates hidden, never catches
 * the mouse and keeps the process out of the Dock, so a lab run never lands on
 * top of what the user is doing. The world still renders into Minecraft's own
 * render target, which is where the lab takes its images and frame times from.
 */
public final class HiddenClient {
    public static final boolean ACTIVE = Boolean.getBoolean("m3render.hidden");

    private HiddenClient() {
    }

    /** Before {@code SDL_Init}: a background app gets no Dock icon and no focus. */
    public static void beforeInit() {
        if (ACTIVE) {
            SDLHints.SDL_SetHint("SDL_MAC_BACKGROUND_APP", "1");
        }
    }

    /** Says yes to the questions about upgrading an older test world; nobody sees them. */
    public static void tick(Minecraft client) {
        if (!ACTIVE) {
            return;
        }
        Screen screen = client.gui.screen();
        int pick = screen instanceof BackupConfirmScreen ? 1 : screen instanceof ConfirmScreen ? 0 : -1;
        if (pick < 0) {
            return;
        }
        List<Button> buttons = screen.children().stream()
            .filter(Button.class::isInstance).map(Button.class::cast).toList();
        if (buttons.size() > pick) {
            Button button = buttons.get(pick);
            System.err.println("m3render: " + screen.getTitle().getString() + " -> " + button.getMessage().getString());
            button.onPress(new MouseButtonEvent(0.0, 0.0, new MouseButtonInfo(0, 0)));
        }
    }
}
