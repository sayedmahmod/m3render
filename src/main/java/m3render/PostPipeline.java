package m3render;

import java.io.IOException;

import org.joml.Matrix4f;
import org.joml.Vector3f;
import org.joml.Vector4f;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import org.lwjgl.opengl.GL30C;

import com.mojang.blaze3d.pipeline.RenderTarget;
import com.mojang.blaze3d.systems.RenderSystem;

import m3render.mixin.GameRendererAccessor;

import net.minecraft.client.Camera;
import net.minecraft.client.Minecraft;
import net.minecraft.core.BlockPos;
import net.minecraft.tags.FluidTags;
import net.minecraft.util.Mth;
import net.minecraft.world.level.LightLayer;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.level.material.FluidState;
import net.minecraft.world.level.material.FogType;
import net.minecraft.world.phys.Vec3;

public final class PostPipeline {
    private static final Logger LOGGER = LoggerFactory.getLogger("m3render");
    private boolean ready;
    private boolean failed;
    private final float[] params = new float[600];
    /** Share of each axis lit this frame, see {@link AutoResolution}. */
    private float renderScale = 1.0F;
    private final GlowLines glowLines = new GlowLines();
    private final float[] invScratch = new float[16];
    private final float[] viewScratch = new float[16];
    private final float[] projScratch = new float[16];
    private final VoxelGrid voxels = new VoxelGrid();
    private final SunShadowMap sunShadow = new SunShadowMap();
    private final WaterMap waterMap = new WaterMap();
    private float spectrumWind = Float.NaN;
    private float spectrumFrom = Float.NaN;
    private float spectrumHeight = Float.NaN;
    /** Sea height and swell scale of the spectrum that is on the GPU. */
    private float gpuHeight;
    private float gpuSwellScale = 1.0F;
    private volatile float pendingHeight;
    private volatile float[] pendingSpectrum;
    private volatile boolean spectrumBuilding;
    private Matrix4f lastProj = new Matrix4f();
    private Matrix4f lastRsProj = new Matrix4f();
    private boolean dumping;

    /** Kept for comparison in the debug dump; getFov reports a wider fov than the world pass uses. */
    private static Matrix4f worldProjection(Minecraft client) {
        Camera camera = client.gameRenderer.getMainCamera();
        float partial = client.getDeltaTracker().getGameTimeDeltaPartialTick(true);
        float fov = ((GameRendererAccessor) client.gameRenderer).m3render$getFov(camera, partial, true);
        return client.gameRenderer.getProjectionMatrix(fov);
    }

    public void init() {
        if (ready || failed) {
            return;
        }
        if (!MetalBackend.init()) {
            failed = true;
            LOGGER.error("pipeline disabled");
            return;
        }
        ready = true;
        LOGGER.info("pipeline ready");
    }

    public void apply(Minecraft client) {
        if (!ready || client.level == null || client.player == null) {
            return;
        }
        if (irisShadersOn()) {
            return;
        }
        RenderTarget target = client.getMainRenderTarget();
        target.bindWrite(false);
        int boundFbo = GL30C.glGetInteger(GL30C.GL_DRAW_FRAMEBUFFER_BINDING);
        int width = target.width;
        int height = target.height;
        if (width <= 0 || height <= 0) {
            return;
        }
        var camPosition = client.gameRenderer.getMainCamera().getPosition();
        PlantModels.update(client);
        voxels.update(client.level, camPosition.x, camPosition.y, camPosition.z);
        waterMap.update(client.level, camPosition.x, camPosition.z, M3Settings.waterDistance * 16);
        updateSpectrum();
        float partial = client.getDeltaTracker().getGameTimeDeltaPartialTick(true);
        boolean dump = DebugDump.consume();
        dumping = dump;
        // MEDIUM and above use animated entity meshes. The expensive
        // validation readback is restricted to F8 dumps.
        sunShadow.render(client, partial, sunWorld(client),
            M3Settings.meshShadows && M3Settings.shadows > 0.01F ? 1024 : 0, dump);
        if (dump && DebugDump.wants("00_before.png")) {
            DebugDump.saveShot(client, "00_before.png");
        }
        RainPuddles.advance(client);
        renderScale = AutoResolution.frame(client);
        fillParams(client, 0.0F);
        // Native readbacks are useful in an F8 dump but catastrophic in the
        // regular render loop. This spare parameter gates all diagnostics.
        params[111] = dump ? 1.0F : 0.0F;
        int srcFbo = boundFbo != 0 ? boundFbo : target.frameBufferId;
        MetalBackend.process(srcFbo, target.getDepthTextureId(), target.getColorTextureId(), width, height, params, true);
        RainPuddles.simulated();
        if (!dump) {
            LightmapControl.restore(client, client.getDeltaTracker().getGameTimeDeltaPartialTick(true));
            return;
        }
        String firstStats = MetalBackend.pixelStats();
        if (DebugDump.wants("01_after.png")) {
            DebugDump.saveShot(client, "01_after.png");
        }
        runDebug(client, srcFbo, target, width, height, 1.0F, "02_depth.png");
        runDebug(client, srcFbo, target, width, height, 2.0F, "03_normals.png");
        runDebug(client, srcFbo, target, width, height, 3.0F, "04_ao.png");
        runDebug(client, srcFbo, target, width, height, 4.0F, "05_raw.png");
        runDebug(client, srcFbo, target, width, height, 5.0F, "06_shadows.png");
        String constStats = runDebug(client, srcFbo, target, width, height, 6.0F, "07_metalconst.png")
            ? MetalBackend.pixelStats() : "skipped";
        String depthRawStats = runDebug(client, srcFbo, target, width, height, 7.0F, "08_depthraw.png")
            ? MetalBackend.pixelStats() : "skipped";
        runDebug(client, srcFbo, target, width, height, 8.0F, "09_voxels.png");
        runDebug(client, srcFbo, target, width, height, 9.0F, "10_worldpos.png");
        runDebug(client, srcFbo, target, width, height, 10.0F, "11_voxhit.png");
        runDebug(client, srcFbo, target, width, height, 11.0F, "12_voxlight.png");
        runDebug(client, srcFbo, target, width, height, 12.0F, "13_worldrel.png");
        runDebug(client, srcFbo, target, width, height, 13.0F, "14_viewpos.png");
        runDebug(client, srcFbo, target, width, height, 14.0F, "15_sundisc.png");
        runDebug(client, srcFbo, target, width, height, 15.0F, "16_uni1.png");
        runDebug(client, srcFbo, target, width, height, 16.0F, "17_uni2.png");
        runDebug(client, srcFbo, target, width, height, 17.0F, "18_voxsolid.png");
        runDebug(client, srcFbo, target, width, height, 18.0F, "19_entshadow.png");
        runDebug(client, srcFbo, target, width, height, 19.0F, "21_shadowmap.png");
        runDebug(client, srcFbo, target, width, height, 20.0F, "22_shadowuv.png");
        runDebug(client, srcFbo, target, width, height, 21.0F, "23_sunvis.png");
        runDebug(client, srcFbo, target, width, height, 22.0F, "24_waterclass.png");
        runDebug(client, srcFbo, target, width, height, 23.0F, "25_waterdepth.png");
        runDebug(client, srcFbo, target, width, height, 24.0F, "26_waterwaves.png");
        runDebug(client, srcFbo, target, width, height, 25.0F, "27_stone.png");
        runDebug(client, srcFbo, target, width, height, 26.0F, "28_puddles.png");
        if (DebugDump.wants("29_watermap.png")) {
            Vec3 cam = client.gameRenderer.getMainCamera().getPosition();
            try {
                waterMap.writeTopView(DebugDump.file(client, "29_watermap.png"), cam.x, cam.z);
            } catch (IOException error) {
                LOGGER.error("water map top view failed", error);
            }
        }
        fillParams(client, 0.0F);
        MetalBackend.process(srcFbo, target.getDepthTextureId(), target.getColorTextureId(), width, height, params, false);
        FogType fog = client.gameRenderer.getMainCamera().getFluidInCamera();
        Vector3f fogColor = fogColor(client, fog);
        Vector3f sun = sunView(client);
        Camera camera = client.gameRenderer.getMainCamera();
        DebugDump.requestFinal(DebugDump.format(
            "width", width,
            "height", height,
            "fbo", target.frameBufferId,
            "boundFbo", boundFbo,
            "srcFbo", srcFbo,
            "colorTex", target.getColorTextureId(),
            "sunX", sun.x,
            "sunY", sun.y,
            "sunZ", sun.z,
            "camYaw", camera.getYRot(),
            "camPitch", camera.getXRot(),
            "timeOfDay", client.level.getTimeOfDay(1.0F),
            "skyDarken", client.level.getSkyDarken(1.0F),
            "fogType", fog,
            "fogR", fogColor.x,
            "fogG", fogColor.y,
            "fogB", fogColor.z,
            "ssao", M3Settings.ssao,
            "shadows", M3Settings.shadows,
            "exposure", M3Settings.exposure,
            "bloom", M3Settings.bloom,
            "enabled", M3Settings.enabled,
            "profile", M3Settings.profile,
            "sunWorldY", params[39],
            "projUsed", matrixLine(lastProj),
            "projGetFov", matrixLine(lastRsProj),
            "depthFar", client.gameRenderer.getDepthFar(),
            "camX", (float) camera.getPosition().x,
            "camY", (float) camera.getPosition().y,
            "camZ", (float) camera.getPosition().z,
            "look", vecLine(camera.getLookVector()),
            "up", vecLine(camera.getUpVector()),
            "left", vecLine(camera.getLeftVector()),
            "hit", hitLine(client),
            "invView", matrixLine(invView(camera)),
            "fps", client.getFps(),
            "timings", MetalBackend.timings(),
            "voxelReady", params[104],
            "voxels", voxels.stats(),
            "plants", PlantModels.stats(),
            "water", waterMap.stats(),
            "wind", M3Settings.wind,
            "oceanHeight", gpuHeight,
            "swellScale", gpuSwellScale,
            "surf", M3Settings.surf + " height=" + M3Settings.surfHeight + " every=" + params[467]
                + "s period=" + M3Settings.surfPeriod + " clock=" + params[468] + " trigger=" + params[473]
                + " active=" + (params[466] > 0.0F),
            "renderScaleUsed", renderScale,
            "seaSurface", waterMap.seaSurface(),
            "sunShadow", sunShadow.stats(),
            "relight", M3Settings.relight,
            "deshade", M3Settings.deshade,
            "lightmapFlat", LightmapControl.flattened(),
            "metalError", MetalBackend.lastError(),
            "depthStats", MetalBackend.debugStats(),
            "firstStats", firstStats,
            "pixelStats", MetalBackend.pixelStats(),
            "constStats", constStats,
            "depthRawStats", depthRawStats
        ));
        LightmapControl.restore(client, client.getDeltaTracker().getGameTimeDeltaPartialTick(true));
        LOGGER.info("debug dump complete");
    }

    /** Called just before translucent terrain; see LevelRendererMixin. */
    public void captureOpaque(Minecraft client) {
        if (!ready || client.level == null || Minecraft.useShaderTransparency() || irisShadersOn()) {
            return;
        }
        RenderTarget target = client.getMainRenderTarget();
        MetalBackend.captureOpaque(target.frameBufferId, target.getDepthTextureId(), target.getColorTextureId(),
            target.width, target.height);
    }

    /** Rebuilds the wave spectrum off-thread when the wind or the sea height moves. */
    private void updateSpectrum() {
        float[] done = pendingSpectrum;
        if (done != null) {
            pendingSpectrum = null;
            MetalBackend.uploadOceanSpectrum(done);
            gpuHeight = pendingHeight;
            gpuSwellScale = done[OceanSpectrum.LENGTH - 1];
        }
        float wind = M3Settings.wind;
        float from = M3Settings.windFrom;
        float height = M3Settings.oceanHeight;
        if (spectrumBuilding || (!Float.isNaN(spectrumWind) && Math.abs(wind - spectrumWind) < 0.05F
            && Math.abs(from - spectrumFrom) < 0.5F && Math.abs(height - spectrumHeight) < 0.01F)) {
            return;
        }
        spectrumWind = wind;
        spectrumFrom = from;
        spectrumHeight = height;
        spectrumBuilding = true;
        Thread worker = new Thread(() -> {
            try {
                float[] built = OceanSpectrum.build(wind, OceanSpectrum.travelAngle(from), height);
                pendingHeight = height;
                pendingSpectrum = built;
            } catch (Throwable error) {
                LOGGER.warn("ocean spectrum build failed", error);
            } finally {
                spectrumBuilding = false;
            }
        }, "m3render-ocean");
        worker.setDaemon(true);
        worker.start();
    }

    /** Renders one diagnostic view and saves it, unless the capture skips it. */
    private boolean runDebug(Minecraft client, int srcFbo, RenderTarget target, int width, int height, float mode, String name) {
        if (!DebugDump.wants(name)) {
            return false;
        }
        fillParams(client, mode);
        MetalBackend.process(srcFbo, target.getDepthTextureId(), target.getColorTextureId(), width, height, params, false);
        DebugDump.saveShot(client, name);
        return true;
    }

    private void fillParams(Minecraft client, float debugMode) {
        FogType fog = client.gameRenderer.getMainCamera().getFluidInCamera();
        Vector3f fogColor = fogColor(client, fog);
        Vector3f sun = sunView(client);
        Matrix4f proj = new Matrix4f(RenderSystem.getProjectionMatrix());
        new Matrix4f(proj).invert().get(invScratch);
        lastProj = proj;
        if (dumping) {
            lastRsProj = worldProjection(client);
        }
        params[0] = M3Settings.exposure;
        params[1] = M3Settings.bloom;
        params[2] = client.level.getRainLevel(client.getDeltaTracker().getGameTimeDeltaPartialTick(true));
        params[3] = fog == FogType.WATER ? 1.0F : 0.0F;
        params[4] = fogColor.x;
        params[5] = fogColor.y;
        params[6] = fogColor.z;
        params[7] = M3Settings.fxaa ? 1.0F : 0.0F;
        params[8] = M3Settings.aces ? 1.0F : 0.0F;
        params[9] = M3Settings.vignette;
        params[10] = M3Settings.saturation;
        params[11] = M3Settings.bloomThreshold;
        params[12] = sun.x;
        params[13] = sun.y;
        params[14] = sun.z;
        params[15] = client.options.getEffectiveRenderDistance() * 16.0F;
        params[16] = M3Settings.ssao;
        params[17] = M3Settings.shadows;
        System.arraycopy(invScratch, 0, params, 18, 16);
        params[34] = debugMode;
        Camera camera = client.gameRenderer.getMainCamera();
        var camPos = camera.getPosition();
        params[35] = (float) camPos.x;
        params[36] = (float) camPos.y;
        params[37] = (float) camPos.z;
        Vector3f sunWorld = sunWorld(client);
        params[38] = sunWorld.x;
        params[39] = sunWorld.y;
        params[40] = sunWorld.z;
        params[41] = 0.0F;
        invView(camera).get(viewScratch);
        System.arraycopy(viewScratch, 0, params, 66, 16);
        proj.get(projScratch);
        System.arraycopy(projScratch, 0, params, 82, 16);
        params[98] = voxels.originX();
        params[99] = voxels.originY();
        params[100] = voxels.originZ();
        params[101] = VoxelGrid.DIM_XZ;
        params[102] = VoxelGrid.DIM_Y;
        params[103] = VoxelGrid.DIM_XZ;
        params[104] = voxels.valid() ? 1.0F : 0.0F;
        params[105] = M3Settings.relight ? 1.0F : 0.0F;
        params[106] = M3Settings.deshade ? 1.0F : 0.0F;
        // Seconds of world time; drives wave and cloud motion.
        float partialTick = client.getDeltaTracker().getGameTimeDeltaPartialTick(true);
        params[107] = (float) (((client.level.getGameTime() % 1728000L) + (double) partialTick) / 20.0);
        params[108] = M3Settings.clouds;
        params[109] = M3Settings.waterQuality;
        params[110] = M3Settings.reflections;
        params[117] = M3Settings.waves;
        params[118] = M3Settings.waterTint;
        params[119] = M3Settings.underwater;
        params[120] = M3Settings.waterColorR;
        params[121] = M3Settings.waterColorG;
        params[122] = M3Settings.waterColorB;
        // Circular analytic entity shadows are intentionally retired. When
        // the mesh pass is disabled (FAST), entities simply do not add a fake
        // blob shadow.
        params[123] = 0.0F;
        params[220] = M3Settings.godRays;
        params[221] = M3Settings.glare;
        System.arraycopy(sunShadow.matrix(), 0, params, 222, 16);
        params[238] = sunShadow.ready() ? 1.0F : 0.0F;
        params[239] = sunShadow.size() > 0 ? 1.0F / sunShadow.size() : 0.0F;
        params[241] = M3Settings.explosions;
        params[242] = M3Settings.explodeFireball;
        params[243] = M3Settings.explodeSmoke;
        glowLines.clear();
        params[240] = ExplosionFx.write(params, 244, glowLines);
        LightningFx.write(params, glowLines);
        MetalBackend.effects(ExplosionFx.data(), ExplosionFx.boxes(), ExplosionFx.parts(), glowLines.data(), glowLines.count());
        params[292] = M3Settings.gi;
        params[293] = M3Settings.aoQuality;
        params[294] = M3Settings.shadowQuality;
        params[295] = M3Settings.underwaterRays;
        // Sky light at the camera: how deep under the surface (or how far into
        // a cave) the viewer is, which the underwater scattering scales with.
        params[296] = client.level.getBrightness(LightLayer.SKY, BlockPos.containing(camPos.x, camPos.y, camPos.z)) / 15.0F;
        // Water. The ocean loops every 200 s (its frequencies are quantised to
        // that period), so the time stays small enough for float phases.
        params[300] = M3Settings.waterDistance * 16.0F;
        params[301] = waterMap.ready() ? 1.0F : 0.0F;
        params[522] = M3Settings.reliefDistance;
        params[523] = M3Settings.cloudShadows;
        params[521] = waterMap.hasSea() ? 1.0F : 0.0F;
        params[302] = waterMap.centerX();
        params[303] = waterMap.centerZ();
        params[304] = 0.0F;
        params[305] = ((client.level.getGameTime() % 4000L) + partialTick) / 20.0F;
        params[306] = M3Settings.wind;
        // Follows the spectrum that is on the GPU, not the slider, so foam
        // streaks and waves turn together once the rebuild lands.
        float travel = OceanSpectrum.travelAngle(Float.isNaN(spectrumFrom) ? M3Settings.windFrom : spectrumFrom);
        params[307] = (float) Math.cos(travel);
        params[308] = (float) Math.sin(travel);
        params[309] = M3Settings.foam;
        int camX = (int) Math.floor(camPos.x);
        int camZ = (int) Math.floor(camPos.z);
        params[310] = waterMap.classAt(camX, camZ);
        params[311] = waterMap.typeAt(camX, camZ);
        params[465] = waterDepthAbove(client, camPos);
        // Surf sets: the clock wraps after 64 sets, which the shader's set
        // hash repeats, so the wrap does not show.
        long surfTicks = Math.max(1L, Math.round(Surf.every() * 20.0F));
        long gameTime = client.level.getGameTime();
        params[467] = surfTicks / 20.0F;
        params[468] = ((gameTime % (surfTicks * 64L)) + partialTick) / 20.0F;
        if (M3Settings.surfDebugTime >= 0.0F) {
            // Lab: the first set, that many seconds after it began at the shore.
            params[468] = Surf.start(0, params[467], Surf.waves(0)) + M3Settings.surfDebugTime;
        }
        params[469] = M3Settings.surfPeriod;
        params[470] = M3Settings.surfBreak;
        params[471] = M3Settings.surfSpread;
        params[472] = M3Settings.surfWaves;
        params[473] = M3Settings.surf ? Surf.triggerElapsed(gameTime, partialTick) : -1.0F;
        if (M3Settings.surfDebugTrigger >= 0.0F) {
            params[473] = M3Settings.surfDebugTrigger;
        }
        // Between sets the shader skips the surf entirely.
        boolean surfOn = M3Settings.surf && (params[473] >= 0.0F || Surf.setNear(params[468], params[467]));
        params[466] = surfOn ? M3Settings.surfHeight : 0.0F;
        params[474] = M3Settings.perfSkip;
        params[475] = renderScale;
        params[476] = RainPuddles.wetPossible() ? 1.0F : 0.0F;
        params[477] = M3Settings.strictSync ? 1.0F : 0.0F;
        params[478] = M3Settings.dofBlades;
        params[479] = M3Settings.dofSamples;
        params[595] = M3Settings.rainHaze;
        params[596] = M3Settings.lampGlow;
        params[493] = M3Settings.dof;
        params[494] = M3Settings.dofAperture;
        params[495] = M3Settings.dofFocus;
        params[480] = M3Settings.cloudHeight;
        params[481] = M3Settings.cloudThickness;
        params[482] = M3Settings.cloudType;
        params[483] = M3Settings.cloudSpeed;
        // Clouds travel with the wind: away from the compass bearing it
        // comes from (0 = north, so a north wind drifts them toward +z).
        double from = Math.toRadians(M3Settings.windFrom);
        params[484] = (float) Math.atan2(Math.cos(from), -Math.sin(from));
        params[485] = M3Settings.cirrus;
        params[486] = M3Settings.cloudSteps;
        Atmosphere.fill(client, params);
        waterMap.rim(camPos.x, camPos.z, params[488] * 0.9F, params, 528);
        FarLand.fill(client, camPos.x, camPos.z, params[488] * 0.95F, params, 561);
        params[487] = M3Settings.cloudDetail;
        ColorGrade.write(params, 496);
        params[512] = M3Settings.shadowSoftness;
        params[513] = M3Settings.shadowDistance;
        params[514] = M3Settings.lightResolution == 0 ? 4.0F : (M3Settings.lightResolution == 2 ? 1.0F : 2.0F);
        params[516] = M3Settings.rayTracing ? 1.0F : 0.0F;
        params[517] = M3Settings.rtGi;
        params[518] = M3Settings.rtRays == 0 ? 2.0F : (M3Settings.rtRays == 2 ? 8.0F : 4.0F);
        params[519] = M3Settings.rtDistance;
        params[520] = M3Settings.rtReflections;
        params[312] = 0.0F;
        float[] optics = WaterOptics.table();
        System.arraycopy(optics, 0, params, 313, optics.length);
        // Per body class: wave height, colour choice, custom rgb, clarity,
        // inflow ring height and reach.
        for (int i = 0; i < M3Settings.BODIES; i++) {
            int o = 400 + i * 8;
            params[o] = M3Settings.bodyWaves[i];
            params[o + 1] = M3Settings.bodyColour[i];
            params[o + 2] = M3Settings.bodyRgb[i][0];
            params[o + 3] = M3Settings.bodyRgb[i][1];
            params[o + 4] = M3Settings.bodyRgb[i][2];
            params[o + 5] = M3Settings.bodyClarity[i];
            params[o + 6] = M3Settings.bodyInflow[i];
            params[o + 7] = M3Settings.bodyReach[i];
        }
        params[440] = gpuHeight;
        params[441] = waterMap.seaSurface();
        params[442] = M3Settings.breaking;
        params[443] = gpuSwellScale;
        params[444] = M3Settings.stoneRelief;
        RainPuddles.fill(client, params);
    }

    /**
     * Direction from the world to the sun.
     *
     * <p>Vanilla draws the sky with rotateY(-90 deg) then rotateX(timeOfDay * 360 deg),
     * so the sun's (0, 1, 0) maps to (-sin a, cos a, 0) with a = timeOfDay * 2pi.
     * getTimeOfDay is already frac(dayTime / 24000 - 0.25), which puts noon at 0.0 —
     * the old "noon at 0.25" offset put the sun on the horizon at midday and flipped
     * every shadow in the frame.
     */
    /**
     * Blocks of water between the camera and the surface straight above it, 0
     * out of water. The underwater light fades with it, red first.
     */
    private static float waterDepthAbove(Minecraft client, net.minecraft.world.phys.Vec3 camPos) {
        BlockPos.MutableBlockPos cursor = new BlockPos.MutableBlockPos();
        int x = Mth.floor(camPos.x);
        int y = Mth.floor(camPos.y);
        int z = Mth.floor(camPos.z);
        if (!client.level.getFluidState(cursor.set(x, y, z)).is(FluidTags.WATER)) {
            return 0.0F;
        }
        for (int dy = 0; dy < 96; dy++) {
            cursor.set(x, y + dy, z);
            FluidState fluid = client.level.getFluidState(cursor);
            FluidState above = client.level.getFluidState(cursor.set(x, y + dy + 1, z));
            if (!above.is(FluidTags.WATER)) {
                float top = y + dy + fluid.getHeight(client.level, cursor.set(x, y + dy, z));
                return Math.max(0.0F, (float) (top - camPos.y));
            }
        }
        return 96.0F;
    }

    static Vector3f sunWorld(Minecraft client) {
        if (Atmosphere.kind(client.level) != Atmosphere.OVERWORLD) {
            // No sun there: far below the horizon it lights nothing.
            return new Vector3f(0.0F, -1.0F, 0.0F);
        }
        float time = client.level.getTimeOfDay(1.0F);
        float angle = time * ((float) Math.PI * 2.0F);
        return new Vector3f(-Mth.sin(angle), Mth.cos(angle), 0.0F).normalize();
    }

    private static Vector3f sunView(Minecraft client) {
        Vector3f world = sunWorld(client);
        Camera camera = client.gameRenderer.getMainCamera();
        Vector3f look = camera.getLookVector();
        Vector3f up = camera.getUpVector();
        Vector3f left = camera.getLeftVector();
        Vector3f out = new Vector3f(-world.dot(left), world.dot(up), -world.dot(look));
        if (out.lengthSquared() < 1.0E-8F) {
            return world;
        }
        return out.normalize();
    }

    private static Vector3f fogColor(Minecraft client, FogType fog) {
        if (client.player.hasEffect(MobEffects.DARKNESS) || client.player.hasEffect(MobEffects.BLINDNESS)) {
            return new Vector3f(0.02F, 0.02F, 0.03F);
        }
        if (fog == FogType.LAVA) {
            return new Vector3f(0.55F, 0.18F, 0.04F);
        }
        if (fog == FogType.WATER) {
            return new Vector3f(0.04F, 0.14F, 0.18F);
        }
        int rgb = client.level.getSkyColor(client.gameRenderer.getMainCamera().getPosition(), 1.0F);
        return new Vector3f(((rgb >> 16) & 255) / 255.0F, ((rgb >> 8) & 255) / 255.0F, (rgb & 255) / 255.0F);
    }

    /**
     * View space to world space.
     *
     * <p>Built from the camera basis rather than camera.rotation(): that
     * quaternion maps camera space to world space, so feeding it to
     * Matrix4f.rotation and inverting the result rotates the wrong way and
     * every reconstructed world position lands beside the real one.
     *
     * <p>View space is right-handed with -Z forward, so the columns are
     * right (= -left), up, and back (= -look), plus the camera position.
     */
    private static Matrix4f invView(Camera camera) {
        Vector3f look = camera.getLookVector();
        Vector3f up = camera.getUpVector();
        Vector3f left = camera.getLeftVector();
        var position = camera.getPosition();
        Matrix4f matrix = new Matrix4f();
        matrix.setColumn(0, new Vector4f(-left.x, -left.y, -left.z, 0.0F));
        matrix.setColumn(1, new Vector4f(up.x, up.y, up.z, 0.0F));
        matrix.setColumn(2, new Vector4f(-look.x, -look.y, -look.z, 0.0F));
        matrix.setColumn(3, new Vector4f((float) position.x, (float) position.y, (float) position.z, 1.0F));
        return matrix;
    }

    private static String vecLine(Vector3f v) {
        return String.format(java.util.Locale.ROOT, "%.4f,%.4f,%.4f", v.x, v.y, v.z);
    }

    /** Where the crosshair actually lands, as ground truth for the reconstruction. */
    private static String hitLine(Minecraft client) {
        var hit = client.hitResult;
        if (hit == null) {
            return "none";
        }
        var l = hit.getLocation();
        var cam = client.gameRenderer.getMainCamera().getPosition();
        return String.format(java.util.Locale.ROOT,
            "abs=%.3f,%.3f,%.3f rel=%.3f,%.3f,%.3f dist=%.3f",
            l.x, l.y, l.z, l.x - cam.x, l.y - cam.y, l.z - cam.z, l.distanceTo(cam));
    }

    private static String matrixLine(Matrix4f m) {
        return String.format(java.util.Locale.ROOT,
            "m00=%.4f m11=%.4f m22=%.6f m23=%.4f m32=%.6f m33=%.4f",
            m.m00(), m.m11(), m.m22(), m.m23(), m.m32(), m.m33());
    }

    /** Iris's config getter and its "shaders enabled" getter; null when Iris is not there. */
    private static final java.lang.reflect.Method[] IRIS = findIris();

    private static java.lang.reflect.Method[] findIris() {
        try {
            java.lang.reflect.Method config = Class.forName("net.irisshaders.iris.Iris").getMethod("getIrisConfig");
            return new java.lang.reflect.Method[] {config, config.getReturnType().getMethod("areShadersEnabled")};
        } catch (Throwable missing) {
            return null;
        }
    }

    static boolean irisShadersOn() {
        if (IRIS == null) {
            return false;
        }
        try {
            return (Boolean) IRIS[1].invoke(IRIS[0].invoke(null));
        } catch (Throwable ignored) {
            return false;
        }
    }
}
