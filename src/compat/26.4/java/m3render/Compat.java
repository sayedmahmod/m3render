package m3render;

import java.util.Optional;
import java.util.OptionalDouble;

import com.mojang.blaze3d.systems.RenderSystem;
import com.mojang.renderpearl.api.buffers.GpuBuffer;
import com.mojang.renderpearl.api.commands.RenderPass;
import com.mojang.renderpearl.api.textures.FilterMode;
import com.mojang.renderpearl.api.textures.GpuTexture;
import com.mojang.renderpearl.api.textures.GpuTextureView;

import net.minecraft.client.Camera;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.LevelTargetBundle;
import net.minecraft.client.renderer.RenderPassLayouts;
import net.minecraft.client.renderer.texture.TextureAtlas;
import net.minecraft.core.Holder;
import net.minecraft.core.particles.ParticleOptions;
import net.minecraft.network.protocol.game.ClientboundExplodePacket;
import net.minecraft.world.level.biome.Biome;
import net.minecraft.world.level.chunk.LevelChunk;
import net.minecraft.world.level.material.FluidState;
import net.minecraft.world.level.material.FogType;

/** What Minecraft 26.4 names or shapes differently from 26.3. */
public final class Compat {
    private Compat() {
    }

    /** A pass that draws on top of what the two textures hold. */
    public static RenderPass drawOnto(String label, GpuTextureView color, GpuTextureView depth) {
        return RenderSystem.getDevice().createCommandEncoder().createRenderPass(
            () -> label, RenderPassLayouts.COLOR_DEPTH, color, Optional.empty(), depth, OptionalDouble.empty());
    }

    /** What the main world pass binds on top of the default uniforms. */
    public static void bindWorldUniforms(RenderPass pass, LevelTargetBundle targets) {
        RenderSystem.bindDefaultUniforms(pass);
        if (targets.waterMask != null) {
            pass.setUniform("WaterMaskSampler", targets.waterMask.get().getColorTextureView(),
                RenderSystem.getSamplerCache().getClampToEdge(FilterMode.NEAREST));
        }
    }

    public static void copyToBuffer(GpuTexture texture, GpuBuffer buffer) {
        RenderSystem.getDevice().createCommandEncoder().copyTextureToBuffer(texture, buffer, 0L, 0);
    }

    /** The block atlas, or null while it is not there. */
    public static GpuTexture blockAtlas(Minecraft client) {
        var view = client.getTextureManager().getTexture(TextureAtlas.LOCATION_BLOCKS).textureView();
        return view == null ? null : view.texture();
    }

    public static FogType fluid(Camera camera) {
        return camera.getFogType();
    }

    /** The biome of the 4x4x4 cell a block lies in. */
    public static Holder<Biome> biome(LevelChunk chunk, int x, int y, int z) {
        return chunk.getBiome(x >> 2, y >> 2, z >> 2);
    }

    public static boolean falling(FluidState fluid) {
        return fluid.isFalling();
    }

    public static ParticleOptions explosionParticle(ClientboundExplodePacket packet) {
        return packet.explosionParticle().orElse(null);
    }
}
