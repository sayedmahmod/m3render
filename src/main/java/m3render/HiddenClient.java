package m3render;

import org.lwjgl.glfw.GLFW;

/**
 * Runs a test client without a window on screen.
 *
 * <p>{@code -Dm3render.hidden=true} (set by {@code launch_client.py --hidden})
 * creates the game window invisible and unfocused and keeps the process out of
 * the Dock, so a lab run never lands on top of what the user is doing. The
 * world still renders into Minecraft's own render target, which is where the
 * lab takes its images and frame times from.
 */
public final class HiddenClient {
    public static final boolean ACTIVE = Boolean.getBoolean("m3render.hidden");

    private HiddenClient() {
    }

    /** Before {@code glfwInit}: without a menu bar GLFW does not become a Dock app. */
    public static void beforeInit() {
        if (ACTIVE) {
            GLFW.glfwInitHint(GLFW.GLFW_COCOA_MENUBAR, GLFW.GLFW_FALSE);
        }
    }

    /** Between {@code glfwDefaultWindowHints} and {@code glfwCreateWindow}. */
    public static void windowHints() {
        if (ACTIVE) {
            GLFW.glfwWindowHint(GLFW.GLFW_VISIBLE, GLFW.GLFW_FALSE);
            GLFW.glfwWindowHint(GLFW.GLFW_FOCUSED, GLFW.GLFW_FALSE);
            GLFW.glfwWindowHint(GLFW.GLFW_FOCUS_ON_SHOW, GLFW.GLFW_FALSE);
        }
    }
}
