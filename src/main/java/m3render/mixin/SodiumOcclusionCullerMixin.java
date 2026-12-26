package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Pseudo;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Redirect;

/**
 * Sodium leaves out every chunk section that lies further below the camera than
 * the render distance. With 12 chunks that is 192 blocks, so the land was gone
 * for anyone up among the clouds. Only the way across counts here, as in
 * vanilla.
 */
@Pseudo
@Mixin(targets = "net.caffeinemc.mods.sodium.client.render.chunk.occlusion.OcclusionCuller", remap = false)
public class SodiumOcclusionCullerMixin {
    @Redirect(
        method = "isWithinRenderDistance",
        at = @At(value = "INVOKE", target = "Ljava/lang/Math;abs(F)F"),
        require = 0
    )
    private static float m3render$anyHeight(float height) {
        return 0.0F;
    }
}
