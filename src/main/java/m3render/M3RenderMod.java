package m3render;

import org.lwjgl.glfw.GLFW;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.blaze3d.platform.InputConstants;

import m3render.gui.M3ShaderOptionsScreen;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.minecraft.client.KeyMapping;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.Screen;

public class M3RenderMod implements ClientModInitializer {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static final PostPipeline PIPELINE = new PostPipeline();
    private KeyMapping toggleKey;
    private KeyMapping menuKey;
    private KeyMapping dumpKey;
    private KeyMapping surfKey;
    private boolean unboundIris;

    @Override
    public void onInitializeClient() {
        M3Settings.load();
        BlockRelief.register();
        LightningFx.register();
        toggleKey = KeyBindingHelper.registerKeyBinding(new KeyMapping(
            "key.m3render.toggle",
            GLFW.GLFW_KEY_G,
            KeyMapping.CATEGORY_MISC
        ));
        menuKey = KeyBindingHelper.registerKeyBinding(new KeyMapping(
            "key.m3render.menu",
            GLFW.GLFW_KEY_O,
            KeyMapping.CATEGORY_MISC
        ));
        dumpKey = KeyBindingHelper.registerKeyBinding(new KeyMapping(
            "key.m3render.dump",
            GLFW.GLFW_KEY_F8,
            KeyMapping.CATEGORY_MISC
        ));
        surfKey = KeyBindingHelper.registerKeyBinding(new KeyMapping(
            "key.m3render.surf",
            GLFW.GLFW_KEY_K,
            KeyMapping.CATEGORY_MISC
        ));
        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            if (!unboundIris && client.options != null) {
                unboundIris = true;
                unbindIrisShaderMenu(client);
            }
            if (dumpKey.consumeClick()) {
                DebugDump.request();
                LOGGER.info("debug dump requested");
            }
            if (surfKey.consumeClick() && client.level != null) {
                if (M3Settings.surf) {
                    Surf.trigger(client.level.getGameTime());
                    LOGGER.info("surf set sent in");
                } else if (client.player != null) {
                    client.player.displayClientMessage(
                        net.minecraft.network.chat.Component.literal("Surf is off (O > Surf)"), true);
                }
            }
            DebugScene.tick(client);
            BlockRelief.tick(client);
            DebugDump.poll(client);
            if (toggleKey.consumeClick()) {
                M3Settings.setEnabled(!M3Settings.enabled);
                M3Settings.save();
                LOGGER.info("m3render {}", M3Settings.enabled ? "on" : "off");
            }
            boolean openMenu = menuKey.consumeClick();
            Screen screen = client.screen;
            if (isIrisShaderScreen(screen)) {
                openMenu = true;
                screen = null;
            }
            if (openMenu) {
                if (client.screen instanceof M3ShaderOptionsScreen options) {
                    // O behaves as a real toggle, so the grading bay never
                    // traps the player in a mouse-only close flow.
                    options.onClose();
                } else {
                    client.setScreen(new M3ShaderOptionsScreen(screen));
                }
            }
        });
        LOGGER.info("M3 Render ready  O shader menu  G toggle  F8 debug dump  K surf set");
    }

    private static void unbindIrisShaderMenu(Minecraft client) {
        boolean changed = false;
        for (KeyMapping mapping : client.options.keyMappings) {
            String name = mapping.getName();
            if ("key.iris.keybind.shaderPackSelection".equals(name) || "iris.keybind.shaderPackSelection".equals(name)) {
                mapping.setKey(InputConstants.UNKNOWN);
                changed = true;
            }
        }
        if (changed) {
            KeyMapping.resetMapping();
            client.options.save();
            LOGGER.info("unbound Iris shader pack key");
        }
    }

    private static boolean isIrisShaderScreen(Screen screen) {
        if (screen == null) {
            return false;
        }
        return screen.getClass().getName().startsWith("net.irisshaders.iris.gui.screen.");
    }

    public static void apply(Minecraft client) {
        if (!M3Settings.enabled || PostPipeline.irisShadersOn()) {
            // No Metal pass this frame (vanilla or an Iris pack). The lab still
            // gets the plain final frame and its frame rate, for comparisons.
            DebugDump.poll(client);
            if (DebugDump.consume()) {
                DebugDump.requestFinal(DebugDump.format(
                    "renderer", PostPipeline.irisShadersOn() ? "iris" : "vanilla",
                    "fps", client.getFps()));
            }
            return;
        }
        DebugDump.poll(client);
        PIPELINE.init();
        PIPELINE.apply(client);
    }

    public static void captureOpaque(Minecraft client) {
        if (!M3Settings.enabled) {
            return;
        }
        PIPELINE.captureOpaque(client);
    }
}
