package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.ModifyArg;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.mojang.blaze3d.platform.Window;

import m3render.HiddenClient;

/** Test clients only, see {@link HiddenClient}. */
@Mixin(Window.class)
public class WindowMixin {
    @Shadow
    private int windowedWidth;
    @Shadow
    private int windowedHeight;
    @Shadow
    private int framebufferWidth;
    @Shadow
    private int framebufferHeight;

    /**
     * Rides on Minecraft's first own window hint: it sits right after the
     * defaults are set, and an argument hook does not clash with the
     * redirects Sodium and Iris put on the window creation itself.
     */
    @ModifyArg(
        method = "<init>",
        at = @At(value = "INVOKE", target = "Lorg/lwjgl/glfw/GLFW;glfwWindowHint(II)V", ordinal = 0, remap = false),
        index = 1,
        require = 0
    )
    private int m3render$hiddenWindow(int value) {
        HiddenClient.windowHints();
        return value;
    }

    /**
     * macOS never makes a window larger than the screen, but nobody sees this
     * one: the picture keeps the size that was asked for, 4K for photos.
     */
    @Inject(method = "refreshFramebufferSize", at = @At("RETURN"))
    private void m3render$fullSize(CallbackInfo info) {
        if (HiddenClient.ACTIVE) {
            this.framebufferWidth = this.windowedWidth;
            this.framebufferHeight = this.windowedHeight;
        }
    }

    @Inject(method = "onFramebufferResize", at = @At("HEAD"), cancellable = true)
    private void m3render$keepSize(long window, int width, int height, CallbackInfo info) {
        if (HiddenClient.ACTIVE) {
            info.cancel();
        }
    }
}
