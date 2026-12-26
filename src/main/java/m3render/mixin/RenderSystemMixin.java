package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.mojang.blaze3d.systems.RenderSystem;

import m3render.HiddenClient;

/** Test clients only, see {@link HiddenClient}. */
@Mixin(RenderSystem.class)
public class RenderSystemMixin {
    @Inject(method = "initBackendSystem", at = @At(value = "INVOKE", target = "Lorg/lwjgl/sdl/SDLInit;SDL_Init(I)Z"))
    private static void m3render$hiddenApp(CallbackInfoReturnable<?> info) {
        HiddenClient.beforeInit();
    }
}
