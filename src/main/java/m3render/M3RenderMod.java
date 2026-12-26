package m3render;

import org.joml.Matrix4f;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.blaze3d.pipeline.RenderTarget;
import com.mojang.blaze3d.platform.InputConstants;
import com.mojang.renderpearl.api.commands.RenderPass;

import m3render.gui.M3ShaderOptionsScreen;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keymapping.v1.KeyMappingHelper;
import net.minecraft.client.KeyMapping;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.components.toasts.SystemToast;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.renderer.LevelTargetBundle;
import net.minecraft.network.chat.Component;

public class M3RenderMod implements ClientModInitializer {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private static final PostPipeline PIPELINE = new PostPipeline();
    private KeyMapping toggleKey;
    private KeyMapping menuKey;
    private KeyMapping dumpKey;
    private KeyMapping surfKey;
    private boolean unboundIris;
    private boolean toldFailure;

    @Override
    public void onInitializeClient() {
        M3Settings.load();
        BlockRelief.register();
        LightningFx.register();
        toggleKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
            "key.m3render.toggle",
            InputConstants.KEY_G,
            KeyMapping.Category.MISC
        ));
        menuKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
            "key.m3render.menu",
            InputConstants.KEY_O,
            KeyMapping.Category.MISC
        ));
        dumpKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
            "key.m3render.dump",
            InputConstants.KEY_F8,
            KeyMapping.Category.MISC
        ));
        surfKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
            "key.m3render.surf",
            InputConstants.KEY_K,
            KeyMapping.Category.MISC
        ));
        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            HiddenClient.tick(client);
            tellFailure(client);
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
                    client.player.sendOverlayMessage(
                        Component.literal("Surf is off (O > Surf)"));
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
            Screen screen = client.gui.screen();
            if (isIrisShaderScreen(screen)) {
                openMenu = true;
                screen = null;
            }
            if (openMenu) {
                if (client.gui.screen() instanceof M3ShaderOptionsScreen options) {
                    // O behaves as a real toggle, so the grading bay never
                    // traps the player in a mouse-only close flow.
                    options.onClose();
                } else {
                    client.gui.setScreen(new M3ShaderOptionsScreen(screen));
                }
            }
        });
        LOGGER.info("M3 Render ready  O shader menu  G toggle  F8 debug dump  K surf set");
    }

    /** Without this the game would just look like vanilla, with the reason only in the log. */
    private void tellFailure(Minecraft client) {
        if (toldFailure || client.level == null || MetalBackend.failure() == null) {
            return;
        }
        toldFailure = true;
        SystemToast.add(client.gui.toastManager(), new SystemToast.SystemToastId(15000L),
            Component.literal("M3 Render is off"), Component.literal(MetalBackend.failure()));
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

    /** Whether the Metal pass lights the world; until then the game must look like vanilla. */
    public static boolean active() {
        return M3Settings.enabled && PIPELINE.ready() && !PostPipeline.irisShadersOn();
    }

    /** Right after the world is drawn, with the projection it was drawn with. */
    public static void apply(Minecraft client, Matrix4f projection) {
        DebugDump.poll(client);
        boolean lit = active();
        if (lit) {
            PIPELINE.apply(client, projection);
            return;
        }
        if (M3Settings.enabled && !PostPipeline.irisShadersOn()) {
            // Starts with the next frame: this one was drawn with vanilla's light.
            PIPELINE.init();
            if (PIPELINE.ready()) {
                return;
            }
        }
        // No Metal pass (vanilla or an Iris pack). The lab still gets the plain
        // final frame and its frame rate, for comparisons.
        if (DebugDump.consume()) {
            DebugDump.requestFinal(DebugDump.format(
                "renderer", PostPipeline.irisShadersOn() ? "iris" : "vanilla",
                "fps", client.getFps()));
        }
    }

    /** Keeps the frame before the translucent layer; no render pass may be open. */
    public static void captureOpaque() {
        if (active()) {
            PIPELINE.captureOpaque(Minecraft.getInstance());
        }
    }

    /**
     * Ends the main pass, keeps the frame and opens a pass that goes on from
     * there. Null when the main pass stays open.
     */
    public static RenderPass splitForWater(RenderPass main, LevelTargetBundle targets) {
        if (!active()) {
            return null;
        }
        main.close();
        captureOpaque();
        RenderTarget target = targets.main.get();
        RenderPass pass = Compat.drawOnto("Main translucent", target.getColorTextureView(), target.getDepthTextureView());
        Compat.bindWorldUniforms(pass, targets);
        return pass;
    }
}
