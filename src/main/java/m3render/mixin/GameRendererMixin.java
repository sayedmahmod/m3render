package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.ModifyConstant;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import m3render.DebugDump;
import m3render.DebugScene;
import m3render.M3RenderMod;
import net.minecraft.client.DeltaTracker;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.GameRenderer;

@Mixin(GameRenderer.class)
public class GameRendererMixin {
    /**
     * Runs straight after the world pass, before RenderSystem.clear wipes the
     * depth buffer for the first-person hand. At renderLevel RETURN the depth
     * buffer only still holds the hand, so terrain depth is gone.
     */
    @Inject(
        method = "renderLevel",
        at = @At(
            value = "INVOKE",
            target = "Lnet/minecraft/client/renderer/LevelRenderer;renderLevel(Lcom/mojang/blaze3d/resource/GraphicsResourceAllocator;Lnet/minecraft/client/DeltaTracker;ZLnet/minecraft/client/Camera;Lnet/minecraft/client/renderer/GameRenderer;Lorg/joml/Matrix4f;Lorg/joml/Matrix4f;)V",
            shift = At.Shift.AFTER
        )
    )
    private void m3render$afterLevel(DeltaTracker deltaTracker, CallbackInfo info) {
        M3RenderMod.apply(Minecraft.getInstance());
    }

    /**
     * The dump is taken inside renderLevel, before the held item and the HUD are
     * drawn, so it can never show them. This grabs the finished frame as well,
     * which is the only way to check the first person hand from a dump.
     */
    @Inject(method = "render", at = @At("RETURN"))
    private void m3render$finalFrame(DeltaTracker deltaTracker, boolean renderLevel, CallbackInfo info) {
        DebugDump.captureFinal(Minecraft.getInstance());
    }

    /** Whether the projection being built is for the hand, not for the world. */
    @Unique
    private boolean m3render$hand;

    @Inject(method = "renderItemInHand", at = @At("HEAD"))
    private void m3render$handStarts(CallbackInfo info) {
        m3render$hand = true;
    }

    @Inject(method = "renderItemInHand", at = @At("RETURN"))
    private void m3render$handEnds(CallbackInfo info) {
        m3render$hand = false;
    }

    /** The shader lab photographs with lenses the options do not offer. */
    @Inject(method = "getFov", at = @At("RETURN"), cancellable = true)
    private void m3render$lens(CallbackInfoReturnable<Float> info) {
        float lens = DebugScene.fieldOfView();
        if (lens > 0.0F && !m3render$hand) {
            info.setReturnValue(lens);
        }
    }

    /**
     * A near plane at 5 cm leaves depth steps of half a block for ground 600
     * blocks away: flat land came out in stripes. Above the highest block
     * nothing comes that close.
     */
    @ModifyConstant(method = "getProjectionMatrix", constant = @Constant(floatValue = 0.05F))
    private float m3render$nearPlane(float near) {
        Minecraft client = Minecraft.getInstance();
        return !m3render$hand && client.level != null
            && client.gameRenderer.getMainCamera().getPosition().y > client.level.getMaxY() + 8.0 ? 0.5F : near;
    }

    /**
     * Vanilla sees four render distances far. With a small render distance that
     * is not enough to reach the ground from up among the clouds.
     */
    @Inject(method = "getDepthFar", at = @At("RETURN"), cancellable = true)
    private void m3render$seeTheGround(CallbackInfoReturnable<Float> info) {
        Minecraft client = Minecraft.getInstance();
        if (client.level == null) {
            return;
        }
        float height = (float) client.gameRenderer.getMainCamera().getPosition().y - client.level.getMinY();
        float across = info.getReturnValueF() * 0.25F;
        float reach = (float) Math.sqrt(height * height + across * across) + 32.0F;
        if (height > 0.0F && reach > info.getReturnValueF()) {
            info.setReturnValue(Math.min(reach, 4096.0F));
        }
    }
}
