package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.mojang.renderpearl.api.device.GpuBackend;

import net.minecraft.client.PreferredGraphicsApi;

/**
 * "Default" means OpenGL first in 26.3 and Vulkan first in 26.4. The mod needs
 * Vulkan, so on a Mac it is Vulkan first in both. A player's own choice stays.
 */
@Mixin(PreferredGraphicsApi.class)
public class PreferredGraphicsApiMixin {
    @Inject(method = "getBackendsToTry", at = @At("HEAD"), cancellable = true)
    private void m3render$vulkanFirst(CallbackInfoReturnable<GpuBackend[]> info) {
        if ((Object) this == PreferredGraphicsApi.DEFAULT && System.getProperty("os.name", "").startsWith("Mac")) {
            info.setReturnValue(PreferredGraphicsApi.VULKAN.getBackendsToTry());
        }
    }
}
