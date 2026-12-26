package m3bench;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Pseudo;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

/**
 * Benchmark only. macOS hands swapchain images back at the refresh rate of the
 * display, even with VSync off, so nothing measures faster than 120 fps on a
 * 120 Hz screen. A hidden client shows nothing anyway: with
 * {@code -Dm3render.hidden=true} the finished frame is not sent to the window.
 * Everything before that point runs as in the game.
 */
@Pseudo
@Mixin(targets = "com.mojang.renderpearl.backend.vulkan.VulkanGpuSurface")
public class UncappedSurfaceMixin {
    private static final boolean SKIP = Boolean.getBoolean("m3render.hidden");

    @Inject(method = {"acquireNextTexture", "blitFromTexture", "present"}, at = @At("HEAD"), cancellable = true)
    private void m3bench$skip(CallbackInfo info) {
        if (SKIP) {
            info.cancel();
        }
    }
}
