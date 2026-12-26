package m3render.mixin;

import org.lwjgl.sdl.SDLVideo;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.ModifyArg;

import com.mojang.renderpearl.backend.opengl.GlBackend;
import com.mojang.renderpearl.backend.vulkan.VulkanBackend;

import m3render.HiddenClient;

/** Test clients only, see {@link HiddenClient}. This version creates its window visible. */
@Mixin({VulkanBackend.class, GlBackend.class})
public class HiddenWindowMixin {
    @ModifyArg(method = "createWindow", index = 3,
        at = @At(value = "INVOKE", target = "Lorg/lwjgl/sdl/SDLVideo;SDL_CreateWindow(Ljava/lang/CharSequence;IIJ)J"))
    private long m3render$stayHidden(long flags) {
        return HiddenClient.ACTIVE ? flags | SDLVideo.SDL_WINDOW_HIDDEN : flags;
    }
}
