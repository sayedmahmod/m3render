package m3render.mixin;

import java.util.function.LongSupplier;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.mojang.blaze3d.platform.GLX;

import m3render.HiddenClient;

/** Test clients only, see {@link HiddenClient}. */
@Mixin(GLX.class)
public class GLXMixin {
    @Inject(method = "_initGlfw", at = @At("HEAD"), require = 0)
    private static void m3render$hiddenInit(CallbackInfoReturnable<LongSupplier> info) {
        HiddenClient.beforeInit();
    }
}
