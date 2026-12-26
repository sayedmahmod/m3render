package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import m3render.HiddenClient;
import net.minecraft.client.MouseHandler;

/** Test clients only, see {@link HiddenClient}. */
@Mixin(MouseHandler.class)
public class MouseHandlerMixin {
    @Inject(method = "grabMouse", at = @At("HEAD"), cancellable = true)
    private void m3render$leaveTheMouse(CallbackInfo info) {
        if (HiddenClient.ACTIVE) {
            info.cancel();
        }
    }
}
