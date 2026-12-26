package m3render.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import com.mojang.blaze3d.systems.RenderSystem;

import m3render.Compat;
import m3render.ExplosionFx;
import net.minecraft.client.multiplayer.ClientPacketListener;
import net.minecraft.network.protocol.game.ClientboundExplodePacket;

@Mixin(ClientPacketListener.class)
public class ClientPacketListenerMixin {
    @Inject(method = "handleExplosion", at = @At("HEAD"))
    private void m3render$explosion(ClientboundExplodePacket packet, CallbackInfo info) {
        // The handler is entered twice: once on the Netty thread, which
        // immediately reschedules it, and once on the render thread. The FX
        // director touches the level's random and the particle engine, so it
        // must only run on the second call.
        if (!RenderSystem.isOnRenderThread()) {
            return;
        }
        var center = packet.center();
        var particle = Compat.explosionParticle(packet);
        if (particle != null) {
            ExplosionFx.onExplosion(particle, center.x, center.y, center.z);
        }
    }
}
