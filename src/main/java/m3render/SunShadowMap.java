package m3render;

import java.util.ArrayList;
import java.util.List;

import org.joml.Matrix4f;
import org.joml.Vector3f;
import org.lwjgl.opengl.GL11C;
import org.lwjgl.opengl.GL30C;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.blaze3d.ProjectionType;
import com.mojang.blaze3d.pipeline.RenderTarget;
import com.mojang.blaze3d.pipeline.TextureTarget;
import com.mojang.blaze3d.platform.GlStateManager;
import com.mojang.blaze3d.systems.RenderSystem;
import com.mojang.blaze3d.vertex.ByteBufferBuilder;
import com.mojang.blaze3d.vertex.PoseStack;

import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.LightTexture;
import net.minecraft.client.renderer.MultiBufferSource;
import net.minecraft.client.renderer.entity.EntityRenderDispatcher;
import net.minecraft.util.Mth;
import net.minecraft.world.entity.Entity;

public final class SunShadowMap {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    public static final float RADIUS = 24.0F;
    private static final float DEPTH = 96.0F;

    private static RenderTarget redirect;

    private TextureTarget target;
    private int size;
    private final Matrix4f lightMatrix = new Matrix4f();
    private final float[] lightScratch = new float[16];
    private boolean ready;
    private int rendered;
    private float minDepth = 1.0F;
    private int minColor = 255;
    private int casterCount;
    private java.nio.FloatBuffer probeDepth;
    private ByteBufferBuilder ownByteBuffer;
    private MultiBufferSource.BufferSource ownBuffers;

    public static RenderTarget redirectTarget() {
        return redirect;
    }

    public boolean ready() {
        return ready;
    }

    public float[] matrix() {
        lightMatrix.get(lightScratch);
        return lightScratch;
    }

    public int size() {
        return size;
    }

    public String stats() {
        return "size=" + size + " entities=" + rendered + " ready=" + ready
            + " minDepth=" + String.format(java.util.Locale.ROOT, "%.4f", minDepth)
            + " minColor=" + minColor + " casters=" + casterCount;
    }

    public void render(Minecraft client, float partialTick, Vector3f sunDir, int wantSize, boolean diagnostics) {
        ready = false;
        rendered = 0;
        minDepth = 1.0F;
        minColor = 255;
        casterCount = 0;
        if (client.level == null || client.player == null || sunDir.y <= 0.02F || wantSize <= 0) {
            return;
        }
        if (target == null || size != wantSize) {
            if (target != null) {
                target.destroyBuffers();
            }
            target = new TextureTarget(wantSize, wantSize, true);
            size = wantSize;
        }

        var camera = client.gameRenderer.getMainCamera();
        var camPos = camera.getPosition();

        Vector3f up = Math.abs(sunDir.y) > 0.98F ? new Vector3f(0, 0, 1) : new Vector3f(0, 1, 0);
        Matrix4f view = new Matrix4f().lookAlong(
            new Vector3f(-sunDir.x, -sunDir.y, -sunDir.z), up);
        float texel = (2.0F * RADIUS) / size;
        Vector3f camLight = new Vector3f((float) camPos.x, (float) camPos.y, (float) camPos.z);
        view.transformPosition(camLight);
        float snapX = (float) Math.floor(camLight.x / texel) * texel;
        float snapY = (float) Math.floor(camLight.y / texel) * texel;
        view.translateLocal(camLight.x - snapX, camLight.y - snapY, 0.0F);
        Matrix4f ortho = new Matrix4f().ortho(-RADIUS, RADIUS, -RADIUS, RADIUS, -DEPTH, DEPTH);
        lightMatrix.set(ortho).mul(view);

        List<Entity> casters = new ArrayList<>();
        var search = client.player.getBoundingBox().inflate(RADIUS);
        casters.add(client.player);
        for (Entity entity : client.level.getEntities(client.player, search)) {
            if (!entity.isAlive() || entity.isSpectator() || entity.isInvisible()) {
                continue;
            }
            casters.add(entity);
            if (casters.size() >= 64) {
                break;
            }
        }

        int prevDraw = GL11C.glGetInteger(GL30C.GL_DRAW_FRAMEBUFFER_BINDING);
        int[] viewport = new int[4];
        GL11C.glGetIntegerv(GL11C.GL_VIEWPORT, viewport);
        EntityRenderDispatcher dispatcher = client.getEntityRenderDispatcher();

        RenderSystem.backupProjectionMatrix();
        var modelViewStack = RenderSystem.getModelViewStack();
        modelViewStack.pushMatrix();
        modelViewStack.mul(view);
        redirect = target;
        try {
            RenderSystem.setProjectionMatrix(ortho, ProjectionType.ORTHOGRAPHIC);
            GlStateManager._disableBlend();
            GlStateManager._disableScissorTest();
            GlStateManager._disableCull();
            GlStateManager._disableDepthTest();
            GlStateManager._enableDepthTest();
            GlStateManager._depthMask(true);
            GlStateManager._depthFunc(GL11C.GL_LEQUAL);
            GlStateManager._enablePolygonOffset();
            GlStateManager._polygonOffset(1.0F, 2.0F);
            dispatcher.setRenderShadow(false);
            target.setClearColor(1.0F, 1.0F, 1.0F, 1.0F);
            target.clear();
            target.bindWrite(true);

            PoseStack pose = new PoseStack();
            if (ownByteBuffer == null) {
                ownByteBuffer = new ByteBufferBuilder(1 << 18);
            }
            if (ownBuffers == null) {
                ownBuffers = MultiBufferSource.immediate(ownByteBuffer);
            }
            MultiBufferSource.BufferSource buffers = ownBuffers;

            for (Entity entity : casters) {
                double ex = Mth.lerp(partialTick, entity.xOld, entity.getX()) - camPos.x;
                double ey = Mth.lerp(partialTick, entity.yOld, entity.getY()) - camPos.y;
                double ez = Mth.lerp(partialTick, entity.zOld, entity.getZ()) - camPos.z;
                if (Math.abs(ex) > RADIUS + 4 || Math.abs(ez) > RADIUS + 4 || Math.abs(ey) > RADIUS + 8) {
                    continue;
                }
                try {
                    pose.setIdentity();
                    dispatcher.render(entity, ex, ey, ez, partialTick, pose, buffers, LightTexture.FULL_BRIGHT);
                    rendered++;
                } catch (Throwable ignored) {
                    while (!pose.clear()) {
                        pose.popPose();
                    }
                    pose.setIdentity();
                }
            }
            // RenderType setup is allowed to bind what it believes is the
            // main target. RedirectTarget keeps those binds on this FBO; the
            // explicit bind also makes the final flush robust to render mods.
            target.bindWrite(true);
            buffers.endBatch();
            casterCount = casters.size();
            ready = rendered > 0;
            if (diagnostics) {
                minDepth = readMinDepth();
                minColor = readMinColor();
                ready = ready && minDepth < 0.999F;
            }
        } catch (Throwable error) {
            LOGGER.warn("sun shadow pass failed", error);
            ready = false;
            ownBuffers = null;
            if (ownByteBuffer != null) {
                ownByteBuffer.close();
                ownByteBuffer = null;
            }
        } finally {
            redirect = null;
            dispatcher.setRenderShadow(true);
            GlStateManager._disablePolygonOffset();
            GlStateManager._enableCull();
            RenderSystem.restoreProjectionMatrix();
            modelViewStack.popMatrix();
            GlStateManager._glBindFramebuffer(GL30C.GL_FRAMEBUFFER, prevDraw);
            GlStateManager._viewport(viewport[0], viewport[1], viewport[2], viewport[3]);
        }

        if (ready) {
            MetalBackend.packShadowDepth(target.getDepthTextureId(), size);
        }
    }

    private float readMinDepth() {
        int probe = Math.min(size, 512);
        int off = (size - probe) / 2;
        if (probeDepth == null || probeDepth.capacity() < probe * probe) {
            probeDepth = org.lwjgl.BufferUtils.createFloatBuffer(probe * probe);
        }
        probeDepth.clear();
        GL30C.glBindFramebuffer(GL30C.GL_READ_FRAMEBUFFER, target.frameBufferId);
        GL11C.glReadPixels(off, off, probe, probe,
            GL11C.GL_DEPTH_COMPONENT, GL11C.GL_FLOAT, probeDepth);
        float min = 1.0F;
        for (int i = 0; i < probe * probe; i++) {
            min = Math.min(min, probeDepth.get(i));
        }
        return min;
    }

    private int readMinColor() {
        int probe = Math.min(size, 512);
        int off = (size - probe) / 2;
        java.nio.ByteBuffer buf = org.lwjgl.BufferUtils.createByteBuffer(probe * probe * 4);
        GL30C.glBindFramebuffer(GL30C.GL_READ_FRAMEBUFFER, target.frameBufferId);
        GL11C.glReadBuffer(GL30C.GL_COLOR_ATTACHMENT0);
        GL11C.glReadPixels(off, off, probe, probe, GL11C.GL_RGBA, GL11C.GL_UNSIGNED_BYTE, buf);
        int min = 255;
        for (int i = 0; i < probe * probe; i++) {
            min = Math.min(min, buf.get(i * 4) & 255);
        }
        return min;
    }

    public void close() {
        redirect = null;
        if (target != null) {
            target.destroyBuffers();
            target = null;
        }
        if (ownByteBuffer != null) {
            ownByteBuffer.close();
            ownByteBuffer = null;
        }
        ownBuffers = null;
    }
}
