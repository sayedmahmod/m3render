package m3render;

import java.util.ArrayList;
import java.util.List;

import org.joml.Matrix4f;
import org.joml.Vector3f;
import org.joml.Vector4f;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.mojang.blaze3d.ProjectionType;
import com.mojang.blaze3d.pipeline.TextureTarget;
import com.mojang.blaze3d.systems.RenderSystem;
import com.mojang.blaze3d.vertex.PoseStack;
import com.mojang.renderpearl.api.GpuFormat;
import com.mojang.renderpearl.api.commands.RenderPass;
import com.mojang.renderpearl.api.textures.GpuTexture;

import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.ProjectionMatrixBuffer;
import net.minecraft.client.renderer.SubmitNodeStorage;
import net.minecraft.client.renderer.entity.EntityRenderDispatcher;
import net.minecraft.client.renderer.entity.state.EntityRenderState;
import net.minecraft.client.renderer.feature.FeatureRenderDispatcher;
import net.minecraft.client.renderer.state.level.CameraRenderState;
import net.minecraft.world.entity.Entity;

/** The entities around the player, drawn once more from the sun. */
public final class SunShadowMap {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    public static final float RADIUS = 24.0F;
    private static final float DEPTH = 96.0F;

    private TextureTarget target;
    private int size;
    private final Matrix4f lightMatrix = new Matrix4f();
    private final float[] lightScratch = new float[16];
    private SubmitNodeStorage nodes;
    private ProjectionMatrixBuffer projection;
    private boolean ready;
    private int rendered;
    private int casterCount;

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

    /** This frame's depth, or null when there is none. */
    GpuTexture depth() {
        return ready ? target.getDepthTexture() : null;
    }

    public String stats() {
        return "size=" + size + " entities=" + rendered + " ready=" + ready + " casters=" + casterCount;
    }

    public void render(Minecraft client, float partialTick, Vector3f sunDir, int wantSize) {
        ready = false;
        rendered = 0;
        casterCount = 0;
        if (client.level == null || client.player == null || sunDir.y <= 0.02F || wantSize <= 0) {
            return;
        }
        if (target == null || size != wantSize) {
            if (target != null) {
                target.destroyBuffers();
            }
            target = new TextureTarget("m3render sun shadow", wantSize, wantSize, GpuFormat.RGBA8_UNORM, GpuFormat.D32_FLOAT);
            size = wantSize;
        }
        if (nodes == null) {
            nodes = new SubmitNodeStorage();
            projection = new ProjectionMatrixBuffer("m3render sun shadow");
        }

        var camPos = client.gameRenderer.mainCamera().position();

        Vector3f up = Math.abs(sunDir.y) > 0.98F ? new Vector3f(0, 0, 1) : new Vector3f(0, 1, 0);
        Matrix4f view = new Matrix4f().lookAlong(
            new Vector3f(-sunDir.x, -sunDir.y, -sunDir.z), up);
        float texel = (2.0F * RADIUS) / size;
        Vector3f camLight = new Vector3f((float) camPos.x, (float) camPos.y, (float) camPos.z);
        view.transformPosition(camLight);
        float snapX = (float) Math.floor(camLight.x / texel) * texel;
        float snapY = (float) Math.floor(camLight.y / texel) * texel;
        view.translateLocal(camLight.x - snapX, camLight.y - snapY, 0.0F);
        // The shader gets the usual -1..1 projection. The game draws with a
        // reversed 0..1 depth, so near and far trade places for the drawing.
        lightMatrix.setOrtho(-RADIUS, RADIUS, -RADIUS, RADIUS, -DEPTH, DEPTH).mul(view);
        Matrix4f draw = new Matrix4f().setOrtho(-RADIUS, RADIUS, -RADIUS, RADIUS, DEPTH, -DEPTH, true);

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
        casterCount = casters.size();

        EntityRenderDispatcher dispatcher = client.getEntityRenderDispatcher();
        FeatureRenderDispatcher features = client.gameRenderer.featureRenderDispatcher();
        CameraRenderState camera = client.gameRenderer.gameRenderState().levelRenderState.cameraRenderState;
        var modelView = RenderSystem.getModelViewStack();
        RenderSystem.backupProjectionMatrix();
        modelView.pushMatrix();
        try {
            modelView.mul(view);
            for (Entity entity : casters) {
                PoseStack pose = new PoseStack();
                try {
                    EntityRenderState state = dispatcher.extractEntity(entity, partialTick);
                    double ex = state.x - camPos.x;
                    double ey = state.y - camPos.y;
                    double ez = state.z - camPos.z;
                    if (Math.abs(ex) > RADIUS + 4 || Math.abs(ez) > RADIUS + 4 || Math.abs(ey) > RADIUS + 8) {
                        continue;
                    }
                    bodyOnly(state);
                    dispatcher.submit(state, camera, ex, ey, ez, pose, nodes);
                    rendered++;
                } catch (Throwable ignored) {
                    // One odd mob goes without a shadow; the others keep theirs.
                }
            }
            RenderSystem.getDevice().createCommandEncoder().clearColorAndDepthTextures(
                target.getColorTexture(), new Vector4f(1.0F, 1.0F, 1.0F, 1.0F), target.getDepthTexture(), 0.0);
            try (FeatureRenderDispatcher.PreparedFrame frame = features.prepareFrame(nodes)) {
                RenderSystem.setProjectionMatrix(projection.getBuffer(draw), ProjectionType.ORTHOGRAPHIC);
                try (RenderPass pass = Compat.drawOnto("m3render sun shadow",
                    target.getColorTextureView(), target.getDepthTextureView())) {
                    RenderSystem.bindDefaultUniforms(pass);
                    FeatureRenderDispatcher.renderAllFeatures(pass, frame);
                }
            }
            ready = rendered > 0;
        } catch (Throwable error) {
            LOGGER.warn("sun shadow pass failed", error);
            nodes = new SubmitNodeStorage();
        } finally {
            modelView.popMatrix();
            RenderSystem.restoreProjectionMatrix();
        }
    }

    /** Names, flames and the round blob throw no shadow. */
    private static void bodyOnly(EntityRenderState state) {
        state.shadowPieces.clear();
        state.nameTag = null;
        state.scoreText = null;
        state.displayFireAnimation = false;
        state.isInvisible = false;
        state.outlineColor = EntityRenderState.NO_OUTLINE;
    }
}
