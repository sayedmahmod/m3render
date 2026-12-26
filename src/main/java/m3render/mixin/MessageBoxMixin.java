package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.mojang.blaze3d.platform.MessageBox;

import m3render.HiddenClient;

/** Test clients only, see {@link HiddenClient}: an error goes to the log, not on the screen. */
@Mixin(MessageBox.class)
public class MessageBoxMixin {
    @Inject(method = "error", at = @At("HEAD"), cancellable = true)
    private static void m3render$noBox(String message, CallbackInfo info) {
        if (HiddenClient.ACTIVE) {
            System.err.println("m3render: message box: " + message);
            info.cancel();
        }
    }

    @Inject(method = "errorWithContinue", at = @At("HEAD"), cancellable = true)
    private static void m3render$noQuestion(String message, CallbackInfoReturnable<Boolean> info) {
        if (HiddenClient.ACTIVE) {
            System.err.println("m3render: message box: " + message);
            info.setReturnValue(false);
        }
    }
}
