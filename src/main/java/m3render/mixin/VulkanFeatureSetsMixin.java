package m3render.mixin;

import java.util.HashSet;
import java.util.Set;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import com.mojang.renderpearl.backend.vulkan.VulkanFeatureSets;
import com.mojang.renderpearl.backend.vulkan.init.FeatureSet;

import m3render.VulkanBridge;

/** Asks for the extension that hands out the Metal objects, where the driver has it. */
@Mixin(VulkanFeatureSets.class)
public class VulkanFeatureSetsMixin {
    @Inject(method = "optionalFeatureSets", at = @At("RETURN"), cancellable = true)
    private static void m3render$metalObjects(CallbackInfoReturnable<Set<FeatureSet>> info) {
        Set<FeatureSet> sets = new HashSet<>(info.getReturnValue());
        sets.add(new FeatureSet("Metal Objects", Set.of(VulkanBridge.EXTENSION), Set.of()));
        info.setReturnValue(sets);
    }
}
