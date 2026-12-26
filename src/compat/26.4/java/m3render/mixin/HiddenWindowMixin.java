package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.mojang.blaze3d.platform.Window;

import m3render.HiddenClient;

/** Test clients only, see {@link HiddenClient}. The game creates its window hidden and shows it later. */
@Mixin(Window.class)
public class HiddenWindowMixin {
    @Inject(method = "show", at = @At("HEAD"), cancellable = true)
    private void m3render$stayHidden(CallbackInfo info) {
        if (HiddenClient.ACTIVE) {
            info.cancel();
        }
    }
}
