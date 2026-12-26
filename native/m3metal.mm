#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <IOSurface/IOSurface.h>
#import <CoreVideo/CoreVideo.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl3.h>
#import <OpenGL/CGLIOSurface.h>
#import <jni.h>
#include <string.h>
#include <stdlib.h>
#include <os/lock.h>
#include <atomic>

#define GL_SILENCE_DEPRECATION 1

typedef struct {
    float invSize[2];
    float fogColor[3];
    float sunView[3];
    float exposure;
    float bloom;
    float rain;
    float water;
    float fxaa;
    float aces;
    float vignette;
    float saturation;
    float bloomThreshold;
    float ssao;
    float shadows;
    float farPlane;
    float invProj[16];
    float debugMode;
    float camPos[3];
    float sunWorld[3];
    float casterCount;
    float caster[24];
    float invView[16];
    float proj[16];
    float voxelOrigin[3];
    float voxelDim[3];
    float voxelReady;
    float relight;
    float deshade;
    float time;
    float cloudiness;
    float waterQuality;
    float reflections;
    float waves;
    float waterTint;
    float underwater;
    float waterColor[3];
    float entityCount;
    float entityData[96];
    float godRays;
    float glare;
    float lightMatrix[16];
    float shadowReady;
    float shadowTexel;
    float explosionCount;
    float explosionStrength;
    float explosionPad0;
    float explosionPad1;
    float explosionData[48];
    float giStrength;
    float aoQuality;
    float shadowQuality;
    float underwaterRays;
    float probeSize[2];
    float camSky;
    float pad0;
    float waterDistance;
    float waterMapReady;
    float waterMapCenter[2];
    float opaqueReady;
    float oceanTime;
    float wind;
    float windDir[2];
    float foamAmount;
    float camWaterClass;
    float camWaterType;
    float waterPad0;
    float waterTypes[72];
    float waterBodies[40];
    float oceanHeight;
    float seaY;
    float breaking;
    float swellScale;
    float stoneRelief;
    float puddleDt;
    float puddleRain;
    float puddleMax;
    float puddleTau;
    float puddleDry;
    float puddleLevel0;
    float puddleFilm0;
    float puddleSize;
    float wetness;
    float puddleForce;
    float rainMapReady;
    float puddleReset;
    float puddleFrame;
    float fallWobble;
    float fallStreaks;
    float rainDrops;
    float rainDropLength;
    float rainDropOpacity;
    float rainDropTint;
    float fallImpact;
    float camDepth;
    // Surf sets: breaker height of the biggest waves (blocks, 0 between
    // sets), seconds between sets and the surf clock (wraps after 64 sets),
    // then the rest of the surf settings (see Shaders.metal).
    float surfHeight;
    float surfEvery;
    float surfTime;
    float surfPeriod;
    float surfBreak;
    float surfSpread;
    float surfWaves;
    float surfTrigger;
    // Shader lab only: bit mask of passes and shader parts to skip (timing).
    float perfSkip;
    // Lighting grid over the frame, 1 at full resolution.
    float lightScale;
    // Whether any ground may be wet (RainPuddles.wetPossible).
    float wetActive;
    // Volumetric clouds (skyPass): deck base Y, thickness, type, drift speed
    // and direction, cirrus amount, march steps, edge erosion.
    float cloudBase;
    float cloudThick;
    float cloudType;
    float cloudWind;
    float cloudDir;
    float cirrus;
    float cloudSteps;
    float cloudDetail;
    // Colour grade of the picked look (ColorGrade.java), see Shaders.metal.
    float gradeTemp;
    float gradeTint;
    float gradeSat;
    float gradeVibrance;
    float gradeContrast;
    float gradeMid;
    float gradeBlack;
    float gradeHigh;
    float gradeShadowTint[3];
    float gradeLightTint[3];
    float gradeAmount;
    float gradePad;
    // Shadow penumbra and the distance the sun is traced for.
    float shadowSoft;
    float shadowDist;
    // Ray tracing: on, indirect strength, rays per probe, reach, reflections.
    float rtOn;
    float rtGi;
    float rtRays;
    float rtDist;
    float rtRefl;
    float seaNear;
    float reliefDistance;
    float cloudShadows;
    float worldKind;
    float hazeColor[3];
    float hazeEnd;
    float moonPhase;
    float stars;
    float aurora;
    float rainbow;
    float rimSea[32];
    float rimType;
    float farLand[24];
    float dof;
    float dofStop;
    float dofFocus;
    float dofBlades;
    float dofSamples;
    float boltKind[2];
    float rainHaze;
    float boltData[8];
    float lampGlow;
    float lampPad[3];
    float skyPhase;
    float skyWhole;
    float skyFull;
    float skyKeep;
    float skyMirror;
} Uniforms;

/** Per-dispatch settings of the ocean FFT passes; mirrors OceanStep in Shaders.metal. */
typedef struct {
    float time;
    float choppy;
    float dt;
    float foamDecay;
    float foamRare;
    float foamGain;
    float reset;
    float pad;
    float fold[4];
} OceanStep;

static const int kParamCount = 600;
/** Rain water per world column, 1024 x 1024 cells of 16 bytes (PuddleCell in Shaders.metal). */
static const int kPuddleSize = 1024;
/** Columns simulated around the camera per side. */
static const int kPuddleWindow = 512;
static const int kOceanN = 256;
static const int kOceanCascades = 3;

static NSString *gError;
static NSString *gDebugStats;
static NSString *gPixelStats;
static int gVoxelUploads;
static int gVoxelBytes;
static double gGpuMsAccum;
static double gGpuMsPeak;
static int gGpuFrames;
// Frame timings come in on Metal's completion thread.
static os_unfair_lock gGpuStatsLock = OS_UNFAIR_LOCK_INIT;
// The last frame's command buffer. nProcess waits for it before it sends in the
// next one, so at most one frame of Metal work is queued.
static id<MTLCommandBuffer> gInFlight;
// Lab switch: the old fully serial hand-off (glFinish, waitUntilCompleted).
static bool gStrictSync;

static void waitForGpu() {
    if (gInFlight) {
        [gInFlight waitUntilCompleted];
        gInFlight = nil;
    }
}
static id<MTLDevice> gDevice;
static id<MTLCommandQueue> gQueue;
static id<MTLLibrary> gLibrary;
static id<MTLComputePipelineState> gExtract;
static id<MTLComputePipelineState> gBlurH;
static id<MTLComputePipelineState> gBlurV;
static id<MTLComputePipelineState> gComposite;
static id<MTLComputePipelineState> gLightScene;
static id<MTLComputePipelineState> gSkyDomePass;
static id<MTLComputePipelineState> gCloudShadePass;
static id<MTLComputePipelineState> gCloudLightPass;
static id<MTLComputePipelineState> gCloudViewPass;
static id<MTLComputePipelineState> gCloudResolvePass;
static id<MTLComputePipelineState> gCloudOverPass;
static id<MTLComputePipelineState> gSeaBeamPass;
static id<MTLComputePipelineState> gSeaTracePass;
static id<MTLComputePipelineState> gSmoothEdges;
static id<MTLComputePipelineState> gRayPass;
static id<MTLComputePipelineState> gProbePass;
static id<MTLTexture> gProbeA;
static id<MTLTexture> gProbeB;
// Soft shadows and the ray traced light are filtered out of the probes into
// these before the lighting reads them (probeFilter).
static id<MTLComputePipelineState> gProbeFilter;
static id<MTLTexture> gProbeFA;
static id<MTLTexture> gProbeFB;
// The frame behind the translucent layer, lit on its own where the side of
// falling water shows it: its probes and its colour.
static id<MTLTexture> gBehindProbeA;
static id<MTLTexture> gBehindProbeB;
static id<MTLTexture> gBehindTex;
static IOSurfaceRef gInSurface;
static IOSurfaceRef gOutSurface;
static IOSurfaceRef gDepthSurface;
static id<MTLTexture> gInTex;
static id<MTLTexture> gOutTex;
static id<MTLTexture> gDepthTex;
static IOSurfaceRef gShadowSurface;
static id<MTLTexture> gShadowTex;
static GLuint gShadowGlTex;
static GLuint gShadowFbo;
static int gShadowSize;
static id<MTLTexture> gVoxelTex;
static id<MTLTexture> gPlantTex;
static id<MTLTexture> gAtlasTex;
static id<MTLBuffer> gPlantModels;
static id<MTLTexture> gWaterMapTex;
static id<MTLTexture> gOceanH0;
static id<MTLTexture> gOceanTmpA;
static id<MTLTexture> gOceanTmpB;
/** The choppy waves before they are resolved over the world: shift, height, foam. */
static id<MTLTexture> gOceanField;
/** Spread of the waves' folding per cascade at choppiness one, from the spectrum. */
static float gOceanFold[4];
static float gOceanFoldNext[4];
/** Lace, bubbles and billows of foam; tiles, built once. */
static id<MTLTexture> gFoamTex;
// Cross-sections of a breaking wave (breakerGen), made when the surf first
// comes on, and the surf over the water map, new every frame (surfMap). One
// empty texel each stands in while the surf is off.
static id<MTLTexture> gBreakerTex;
/** The noise white water is made of (lumpGen). */
static id<MTLTexture> gLumpTex;
static id<MTLTexture> gSurfTex;
static id<MTLTexture> gSurfLeftTex;
static id<MTLComputePipelineState> gSurfMapPass;
static id<MTLTexture> gNoBreaker;
static id<MTLTexture> gNoSurf;
static id<MTLTexture> gOceanWave;
/** Surface height per cascade, mipmapped like gOceanWave. */
static id<MTLTexture> gOceanHeight;
/** Per water map column: swell 0..1, surf travel time to the shore (s), smoothed depth, surf mask. */
static id<MTLTexture> gSwellTex;
/** Top block and precipitation per water map column, R16Uint (WaterMap). */
static id<MTLTexture> gRainMapTex;
static id<MTLBuffer> gPuddleCells;
static id<MTLComputePipelineState> gPuddlePass;
static id<MTLComputePipelineState> gOceanRows;
static id<MTLComputePipelineState> gOceanColumns;
static id<MTLComputePipelineState> gOceanResolve;
static id<MTLComputePipelineState> gOceanMips;
/** One view per mip level of the wave and height maps, for oceanMips. */
static NSArray<id<MTLTexture>> *gOceanWaveLevels;
static NSArray<id<MTLTexture>> *gOceanHeightLevels;
static bool gOceanFresh = true;
static bool gOceanHasSpectrum;
static float gOceanLastTime = -1.0f;
static IOSurfaceRef gOpaqueSurface;
static IOSurfaceRef gOpaqueDepthSurface;
static id<MTLTexture> gOpaqueTex;
static id<MTLTexture> gOpaqueDepthTex;
static GLuint gOpaqueGlTex;
static GLuint gOpaqueFbo;
static GLuint gOpaqueDepthGlTex;
static GLuint gOpaqueDepthFbo;
static bool gOpaqueCaptured;
static bool gOpaqueThisFrame;
static id<MTLTexture> gLitTex;
// How far each tile of gLitTex can see before the raised sea (seaBeam).
static id<MTLTexture> gSeaBeam;
// Where each pixel's ray meets the raised sea (seaTrace).
static id<MTLTexture> gSeaHit;
static const int kBeamTile = 8;
// Sky and clouds by direction, renewed bit by bit, and the sky without its
// clouds; see skyDome.
static id<MTLTexture> gSkyDome;
static id<MTLTexture> gClearDome;
static int gSkyFrame;
static int gSkyFastFrames;
// What the dome was made for: the sun, the weather, the cloud settings.
static float gSkyMade[16];
static id<MTLTexture> gCloudShade;
// The finished picture before edge smoothing.
static id<MTLTexture> gComposed;
// Depth of field, made when it is first switched on: the half size picture with
// the radius of each pixel's disc, tiles with the widest ones, and the blurred
// layers behind and in front of the focus. gLens holds the distance in focus.
static id<MTLTexture> gLensSrc;
static id<MTLTexture> gLensTiles[2];
static id<MTLTexture> gLensFar[2];
static id<MTLTexture> gLensNear[2];
static id<MTLBuffer> gLens;
static id<MTLComputePipelineState> gLensFocusPass;
static id<MTLComputePipelineState> gLensPrepPass;
static id<MTLComputePipelineState> gLensTilesPass;
static id<MTLComputePipelineState> gLensReachPass;
static id<MTLComputePipelineState> gLensGatherPass;
static id<MTLComputePipelineState> gLensFillPass;
// Explosions and lightning: what ExplosionFx and LightningFx sent for this
// frame, and the volumes and passes that draw it. Made on first use.
static const int kBlastSlots = 4;
static const int kBlastCells = 64;
static const int kBlastShadeCells = 32;
static const int kBlastHeader = kBlastSlots * 20;
static id<MTLBuffer> gBlastData;
static int gBlastCount;
static id<MTLBuffer> gGlowLines;
static int gGlowCount;
static id<MTLTexture> gBlastVolume;
static id<MTLTexture> gBlastLight;
static id<MTLTexture> gBlastTex;
static id<MTLTexture> gBlastWhere;
static id<MTLTexture> gBlastFar;
static id<MTLComputePipelineState> gBlastFieldPass;
static id<MTLComputePipelineState> gBlastShadePass;
static id<MTLComputePipelineState> gBlastMarchPass;
static id<MTLComputePipelineState> gBlastOverPass;
static id<MTLRenderPipelineState> gGlowPass;
static id<MTLRenderPipelineState> gFlashPass;
// Tiling noise maps for the clouds, generated once at init.
static id<MTLTexture> gCloudWeather;
static id<MTLTexture> gCloudShape;
static id<MTLTexture> gCloudDetail;
static id<MTLTexture> gCirrusTex;
// Sunlight and skylight inside the clouds, three boxes of cells around the
// camera, each three times as wide as the one before; see cloudLightFill.
static id<MTLTexture> gCloudLight[3];
static const NSUInteger kCloudLightAcross = 160;
static bool gCloudLightWhole = true;
// The clouds in view: this frame's rays, how far away they are, and the whole
// picture of this frame and the last one; see cloudView and cloudResolve.
static id<MTLTexture> gCloudRays;
static id<MTLTexture> gCloudWhere;
static id<MTLTexture> gCloudPicture[2];
static int gCloudTurn;
static bool gCloudPictureKnown;
static id<MTLTexture> gRayTex;
static id<MTLTexture> gBloomA;
static id<MTLTexture> gBloomB;
static GLuint gInGlTex;
static GLuint gOutGlTex;
static GLuint gDepthGlTex;
static GLuint gInFbo;
static GLuint gOutFbo;
static GLuint gDepthFbo;
static GLuint gDepthProg;
static GLuint gColorProg;
// Colour and packed depth in one draw: two targets, one render pass.
static GLuint gPairProg;
static GLint gPairColorLoc;
static GLint gPairDepthLoc;
static GLuint gInPairFbo;
static GLuint gOpaquePairFbo;
static GLuint gDepthVao;
static GLint gDepthLoc;
static GLint gColorLoc;
static GLuint gDepthCopyTex;
static GLuint gDepthCopyFbo;
static int gWidth;
static int gHeight;
static float *gDepthScratch;
static int gDepthScratchCount;

static void probeSurface(IOSurfaceRef surface, int x, int y, unsigned char *out) {
    out[0] = 0;
    out[1] = 0;
    out[2] = 0;
    out[3] = 0;
    if (!surface) {
        return;
    }
    IOSurfaceLock(surface, kIOSurfaceLockReadOnly, NULL);
    unsigned char *base = (unsigned char *)IOSurfaceGetBaseAddress(surface);
    size_t bpr = IOSurfaceGetBytesPerRow(surface);
    if (base) {
        unsigned char *px = base + (size_t)y * bpr + (size_t)x * 4;
        out[0] = px[2];
        out[1] = px[1];
        out[2] = px[0];
        out[3] = px[3];
    }
    IOSurfaceUnlock(surface, kIOSurfaceLockReadOnly, NULL);
}

static unsigned surfaceMax(IOSurfaceRef surface, int w, int h) {
    if (!surface || w <= 1 || h <= 1) {
        return 0;
    }
    unsigned best = 0;
    IOSurfaceLock(surface, kIOSurfaceLockReadOnly, NULL);
    unsigned char *base = (unsigned char *)IOSurfaceGetBaseAddress(surface);
    size_t bpr = IOSurfaceGetBytesPerRow(surface);
    if (base) {
        for (int gy = 0; gy < 9; gy++) {
            for (int gx = 0; gx < 9; gx++) {
                int x = gx * (w - 1) / 8;
                int y = gy * (h - 1) / 8;
                unsigned char *px = base + (size_t)y * bpr + (size_t)x * 4;
                unsigned v = px[0] > px[1] ? px[0] : px[1];
                if (px[2] > v) {
                    v = px[2];
                }
                if (v > best) {
                    best = v;
                }
            }
        }
    }
    IOSurfaceUnlock(surface, kIOSurfaceLockReadOnly, NULL);
    return best;
}

static unsigned glMaxOfFbo(GLuint fbo, int w, int h) {
    if (!fbo || w <= 1 || h <= 1) {
        return 0;
    }
    GLint prevRead = 0;
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &prevRead);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, fbo);
    unsigned best = 0;
    for (int gy = 0; gy < 5; gy++) {
        for (int gx = 0; gx < 5; gx++) {
            unsigned char px[4] = {0, 0, 0, 0};
            glReadPixels(gx * (w - 1) / 4, gy * (h - 1) / 4, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, px);
            unsigned v = px[0] > px[1] ? px[0] : px[1];
            if (px[2] > v) {
                v = px[2];
            }
            if (v > best) {
                best = v;
            }
        }
    }
    glBindFramebuffer(GL_READ_FRAMEBUFFER, prevRead);
    return best;
}

static void setError(NSString *message) {
    gError = message;
}

static void deleteGl(GLuint *tex, GLuint *fbo) {
    if (*fbo) {
        glDeleteFramebuffers(1, fbo);
        *fbo = 0;
    }
    if (*tex) {
        glDeleteTextures(1, tex);
        *tex = 0;
    }
}

static GLuint compileShader(GLenum type, const char *src) {
    GLuint sh = glCreateShader(type);
    glShaderSource(sh, 1, &src, nullptr);
    glCompileShader(sh);
    GLint ok = 0;
    glGetShaderiv(sh, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        char log[512];
        glGetShaderInfoLog(sh, 512, nullptr, log);
        setError([NSString stringWithUTF8String:log]);
        glDeleteShader(sh);
        return 0;
    }
    return sh;
}

static bool compileDepthProgram() {
    const char *vert =
        "#version 410 core\n"
        "void main(){\n"
        "  vec2 p = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);\n"
        "  gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);\n"
        "}\n";
    const char *frag =
        "#version 410 core\n"
        "uniform sampler2D uDepth;\n"
        "out vec4 fragColor;\n"
        "void main(){\n"
        "  float z = texelFetch(uDepth, ivec2(gl_FragCoord.xy), 0).r;\n"
        "  z = min(z, 0.99999994);\n"
        "  vec3 enc = fract(z * vec3(1.0, 255.0, 65025.0));\n"
        "  enc -= enc.yzz * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0);\n"
        "  fragColor = vec4(enc, 1.0);\n"
        "}\n";
    GLuint vs = compileShader(GL_VERTEX_SHADER, vert);
    GLuint fs = compileShader(GL_FRAGMENT_SHADER, frag);
    if (!vs || !fs) {
        return false;
    }
    gDepthProg = glCreateProgram();
    glAttachShader(gDepthProg, vs);
    glAttachShader(gDepthProg, fs);
    glLinkProgram(gDepthProg);
    glDeleteShader(vs);
    glDeleteShader(fs);
    GLint ok = 0;
    glGetProgramiv(gDepthProg, GL_LINK_STATUS, &ok);
    if (!ok) {
        setError(@"depth pack link failed");
        return false;
    }
    gDepthLoc = glGetUniformLocation(gDepthProg, "uDepth");
    glGenVertexArrays(1, &gDepthVao);
    const char *cvert =
        "#version 410 core\n"
        "void main(){\n"
        "  vec2 p = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);\n"
        "  gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);\n"
        "}\n";
    const char *cfrag =
        "#version 410 core\n"
        "uniform sampler2D uColor;\n"
        "out vec4 fragColor;\n"
        "void main(){\n"
        "  fragColor = texelFetch(uColor, ivec2(gl_FragCoord.xy), 0);\n"
        "}\n";
    GLuint cvs = compileShader(GL_VERTEX_SHADER, cvert);
    GLuint cfs = compileShader(GL_FRAGMENT_SHADER, cfrag);
    if (!cvs || !cfs) {
        return false;
    }
    gColorProg = glCreateProgram();
    glAttachShader(gColorProg, cvs);
    glAttachShader(gColorProg, cfs);
    glLinkProgram(gColorProg);
    glDeleteShader(cvs);
    glDeleteShader(cfs);
    glGetProgramiv(gColorProg, GL_LINK_STATUS, &ok);
    if (!ok) {
        setError(@"color copy link failed");
        return false;
    }
    gColorLoc = glGetUniformLocation(gColorProg, "uColor");
    const char *pfrag =
        "#version 410 core\n"
        "uniform sampler2D uColor;\n"
        "uniform sampler2D uDepth;\n"
        "layout(location = 0) out vec4 outColor;\n"
        "layout(location = 1) out vec4 outDepth;\n"
        "void main(){\n"
        "  ivec2 at = ivec2(gl_FragCoord.xy);\n"
        "  outColor = texelFetch(uColor, at, 0);\n"
        "  float z = min(texelFetch(uDepth, at, 0).r, 0.99999994);\n"
        "  vec3 enc = fract(z * vec3(1.0, 255.0, 65025.0));\n"
        "  enc -= enc.yzz * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0);\n"
        "  outDepth = vec4(enc, 1.0);\n"
        "}\n";
    GLuint pvs = compileShader(GL_VERTEX_SHADER, cvert);
    GLuint pfs = compileShader(GL_FRAGMENT_SHADER, pfrag);
    if (pvs && pfs) {
        gPairProg = glCreateProgram();
        glAttachShader(gPairProg, pvs);
        glAttachShader(gPairProg, pfs);
        glLinkProgram(gPairProg);
        glDeleteShader(pvs);
        glDeleteShader(pfs);
        glGetProgramiv(gPairProg, GL_LINK_STATUS, &ok);
        if (ok) {
            gPairColorLoc = glGetUniformLocation(gPairProg, "uColor");
            gPairDepthLoc = glGetUniformLocation(gPairProg, "uDepth");
        } else {
            // The single copies still work.
            glDeleteProgram(gPairProg);
            gPairProg = 0;
        }
    }
    return true;
}

/** One framebuffer over a colour and a depth surface, or 0 when the driver refuses. */
static GLuint pairFbo(GLuint colorTex, GLuint depthTex) {
    if (!gPairProg) {
        return 0;
    }
    GLuint fbo = 0;
    glGenFramebuffers(1, &fbo);
    glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_RECTANGLE, colorTex, 0);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT1, GL_TEXTURE_RECTANGLE, depthTex, 0);
    const GLenum both[2] = {GL_COLOR_ATTACHMENT0, GL_COLOR_ATTACHMENT1};
    glDrawBuffers(2, both);
    bool complete = glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    if (!complete) {
        glDeleteFramebuffers(1, &fbo);
        return 0;
    }
    return fbo;
}

static bool bindSurface(IOSurfaceRef surface, GLuint *tex, GLuint *fbo, int w, int h) {
    CGLContextObj ctx = CGLGetCurrentContext();
    if (!ctx) {
        setError(@"no CGL context");
        return false;
    }
    deleteGl(tex, fbo);
    glGenTextures(1, tex);
    glBindTexture(GL_TEXTURE_RECTANGLE, *tex);
    glTexParameteri(GL_TEXTURE_RECTANGLE, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_RECTANGLE, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    CGLError cgl = CGLTexImageIOSurface2D(
        ctx,
        GL_TEXTURE_RECTANGLE,
        GL_RGBA,
        w,
        h,
        GL_BGRA,
        GL_UNSIGNED_INT_8_8_8_8_REV,
        surface,
        0
    );
    if (cgl != kCGLNoError) {
        setError([NSString stringWithFormat:@"CGLTexImageIOSurface2D %d", (int)cgl]);
        return false;
    }
    glGenFramebuffers(1, fbo);
    glBindFramebuffer(GL_FRAMEBUFFER, *fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_RECTANGLE, *tex, 0);
    GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glBindTexture(GL_TEXTURE_RECTANGLE, 0);
    if (status != GL_FRAMEBUFFER_COMPLETE) {
        setError([NSString stringWithFormat:@"IOSurface FBO %u", (unsigned)status]);
        return false;
    }
    return true;
}

static IOSurfaceRef makeSurface(int w, int h) {
    NSDictionary *props = @{
        (id)kIOSurfaceWidth: @(w),
        (id)kIOSurfaceHeight: @(h),
        (id)kIOSurfaceBytesPerElement: @4,
        (id)kIOSurfacePixelFormat: @(kCVPixelFormatType_32BGRA)
    };
    return IOSurfaceCreate((__bridge CFDictionaryRef)props);
}

static id<MTLTexture> metalFromSurface(IOSurfaceRef surface, int w, int h) {
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm
                                                                                    width:(NSUInteger)w
                                                                                   height:(NSUInteger)h
                                                                                mipmapped:NO];
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    desc.storageMode = MTLStorageModeShared;
    return [gDevice newTextureWithDescriptor:desc iosurface:surface plane:0];
}

static id<MTLTexture> privateTexOf(MTLPixelFormat format, int w, int h) {
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:format
                                                                                    width:(NSUInteger)w
                                                                                   height:(NSUInteger)h
                                                                                mipmapped:NO];
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    desc.storageMode = MTLStorageModePrivate;
    return [gDevice newTextureWithDescriptor:desc];
}

/** One texel per tile of a light pass this big; see seaBeam. */
static id<MTLTexture> beamTexFor(int w, int h) {
    return privateTexOf(MTLPixelFormatR32Float, (w + kBeamTile - 1) / kBeamTile, (h + kBeamTile - 1) / kBeamTile);
}

static id<MTLTexture> hdrTex(int w, int h) {
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float
                                                                                    width:(NSUInteger)w
                                                                                   height:(NSUInteger)h
                                                                                mipmapped:NO];
    // Lines of light are drawn into the lit picture.
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite | MTLTextureUsageRenderTarget;
    desc.storageMode = MTLStorageModePrivate;
    return [gDevice newTextureWithDescriptor:desc];
}

static id<MTLTexture> privateTex(int w, int h) {
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float
                                                                                    width:(NSUInteger)w
                                                                                   height:(NSUInteger)h
                                                                                mipmapped:NO];
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    desc.storageMode = MTLStorageModePrivate;
    return [gDevice newTextureWithDescriptor:desc];
}

/** One view per mip level of an array texture, so a kernel can write a level from the one above. */
static NSArray<id<MTLTexture>> *mipViews(id<MTLTexture> tex) {
    NSMutableArray<id<MTLTexture>> *views = [NSMutableArray new];
    for (NSUInteger level = 0; level < tex.mipmapLevelCount; level++) {
        id<MTLTexture> view = [tex newTextureViewWithPixelFormat:tex.pixelFormat
                                                     textureType:tex.textureType
                                                          levels:NSMakeRange(level, 1)
                                                          slices:NSMakeRange(0, tex.arrayLength)];
        if (!view) {
            return nil;
        }
        [views addObject:view];
    }
    return views;
}

// The big kernels, built again for the state of the frame (Shaders.metal,
// "variants"). Compiled in the background on first use; the general kernel
// runs until then.
enum FrameState : uint32_t {
    kStateUnderwater = 1,
    kStateRayTracing = 2,
    kStateRain = 4,
    kStateWet = 8,
    kStateSurf = 16,
    kStateExplosions = 32,
    kStateBehind = 64,
    kStateSea = 128,
    kStateLoaded = 256
};

static NSMutableDictionary<NSString *, id> *gVariants;
static os_unfair_lock gVariantLock = OS_UNFAIR_LOCK_INIT;

static MTLFunctionConstantValues *variantConstants(bool variant, uint32_t state) {
    MTLFunctionConstantValues *values = [MTLFunctionConstantValues new];
    [values setConstantValue:&variant type:MTLDataTypeBool atIndex:0];
    [values setConstantValue:&state type:MTLDataTypeUInt atIndex:1];
    return values;
}

static id<MTLFunction> generalFunction(NSString *name) {
    return [gLibrary newFunctionWithName:name constantValues:variantConstants(false, 0) error:nil];
}

static id<MTLComputePipelineState> variantFor(NSString *name, uint32_t state, id<MTLComputePipelineState> general) {
    if (!(state & kStateLoaded)) {
        return general;
    }
    NSString *key = [NSString stringWithFormat:@"%@.%u", name, state];
    os_unfair_lock_lock(&gVariantLock);
    if (!gVariants) {
        gVariants = [NSMutableDictionary new];
    }
    id known = gVariants[key];
    if (!known) {
        gVariants[key] = [NSNull null];
    }
    os_unfair_lock_unlock(&gVariantLock);
    if (known) {
        return known == [NSNull null] ? general : (id<MTLComputePipelineState>)known;
    }
    [gLibrary newFunctionWithName:name
                   constantValues:variantConstants(true, state)
                completionHandler:^(id<MTLFunction> fn, NSError *) {
        if (!fn) {
            return;
        }
        [gDevice newComputePipelineStateWithFunction:fn
                                   completionHandler:^(id<MTLComputePipelineState> pso, NSError *) {
            if (pso) {
                os_unfair_lock_lock(&gVariantLock);
                gVariants[key] = pso;
                os_unfair_lock_unlock(&gVariantLock);
            }
        }];
    }];
    return general;
}

// What the last frame showed (lightScene writes it), so work nobody would see
// is left out: the ocean simulation without a water surface in view, the pass
// behind falling water without a fall. Read once the GPU is done with that
// frame; a surface coming into view is one frame late.
static id<MTLBuffer> gSeen;
static id<MTLTexture> gNothingBehind;
static int gFramesSinceWater;
static int gFramesSinceFall;
static int gFramesSinceCloudedLand;

// Lab timing (perfSkip bit 32768): one encoder per pass with a GPU timestamp at
// either end. Costs a little itself, so it is off in play.
static const int kMaxTimedPasses = 32;
struct PassNames {
    const char *at[kMaxTimedPasses] = {};
};
static id<MTLCounterSampleBuffer> gPassSamples[2];
static int gPassSampleTurn;
static double gPassMs[kMaxTimedPasses];
static PassNames gPassNames;
static int gPassFrames;

static id<MTLCounterSampleBuffer> passSamples() {
    gPassSampleTurn ^= 1;
    if (!gPassSamples[gPassSampleTurn]) {
        MTLCounterSampleBufferDescriptor *desc = [MTLCounterSampleBufferDescriptor new];
        for (id<MTLCounterSet> set in gDevice.counterSets) {
            if ([set.name isEqualToString:MTLCommonCounterSetTimestamp]) {
                desc.counterSet = set;
            }
        }
        desc.storageMode = MTLStorageModeShared;
        desc.sampleCount = kMaxTimedPasses * 2;
        if (desc.counterSet && [gDevice supportsCounterSampling:MTLCounterSamplingPointAtStageBoundary]) {
            gPassSamples[gPassSampleTurn] = [gDevice newCounterSampleBufferWithDescriptor:desc error:nil];
        }
    }
    return gPassSamples[gPassSampleTurn];
}

/**
 * The frame's compute passes. All of them share one encoder; only while
 * timing does each get its own, and then the bindings carry over. The encoder
 * is concurrent: passes overlap on the GPU unless barrier() stands between
 * them, so call it before a pass that reads what an earlier one wrote.
 */
static const int kTextureSlots = 25;
/** Cells along one side of the surf map; the water map it lies over wraps the same way. */
static const int kSurfMapSize = 1024;
static const MTLSize kGroupSize = {16, 16, 1};
/** Blocks per metre of the clouds; as CloudLayer.scale in Shaders.metal. */
static float cloudScale(const Uniforms &u) {
    return fmaxf(u.cloudBase - 64.0f, 60.0f) / 1000.0f;
}

/**
 * Sizes the sky dome for the cloud quality and decides whether it can go on
 * being renewed bit by bit. A jump of the sun or the weather, a changed cloud
 * setting or a long teleport lets the whole map follow within four frames.
 */
static void prepareSky(Uniforms &u) {
    NSUInteger size = u.cloudSteps >= 72.0f ? 1536 : u.cloudSteps < 40.0f ? 768 : 1024;
    if (!gSkyDome || gSkyDome.width != size) {
        gSkyDome = hdrTex((int)size, (int)size);
        gClearDome = hdrTex((int)size, (int)size);
        gSkyFastFrames = 4;
    }
    if (!gCloudShade) {
        MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR16Float
                                                                                        width:128
                                                                                       height:128
                                                                                    mipmapped:NO];
        desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
        desc.storageMode = MTLStorageModePrivate;
        gCloudShade = [gDevice newTextureWithDescriptor:desc];
    }
    // The whole sphere once there may be clouds below as well. Some blocks of
    // play, or a player bobbing at the border would redo the map all the time.
    static bool full = false;
    full = u.worldKind > 0.5f || u.camPos[1] > u.cloudBase * (full ? 0.66f : 0.7f);
    float length = sqrtf(u.sunWorld[0] * u.sunWorld[0] + u.sunWorld[1] * u.sunWorld[1] + u.sunWorld[2] * u.sunWorld[2]);
    length = fmaxf(length, 1.0e-6f);
    const float now[16] = {
        u.sunWorld[0] / length, u.sunWorld[1] / length, u.sunWorld[2] / length, u.rain,
        u.cloudiness, u.cloudBase, u.cloudThick, u.cloudType, u.cloudWind, u.cloudDir, u.cirrus, u.cloudDetail,
        u.camPos[0], u.camPos[1], u.camPos[2], u.worldKind * 2.0f + (full ? 1.0f : 0.0f)};
    // Steps a running game stays under between two frames.
    const float slack[16] = {
        0.01f, 0.01f, 0.01f, 0.06f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 60.0f, 60.0f, 60.0f, 0.0f};
    for (int i = 0; i < 16; i++) {
        if (!(fabsf(now[i] - gSkyMade[i]) <= slack[i])) {
            gSkyFastFrames = 4;
            gCloudLightWhole = true;
        }
        gSkyMade[i] = now[i];
    }
    // How many texels of the map the clouds overhead move from one frame to
    // the next: too far, and a renewed texel must not be averaged with what
    // it held.
    static float lastCam[3];
    static float lastTime;
    float move = sqrtf((u.camPos[0] - lastCam[0]) * (u.camPos[0] - lastCam[0])
                       + (u.camPos[1] - lastCam[1]) * (u.camPos[1] - lastCam[1])
                       + (u.camPos[2] - lastCam[2]) * (u.camPos[2] - lastCam[2]))
        + u.cloudWind * cloudScale(u) * fmaxf(0.0f, fminf(u.time - lastTime, 0.1f));
    memcpy(lastCam, u.camPos, sizeof(lastCam));
    lastTime = u.time;
    float drift = move / fmaxf(fabsf(u.cloudBase - u.camPos[1]), 40.0f) * (float)size / (float)M_PI;
    gSkyFrame = (gSkyFrame + 1) & 1023;
    u.skyPhase = (float)gSkyFrame;
    u.skyWhole = gSkyFastFrames > 0 ? 1.0f : 0.0f;
    u.skyFull = full ? 1.0f : 0.0f;
    u.skyKeep = drift > 0.5f ? 0.0f : 0.5f;
    u.skyMirror = gFramesSinceWater < 8 ? 1.0f : 0.0f;
    if (gSkyFastFrames > 0) {
        gSkyFastFrames--;
    }
}

/** Mirrors CloudStep in Shaders.metal. */
struct CloudStep {
    float wasInvView[16];
    float wasProj[16];
    float drift[2];
    float turn;
    float restart;
    float halved;
    float pad[3];   // the shader's struct ends on 16 bytes
};

/**
 * The textures for the clouds in view and what the passes must know about the
 * frame before. False when they are not drawn: under water, in the Nether and
 * the End, with clouds off.
 */
static bool prepareCloudView(const Uniforms &u, CloudStep &step) {
    static float lastInvView[16];
    static float lastProj[16];
    static float lastTime;
    bool drawn = u.cloudiness > 0.01f && u.worldKind < 0.5f && u.water < 0.5f && gLitTex;
    if (drawn) {
        // Clouds are soft: the picture needs no more than so many pixels. LOW
        // spares some more, the rays per frame go with it.
        float share = u.cloudSteps < 40.0f ? 3.0f : u.cloudSteps < 72.0f ? 2.5f : 2.0f;
        int w = (int)ceilf((float)gLitTex.width / share);
        int h = (int)ceilf((float)gLitTex.height / share);
        if (!gCloudPicture[0] || (int)gCloudPicture[0].width != w || (int)gCloudPicture[0].height != h) {
            gCloudPicture[0] = hdrTex(w, h);
            gCloudPicture[1] = hdrTex(w, h);
            gCloudRays = hdrTex((w + 1) / 2, (h + 1) / 2);
            gCloudWhere = privateTexOf(MTLPixelFormatRG16Float, (w + 1) / 2, (h + 1) / 2);
            gCloudPictureKnown = false;
        }
        drawn = gCloudPicture[0] && gCloudPicture[1] && gCloudRays && gCloudWhere;
    }
    float passed = u.time - lastTime;
    float moved = u.cloudWind * cloudScale(u) * passed;
    step.drift[0] = cosf(u.cloudDir) * moved;
    step.drift[1] = sinf(u.cloudDir) * moved;
    gCloudTurn = (gCloudTurn + 1) & 1023;
    step.turn = (float)gCloudTurn;
    // Rays left over from the last frame point where the view was then. While
    // it turns by more than half a ray they would weave a net into the clouds.
    float turned = 0.0f;
    for (int i = 0; i < 12; i++) {
        turned = fmaxf(turned, fabsf(u.invView[i] - lastInvView[i]));
    }
    float went = 0.0f;
    for (int i = 12; i < 15; i++) {
        went += fabsf(u.invView[i] - lastInvView[i]);
    }
    float near = fmaxf(fmaxf(u.cloudBase - u.camPos[1], u.camPos[1] - u.cloudBase - u.cloudThick), 60.0f);
    float rays = (turned + went / near) * u.proj[5] * 0.5f * (gCloudRays ? (float)gCloudRays.height : 0.0f);
    step.halved = u.cloudSteps < 72.0f && gCloudPictureKnown && u.skyWhole < 0.5f && fabsf(passed) <= 1.0f && rays < 0.5f
        ? 1.0f : 0.0f;
    step.restart = !gCloudPictureKnown || u.skyWhole > 0.5f || fabsf(passed) > 1.0f ? 1.0f : 0.0f;
    memcpy(step.wasInvView, lastInvView, sizeof(lastInvView));
    memcpy(step.wasProj, lastProj, sizeof(lastProj));
    memcpy(lastInvView, u.invView, sizeof(lastInvView));
    memcpy(lastProj, u.proj, sizeof(lastProj));
    lastTime = u.time;
    gCloudPictureKnown = drawn;
    return drawn;
}

/** The textures of the depth of field, in half the size of the lit picture. */
static bool prepareLens(void) {
    int w = ((int)gLitTex.width + 1) / 2;
    int h = ((int)gLitTex.height + 1) / 2;
    if (!gLensSrc || (int)gLensSrc.width != w || (int)gLensSrc.height != h) {
        gLensSrc = hdrTex(w, h);
        for (int i = 0; i < 2; i++) {
            gLensTiles[i] = privateTexOf(MTLPixelFormatRG16Float, (w + 15) / 16, (h + 15) / 16);
            gLensFar[i] = hdrTex(w, h);
            gLensNear[i] = hdrTex(w, h);
        }
    }
    return gLensSrc && gLensTiles[0] && gLensTiles[1] && gLensFar[0] && gLensFar[1] && gLensNear[0] && gLensNear[1];
}

/** Volumes for the blasts and the half size picture they are marched into. */
static bool prepareBlasts(void) {
    for (int i = 0; i < 2; i++) {
        __strong id<MTLTexture> &volume = i == 0 ? gBlastVolume : gBlastLight;
        if (!volume) {
            NSUInteger n = (NSUInteger)(i == 0 ? kBlastCells : kBlastShadeCells);
            MTLTextureDescriptor *desc = [MTLTextureDescriptor new];
            desc.textureType = MTLTextureType3D;
            desc.pixelFormat = MTLPixelFormatRGBA16Float;
            desc.width = n;
            desc.height = n;
            desc.depth = n * kBlastSlots;
            desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
            desc.storageMode = MTLStorageModePrivate;
            volume = [gDevice newTextureWithDescriptor:desc];
        }
    }
    int w = ((int)gLitTex.width + 1) / 2;
    int h = ((int)gLitTex.height + 1) / 2;
    if (!gBlastTex || (int)gBlastTex.width != w || (int)gBlastTex.height != h
        || gBlastFar.width != gLitTex.width || gBlastFar.height != gLitTex.height) {
        gBlastTex = hdrTex(w, h);
        gBlastWhere = privateTexOf(MTLPixelFormatR32Float, w, h);
        gBlastFar = privateTexOf(MTLPixelFormatR32Float, (int)gLitTex.width, (int)gLitTex.height);
    }
    return gBlastVolume && gBlastLight && gBlastTex && gBlastWhere && gBlastFar;
}

struct Passes {
    id<MTLCommandBuffer> cmd;
    id<MTLComputeCommandEncoder> enc;
    id<MTLCounterSampleBuffer> samples;
    id<MTLTexture> textures[kTextureSlots];
    id<MTLBuffer> buffers[8];
    const Uniforms *uniforms;
    float kind = 0.0f;
    PassNames names;
    int count = 0;

    void texture(id<MTLTexture> tex, int index) {
        textures[index] = tex;
        if (enc) {
            [enc setTexture:tex atIndex:(NSUInteger)index];
        }
    }

    void buffer(id<MTLBuffer> buf, int index) {
        buffers[index] = buf;
        if (enc) {
            [enc setBuffer:buf offset:0 atIndex:(NSUInteger)index];
        }
    }

    void passKind(float value) {
        kind = value;
        if (enc) {
            [enc setBytes:&kind length:sizeof(float) atIndex:3];
        }
    }

    void end() {
        if (enc) {
            [enc endEncoding];
            enc = nil;
        }
    }

    void begin(const char *name) {
        if (enc && (!samples || count >= kMaxTimedPasses)) {
            return;
        }
        end();
        if (samples && count < kMaxTimedPasses) {
            MTLComputePassDescriptor *desc = [MTLComputePassDescriptor computePassDescriptor];
            desc.sampleBufferAttachments[0].sampleBuffer = samples;
            desc.sampleBufferAttachments[0].startOfEncoderSampleIndex = (NSUInteger)count * 2;
            desc.sampleBufferAttachments[0].endOfEncoderSampleIndex = (NSUInteger)count * 2 + 1;
            desc.dispatchType = MTLDispatchTypeConcurrent;
            names.at[count++] = name;
            enc = [cmd computeCommandEncoderWithDescriptor:desc];
        } else {
            enc = [cmd computeCommandEncoderWithDispatchType:MTLDispatchTypeConcurrent];
        }
        [enc setBytes:uniforms length:sizeof(Uniforms) atIndex:0];
        [enc setBytes:&kind length:sizeof(float) atIndex:3];
        for (int i = 0; i < kTextureSlots; i++) {
            if (textures[i]) {
                [enc setTexture:textures[i] atIndex:(NSUInteger)i];
            }
        }
        for (int i = 1; i < 8; i++) {
            if (buffers[i]) {
                [enc setBuffer:buffers[i] offset:0 atIndex:(NSUInteger)i];
            }
        }
    }

    void run(const char *name, id<MTLComputePipelineState> pso, int w, int h) {
        begin(name);
        [enc setComputePipelineState:pso];
        [enc dispatchThreads:MTLSizeMake((NSUInteger)w, (NSUInteger)h, 1) threadsPerThreadgroup:kGroupSize];
    }

    void barrier() {
        if (enc) {
            [enc memoryBarrierWithScope:MTLBarrierScopeTextures | MTLBarrierScopeBuffers];
        }
    }

    /** Adds this frame's pass times to the running sums once the GPU is done. */
    void collect() {
        if (!samples || count == 0) {
            return;
        }
        int n = count;
        id<MTLCounterSampleBuffer> buf = samples;
        PassNames passNames = names;
        [cmd addCompletedHandler:^(id<MTLCommandBuffer>) {
            NSData *data = [buf resolveCounterRange:NSMakeRange(0, (NSUInteger)n * 2)];
            if (data.length < sizeof(MTLCounterResultTimestamp) * (NSUInteger)n * 2) {
                return;
            }
            const MTLCounterResultTimestamp *t = (const MTLCounterResultTimestamp *)data.bytes;
            os_unfair_lock_lock(&gGpuStatsLock);
            for (int i = 0; i < n; i++) {
                if (gPassNames.at[i] != passNames.at[i]) {
                    memset(gPassMs, 0, sizeof(gPassMs));
                    gPassNames = passNames;
                    gPassFrames = 0;
                }
            }
            for (int i = 0; i < n; i++) {
                uint64_t a = t[i * 2].timestamp;
                uint64_t b = t[i * 2 + 1].timestamp;
                if (a != MTLCounterErrorValue && b != MTLCounterErrorValue && b > a) {
                    gPassMs[i] += (double)(b - a) / 1.0e6;
                }
            }
            gPassFrames++;
            os_unfair_lock_unlock(&gGpuStatsLock);
        }];
    }
};

/**
 * Renews the light inside the clouds. A column is a long march of its own that
 * takes its time however few there are, so nothing should wait for them.
 */
static void encodeCloudLight(Passes &pass, const Uniforms &u, bool whole) {
    MTLSize columns = whole ? MTLSizeMake(kCloudLightAcross, kCloudLightAcross, 1)
                            : MTLSizeMake(kCloudLightAcross / 16, kCloudLightAcross / 8, 1);
    pass.texture(gCloudWeather, 1);
    pass.texture(gCloudShape, 2);
    pass.texture(gCloudDetail, 3);
    pass.begin("cloudLight");
    [pass.enc setComputePipelineState:gCloudLightPass];
    // One box a frame keeps up with the drifting clouds and with a walk. In
    // fast flight the boxes have to follow the player.
    static float lastX, lastZ, lastTime;
    float passed = u.time - lastTime;
    float dx = u.camPos[0] - lastX, dz = u.camPos[2] - lastZ;
    bool fast = whole || !(passed > 0.0f) || dx * dx + dz * dz > 225.0f * passed * passed;
    lastX = u.camPos[0];
    lastZ = u.camPos[2];
    lastTime = u.time;
    for (int i = 0; i < 3; i++) {
        if (!fast && (int)u.skyPhase % 3 != i) {
            continue;
        }
        const float box[3] = {(float)i, fast ? u.skyPhase : floorf(u.skyPhase / 3.0f), whole ? 1.0f : 0.0f};
        pass.texture(gCloudLight[i], 0);
        [pass.enc setBytes:box length:sizeof(box) atIndex:5];
        [pass.enc dispatchThreads:columns threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
    }
    gCloudLightWhole = false;
}

static float readDepthAt(GLuint fbo, int x, int y) {
    float z = -1.0f;
    glBindFramebuffer(GL_READ_FRAMEBUFFER, fbo);
    glReadPixels(x, y, 1, 1, GL_DEPTH_COMPONENT, GL_FLOAT, &z);
    return z;
}

static void copyColorInto(GLuint targetFbo, GLuint colorTex, int w, int h) {
    if (!gColorProg || !targetFbo || colorTex == 0) {
        return;
    }
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_BLEND);
    glDisable(GL_CULL_FACE);
    glBindFramebuffer(GL_FRAMEBUFFER, targetFbo);
    glDrawBuffer(GL_COLOR_ATTACHMENT0);
    glViewport(0, 0, w, h);
    glUseProgram(gColorProg);
    glUniform1i(gColorLoc, 0);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, colorTex);
    glBindVertexArray(gDepthVao);
    glDrawArrays(GL_TRIANGLES, 0, 3);
}

static void copyColorFromTex(GLuint colorTex, int w, int h) {
    copyColorInto(gInFbo, colorTex, w, h);
}

static void packDepthInto(GLuint targetFbo, GLuint tex, int w, int h) {
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_BLEND);
    glDisable(GL_CULL_FACE);
    glBindFramebuffer(GL_FRAMEBUFFER, targetFbo);
    glViewport(0, 0, w, h);
    glClearColor(1.0f, 1.0f, 1.0f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    glUseProgram(gDepthProg);
    glUniform1i(gDepthLoc, 0);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, tex);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_COMPARE_MODE, GL_NONE);
    glBindVertexArray(gDepthVao);
    glDrawArrays(GL_TRIANGLES, 0, 3);
}

/** Colour and depth of the game's frame into a pair of surfaces. Leaves GL state changed. */
static void copyPairInto(GLuint fbo, GLuint colorTex, GLuint depthTex, int w, int h) {
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_BLEND);
    glDisable(GL_CULL_FACE);
    glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glViewport(0, 0, w, h);
    // Everything is overwritten; the clear only saves loading the old content.
    glClearColor(1.0f, 1.0f, 1.0f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    glUseProgram(gPairProg);
    glUniform1i(gPairColorLoc, 0);
    glUniform1i(gPairDepthLoc, 1);
    glActiveTexture(GL_TEXTURE1);
    glBindTexture(GL_TEXTURE_2D, depthTex);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, colorTex);
    glBindVertexArray(gDepthVao);
    glDrawArrays(GL_TRIANGLES, 0, 3);
}

/**
 * The GL state the copies touch. GlStateManager caches its own idea of it, so
 * whatever is not put back stays wrong for everything Minecraft draws later;
 * with GL_DEPTH_TEST left off OpenGL writes no depth at all.
 */
struct SavedGl {
    GLint prog = 0, vao = 0, active = 0, tex0 = 0, tex1 = 0, draw = 0, read = 0;
    GLint vp[4] = {0, 0, 0, 0};
    GLboolean depth, blend, cull, scissor;
    GLboolean colorMask[4] = {GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE};
    GLfloat clear[4] = {0.0f, 0.0f, 0.0f, 0.0f};

    SavedGl() {
        glGetIntegerv(GL_CURRENT_PROGRAM, &prog);
        glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &vao);
        glGetIntegerv(GL_ACTIVE_TEXTURE, &active);
        glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &draw);
        glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &read);
        glGetIntegerv(GL_VIEWPORT, vp);
        glActiveTexture(GL_TEXTURE1);
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &tex1);
        glActiveTexture(GL_TEXTURE0);
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &tex0);
        depth = glIsEnabled(GL_DEPTH_TEST);
        blend = glIsEnabled(GL_BLEND);
        cull = glIsEnabled(GL_CULL_FACE);
        scissor = glIsEnabled(GL_SCISSOR_TEST);
        glGetBooleanv(GL_COLOR_WRITEMASK, colorMask);
        glGetFloatv(GL_COLOR_CLEAR_VALUE, clear);
        glDisable(GL_SCISSOR_TEST);
        glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
    }

    ~SavedGl() {
        glBindVertexArray(vao);
        glActiveTexture(GL_TEXTURE1);
        glBindTexture(GL_TEXTURE_2D, tex1);
        glActiveTexture(GL_TEXTURE0);
        glBindTexture(GL_TEXTURE_2D, tex0);
        glActiveTexture(active);
        glUseProgram(prog);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, draw);
        glBindFramebuffer(GL_READ_FRAMEBUFFER, read);
        glViewport(vp[0], vp[1], vp[2], vp[3]);
        glColorMask(colorMask[0], colorMask[1], colorMask[2], colorMask[3]);
        glClearColor(clear[0], clear[1], clear[2], clear[3]);
        if (depth) {
            glEnable(GL_DEPTH_TEST);
        }
        if (blend) {
            glEnable(GL_BLEND);
        }
        if (cull) {
            glEnable(GL_CULL_FACE);
        }
        if (scissor) {
            glEnable(GL_SCISSOR_TEST);
        }
    }
};

static void packDepthFromTex(GLuint tex, int w, int h) {
    packDepthInto(gDepthFbo, tex, w, h);
}

static void copyDepth(GLuint gameFbo, GLuint depthTex, int w, int h, bool diagnostics) {
    if (!gDepthProg || !gDepthFbo || !gDepthCopyFbo) {
        return;
    }
    GLint prevProg = 0;
    GLint prevVao = 0;
    GLint prevActive = 0;
    GLint prevTex = 0;
    GLint prevDraw = 0;
    GLint prevRead = 0;
    GLint vp[4];
    glGetIntegerv(GL_CURRENT_PROGRAM, &prevProg);
    glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &prevVao);
    glGetIntegerv(GL_ACTIVE_TEXTURE, &prevActive);
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &prevDraw);
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &prevRead);
    glGetIntegerv(GL_VIEWPORT, vp);
    glActiveTexture(GL_TEXTURE0);
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
    GLboolean depthTest = glIsEnabled(GL_DEPTH_TEST);
    GLboolean blend = glIsEnabled(GL_BLEND);
    GLboolean cull = glIsEnabled(GL_CULL_FACE);
    GLboolean scissor = glIsEnabled(GL_SCISSOR_TEST);
    while (glGetError() != GL_NO_ERROR) {
    }
    if (scissor) {
        glDisable(GL_SCISSOR_TEST);
    }
    GLint attType = 0, attName = 0, texW = 0, texH = 0, texFmt = 0;
    int cx = w / 2;
    int cy = h / 2;
    float srcC = -1.0f;
    float srcTL = -1.0f;
    if (diagnostics) {
        glBindFramebuffer(GL_READ_FRAMEBUFFER, gameFbo);
        glGetFramebufferAttachmentParameteriv(GL_READ_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE, &attType);
        glGetFramebufferAttachmentParameteriv(GL_READ_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME, &attName);
        if (depthTex != 0) {
            glBindTexture(GL_TEXTURE_2D, depthTex);
            glGetTexLevelParameteriv(GL_TEXTURE_2D, 0, GL_TEXTURE_WIDTH, &texW);
            glGetTexLevelParameteriv(GL_TEXTURE_2D, 0, GL_TEXTURE_HEIGHT, &texH);
            glGetTexLevelParameteriv(GL_TEXTURE_2D, 0, GL_TEXTURE_INTERNAL_FORMAT, &texFmt);
        }
        srcC = readDepthAt(gameFbo, cx, cy);
        srcTL = readDepthAt(gameFbo, 8, h > 16 ? h - 9 : 8);
    }
    while (glGetError() != GL_NO_ERROR) {
    }
    glBindFramebuffer(GL_READ_FRAMEBUFFER, gameFbo);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, gDepthCopyFbo);
    glBlitFramebuffer(0, 0, w, h, 0, 0, w, h, GL_DEPTH_BUFFER_BIT, GL_NEAREST);
    GLenum blitErr = glGetError();
    GLenum copyErr = GL_NO_ERROR;
    float copyC = diagnostics ? readDepthAt(gDepthCopyFbo, cx, cy) : 1.0f;
    float zmin = 1.0f;
    float zmax = 0.0f;
    if (diagnostics) {
        for (int gy = 0; gy < 5; gy++) {
            for (int gx = 0; gx < 5; gx++) {
                int px = gx * (w - 1) / 4;
                int py = gy * (h - 1) / 4;
                float z = readDepthAt(gDepthCopyFbo, px, py);
                if (z < zmin) {
                    zmin = z;
                }
                if (z > zmax) {
                    zmax = z;
                }
            }
        }
    }
    int usedGetTex = 0;
    if ((blitErr != GL_NO_ERROR || copyC <= 0.00001f) && depthTex != 0) {
        int count = w * h;
        if (gDepthScratchCount < count) {
            free(gDepthScratch);
            gDepthScratch = (float *)malloc((size_t)count * sizeof(float));
            gDepthScratchCount = gDepthScratch ? count : 0;
        }
        if (gDepthScratch) {
            while (glGetError() != GL_NO_ERROR) {
            }
            glBindTexture(GL_TEXTURE_2D, depthTex);
            glGetTexImage(GL_TEXTURE_2D, 0, GL_DEPTH_COMPONENT, GL_FLOAT, gDepthScratch);
            GLenum getErr = glGetError();
            if (getErr == GL_NO_ERROR) {
                glBindTexture(GL_TEXTURE_2D, gDepthCopyTex);
                glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, w, h, GL_DEPTH_COMPONENT, GL_FLOAT, gDepthScratch);
                copyC = gDepthScratch[(size_t)cy * (size_t)w + (size_t)cx];
                srcC = copyC;
                srcTL = gDepthScratch[(size_t)(h > 16 ? h - 9 : 8) * (size_t)w + 8];
                usedGetTex = 1;
                copyErr = glGetError();
            } else {
                copyErr = getErr;
            }
        }
    }
    GLuint packSrc = gDepthCopyTex;
    if ((blitErr != GL_NO_ERROR || copyC <= 0.00001f) && usedGetTex == 0 && depthTex != 0) {
        packSrc = depthTex;
    }
    packDepthFromTex(packSrc, w, h);
    if (diagnostics) {
        unsigned char packed[4];
        glBindFramebuffer(GL_READ_FRAMEBUFFER, gDepthFbo);
        glReadPixels(cx, cy, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, packed);
        gDebugStats = [NSString stringWithFormat:
            @"blitErr=%u copyErr=%u packSrc=%u attType=%d attName=%d texW=%d texH=%d texFmt=%d srcCenter=%.5f srcTL=%.5f copyCenter=%.5f zmin=%.5f zmax=%.5f packR=%u packG=%u packB=%u getTex=%d",
            (unsigned)blitErr,
            (unsigned)copyErr,
            (unsigned)packSrc,
            (int)attType,
            (int)attName,
            (int)texW,
            (int)texH,
            (int)texFmt,
            srcC,
            srcTL,
            copyC,
            zmin,
            zmax,
            (unsigned)packed[0],
            (unsigned)packed[1],
            (unsigned)packed[2],
            usedGetTex];
    }
    glBindVertexArray(prevVao);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, prevTex);
    glActiveTexture(prevActive);
    glUseProgram(prevProg);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, prevDraw);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, prevRead);
    glViewport(vp[0], vp[1], vp[2], vp[3]);
    if (depthTest) {
        glEnable(GL_DEPTH_TEST);
    }
    if (blend) {
        glEnable(GL_BLEND);
    }
    if (cull) {
        glEnable(GL_CULL_FACE);
    }
    if (scissor) {
        glEnable(GL_SCISSOR_TEST);
    }
}

/**
 * Explosions and lightning of the coming frame: the blasts' boxes and parts
 * (BlastFrame in Shaders.metal) and the lines of light (GlowLine).
 */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nEffects(JNIEnv *env, jclass, jfloatArray blasts, jint boxes, jint parts,
                                                                     jfloatArray lines, jint lineCount) {
    // New buffers each time: the GPU may still be reading the last ones.
    gBlastCount = 0;
    gGlowCount = 0;
    gBlastData = nil;
    gGlowLines = nil;
    if (!gDevice) {
        return;
    }
    jsize floats = kBlastHeader + parts * 12;
    if (boxes > 0 && parts > 0 && blasts && env->GetArrayLength(blasts) >= floats) {
        gBlastData = [gDevice newBufferWithLength:(NSUInteger)floats * sizeof(float) options:MTLResourceStorageModeShared];
        env->GetFloatArrayRegion(blasts, 0, floats, (jfloat *)gBlastData.contents);
        gBlastCount = MIN((int)boxes, kBlastSlots);
    }
    if (lineCount > 0 && lines && env->GetArrayLength(lines) >= lineCount * 12) {
        gGlowLines = [gDevice newBufferWithLength:(NSUInteger)lineCount * 12 * sizeof(float) options:MTLResourceStorageModeShared];
        env->GetFloatArrayRegion(lines, 0, lineCount * 12, (jfloat *)gGlowLines.contents);
        gGlowCount = (int)lineCount;
    }
}

extern "C" JNIEXPORT jstring JNICALL Java_m3render_MetalBackend_nLastError(JNIEnv *env, jclass) {
    const char *text = gError ? gError.UTF8String : "";
    return env->NewStringUTF(text);
}

extern "C" JNIEXPORT jstring JNICALL Java_m3render_MetalBackend_nDebugStats(JNIEnv *env, jclass) {
    const char *text = gDebugStats ? gDebugStats.UTF8String : "";
    return env->NewStringUTF(text);
}

// World data goes to the GPU without either side waiting. The Java workers
// write straight into shared buffers; an upload call only notes what changed,
// and the next nProcess copies it into the textures at the head of its command
// buffer. Until that copy has run, the buffer reports busy and is not written.
enum { kBufVoxels, kBufPlants, kBufWater, kBufSwell, kBufRain, kBufCount };
/** Busy groups: the voxel and plant volumes go together, and so do the water maps. */
enum { kUploadVoxels = 1, kUploadWater = 2 };
static id<MTLBuffer> gShared[kBufCount];
static std::atomic<int> gUploadBusy{0};
static int gUploadPending;
static MTLRegion gVoxelRegion;
static int gVoxelDimXZ;
static int gVoxelDimY;
static int gWaterMapSize;
static id<MTLBuffer> gSpectrumStaging;

extern "C" JNIEXPORT jobject JNICALL Java_m3render_MetalBackend_nSharedBuffer(JNIEnv *env, jclass, jint slot, jint bytes) {
    if (!gDevice || slot < 0 || slot >= kBufCount || bytes <= 0) {
        return nullptr;
    }
    if (!gShared[slot] || (jint)gShared[slot].length < bytes) {
        gShared[slot] = [gDevice newBufferWithLength:(NSUInteger)bytes options:MTLResourceStorageModeShared];
        if (!gShared[slot]) {
            setError(@"shared buffer alloc failed");
            return nullptr;
        }
        memset(gShared[slot].contents, 0, (size_t)bytes);
    }
    return env->NewDirectByteBuffer(gShared[slot].contents, bytes);
}

extern "C" JNIEXPORT jboolean JNICALL Java_m3render_MetalBackend_nUploadBusy(JNIEnv *, jclass, jint slot) {
    int group = slot <= kBufPlants ? kUploadVoxels : kUploadWater;
    return (gUploadBusy.load(std::memory_order_acquire) & group) != 0;
}

/** Notes a box of the voxel and plant volumes for the next frame's copy. */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nUploadVoxels(
    JNIEnv *, jclass, jint dimXZ, jint dimY, jint x0, jint y0, jint z0, jint w, jint h, jint d
) {
    if (!gDevice || dimXZ <= 0 || dimY <= 0 || w <= 0 || h <= 0 || d <= 0
        || x0 < 0 || y0 < 0 || z0 < 0 || x0 + w > dimXZ || y0 + h > dimY || z0 + d > dimXZ) {
        return;
    }
    NSUInteger bytes = (NSUInteger)dimXZ * (NSUInteger)dimY * (NSUInteger)dimXZ * 4;
    if (!gShared[kBufVoxels] || !gShared[kBufPlants] || gShared[kBufVoxels].length < bytes
        || gShared[kBufPlants].length < bytes) {
        return;
    }
    if ((int)gVoxelTex.width != dimXZ || (int)gVoxelTex.height != dimY) {
        MTLTextureDescriptor *desc = [[MTLTextureDescriptor alloc] init];
        desc.textureType = MTLTextureType3D;
        desc.pixelFormat = MTLPixelFormatRGBA8Unorm;
        desc.width = (NSUInteger)dimXZ;
        desc.height = (NSUInteger)dimY;
        desc.depth = (NSUInteger)dimXZ;
        desc.usage = MTLTextureUsageShaderRead;
        desc.storageMode = MTLStorageModePrivate;
        id<MTLTexture> voxels = [gDevice newTextureWithDescriptor:desc];
        desc.pixelFormat = MTLPixelFormatRGBA8Uint;
        id<MTLTexture> plants = [gDevice newTextureWithDescriptor:desc];
        if (!voxels || !plants) {
            setError(@"voxel texture alloc failed");
            return;
        }
        gVoxelTex = voxels;
        gPlantTex = plants;
        // A fresh texture has to be filled whole.
        x0 = y0 = z0 = 0;
        w = d = dimXZ;
        h = dimY;
    }
    gVoxelRegion = MTLRegionMake3D((NSUInteger)x0, (NSUInteger)y0, (NSUInteger)z0, (NSUInteger)w, (NSUInteger)h, (NSUInteger)d);
    gVoxelDimXZ = dimXZ;
    gVoxelDimY = dimY;
    gVoxelUploads++;
    gVoxelBytes = w * h * d * 4;
    gUploadPending |= kUploadVoxels;
    gUploadBusy.fetch_or(kUploadVoxels, std::memory_order_release);
}

static id<MTLTexture> dataMap(id<MTLTexture> old, MTLPixelFormat format, int size) {
    if (old && (int)old.width == size && old.pixelFormat == format && old.storageMode == MTLStorageModePrivate) {
        return old;
    }
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:format
                                                                                    width:(NSUInteger)size
                                                                                   height:(NSUInteger)size
                                                                                mipmapped:NO];
    desc.usage = MTLTextureUsageShaderRead;
    desc.storageMode = MTLStorageModePrivate;
    return [gDevice newTextureWithDescriptor:desc];
}

/** Notes the water, swell and rain maps for the next frame's copy. */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nUploadWaterMap(JNIEnv *, jclass, jint size) {
    if (!gDevice || size <= 0) {
        return;
    }
    NSUInteger texels = (NSUInteger)size * (NSUInteger)size;
    if (gShared[kBufWater].length < texels * 8 || gShared[kBufSwell].length < texels * 8 || gShared[kBufRain].length < texels * 2) {
        return;
    }
    id<MTLTexture> water = dataMap(gWaterMapTex, MTLPixelFormatRGBA16Uint, size);
    id<MTLTexture> swell = dataMap(gSwellTex, MTLPixelFormatRGBA16Float, size);
    id<MTLTexture> rain = dataMap(gRainMapTex, MTLPixelFormatR16Uint, size);
    if (!water || !swell || !rain) {
        setError(@"water map alloc failed");
        return;
    }
    gWaterMapTex = water;
    gSwellTex = swell;
    gRainMapTex = rain;
    gWaterMapSize = size;
    gUploadPending |= kUploadWater;
    gUploadBusy.fetch_or(kUploadWater, std::memory_order_release);
}

/** Copies whatever the uploads above noted into the textures, ahead of the frame's passes. */
static void encodeUploads(id<MTLCommandBuffer> cmd) {
    if (!gUploadPending && !gSpectrumStaging) {
        return;
    }
    id<MTLBlitCommandEncoder> blit = [cmd blitCommandEncoder];
    if (gUploadPending & kUploadVoxels) {
        NSUInteger row = (NSUInteger)gVoxelDimXZ * 4;
        NSUInteger image = row * (NSUInteger)gVoxelDimY;
        MTLOrigin o = gVoxelRegion.origin;
        NSUInteger offset = o.z * image + o.y * row + o.x * 4;
        [blit copyFromBuffer:gShared[kBufVoxels] sourceOffset:offset sourceBytesPerRow:row sourceBytesPerImage:image
                  sourceSize:gVoxelRegion.size toTexture:gVoxelTex destinationSlice:0 destinationLevel:0 destinationOrigin:o];
        [blit copyFromBuffer:gShared[kBufPlants] sourceOffset:offset sourceBytesPerRow:row sourceBytesPerImage:image
                  sourceSize:gVoxelRegion.size toTexture:gPlantTex destinationSlice:0 destinationLevel:0 destinationOrigin:o];
    }
    if (gUploadPending & kUploadWater) {
        NSUInteger n = (NSUInteger)gWaterMapSize;
        id<MTLTexture> maps[3] = {gWaterMapTex, gSwellTex, gRainMapTex};
        const int slots[3] = {kBufWater, kBufSwell, kBufRain};
        const NSUInteger texel[3] = {8, 8, 2};
        for (int i = 0; i < 3; i++) {
            [blit copyFromBuffer:gShared[slots[i]] sourceOffset:0 sourceBytesPerRow:n * texel[i] sourceBytesPerImage:n * n * texel[i]
                      sourceSize:MTLSizeMake(n, n, 1) toTexture:maps[i] destinationSlice:0 destinationLevel:0
               destinationOrigin:MTLOriginMake(0, 0, 0)];
        }
    }
    if (gSpectrumStaging) {
        const NSUInteger slice = (NSUInteger)kOceanN * kOceanN * 4 * sizeof(float);
        for (int c = 0; c < kOceanCascades; c++) {
            [blit copyFromBuffer:gSpectrumStaging sourceOffset:slice * (NSUInteger)c sourceBytesPerRow:slice / kOceanN sourceBytesPerImage:slice
                      sourceSize:MTLSizeMake(kOceanN, kOceanN, 1) toTexture:gOceanH0 destinationSlice:(NSUInteger)c destinationLevel:0
               destinationOrigin:MTLOriginMake(0, 0, 0)];
        }
        gSpectrumStaging = nil;
        memcpy(gOceanFold, gOceanFoldNext, sizeof(gOceanFold));
        gOceanHasSpectrum = true;
    }
    [blit endEncoding];
    int done = gUploadPending;
    gUploadPending = 0;
    if (done) {
        [cmd addCompletedHandler:^(id<MTLCommandBuffer>) {
            gUploadBusy.fetch_and(~done, std::memory_order_release);
        }];
    }
}

/**
 * Copies the alpha of the block atlas's base level into an R8 Metal texture.
 * Runs once per resource load; plant shadows alpha test against it.
 */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nUploadAtlas(JNIEnv *env, jclass, jint glTex) {
    (void)env;
    if (!gDevice || glTex <= 0) {
        return;
    }
    GLint prevActive = 0;
    GLint prevTex = 0;
    GLint prevPack = 0;
    glGetIntegerv(GL_ACTIVE_TEXTURE, &prevActive);
    glActiveTexture(GL_TEXTURE0);
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
    glGetIntegerv(GL_PACK_ALIGNMENT, &prevPack);
    glBindTexture(GL_TEXTURE_2D, (GLuint)glTex);
    GLint w = 0;
    GLint h = 0;
    glGetTexLevelParameteriv(GL_TEXTURE_2D, 0, GL_TEXTURE_WIDTH, &w);
    glGetTexLevelParameteriv(GL_TEXTURE_2D, 0, GL_TEXTURE_HEIGHT, &h);
    unsigned char *rgba = NULL;
    if (w > 0 && h > 0 && w <= 16384 && h <= 16384) {
        rgba = (unsigned char *)malloc((size_t)w * (size_t)h * 4);
    }
    if (rgba) {
        glPixelStorei(GL_PACK_ALIGNMENT, 1);
        glGetTexImage(GL_TEXTURE_2D, 0, GL_RGBA, GL_UNSIGNED_BYTE, rgba);
    }
    glPixelStorei(GL_PACK_ALIGNMENT, prevPack);
    glBindTexture(GL_TEXTURE_2D, (GLuint)prevTex);
    glActiveTexture((GLenum)prevActive);
    if (!rgba) {
        setError(@"atlas readback failed");
        return;
    }
    size_t count = (size_t)w * (size_t)h;
    unsigned char *alpha = (unsigned char *)malloc(count);
    if (!alpha) {
        free(rgba);
        return;
    }
    for (size_t i = 0; i < count; i++) {
        alpha[i] = rgba[i * 4 + 3];
    }
    free(rgba);
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR8Unorm
                                                                                    width:(NSUInteger)w
                                                                                   height:(NSUInteger)h
                                                                                mipmapped:NO];
    desc.usage = MTLTextureUsageShaderRead;
    desc.storageMode = MTLStorageModeShared;
    id<MTLTexture> tex = [gDevice newTextureWithDescriptor:desc];
    if (tex) {
        [tex replaceRegion:MTLRegionMake2D(0, 0, (NSUInteger)w, (NSUInteger)h)
               mipmapLevel:0
                 withBytes:alpha
               bytesPerRow:(NSUInteger)w];
        gAtlasTex = tex;
    }
    free(alpha);
}

/** The PlantModels quad table, as float4 slots. */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nUploadPlantModels(JNIEnv *env, jclass, jfloatArray table) {
    if (!gDevice || !table) {
        return;
    }
    jsize count = env->GetArrayLength(table);
    if (count < 4) {
        return;
    }
    jfloat *data = env->GetFloatArrayElements(table, nullptr);
    if (!data) {
        return;
    }
    id<MTLBuffer> buf = [gDevice newBufferWithBytes:data
                                             length:(NSUInteger)count * sizeof(float)
                                            options:MTLResourceStorageModeShared];
    env->ReleaseFloatArrayElements(table, data, JNI_ABORT);
    if (buf) {
        gPlantModels = buf;
    }
}

/** OceanSpectrum amplitudes: cascades x N x N x (h0, conj h0(-k)). */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nUploadOceanSpectrum(JNIEnv *env, jclass, jfloatArray data) {
    if (!gDevice || !gOceanH0 || !data) {
        return;
    }
    jsize count = kOceanN * kOceanN * 4 * kOceanCascades;
    if (env->GetArrayLength(data) < count) {
        return;
    }
    id<MTLBuffer> staging = [gDevice newBufferWithLength:(NSUInteger)count * sizeof(float) options:MTLResourceStorageModeShared];
    if (staging) {
        env->GetFloatArrayRegion(data, 0, count, (jfloat *)staging.contents);
        // How strongly each cascade's waves squeeze the water together: the
        // variance of the divergence of their shift is that of their slope.
        const float patches[kOceanCascades] = {256.0f, 48.0f, 9.0f};
        const float *h = (const float *)staging.contents;
        for (int c = 0; c < kOceanCascades; c++) {
            const double dk = 2.0 * M_PI / patches[c];
            double sum = 0.0;
            for (int y = 0; y < kOceanN; y++) {
                for (int x = 0; x < kOceanN; x++, h += 4) {
                    double kx = (x - kOceanN / 2) * dk;
                    double kz = (y - kOceanN / 2) * dk;
                    sum += (kx * kx + kz * kz) * (h[0] * h[0] + h[1] * h[1] + h[2] * h[2] + h[3] * h[3]);
                }
            }
            gOceanFoldNext[c] = (float)sqrt(sum);
        }
        gSpectrumStaging = staging;
    }
}

/**
 * Copies colour and depth of the main target just before translucent terrain
 * is drawn. The water shading reads the sea floor from here, unblended with
 * vanilla's water texture, and the true water thickness along each view ray.
 */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nCaptureOpaque(
    JNIEnv *env, jclass, jint gameFbo, jint depthTex, jint colorTex, jint width, jint height
) {
    (void)env;
    (void)gameFbo;
    if (!gOpaqueFbo || !gOpaqueDepthFbo || !gDepthProg || width != gWidth || height != gHeight) {
        return;
    }
    if (gOpaquePairFbo) {
        SavedGl saved;
        while (glGetError() != GL_NO_ERROR) {
        }
        copyPairInto(gOpaquePairFbo, (GLuint)colorTex, (GLuint)depthTex, width, height);
        gOpaqueCaptured = glGetError() == GL_NO_ERROR;
        return;
    }
    GLint prevProg = 0;
    GLint prevVao = 0;
    GLint prevActive = 0;
    GLint prevTex = 0;
    GLint prevDraw = 0;
    GLint prevRead = 0;
    GLint vp[4];
    glGetIntegerv(GL_CURRENT_PROGRAM, &prevProg);
    glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &prevVao);
    glGetIntegerv(GL_ACTIVE_TEXTURE, &prevActive);
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &prevDraw);
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &prevRead);
    glGetIntegerv(GL_VIEWPORT, vp);
    glActiveTexture(GL_TEXTURE0);
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
    GLboolean depthTest = glIsEnabled(GL_DEPTH_TEST);
    GLboolean blend = glIsEnabled(GL_BLEND);
    GLboolean cull = glIsEnabled(GL_CULL_FACE);
    GLboolean scissor = glIsEnabled(GL_SCISSOR_TEST);
    GLboolean depthMask = GL_TRUE;
    glGetBooleanv(GL_DEPTH_WRITEMASK, &depthMask);
    GLboolean colorMask[4] = {GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE};
    glGetBooleanv(GL_COLOR_WRITEMASK, colorMask);
    GLfloat clearColor[4] = {0.0f, 0.0f, 0.0f, 0.0f};
    glGetFloatv(GL_COLOR_CLEAR_VALUE, clearColor);
    GLint prevCompare = GL_NONE;
    glBindTexture(GL_TEXTURE_2D, (GLuint)depthTex);
    glGetTexParameteriv(GL_TEXTURE_2D, GL_TEXTURE_COMPARE_MODE, &prevCompare);
    while (glGetError() != GL_NO_ERROR) {
    }
    if (scissor) {
        glDisable(GL_SCISSOR_TEST);
    }
    glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
    copyColorInto(gOpaqueFbo, (GLuint)colorTex, width, height);
    packDepthInto(gOpaqueDepthFbo, (GLuint)depthTex, width, height);
    GLenum err = glGetError();
    glBindTexture(GL_TEXTURE_2D, (GLuint)depthTex);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_COMPARE_MODE, prevCompare);
    glBindVertexArray(prevVao);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, prevTex);
    glActiveTexture(prevActive);
    glUseProgram(prevProg);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, prevDraw);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, prevRead);
    glViewport(vp[0], vp[1], vp[2], vp[3]);
    glColorMask(colorMask[0], colorMask[1], colorMask[2], colorMask[3]);
    glDepthMask(depthMask);
    glClearColor(clearColor[0], clearColor[1], clearColor[2], clearColor[3]);
    if (depthTest) {
        glEnable(GL_DEPTH_TEST);
    }
    if (blend) {
        glEnable(GL_BLEND);
    }
    if (cull) {
        glEnable(GL_CULL_FACE);
    }
    if (scissor) {
        glEnable(GL_SCISSOR_TEST);
    }
    gOpaqueCaptured = err == GL_NO_ERROR;
}

/**
 * Packs the sun shadow map's GL depth texture into an IOSurface that Metal can
 * read, using the same 24 bit encoding as the camera depth. A depth texture
 * cannot be shared with Metal directly, and 8 bits is nowhere near enough for a
 * depth comparison.
 */
extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nPackShadowDepth(
    JNIEnv *env,
    jclass,
    jint depthTex,
    jint size
) {
    (void)env;
    if (!gDevice || !gDepthProg || size <= 0 || depthTex == 0) {
        return;
    }
    if (gShadowSize != size || !gShadowSurface) {
        deleteGl(&gShadowGlTex, &gShadowFbo);
        if (gShadowSurface) {
            CFRelease(gShadowSurface);
            gShadowSurface = NULL;
        }
        gShadowTex = nil;
        gShadowSurface = makeSurface(size, size);
        if (!gShadowSurface) {
            setError(@"shadow IOSurface failed");
            return;
        }
        gShadowTex = metalFromSurface(gShadowSurface, size, size);
        if (!bindSurface(gShadowSurface, &gShadowGlTex, &gShadowFbo, size, size)) {
            return;
        }
        gShadowSize = size;
    }

    GLint prevProg = 0;
    GLint prevVao = 0;
    GLint prevActive = 0;
    GLint prevTex = 0;
    GLint prevDraw = 0;
    GLint prevRead = 0;
    GLint vp[4];
    glGetIntegerv(GL_CURRENT_PROGRAM, &prevProg);
    glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &prevVao);
    glGetIntegerv(GL_ACTIVE_TEXTURE, &prevActive);
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &prevDraw);
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &prevRead);
    glGetIntegerv(GL_VIEWPORT, vp);
    GLboolean depthTest = glIsEnabled(GL_DEPTH_TEST);
    GLboolean blend = glIsEnabled(GL_BLEND);
    GLboolean cull = glIsEnabled(GL_CULL_FACE);
    glActiveTexture(GL_TEXTURE0);
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);

    GLuint savedFbo = gDepthFbo;
    gDepthFbo = gShadowFbo;
    packDepthFromTex((GLuint)depthTex, size, size);
    gDepthFbo = savedFbo;
    // Submitting is enough: work that reaches the GPU first runs first, so the
    // frame's Metal pass, committed later, sees the finished pack.
    if (gStrictSync) {
        glFinish();
    } else {
        glFlush();
    }

    glBindVertexArray(prevVao);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, prevTex);
    glActiveTexture(prevActive);
    glUseProgram(prevProg);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, prevDraw);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, prevRead);
    glViewport(vp[0], vp[1], vp[2], vp[3]);
    if (depthTest) {
        glEnable(GL_DEPTH_TEST);
    }
    if (blend) {
        glEnable(GL_BLEND);
    }
    if (cull) {
        glEnable(GL_CULL_FACE);
    }
}

extern "C" JNIEXPORT jstring JNICALL Java_m3render_MetalBackend_nTimings(JNIEnv *env, jclass) {
    os_unfair_lock_lock(&gGpuStatsLock);
    double avg = gGpuFrames > 0 ? gGpuMsAccum / (double)gGpuFrames : 0.0;
    double peak = gGpuMsPeak;
    int frames = gGpuFrames;
    gGpuMsAccum = 0.0;
    gGpuMsPeak = 0.0;
    gGpuFrames = 0;
    NSMutableString *passText = [NSMutableString string];
    for (int i = 0; i < kMaxTimedPasses && gPassNames.at[i] && gPassFrames > 0; i++) {
        [passText appendFormat:@" %s=%.2f", gPassNames.at[i], gPassMs[i] / gPassFrames];
    }
    memset(gPassMs, 0, sizeof(gPassMs));
    gPassNames = PassNames();
    gPassFrames = 0;
    os_unfair_lock_unlock(&gGpuStatsLock);
    NSString *text = [NSString stringWithFormat:
        @"gpuAvgMs=%.3f gpuPeakMs=%.3f frames=%d voxTex=%dx%dx%d uploads=%d bytes=%d strictSync=%d passes:%@",
        avg, peak, frames,
        gVoxelTex ? (int)gVoxelTex.width : -1,
        gVoxelTex ? (int)gVoxelTex.height : -1,
        gVoxelTex ? (int)gVoxelTex.depth : -1,
        gVoxelUploads, gVoxelBytes, (int)gStrictSync, passText];
    return env->NewStringUTF(text.UTF8String);
}

extern "C" JNIEXPORT jstring JNICALL Java_m3render_MetalBackend_nPixelStats(JNIEnv *env, jclass) {
    const char *text = gPixelStats ? gPixelStats.UTF8String : "";
    return env->NewStringUTF(text);
}

/**
 * The clouds' noise maps, made once by four kernels: where clouds stand, their
 * turrets, the small heads and torn edges, and the ice clouds. All of them
 * tile and have a mip chain, so the clouds sample them at any scale.
 */
static bool buildCloudNoise() {
    struct Map {
        NSString *kernel;
        MTLPixelFormat format;
        int size;
        bool volume;
    };
    const Map maps[4] = {
        {@"cloudWeatherGen", MTLPixelFormatRGBA16Float, 1024, false},
        {@"cloudShapeGen", MTLPixelFormatRG8Unorm, 128, true},
        {@"cloudDetailGen", MTLPixelFormatRG8Unorm, 64, true},
        {@"cirrusGen", MTLPixelFormatRGBA8Unorm, 1024, false},
    };
    id<MTLTexture> textures[4];
    id<MTLCommandBuffer> cmd = [gQueue commandBuffer];
    for (int i = 0; i < 4; i++) {
        NSError *error = nil;
        id<MTLFunction> fn = generalFunction(maps[i].kernel);
        id<MTLComputePipelineState> pso = fn ? [gDevice newComputePipelineStateWithFunction:fn error:&error] : nil;
        MTLTextureDescriptor *desc = [MTLTextureDescriptor new];
        desc.textureType = maps[i].volume ? MTLTextureType3D : MTLTextureType2D;
        desc.pixelFormat = maps[i].format;
        desc.width = maps[i].size;
        desc.height = maps[i].size;
        desc.depth = maps[i].volume ? maps[i].size : 1;
        desc.mipmapLevelCount = (NSUInteger)log2f((float)maps[i].size) + 1;
        desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
        desc.storageMode = MTLStorageModePrivate;
        textures[i] = [gDevice newTextureWithDescriptor:desc];
        if (!pso || !textures[i]) {
            setError(error.localizedDescription ?: @"cloud noise failed");
            return false;
        }
        id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
        [enc setComputePipelineState:pso];
        [enc setTexture:textures[i] atIndex:0];
        [enc dispatchThreads:MTLSizeMake(desc.width, desc.height, desc.depth)
            threadsPerThreadgroup:MTLSizeMake(8, 8, maps[i].volume ? 4 : 1)];
        [enc endEncoding];
        id<MTLBlitCommandEncoder> blit = [cmd blitCommandEncoder];
        [blit generateMipmapsForTexture:textures[i]];
        [blit endEncoding];
    }
    [cmd commit];
    [cmd waitUntilCompleted];
    gCloudWeather = textures[0];
    gCloudShape = textures[1];
    gCloudDetail = textures[2];
    gCirrusTex = textures[3];
    for (int i = 0; i < 3; i++) {
        MTLTextureDescriptor *desc = [MTLTextureDescriptor new];
        desc.textureType = MTLTextureType3D;
        desc.pixelFormat = MTLPixelFormatRG16Float;
        desc.width = kCloudLightAcross;
        desc.height = 32;
        desc.depth = kCloudLightAcross;
        desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
        desc.storageMode = MTLStorageModePrivate;
        gCloudLight[i] = [gDevice newTextureWithDescriptor:desc];
        if (!gCloudLight[i]) {
            setError(@"cloud light texture failed");
            return false;
        }
    }
    gCloudLightWhole = true;
    return true;
}

/** The foam map the sea samples: made once on the GPU, with its mip chain. */
static bool buildFoamMap() {
    NSError *error = nil;
    id<MTLFunction> fn = generalFunction(@"foamGen");
    id<MTLComputePipelineState> pso = fn ? [gDevice newComputePipelineStateWithFunction:fn error:&error] : nil;
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm
                                                                                    width:512
                                                                                   height:512
                                                                                mipmapped:YES];
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    desc.storageMode = MTLStorageModePrivate;
    gFoamTex = [gDevice newTextureWithDescriptor:desc];
    if (!pso || !gFoamTex) {
        setError(error.localizedDescription ?: @"foam map failed");
        return false;
    }
    id<MTLCommandBuffer> cmd = [gQueue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:pso];
    [enc setTexture:gFoamTex atIndex:0];
    [enc dispatchThreads:MTLSizeMake(512, 512, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
    [enc endEncoding];
    id<MTLBlitCommandEncoder> blit = [cmd blitCommandEncoder];
    [blit generateMipmapsForTexture:gFoamTex];
    [blit endEncoding];
    [cmd commit];
    return true;
}

static id<MTLTexture> surfTexture(MTLTextureType type, NSUInteger w, NSUInteger h, NSUInteger d,
                                  MTLPixelFormat format = MTLPixelFormatRGBA16Float) {
    MTLTextureDescriptor *desc = [MTLTextureDescriptor new];
    desc.textureType = type;
    desc.pixelFormat = format;
    desc.width = w;
    desc.height = h;
    desc.depth = d;
    desc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    desc.storageMode = MTLStorageModePrivate;
    return [gDevice newTextureWithDescriptor:desc];
}

/**
 * Everything the surf needs beyond the sea: made the first time it is on, as
 * most coasts are left without. Tried once; without it the surf stays off.
 */
static bool surfReady() {
    static bool tried = false;
    if (tried) {
        return gSurfMapPass != nil;
    }
    tried = true;
    id<MTLFunction> gen = generalFunction(@"breakerGen");
    id<MTLFunction> lump = generalFunction(@"lumpGen");
    id<MTLFunction> map = generalFunction(@"surfMap");
    id<MTLComputePipelineState> genPso = gen ? [gDevice newComputePipelineStateWithFunction:gen error:nil] : nil;
    id<MTLComputePipelineState> lumpPso = lump ? [gDevice newComputePipelineStateWithFunction:lump error:nil] : nil;
    id<MTLComputePipelineState> mapPso = map ? [gDevice newComputePipelineStateWithFunction:map error:nil] : nil;
    gBreakerTex = surfTexture(MTLTextureType3D, 256, 128, 64);
    gLumpTex = surfTexture(MTLTextureType3D, 128, 128, 128, MTLPixelFormatR16Float);
    gSurfTex = surfTexture(MTLTextureType2D, kSurfMapSize, kSurfMapSize, 1);
    gSurfLeftTex = surfTexture(MTLTextureType2D, kSurfMapSize, kSurfMapSize, 1);
    if (!genPso || !lumpPso || !mapPso || !gBreakerTex || !gLumpTex || !gSurfTex || !gSurfLeftTex) {
        NSLog(@"[m3render] no surf: its maps could not be made");
        return false;
    }
    id<MTLCommandBuffer> cmd = [gQueue commandBuffer];
    id<MTLComputeCommandEncoder> enc = [cmd computeCommandEncoder];
    [enc setComputePipelineState:genPso];
    [enc setTexture:gBreakerTex atIndex:0];
    [enc dispatchThreads:MTLSizeMake(256, 128, 64) threadsPerThreadgroup:MTLSizeMake(8, 8, 4)];
    [enc setComputePipelineState:lumpPso];
    [enc setTexture:gLumpTex atIndex:0];
    [enc dispatchThreads:MTLSizeMake(128, 128, 128) threadsPerThreadgroup:MTLSizeMake(8, 8, 4)];
    [enc endEncoding];
    [cmd commit];
    gSurfMapPass = mapPso;
    return true;
}

/**
 * How many standard deviations out the crests lie that break, for the share
 * of the sea that breaks at a time. Monahan and O'Muircheartaigh found
 * 3.84e-6 U^3.41 of the sea white; about a third of that is breaking, the
 * rest is foam left behind.
 */
static float whitecapRarity(float wind, float breaking) {
    float share = fminf(1.3e-6f * powf(fmaxf(wind, 0.5f), 3.41f) * breaking, 0.2f);
    if (share < 1.0e-7f) {
        return 9.0f;
    }
    float q = sqrtf(-2.0f * logf(share));
    return q - (2.30753f + 0.27061f * q) / (1.0f + 0.99229f * q + 0.04481f * q * q);
}

extern "C" JNIEXPORT jboolean JNICALL Java_m3render_MetalBackend_nInit(JNIEnv *env, jclass, jstring source) {
    const char *csrc = env->GetStringUTFChars(source, nullptr);
    if (!csrc) {
        setError(@"empty metal source");
        return JNI_FALSE;
    }
    NSString *nsSrc = [NSString stringWithUTF8String:csrc];
    env->ReleaseStringUTFChars(source, csrc);
    gDevice = MTLCreateSystemDefaultDevice();
    if (!gDevice) {
        setError(@"no MTLDevice");
        return JNI_FALSE;
    }
    gQueue = [gDevice newCommandQueue];
    // Metal validates texture arguments even when a guarded shader path never
    // samples them. Keep a tiny placeholder bound until the async voxel build
    // uploads the real volume on a later frame.
    MTLTextureDescriptor *voxelPlaceholder = [[MTLTextureDescriptor alloc] init];
    voxelPlaceholder.textureType = MTLTextureType3D;
    voxelPlaceholder.pixelFormat = MTLPixelFormatRGBA8Unorm;
    voxelPlaceholder.width = 1;
    voxelPlaceholder.height = 1;
    voxelPlaceholder.depth = 1;
    voxelPlaceholder.usage = MTLTextureUsageShaderRead;
    voxelPlaceholder.storageMode = MTLStorageModeShared;
    gVoxelTex = [gDevice newTextureWithDescriptor:voxelPlaceholder];
    voxelPlaceholder.pixelFormat = MTLPixelFormatRGBA8Uint;
    gPlantTex = [gDevice newTextureWithDescriptor:voxelPlaceholder];
    MTLTextureDescriptor *atlasPlaceholder = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR8Unorm
                                                                                                width:1
                                                                                               height:1
                                                                                            mipmapped:NO];
    atlasPlaceholder.usage = MTLTextureUsageShaderRead;
    atlasPlaceholder.storageMode = MTLStorageModeShared;
    gAtlasTex = [gDevice newTextureWithDescriptor:atlasPlaceholder];
    // Slot 0 holds the model count; zero models means every plant id is ignored.
    float emptyModels[4] = {0.0f, 0.0f, 0.0f, 0.0f};
    gPlantModels = [gDevice newBufferWithBytes:emptyModels length:sizeof(emptyModels) options:MTLResourceStorageModeShared];
    MTLTextureDescriptor *mapPlaceholder = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Uint
                                                                                              width:1
                                                                                             height:1
                                                                                          mipmapped:NO];
    mapPlaceholder.usage = MTLTextureUsageShaderRead;
    mapPlaceholder.storageMode = MTLStorageModeShared;
    gWaterMapTex = [gDevice newTextureWithDescriptor:mapPlaceholder];
    uint16_t emptyColumn[4] = {0, 0, 0, 0};
    [gWaterMapTex replaceRegion:MTLRegionMake2D(0, 0, 1, 1) mipmapLevel:0 withBytes:emptyColumn bytesPerRow:8];
    MTLTextureDescriptor *swellPlaceholder = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float
                                                                                                width:1
                                                                                               height:1
                                                                                            mipmapped:NO];
    swellPlaceholder.usage = MTLTextureUsageShaderRead;
    swellPlaceholder.storageMode = MTLStorageModeShared;
    gSwellTex = [gDevice newTextureWithDescriptor:swellPlaceholder];
    uint16_t noSwell[4] = {0, 0, 0, 0};
    [gSwellTex replaceRegion:MTLRegionMake2D(0, 0, 1, 1) mipmapLevel:0 withBytes:noSwell bytesPerRow:8];
    MTLTextureDescriptor *rainPlaceholder = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR16Uint
                                                                                               width:1
                                                                                              height:1
                                                                                           mipmapped:NO];
    rainPlaceholder.usage = MTLTextureUsageShaderRead;
    rainPlaceholder.storageMode = MTLStorageModeShared;
    gRainMapTex = [gDevice newTextureWithDescriptor:rainPlaceholder];
    uint16_t noRain = 0;
    [gRainMapTex replaceRegion:MTLRegionMake2D(0, 0, 1, 1) mipmapLevel:0 withBytes:&noRain bytesPerRow:2];
    // Zeroed cells carry tag 0, which no column matches: each starts from
    // the level the Java side hands in.
    gPuddleCells = [gDevice newBufferWithLength:(NSUInteger)kPuddleSize * kPuddleSize * 16
                                        options:MTLResourceStorageModeShared];
    if (!gPuddleCells || !gRainMapTex) {
        setError(@"puddle buffer alloc failed");
        return JNI_FALSE;
    }
    memset(gPuddleCells.contents, 0, gPuddleCells.length);
    MTLTextureDescriptor *oceanDesc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA32Float
                                                                                         width:kOceanN
                                                                                        height:kOceanN
                                                                                     mipmapped:NO];
    oceanDesc.textureType = MTLTextureType2DArray;
    oceanDesc.arrayLength = kOceanCascades;
    oceanDesc.usage = MTLTextureUsageShaderRead;
    oceanDesc.storageMode = MTLStorageModeShared;
    gOceanH0 = [gDevice newTextureWithDescriptor:oceanDesc];
    float *zeros = (float *)calloc((size_t)kOceanN * kOceanN * 4, sizeof(float));
    for (int c = 0; c < kOceanCascades && zeros; c++) {
        [gOceanH0 replaceRegion:MTLRegionMake2D(0, 0, kOceanN, kOceanN)
                    mipmapLevel:0
                          slice:(NSUInteger)c
                      withBytes:zeros
                    bytesPerRow:kOceanN * 4 * sizeof(float)
                  bytesPerImage:0];
    }
    free(zeros);
    oceanDesc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    oceanDesc.storageMode = MTLStorageModePrivate;
    gOceanTmpA = [gDevice newTextureWithDescriptor:oceanDesc];
    oceanDesc.pixelFormat = MTLPixelFormatRG32Float;
    gOceanTmpB = [gDevice newTextureWithDescriptor:oceanDesc];
    oceanDesc.pixelFormat = MTLPixelFormatRGBA16Float;
    gOceanField = [gDevice newTextureWithDescriptor:oceanDesc];
    MTLTextureDescriptor *waveDesc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float
                                                                                        width:kOceanN
                                                                                       height:kOceanN
                                                                                    mipmapped:YES];
    waveDesc.textureType = MTLTextureType2DArray;
    waveDesc.arrayLength = kOceanCascades;
    waveDesc.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    waveDesc.storageMode = MTLStorageModePrivate;
    gOceanWave = [gDevice newTextureWithDescriptor:waveDesc];
    waveDesc.pixelFormat = MTLPixelFormatR16Float;
    gOceanHeight = [gDevice newTextureWithDescriptor:waveDesc];
    if (!gOceanH0 || !gOceanTmpA || !gOceanTmpB || !gOceanField || !gOceanWave || !gOceanHeight || !gSwellTex) {
        setError(@"ocean texture alloc failed");
        return JNI_FALSE;
    }
    gOceanWaveLevels = mipViews(gOceanWave);
    gOceanHeightLevels = mipViews(gOceanHeight);
    if (gOceanWaveLevels.count < 9 || gOceanHeightLevels.count < 9) {
        setError(@"ocean mip views failed");
        return JNI_FALSE;
    }
    MTLCompileOptions *opts = [MTLCompileOptions new];
    opts.languageVersion = MTLLanguageVersion3_0;
    NSError *error = nil;
    gLibrary = [gDevice newLibraryWithSource:nsSrc options:opts error:&error];
    if (!gLibrary) {
        setError(error.localizedDescription ?: @"metal compile failed");
        return JNI_FALSE;
    }
    id<MTLFunction> extract = generalFunction(@"extractBloom");
    id<MTLFunction> blurH = generalFunction(@"blurH");
    id<MTLFunction> blurV = generalFunction(@"blurV");
    id<MTLFunction> composite = generalFunction(@"composite");
    id<MTLFunction> lightScene = generalFunction(@"lightScene");
    id<MTLFunction> skyDome = generalFunction(@"skyDome");
    id<MTLFunction> cloudShadeMap = generalFunction(@"cloudShadeMap");
    id<MTLFunction> seaBeam = generalFunction(@"seaBeam");
    id<MTLFunction> seaTrace = generalFunction(@"seaTrace");
    id<MTLFunction> smoothEdges = generalFunction(@"smoothEdges");
    id<MTLFunction> rayPass = generalFunction(@"rayPass");
    id<MTLFunction> probePass = generalFunction(@"probePass");
    id<MTLFunction> probeFilter = generalFunction(@"probeFilter");
    if (!extract || !blurH || !blurV || !composite || !lightScene || !skyDome || !cloudShadeMap || !seaBeam || !seaTrace || !smoothEdges || !rayPass || !probePass || !probeFilter) {
        setError(@"missing metal kernel");
        return JNI_FALSE;
    }
    gExtract = [gDevice newComputePipelineStateWithFunction:extract error:&error];
    gBlurH = [gDevice newComputePipelineStateWithFunction:blurH error:&error];
    gBlurV = [gDevice newComputePipelineStateWithFunction:blurV error:&error];
    gComposite = [gDevice newComputePipelineStateWithFunction:composite error:&error];
    gLightScene = [gDevice newComputePipelineStateWithFunction:lightScene error:&error];
    gSkyDomePass = [gDevice newComputePipelineStateWithFunction:skyDome error:&error];
    gCloudShadePass = [gDevice newComputePipelineStateWithFunction:cloudShadeMap error:&error];
    gSeaBeamPass = [gDevice newComputePipelineStateWithFunction:seaBeam error:&error];
    gSeaTracePass = [gDevice newComputePipelineStateWithFunction:seaTrace error:&error];
    gSmoothEdges = [gDevice newComputePipelineStateWithFunction:smoothEdges error:&error];
    gRayPass = [gDevice newComputePipelineStateWithFunction:rayPass error:&error];
    gProbePass = [gDevice newComputePipelineStateWithFunction:probePass error:&error];
    gProbeFilter = [gDevice newComputePipelineStateWithFunction:probeFilter error:&error];
    if (!gExtract || !gBlurH || !gBlurV || !gComposite || !gLightScene || !gSkyDomePass || !gCloudShadePass || !gSeaBeamPass || !gSeaTracePass || !gSmoothEdges || !gRayPass || !gProbePass
        || !gProbeFilter) {
        setError(error.localizedDescription ?: @"pipeline state failed");
        return JNI_FALSE;
    }
    struct { const char *name; __strong id<MTLComputePipelineState> *pso; } lensPasses[] = {
        {"lensFocus", &gLensFocusPass}, {"lensPrep", &gLensPrepPass}, {"lensTiles", &gLensTilesPass},
        {"lensReach", &gLensReachPass}, {"lensGather", &gLensGatherPass}, {"lensFill", &gLensFillPass},
    };
    for (auto &one : lensPasses) {
        id<MTLFunction> function = generalFunction([NSString stringWithUTF8String:one.name]);
        *one.pso = function ? [gDevice newComputePipelineStateWithFunction:function error:&error] : nil;
        if (!*one.pso) {
            setError(error.localizedDescription ?: @"missing depth of field kernel");
            return JNI_FALSE;
        }
    }
    struct { const char *name; __strong id<MTLComputePipelineState> *pso; } blastPasses[] = {
        {"blastField", &gBlastFieldPass}, {"blastShade", &gBlastShadePass},
        {"blastMarch", &gBlastMarchPass}, {"blastOver", &gBlastOverPass},
    };
    for (auto &one : blastPasses) {
        id<MTLFunction> function = generalFunction([NSString stringWithUTF8String:one.name]);
        *one.pso = function ? [gDevice newComputePipelineStateWithFunction:function error:&error] : nil;
        if (!*one.pso) {
            setError(error.localizedDescription ?: @"missing explosion kernel");
            return JNI_FALSE;
        }
    }
    for (int i = 0; i < 2; i++) {
        MTLRenderPipelineDescriptor *desc = [MTLRenderPipelineDescriptor new];
        desc.vertexFunction = generalFunction(i == 0 ? @"glowVertex" : @"flashVertex");
        desc.fragmentFunction = generalFunction(i == 0 ? @"glowFragment" : @"flashFragment");
        MTLRenderPipelineColorAttachmentDescriptor *target = desc.colorAttachments[0];
        target.pixelFormat = MTLPixelFormatRGBA16Float;
        target.blendingEnabled = YES;
        target.sourceRGBBlendFactor = MTLBlendFactorOne;
        target.destinationRGBBlendFactor = MTLBlendFactorOne;
        target.writeMask = MTLColorWriteMaskRed | MTLColorWriteMaskGreen | MTLColorWriteMaskBlue;
        id<MTLRenderPipelineState> pso = desc.vertexFunction && desc.fragmentFunction
            ? [gDevice newRenderPipelineStateWithDescriptor:desc error:&error] : nil;
        if (!pso) {
            setError(error.localizedDescription ?: @"missing lightning shader");
            return JNI_FALSE;
        }
        (i == 0 ? gGlowPass : gFlashPass) = pso;
    }
    gLens = [gDevice newBufferWithLength:4 * sizeof(float) options:MTLResourceStorageModeShared];
    memset(gLens.contents, 0, gLens.length);
    id<MTLFunction> oceanRows = generalFunction(@"oceanRows");
    id<MTLFunction> oceanColumns = generalFunction(@"oceanColumns");
    id<MTLFunction> oceanResolve = generalFunction(@"oceanResolve");
    id<MTLFunction> oceanMips = generalFunction(@"oceanMips");
    if (!oceanRows || !oceanColumns || !oceanResolve || !oceanMips) {
        setError(@"missing ocean kernel");
        return JNI_FALSE;
    }
    gOceanRows = [gDevice newComputePipelineStateWithFunction:oceanRows error:&error];
    gOceanColumns = [gDevice newComputePipelineStateWithFunction:oceanColumns error:&error];
    gOceanResolve = [gDevice newComputePipelineStateWithFunction:oceanResolve error:&error];
    gOceanMips = [gDevice newComputePipelineStateWithFunction:oceanMips error:&error];
    if (!gOceanRows || !gOceanColumns || !gOceanResolve || !gOceanMips) {
        setError(error.localizedDescription ?: @"ocean pipeline failed");
        return JNI_FALSE;
    }
    NSString *cloudKernels[4] = {@"cloudLightFill", @"cloudView", @"cloudResolve", @"cloudOver"};
    id<MTLComputePipelineState> cloudPasses[4];
    for (int i = 0; i < 4; i++) {
        id<MTLFunction> fn = generalFunction(cloudKernels[i]);
        cloudPasses[i] = fn ? [gDevice newComputePipelineStateWithFunction:fn error:&error] : nil;
        if (!cloudPasses[i]) {
            setError(error.localizedDescription ?: @"missing cloud kernel");
            return JNI_FALSE;
        }
    }
    gCloudLightPass = cloudPasses[0];
    gCloudViewPass = cloudPasses[1];
    gCloudResolvePass = cloudPasses[2];
    gCloudOverPass = cloudPasses[3];
    id<MTLFunction> puddleUpdate = generalFunction(@"puddleUpdate");
    gPuddlePass = puddleUpdate ? [gDevice newComputePipelineStateWithFunction:puddleUpdate error:&error] : nil;
    if (!gPuddlePass) {
        setError(error.localizedDescription ?: @"missing puddle kernel");
        return JNI_FALSE;
    }
    gSeen = [gDevice newBufferWithLength:16 options:MTLResourceStorageModeShared];
    memset(gSeen.contents, 0, gSeen.length);
    MTLTextureDescriptor *nothing = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float
                                                                                      width:1
                                                                                     height:1
                                                                                  mipmapped:NO];
    nothing.usage = MTLTextureUsageShaderRead;
    nothing.storageMode = MTLStorageModeShared;
    gNothingBehind = [gDevice newTextureWithDescriptor:nothing];
    uint16_t none[4] = {0, 0, 0, 0};
    [gNothingBehind replaceRegion:MTLRegionMake2D(0, 0, 1, 1) mipmapLevel:0 withBytes:none bytesPerRow:8];
    if (!compileDepthProgram()) {
        return JNI_FALSE;
    }
    gNoBreaker = surfTexture(MTLTextureType3D, 1, 1, 1);
    gNoSurf = surfTexture(MTLTextureType2D, 1, 1, 1);
    if (!buildCloudNoise() || !buildFoamMap()) {
        return JNI_FALSE;
    }
    setError(nil);
    return JNI_TRUE;
}

extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nResize(JNIEnv *env, jclass, jint w, jint h) {
    waitForGpu();
    (void)env;
    if (w <= 0 || h <= 0) {
        return;
    }
    if (gWidth == w && gHeight == h && gInSurface) {
        return;
    }
    gWidth = 0;
    gHeight = 0;
    deleteGl(&gInGlTex, &gInFbo);
    deleteGl(&gOutGlTex, &gOutFbo);
    deleteGl(&gDepthGlTex, &gDepthFbo);
    glDeleteFramebuffers(1, &gInPairFbo);
    glDeleteFramebuffers(1, &gOpaquePairFbo);
    gInPairFbo = 0;
    gOpaquePairFbo = 0;
    if (gDepthCopyFbo) {
        glDeleteFramebuffers(1, &gDepthCopyFbo);
        gDepthCopyFbo = 0;
    }
    if (gDepthCopyTex) {
        glDeleteTextures(1, &gDepthCopyTex);
        gDepthCopyTex = 0;
    }
    gInTex = nil;
    gOutTex = nil;
    gDepthTex = nil;
    gBloomA = nil;
    gBloomB = nil;
    gLitTex = nil;
    gSeaBeam = nil;
    gSeaHit = nil;
    gComposed = nil;
    gLensSrc = nil;
    gRayTex = nil;
    gProbeA = nil;
    gProbeB = nil;
    gProbeFA = nil;
    gProbeFB = nil;
    gBehindProbeA = nil;
    gBehindProbeB = nil;
    gBehindTex = nil;
    if (gInSurface) {
        CFRelease(gInSurface);
        gInSurface = NULL;
    }
    if (gOutSurface) {
        CFRelease(gOutSurface);
        gOutSurface = NULL;
    }
    if (gDepthSurface) {
        CFRelease(gDepthSurface);
        gDepthSurface = NULL;
    }
    deleteGl(&gOpaqueGlTex, &gOpaqueFbo);
    deleteGl(&gOpaqueDepthGlTex, &gOpaqueDepthFbo);
    gOpaqueTex = nil;
    gOpaqueDepthTex = nil;
    gOpaqueCaptured = false;
    gOpaqueThisFrame = false;
    if (gOpaqueSurface) {
        CFRelease(gOpaqueSurface);
        gOpaqueSurface = NULL;
    }
    if (gOpaqueDepthSurface) {
        CFRelease(gOpaqueDepthSurface);
        gOpaqueDepthSurface = NULL;
    }
    gOpaqueSurface = makeSurface(w, h);
    gOpaqueDepthSurface = makeSurface(w, h);
    gInSurface = makeSurface(w, h);
    gOutSurface = makeSurface(w, h);
    gDepthSurface = makeSurface(w, h);
    if (!gInSurface || !gOutSurface || !gDepthSurface) {
        setError(@"IOSurfaceCreate failed");
        return;
    }
    gInTex = metalFromSurface(gInSurface, w, h);
    gOutTex = metalFromSurface(gOutSurface, w, h);
    gDepthTex = metalFromSurface(gDepthSurface, w, h);
    int bw = (w + 1) / 2;
    int bh = (h + 1) / 2;
    gBloomA = privateTex(bw, bh);
    gBloomB = privateTex(bw, bh);
    gLitTex = hdrTex(w, h);
    gSeaBeam = beamTexFor(w, h);
    gSeaHit = privateTexOf(MTLPixelFormatR32Float, w, h);
    MTLTextureDescriptor *composed = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm
                                                                                       width:(NSUInteger)w
                                                                                      height:(NSUInteger)h
                                                                                   mipmapped:NO];
    composed.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    composed.storageMode = MTLStorageModePrivate;
    gComposed = [gDevice newTextureWithDescriptor:composed];
    gRayTex = hdrTex((w + 3) / 4, (h + 3) / 4);
    // Shadow, occlusion and bounce light are traced at half resolution and
    // upsampled with the full resolution depth. See probePass.
    gProbeA = hdrTex(bw, bh);
    gProbeB = hdrTex(bw, bh);
    gProbeFA = hdrTex(bw, bh);
    gProbeFB = hdrTex(bw, bh);
    gBehindProbeA = hdrTex(bw, bh);
    gBehindProbeB = hdrTex(bw, bh);
    // Seen through a moving sheet of water that bends it: half resolution is
    // enough, and the pass costs a quarter.
    gBehindTex = hdrTex(bw, bh);
    if (!gLitTex || !gSeaBeam || !gSeaHit || !gComposed || !gRayTex || !gProbeA || !gProbeB || !gProbeFA || !gProbeFB
        || !gBehindProbeA || !gBehindProbeB || !gBehindTex) {
        setError(@"hdr target alloc failed");
        return;
    }
    if (!bindSurface(gInSurface, &gInGlTex, &gInFbo, w, h)) {
        return;
    }
    if (!bindSurface(gOutSurface, &gOutGlTex, &gOutFbo, w, h)) {
        return;
    }
    if (!bindSurface(gDepthSurface, &gDepthGlTex, &gDepthFbo, w, h)) {
        return;
    }
    gInPairFbo = pairFbo(gInGlTex, gDepthGlTex);
    // The opaque copy is optional: without it the water falls back to the
    // voxel depth estimate, so a failure here must not stop the pipeline.
    if (gOpaqueSurface && gOpaqueDepthSurface
        && bindSurface(gOpaqueSurface, &gOpaqueGlTex, &gOpaqueFbo, w, h)
        && bindSurface(gOpaqueDepthSurface, &gOpaqueDepthGlTex, &gOpaqueDepthFbo, w, h)) {
        gOpaqueTex = metalFromSurface(gOpaqueSurface, w, h);
        gOpaqueDepthTex = metalFromSurface(gOpaqueDepthSurface, w, h);
        gOpaquePairFbo = pairFbo(gOpaqueGlTex, gOpaqueDepthGlTex);
    } else {
        deleteGl(&gOpaqueGlTex, &gOpaqueFbo);
        deleteGl(&gOpaqueDepthGlTex, &gOpaqueDepthFbo);
        setError(nil);
    }
    glGenTextures(1, &gDepthCopyTex);
    glBindTexture(GL_TEXTURE_2D, gDepthCopyTex);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_COMPARE_MODE, GL_NONE);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_DEPTH_COMPONENT32F, w, h, 0, GL_DEPTH_COMPONENT, GL_FLOAT, nullptr);
    glGenFramebuffers(1, &gDepthCopyFbo);
    glBindFramebuffer(GL_FRAMEBUFFER, gDepthCopyFbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, gDepthCopyTex, 0);
    glDrawBuffer(GL_NONE);
    glReadBuffer(GL_NONE);
    GLenum depthStatus = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    if (depthStatus != GL_FRAMEBUFFER_COMPLETE) {
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, 0, 0);
        glBindTexture(GL_TEXTURE_2D, gDepthCopyTex);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_DEPTH24_STENCIL8, w, h, 0, GL_DEPTH_STENCIL, GL_UNSIGNED_INT_24_8, nullptr);
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_STENCIL_ATTACHMENT, GL_TEXTURE_2D, gDepthCopyTex, 0);
        glDrawBuffer(GL_NONE);
        glReadBuffer(GL_NONE);
        depthStatus = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    }
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glBindTexture(GL_TEXTURE_2D, 0);
    if (depthStatus != GL_FRAMEBUFFER_COMPLETE) {
        setError([NSString stringWithFormat:@"depth copy FBO %u", (unsigned)depthStatus]);
        return;
    }
    gWidth = w;
    gHeight = h;
    setError(nil);
}

extern "C" JNIEXPORT void JNICALL Java_m3render_MetalBackend_nProcess(
    JNIEnv *env,
    jclass,
    jint gameFbo,
    jint depthTex,
    jint colorTex,
    jint width,
    jint height,
    jfloatArray params,
    jboolean copyColor
) {
    if (!gQueue || !gInFbo || !gOutFbo || width != gWidth || height != gHeight || !params) {
        return;
    }
    if (env->GetArrayLength(params) < kParamCount) {
        return;
    }
    jfloat *p = env->GetFloatArrayElements(params, nullptr);
    if (!p) {
        return;
    }
    GLint prevDraw = 0;
    GLint prevRead = 0;
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &prevDraw);
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &prevRead);
    GLenum copyErr = GL_NO_ERROR;
    // A dump takes the long way round: it reads the single copies back.
    bool pairCopied = false;
    if (copyColor && gInPairFbo && p[111] <= 0.5f) {
        SavedGl saved;
        while (glGetError() != GL_NO_ERROR) {
        }
        copyPairInto(gInPairFbo, (GLuint)colorTex, (GLuint)depthTex, width, height);
        copyErr = glGetError();
        pairCopied = copyErr == GL_NO_ERROR;
    }
    if (copyColor && !pairCopied) {
        GLint prevProg = 0;
        GLint prevVao = 0;
        GLint prevTex = 0;
        GLint prevActive = 0;
        GLint vp[4];
        glGetIntegerv(GL_CURRENT_PROGRAM, &prevProg);
        glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &prevVao);
        glGetIntegerv(GL_ACTIVE_TEXTURE, &prevActive);
        glGetIntegerv(GL_VIEWPORT, vp);
        glActiveTexture(GL_TEXTURE0);
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
        // copyColorFromTex turns these off. GlStateManager caches its own idea
        // of them, so anything Minecraft draws afterwards keeps running with
        // them off; with GL_DEPTH_TEST disabled OpenGL writes no depth at all,
        // which silently emptied the sun shadow map.
        GLboolean hadDepth = glIsEnabled(GL_DEPTH_TEST);
        GLboolean hadBlend = glIsEnabled(GL_BLEND);
        GLboolean hadCull = glIsEnabled(GL_CULL_FACE);
        while (glGetError() != GL_NO_ERROR) {
        }
        glBindFramebuffer(GL_FRAMEBUFFER, 0);
        copyColorFromTex((GLuint)colorTex, width, height);
        copyErr = glGetError();
        if (hadDepth) {
            glEnable(GL_DEPTH_TEST);
        }
        if (hadBlend) {
            glEnable(GL_BLEND);
        }
        if (hadCull) {
            glEnable(GL_CULL_FACE);
        }
        glBindVertexArray(prevVao);
        glActiveTexture(GL_TEXTURE0);
        glBindTexture(GL_TEXTURE_2D, prevTex);
        glActiveTexture(prevActive);
        glUseProgram(prevProg);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, prevDraw);
        glBindFramebuffer(GL_READ_FRAMEBUFFER, prevRead);
        glViewport(vp[0], vp[1], vp[2], vp[3]);
    }

    Uniforms u;
    memset(&u, 0, sizeof(u));
    u.invSize[0] = 1.0f / (float)width;
    u.invSize[1] = 1.0f / (float)height;
    u.exposure = p[0];
    u.bloom = p[1];
    u.rain = p[2];
    u.water = p[3];
    u.fogColor[0] = p[4];
    u.fogColor[1] = p[5];
    u.fogColor[2] = p[6];
    u.fxaa = p[7];
    u.aces = p[8];
    u.vignette = p[9];
    u.saturation = p[10];
    u.bloomThreshold = p[11];
    u.sunView[0] = p[12];
    u.sunView[1] = p[13];
    u.sunView[2] = p[14];
    u.farPlane = p[15];
    u.ssao = p[16];
    u.shadows = p[17];
    memcpy(u.invProj, p + 18, 16 * sizeof(float));
    u.debugMode = p[34];
    u.camPos[0] = p[35];
    u.camPos[1] = p[36];
    u.camPos[2] = p[37];
    u.sunWorld[0] = p[38];
    u.sunWorld[1] = p[39];
    u.sunWorld[2] = p[40];
    u.casterCount = p[41];
    memcpy(u.caster, p + 42, 24 * sizeof(float));
    memcpy(u.invView, p + 66, 16 * sizeof(float));
    memcpy(u.proj, p + 82, 16 * sizeof(float));
    u.voxelOrigin[0] = p[98];
    u.voxelOrigin[1] = p[99];
    u.voxelOrigin[2] = p[100];
    u.voxelDim[0] = p[101];
    u.voxelDim[1] = p[102];
    u.voxelDim[2] = p[103];
    u.voxelReady = gVoxelTex ? p[104] : 0.0f;
    u.relight = p[105];
    u.deshade = p[106];
    u.time = p[107];
    u.cloudiness = p[108];
    u.waterQuality = p[109];
    u.reflections = p[110];
    u.waves = p[117];
    u.waterTint = p[118];
    u.underwater = p[119];
    u.waterColor[0] = p[120];
    u.waterColor[1] = p[121];
    u.waterColor[2] = p[122];
    u.entityCount = p[123];
    memcpy(u.entityData, p + 124, 96 * sizeof(float));
    u.godRays = p[220];
    u.glare = p[221];
    memcpy(u.lightMatrix, p + 222, 16 * sizeof(float));
    u.shadowReady = gShadowTex ? p[238] : 0.0f;
    u.shadowTexel = p[239];
    u.explosionCount = p[240];
    u.explosionStrength = p[241];
    u.explosionPad0 = p[242];
    u.explosionPad1 = p[243];
    memcpy(u.explosionData, p + 244, 48 * sizeof(float));
    u.giStrength = p[292];
    u.aoQuality = p[293];
    u.shadowQuality = p[294];
    u.underwaterRays = p[295];
    u.camSky = p[296];
    u.waterDistance = p[300];
    u.waterMapReady = gWaterMapTex && gWaterMapTex.width > 1 ? p[301] : 0.0f;
    u.waterMapCenter[0] = p[302];
    u.waterMapCenter[1] = p[303];
    if (copyColor) {
        // The capture belongs to this frame only; debug re-runs of the same
        // frame reuse it.
        gOpaqueThisFrame = gOpaqueCaptured;
        gOpaqueCaptured = false;
    }
    u.opaqueReady = (gOpaqueThisFrame && gOpaqueTex && gOpaqueDepthTex) ? 1.0f : 0.0f;
    u.oceanTime = p[305];
    u.wind = p[306];
    u.windDir[0] = p[307];
    u.windDir[1] = p[308];
    u.foamAmount = p[309];
    u.camWaterClass = p[310];
    u.camWaterType = p[311];
    memcpy(u.waterTypes, p + 313, 72 * sizeof(float));
    memcpy(u.waterBodies, p + 400, 40 * sizeof(float));
    u.oceanHeight = p[440];
    u.seaY = p[441];
    u.breaking = p[442];
    u.swellScale = p[443];
    u.stoneRelief = p[444];
    u.puddleDt = p[445];
    u.puddleRain = p[446];
    u.puddleMax = p[447];
    u.puddleTau = p[448];
    u.puddleDry = p[449];
    u.puddleLevel0 = p[450];
    u.puddleFilm0 = p[451];
    u.puddleSize = p[452];
    u.wetness = p[453];
    u.puddleForce = p[454];
    u.rainMapReady = gRainMapTex && gRainMapTex.width > 1 ? p[301] : 0.0f;
    u.puddleReset = p[456];
    u.puddleFrame = p[457];
    u.fallWobble = p[458];
    u.fallStreaks = p[459];
    u.rainDrops = p[460];
    u.rainDropLength = p[461];
    u.rainDropOpacity = p[462];
    u.rainDropTint = p[463];
    u.fallImpact = p[464];
    u.camDepth = p[465];
    u.surfHeight = p[466] > 0.01f && surfReady() ? p[466] : 0.0f;
    u.surfEvery = p[467];
    u.surfTime = p[468];
    u.surfPeriod = p[469];
    u.surfBreak = p[470];
    u.surfSpread = p[471];
    u.surfWaves = p[472];
    u.surfTrigger = p[473];
    u.perfSkip = p[474];
    u.wetActive = p[476];
    u.cloudBase = p[480];
    u.cloudThick = p[481];
    u.cloudType = p[482];
    u.cloudWind = p[483];
    u.cloudDir = p[484];
    u.cirrus = p[485];
    u.cloudSteps = fmaxf(8.0f, p[486]);
    u.cloudDetail = p[487];
    u.gradeTemp = p[496];
    u.gradeTint = p[497];
    u.gradeSat = p[498];
    u.gradeVibrance = p[499];
    u.gradeContrast = p[500];
    u.gradeMid = p[501];
    u.gradeBlack = p[502];
    u.gradeHigh = p[503];
    memcpy(u.gradeShadowTint, p + 504, 3 * sizeof(float));
    memcpy(u.gradeLightTint, p + 507, 3 * sizeof(float));
    u.gradeAmount = p[510];
    u.shadowSoft = p[512];
    u.shadowDist = p[513];
    u.rtOn = p[516];
    u.rtGi = p[517];
    u.rtRays = p[518];
    u.rtDist = p[519];
    u.rtRefl = p[520];
    u.seaNear = p[521];
    u.reliefDistance = p[522];
    u.cloudShadows = p[523];
    u.worldKind = p[524];
    u.hazeColor[0] = p[525];
    u.hazeColor[1] = p[526];
    u.hazeColor[2] = p[527];
    u.hazeEnd = p[488];
    u.moonPhase = p[489];
    u.stars = p[490];
    u.aurora = p[491];
    u.rainbow = p[492];
    memcpy(u.rimSea, p + 528, 32 * sizeof(float));
    u.rimType = p[560];
    memcpy(u.farLand, p + 561, 24 * sizeof(float));
    u.dof = p[493];
    u.dofStop = p[494];
    u.dofFocus = p[495];
    u.dofBlades = p[478];
    u.dofSamples = fmaxf(16.0f, fminf(p[479], 512.0f));
    memcpy(u.boltData, p + 585, 8 * sizeof(float));
    memcpy(u.boltKind, p + 593, 2 * sizeof(float));
    u.rainHaze = p[595];
    u.lampGlow = p[596];
    // Render scale: the lighting runs on a smaller grid and composite brings
    // it back to full size. The probes (shadow, occlusion, bounce) run at a
    // share of that grid: Light Resolution, 1 full, 2 half, 4 quarter.
    float lightScale = fmaxf(0.25f, fminf(p[475], 1.0f));
    int lw = lightScale > 0.999f ? width : (int)ceilf((float)width * lightScale);
    int lh = lightScale > 0.999f ? height : (int)ceilf((float)height * lightScale);
    if (gLitTex && ((int)gLitTex.width != lw || (int)gLitTex.height != lh)) {
        id<MTLTexture> lit = hdrTex(lw, lh);
        id<MTLTexture> behindLit = hdrTex((lw + 1) / 2, (lh + 1) / 2);
        id<MTLTexture> beam = beamTexFor(lw, lh);
        id<MTLTexture> hit = privateTexOf(MTLPixelFormatR32Float, lw, lh);
        if (lit && behindLit && beam && hit) {
            gLitTex = lit;
            gSeaBeam = beam;
            gSeaHit = hit;
            gBehindTex = behindLit;
        }
    }
    int probeDiv = p[514] < 1.5f ? 1 : (p[514] > 3.0f ? 4 : 2);
    int pw = ((int)gLitTex.width + probeDiv - 1) / probeDiv;
    int ph = ((int)gLitTex.height + probeDiv - 1) / probeDiv;
    if (gProbeA && ((int)gProbeA.width != pw || (int)gProbeA.height != ph)) {
        id<MTLTexture> a = hdrTex(pw, ph);
        id<MTLTexture> b = hdrTex(pw, ph);
        id<MTLTexture> ba = hdrTex(pw, ph);
        id<MTLTexture> bb = hdrTex(pw, ph);
        id<MTLTexture> fa = hdrTex(pw, ph);
        id<MTLTexture> fb = hdrTex(pw, ph);
        if (a && b && ba && bb && fa && fb) {
            gProbeA = a;
            gProbeB = b;
            gBehindProbeA = ba;
            gBehindProbeB = bb;
            gProbeFA = fa;
            gProbeFB = fb;
        }
    }
    u.lightScale = (float)gLitTex.width / (float)width;
    if (u.debugMode > 0.5f || (u.dof > 0.01f && !prepareLens())) {
        u.dof = 0.0f;
    }
    u.probeSize[0] = (float)gProbeA.width;
    u.probeSize[1] = (float)gProbeA.height;
    bool diagnostics = p[111] > 0.5f;
    gStrictSync = p[477] > 0.5f;
    env->ReleaseFloatArrayElements(params, p, JNI_ABORT);

    // Color and depth must belong to the same frame. Previously depth was
    // copied after Metal completed, so every frame lit current color with the
    // previous frame's geometry and shimmered whenever the camera moved.
    // Hand-off between the two APIs without stalling the CPU: glFlush puts
    // the copies on the GPU ahead of the Metal pass, and waitUntilScheduled
    // below puts the Metal pass ahead of the blit back. The GPU runs them in
    // that order while the CPU goes on with the rest of the frame.
    if (copyColor && !pairCopied) {
        copyDepth((GLuint)gameFbo, (GLuint)depthTex, width, height, diagnostics);
    }
    if (gStrictSync || diagnostics) {
        glFinish();
    } else {
        glFlush();
    }
    // One frame of Metal work in flight, no more. Without this the CPU ran
    // three or four frames ahead and then stood still for all of them at once,
    // about 100 ms: a smooth average with a stutter in it. The frame's GL work
    // is already on its way, so the GPU stays busy while this waits.
    waitForGpu();

    uint32_t *seen = (uint32_t *)gSeen.contents;
    if (copyColor) {
        gFramesSinceWater = seen[0] ? 0 : gFramesSinceWater + 1;
        gFramesSinceFall = seen[1] ? 0 : gFramesSinceFall + 1;
        gFramesSinceCloudedLand = seen[2] ? 0 : gFramesSinceCloudedLand + 1;
        seen[0] = 0;
        seen[1] = 0;
        seen[2] = 0;
    }

    int bw = (int)gBloomA.width;
    int bh = (int)gBloomA.height;
    id<MTLCommandBuffer> cmd = [gQueue commandBuffer];
    encodeUploads(cmd);
    // Shader lab timing: passes to leave out (bits as in M3Settings.perfSkip).
    int skip = (int)u.perfSkip;
    Passes pass;
    prepareSky(u);
    CloudStep cloudStep;
    bool cloudsInView = prepareCloudView(u, cloudStep) && !(skip & 2);
    // Dry ground needs no bookkeeping. The columns start over from the tracked
    // level once it rains again.
    static bool puddlesRested = false;
    bool puddlesRun = copyColor && !(skip & 256) && (u.wetActive > 0.5f || u.puddleReset > 0.5f);
    if (puddlesRun && puddlesRested) {
        u.puddleReset = 1.0f;
        puddlesRested = false;
    } else if (copyColor && !puddlesRun) {
        puddlesRested = true;
    }
    pass.cmd = cmd;
    pass.uniforms = &u;
    if ((skip & 32768) && copyColor && !diagnostics) {
        pass.samples = passSamples();
    }
    uint32_t state = 0;
    state |= u.water > 0.5f ? kStateUnderwater : 0;
    state |= u.rtOn > 0.5f ? kStateRayTracing : 0;
    state |= u.rain > 0.0f ? kStateRain : 0;
    state |= u.wetness > 0.001f && u.wetActive > 0.5f ? kStateWet : 0;
    state |= u.surfHeight > 0.01f ? kStateSurf : 0;
    bool bolts = u.boltData[3] > 0.004f || u.boltData[7] > 0.004f;
    state |= u.explosionCount > 0.5f || bolts ? kStateExplosions : 0;
    state |= u.seaNear > 0.5f ? kStateSea : 0;
    state |= u.voxelReady > 0.5f && u.waterMapReady > 0.5f && u.opaqueReady > 0.5f ? kStateLoaded : 0;
    // Debug views and the lab's timing switches only exist in the general one.
    if (u.debugMode > 0.5f || (skip & (512 | 1024 | 2048 | 4096 | 8192 | 16384 | 65536))) {
        state = 0;
    }
    // First everything that only needs what the CPU sent, side by side: the
    // ocean's rows, the sky, the rain water and the probes.
    OceanStep step;
    bool oceanRuns = false;
    // One threadgroup of a quarter line's width per line of each cascade.
    MTLSize lines = MTLSizeMake(kOceanN, kOceanCascades, 1);
    MTLSize line = MTLSizeMake(kOceanN / 4, 1, 1);
    if (copyColor && gOceanHasSpectrum && !(skip & 1) && (gOceanFresh || gFramesSinceWater < 8)) {
        // Advance the ocean once per frame: the spectrum at the current time
        // and its FFT along the rows, the columns with slopes and foam, then
        // the mip chain the water samples at a distance.
        float dt = gOceanLastTime < 0.0f ? 0.0f : u.oceanTime - gOceanLastTime;
        if (dt < 0.0f || dt > 0.25f) {
            dt = dt < 0.0f && dt > -1.0f ? 0.0f : 0.016f;
        }
        gOceanLastTime = u.oceanTime;
        step.time = fmodf(u.oceanTime, 200.0f);
        // Breaking sharpens the crests (more horizontal displacement), lets
        // more of them fold and keeps the foam they leave for longer.
        float breaking = fmaxf(0.0f, fminf(u.breaking, 2.0f));
        step.choppy = 0.75f + 0.35f * breaking;
        step.dt = dt;
        step.foamDecay = 0.45f - 0.12f * breaking;
        step.foamRare = whitecapRarity(u.wind, breaking);
        step.foamGain = 2.0f;
        step.reset = gOceanFresh ? 1.0f : 0.0f;
        step.pad = 0.0f;
        for (int c = 0; c < 4; c++) {
            // The ripples of the smallest cascade leave no foam.
            step.fold[c] = c < 2 ? 1.0f / fmaxf(step.choppy * gOceanFold[c], 0.02f) : 0.0f;
        }
        gOceanFresh = false;
        oceanRuns = true;
        pass.begin("oceanRows");
        [pass.enc setComputePipelineState:gOceanRows];
        pass.texture(gOceanH0, 0);
        pass.texture(gOceanTmpA, 1);
        pass.texture(gOceanTmpB, 2);
        [pass.enc setBytes:&step length:sizeof(step) atIndex:0];
        [pass.enc dispatchThreadgroups:lines threadsPerThreadgroup:line];
        [pass.enc setBytes:&u length:sizeof(u) atIndex:0];
    }
    pass.buffer(gSeen, 4);
    if (!(skip & 2)) {
        pass.texture(gCloudWeather, 1);
        pass.texture(gCloudShape, 2);
        pass.texture(gCloudDetail, 3);
        // The light inside the clouds: all of it at once when the sky jumps,
        // else a few columns each frame while the scene is lit.
        if (u.cloudiness > 0.01f && gCloudLightWhole) {
            encodeCloudLight(pass, u, true);
            pass.barrier();
        }
        pass.texture(gSkyDome, 0);
        pass.texture(gCirrusTex, 4);
        for (int i = 0; i < 3; i++) {
            pass.texture(gCloudLight[i], 5 + i);
        }
        pass.texture(gDepthTex, 8);
        pass.texture(gClearDome, 9);
        pass.run("sky", gSkyDomePass, (int)gSkyDome.width / 4, (int)gSkyDome.height / 4);
        if (u.cloudShadows > 0.01f) {
            pass.texture(gCloudShade, 0);
            pass.run("cloudShade", gCloudShadePass, (int)gCloudShade.width, (int)gCloudShade.height);
        }
        if (cloudsInView && !(skip & 262144)) {
            pass.texture(gCloudRays, 0);
            pass.texture(gCloudWhere, 4);
            pass.begin("cloudView");
            [pass.enc setBytes:&cloudStep length:sizeof(cloudStep) atIndex:5];
            [pass.enc setComputePipelineState:gCloudViewPass];
            [pass.enc dispatchThreads:MTLSizeMake(gCloudRays.width, gCloudRays.height, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
        }
    }
    // Rain water: once per real frame, in the window of columns around the
    // camera. Debug re-runs of the frame leave it alone.
    pass.buffer(gPuddleCells, 2);
    pass.texture(gRainMapTex, 14);
    if (puddlesRun) {
        pass.texture(gVoxelTex, 3);
        pass.run("puddles", gPuddlePass, kPuddleWindow, kPuddleWindow);
    }
    pass.texture(gInTex, 0);
    pass.texture(gDepthTex, 1);
    pass.texture(gVoxelTex, 2);
    pass.texture(gShadowTex, 3);
    pass.texture(gProbeA, 4);
    pass.texture(gProbeB, 5);
    pass.texture(gAtlasTex, 6);
    pass.texture(gPlantTex, 7);
    pass.buffer(gPlantModels, 1);
    pass.texture(gWaterMapTex, 8);
    pass.texture(gDepthTex, 9);
    pass.passKind(0.0f);
    if (!(skip & 4)) {
        id<MTLComputePipelineState> pso = variantFor(@"probePass", state & (kStateRayTracing | kStateRain | kStateLoaded), gProbePass);
        pass.run("probes", pso, (int)gProbeA.width, (int)gProbeA.height);
    }
    // The frame captured before the translucent terrain, lit like the real
    // one wherever the side of falling water lets it show through. Both
    // passes leave every other pixel at once.
    bool behind = u.opaqueReady > 0.5f && u.water < 0.5f && u.waterMapReady > 0.5f && !(skip & 8)
        && (gFramesSinceFall < 30 || diagnostics);
    if (behind) {
        pass.passKind(1.0f);
        pass.texture(gOpaqueTex, 0);
        pass.texture(gOpaqueDepthTex, 1);
        pass.texture(gBehindProbeA, 4);
        pass.texture(gBehindProbeB, 5);
        pass.run("behindProbes", variantFor(@"probePass", (state & (kStateLoaded | kStateRain)) | kStateBehind, gProbePass),
            (int)gProbeA.width, (int)gProbeA.height);
        pass.passKind(0.0f);
    }
    pass.barrier();
    if (oceanRuns) {
        pass.begin("oceanColumns");
        [pass.enc setComputePipelineState:gOceanColumns];
        pass.texture(gOceanTmpA, 0);
        pass.texture(gOceanTmpB, 1);
        pass.texture(gOceanField, 2);
        [pass.enc setBytes:&step length:sizeof(step) atIndex:0];
        [pass.enc dispatchThreadgroups:lines threadsPerThreadgroup:line];
        [pass.enc setBytes:&u length:sizeof(u) atIndex:0];
    }
    if (cloudsInView) {
        pass.texture(gCloudRays, 0);
        pass.texture(gCloudWhere, 1);
        pass.texture(gCloudPicture[(gCloudTurn + 1) & 1], 2);
        pass.texture(gCloudPicture[gCloudTurn & 1], 3);
        pass.begin("cloudResolve");
        [pass.enc setBytes:&cloudStep length:sizeof(cloudStep) atIndex:5];
        [pass.enc setComputePipelineState:gCloudResolvePass];
        [pass.enc dispatchThreads:MTLSizeMake(gCloudPicture[0].width, gCloudPicture[0].height, 1) threadsPerThreadgroup:kGroupSize];
    }
    // The surf where the player can see it, one cell a block.
    if (u.surfHeight > 0.01f && u.waterMapReady > 0.5f) {
        int reach = MIN((int)(u.waterDistance * 1.15f) + 8, kSurfMapSize / 2);
        const int origin[2] = {(int)floorf(u.camPos[0]) - reach, (int)floorf(u.camPos[2]) - reach};
        pass.begin("surfMap");
        [pass.enc setComputePipelineState:gSurfMapPass];
        pass.texture(gSurfTex, 0);
        pass.texture(gSurfLeftTex, 1);
        pass.texture(gSwellTex, 13);
        [pass.enc setBytes:origin length:sizeof(origin) atIndex:5];
        [pass.enc dispatchThreads:MTLSizeMake((NSUInteger)reach * 2, (NSUInteger)reach * 2, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
    }
    // Soft shadow penumbrae and the denoise of the ray traced light. Hard
    // shadows without ray tracing read the probes as they are.
    bool probeFiltered = (u.shadowSoft > 0.01f || u.rtOn > 0.5f) && !(skip & 4) && gProbeFA && gProbeFB;
    if (probeFiltered) {
        pass.texture(gProbeA, 0);
        pass.texture(gProbeB, 1);
        pass.texture(gProbeFA, 2);
        pass.texture(gProbeFB, 3);
        pass.run("probeFilter", gProbeFilter, (int)gProbeA.width, (int)gProbeA.height);
    }
    if (oceanRuns) {
        pass.barrier();
        pass.begin("oceanResolve");
        [pass.enc setComputePipelineState:gOceanResolve];
        pass.texture(gOceanField, 0);
        pass.texture(gOceanWaveLevels[0], 1);
        pass.texture(gOceanHeightLevels[0], 2);
        [pass.enc dispatchThreads:MTLSizeMake(kOceanN, kOceanN, kOceanCascades) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
        pass.begin("oceanMips");
        [pass.enc setComputePipelineState:gOceanMips];
        for (NSUInteger level = 0; level < 8; level += 4) {
            pass.barrier();
            for (NSUInteger i = 0; i <= 4; i++) {
                pass.texture(gOceanWaveLevels[level + i], (int)i);
                pass.texture(gOceanHeightLevels[level + i], (int)(5 + i));
            }
            NSUInteger size = (NSUInteger)kOceanN >> (level + 1);
            [pass.enc dispatchThreads:MTLSizeMake(size, size, kOceanCascades) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
        }
    }
    pass.barrier();
    pass.texture(gOceanHeight, 12);
    pass.texture(gSwellTex, 13);
    bool surf = u.surfHeight > 0.01f;
    pass.texture(surf ? gBreakerTex : gNoBreaker, 19);
    pass.texture(surf ? gLumpTex : gNoBreaker, 22);
    pass.texture(surf ? gSurfTex : gNoSurf, 20);
    pass.texture(surf ? gSurfLeftTex : gNoSurf, 21);
    // Where the raised sea begins along the rays of each tile. The light
    // passes only read it under these same conditions.
    uint32_t seaState = state & (kStateSurf | kStateSea | kStateLoaded);
    bool raisedSea = u.seaNear > 0.5f && (u.oceanHeight > 0.01f || u.surfHeight > 0.01f) && u.water < 0.5f
        && u.waterMapReady > 0.5f && u.waterDistance > 0.5f && !(skip & 1024);
    if (raisedSea) {
        float lit[2] = {(float)gLitTex.width, (float)gLitTex.height};
        pass.texture(gSeaBeam, 0);
        pass.begin("seaBeam");
        [pass.enc setComputePipelineState:variantFor(@"seaBeam", seaState, gSeaBeamPass)];
        [pass.enc setBytes:lit length:sizeof(lit) atIndex:5];
        [pass.enc dispatchThreads:MTLSizeMake(gSeaBeam.width, gSeaBeam.height, 1) threadsPerThreadgroup:kGroupSize];
        pass.barrier();
    }
    pass.texture(gVoxelTex, 3);
    pass.texture(gSkyDome, 4);
    pass.texture(gShadowTex, 5);
    pass.texture(gOceanWave, 8);
    pass.texture(gWaterMapTex, 9);
    pass.texture(gCloudShade, 16);
    pass.texture(gFoamTex, 18);
    pass.texture(cloudsInView ? gClearDome : gSkyDome, 23);
    pass.texture(cloudsInView ? gCloudPicture[gCloudTurn & 1] : gNothingBehind, 24);
    if (raisedSea && !(skip & 16)) {
        pass.texture(gSeaHit, 0);
        pass.texture(gSeaBeam, 1);
        pass.texture(gDepthTex, 2);
        pass.texture(gOpaqueDepthTex ?: gDepthTex, 11);
        pass.run("seaTrace", variantFor(@"seaTrace", seaState, gSeaTracePass), (int)gSeaHit.width, (int)gSeaHit.height);
    }
    if (behind) {
        pass.passKind(1.0f);
        pass.texture(gOpaqueTex, 0);
        pass.texture(gBehindTex, 1);
        pass.texture(gOpaqueDepthTex, 2);
        pass.texture(gBehindProbeA, 6);
        pass.texture(gBehindProbeB, 7);
        pass.texture(gOpaqueTex, 10);
        pass.texture(gOpaqueDepthTex, 11);
        pass.texture(gDepthTex, 15);
        pass.texture(gSeaBeam, 17);
        pass.run("behindLight", variantFor(@"lightScene", state | kStateBehind, gLightScene),
            (int)gBehindTex.width, (int)gBehindTex.height);
        pass.passKind(0.0f);
    }
    if (behind || raisedSea) {
        pass.barrier();
    }
    if (!(skip & 16)) {
        pass.texture(gInTex, 0);
        pass.texture(gLitTex, 1);
        pass.texture(gDepthTex, 2);
        pass.texture(probeFiltered ? gProbeFA : gProbeA, 6);
        pass.texture(probeFiltered ? gProbeFB : gProbeB, 7);
        pass.texture(gOpaqueTex ?: gInTex, 10);
        pass.texture(gOpaqueDepthTex ?: gDepthTex, 11);
        pass.texture(behind ? gBehindTex : gNothingBehind, 15);
        pass.texture(gSeaHit, 17);
        pass.run("light", variantFor(@"lightScene", state, gLightScene), (int)gLitTex.width, (int)gLitTex.height);
    }
    if (u.cloudiness > 0.01f && !(skip & 2) && !(skip & 131072)) {
        encodeCloudLight(pass, u, false);
    }
    id<MTLTexture> seaHit = raisedSea && !(skip & 16) ? gSeaHit : gNothingBehind;
    // Shafts, spray and the sun's visibility need the depth and the waves. Composite
    // reads the visibility for the glare as well, so the pass has to run
    // whenever either effect is on.
    if ((u.godRays > 0.01f || u.glare > 0.01f || u.surfHeight > 0.01f
        || (u.water > 0.5f && u.underwater > 0.01f)) && u.debugMode < 0.5f && !(skip & 64)) {
        pass.texture(gDepthTex, 0);
        pass.texture(gRayTex, 1);
        pass.texture(gVoxelTex, 2);
        pass.texture(gSwellTex, 3);
        pass.texture(gSkyDome, 4);
        pass.texture(seaHit, 5);
        pass.run("rays", gRayPass, (int)gRayTex.width, (int)gRayTex.height);
    }
    pass.barrier();
    // Clouds in front of land: from above the deck, or on a peak inside it.
    if (cloudsInView && gFramesSinceCloudedLand < 8 && u.debugMode < 0.5f && !(skip & 16)) {
        pass.texture(gLitTex, 0);
        pass.texture(gCloudPicture[gCloudTurn & 1], 1);
        pass.texture(gCloudWhere, 2);
        pass.texture(gDepthTex, 3);
        pass.texture(seaHit, 4);
        pass.run("cloudOver", gCloudOverPass, (int)gLitTex.width, (int)gLitTex.height);
        pass.barrier();
    }
    // Fire and smoke, then lightning and sparks on top.
    if (gBlastCount > 0 && u.explosionCount > 0.5f && u.debugMode < 0.5f && !(skip & 16) && prepareBlasts()) {
        pass.buffer(gBlastData, 7);
        pass.texture(gBlastVolume, 0);
        pass.begin("blastField");
        [pass.enc setComputePipelineState:gBlastFieldPass];
        [pass.enc dispatchThreads:MTLSizeMake(kBlastCells, kBlastCells, (NSUInteger)(kBlastCells * gBlastCount))
            threadsPerThreadgroup:MTLSizeMake(8, 8, 4)];
        pass.barrier();
        pass.texture(gBlastLight, 0);
        pass.texture(gBlastVolume, 1);
        pass.texture(gVoxelTex, 2);
        pass.begin("blastShade");
        [pass.enc setComputePipelineState:gBlastShadePass];
        [pass.enc dispatchThreads:MTLSizeMake(kBlastShadeCells, kBlastShadeCells, (NSUInteger)(kBlastShadeCells * gBlastCount))
            threadsPerThreadgroup:MTLSizeMake(8, 8, 4)];
        pass.barrier();
        pass.texture(gBlastTex, 0);
        pass.texture(gBlastWhere, 1);
        pass.texture(gDepthTex, 2);
        pass.texture(seaHit, 3);
        pass.texture(gBlastVolume, 4);
        pass.texture(gBlastLight, 5);
        pass.texture(gCloudShape, 6);
        pass.texture(gCloudDetail, 7);
        pass.run("blastMarch", gBlastMarchPass, (int)gBlastTex.width, (int)gBlastTex.height);
        pass.barrier();
        pass.texture(gLitTex, 0);
        pass.texture(gBlastTex, 1);
        pass.texture(gBlastWhere, 2);
        pass.texture(gDepthTex, 3);
        pass.texture(seaHit, 4);
        pass.texture(gBlastFar, 5);
        pass.run("blastOver", gBlastOverPass, (int)gLitTex.width, (int)gLitTex.height);
        pass.barrier();
        // From here on the smoke counts as the surface the lens looks at.
        seaHit = gBlastFar;
    }
    if ((bolts || gGlowCount > 0) && u.water < 0.5f && u.debugMode < 0.5f && !(skip & 16)) {
        pass.end();
        MTLRenderPassDescriptor *desc = [MTLRenderPassDescriptor renderPassDescriptor];
        desc.colorAttachments[0].texture = gLitTex;
        desc.colorAttachments[0].loadAction = MTLLoadActionLoad;
        desc.colorAttachments[0].storeAction = MTLStoreActionStore;
        id<MTLRenderCommandEncoder> draw = [cmd renderCommandEncoderWithDescriptor:desc];
        [draw setFragmentTexture:gDepthTex atIndex:0];
        [draw setFragmentTexture:seaHit atIndex:1];
        [draw setFragmentTexture:cloudsInView ? gCloudPicture[gCloudTurn & 1] : gNothingBehind atIndex:2];
        [draw setFragmentTexture:gCloudShape atIndex:3];
        [draw setVertexBytes:&u length:sizeof(u) atIndex:0];
        [draw setFragmentBytes:&u length:sizeof(u) atIndex:0];
        if (bolts && gGlowLines) {
            [draw setFragmentBuffer:gGlowLines offset:0 atIndex:1];
        }
        if (bolts) {
            [draw setRenderPipelineState:gFlashPass];
            [draw drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
        }
        if (gGlowCount > 0) {
            [draw setRenderPipelineState:gGlowPass];
            [draw setVertexBuffer:gGlowLines offset:0 atIndex:1];
            [draw drawPrimitives:MTLPrimitiveTypeTriangleStrip vertexStart:0 vertexCount:4 instanceCount:(NSUInteger)gGlowCount];
        }
        [draw endEncoding];
    }
    bool bloom = u.bloom > 0.01f && u.debugMode < 0.5f && !(skip & 32);
    bool lens = u.dof > 0.01f;
    if (lens) {
        static CFTimeInterval lastLens;
        CFTimeInterval now = CFAbsoluteTimeGetCurrent();
        float dt = (float)fmax(0.0, fmin(now - lastLens, 0.25));
        lastLens = now;
        pass.buffer(gLens, 6);
        pass.texture(gDepthTex, 0);
        pass.texture(seaHit, 1);
        pass.begin("lensFocus");
        [pass.enc setBytes:&dt length:sizeof(dt) atIndex:5];
        [pass.enc setComputePipelineState:gLensFocusPass];
        [pass.enc dispatchThreads:MTLSizeMake(1, 1, 1) threadsPerThreadgroup:MTLSizeMake(1, 1, 1)];
    }
    // Bloom and the depth of field start from the same picture, side by side.
    if (bloom) {
        pass.texture(gLitTex, 0);
        pass.texture(gBloomA, 1);
        pass.run("bloom", gExtract, bw, bh);
    }
    if (bloom || lens) {
        pass.barrier();
    }
    if (bloom) {
        pass.texture(gBloomA, 0);
        pass.texture(gBloomB, 1);
        pass.run("blurH", gBlurH, bw, bh);
    }
    if (lens) {
        pass.texture(gLitTex, 0);
        pass.texture(gLensSrc, 1);
        pass.texture(gDepthTex, 2);
        pass.texture(seaHit, 3);
        pass.run("lensPrep", gLensPrepPass, (int)gLensSrc.width, (int)gLensSrc.height);
    }
    if (bloom || lens) {
        pass.barrier();
    }
    if (bloom) {
        pass.texture(gBloomB, 0);
        pass.texture(gBloomA, 1);
        pass.run("blurV", gBlurV, bw, bh);
    }
    if (lens) {
        int tw = (int)gLensTiles[0].width;
        int th = (int)gLensTiles[0].height;
        pass.texture(gLensSrc, 0);
        pass.texture(gLensTiles[0], 1);
        pass.run("lensTiles", gLensTilesPass, tw, th);
        pass.barrier();
        pass.texture(gLensTiles[0], 0);
        pass.texture(gLensTiles[1], 1);
        pass.run("lensReach", gLensReachPass, tw, th);
        pass.barrier();
        pass.texture(gLensSrc, 0);
        pass.texture(gLensFar[0], 2);
        pass.texture(gLensNear[0], 3);
        pass.run("lensGather", gLensGatherPass, (int)gLensSrc.width, (int)gLensSrc.height);
        pass.barrier();
        pass.texture(gLensFar[0], 0);
        pass.texture(gLensNear[0], 1);
        pass.texture(gLensFar[1], 2);
        pass.texture(gLensNear[1], 3);
        pass.texture(gLensSrc, 4);
        pass.texture(gLensTiles[1], 5);
        pass.run("lensFill", gLensFillPass, (int)gLensSrc.width, (int)gLensSrc.height);
    }
    if (bloom || lens) {
        pass.barrier();
    }
    if (!(skip & 128)) {
        bool smooth = u.fxaa > 0.5f && u.debugMode < 0.5f;
        pass.texture(gLitTex, 0);
        pass.texture(gBloomA, 1);
        pass.texture(smooth ? gComposed : gOutTex, 2);
        pass.texture(gRayTex, 3);
        pass.texture(gInTex, 4);
        pass.texture(gDepthTex, 5);
        pass.texture(lens ? gLensFar[1] : gNothingBehind, 6);
        pass.texture(lens ? gLensNear[1] : gNothingBehind, 7);
        pass.texture(seaHit, 8);
        pass.buffer(gLens, 6);
        pass.run("composite", gComposite, width, height);
        if (smooth) {
            pass.barrier();
            pass.texture(gComposed, 0);
            pass.texture(gOutTex, 1);
            pass.run("smooth", gSmoothEdges, width, height);
        }
    }
    pass.end();
    pass.collect();
    [cmd addCompletedHandler:^(id<MTLCommandBuffer> done) {
        double gpuMs = (done.GPUEndTime - done.GPUStartTime) * 1000.0;
        if (gpuMs > 0.0 && gpuMs < 1000.0) {
            os_unfair_lock_lock(&gGpuStatsLock);
            gGpuMsAccum += gpuMs;
            gGpuFrames++;
            if (gpuMs > gGpuMsPeak) {
                gGpuMsPeak = gpuMs;
            }
            os_unfair_lock_unlock(&gGpuStatsLock);
        }
    }];
    [cmd commit];
    if (gStrictSync || diagnostics) {
        [cmd waitUntilCompleted];
        gInFlight = nil;
    } else {
        [cmd waitUntilScheduled];
        gInFlight = cmd;
    }
    NSString *cmdErr = diagnostics && cmd.error ? cmd.error.localizedDescription : @"-";

    while (glGetError() != GL_NO_ERROR) {
    }
    glBindFramebuffer(GL_READ_FRAMEBUFFER, gOutFbo);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, gameFbo);
    glDrawBuffer(GL_COLOR_ATTACHMENT0);
    glReadBuffer(GL_COLOR_ATTACHMENT0);
    glBlitFramebuffer(0, 0, width, height, 0, 0, width, height, GL_COLOR_BUFFER_BIT, GL_NEAREST);
    GLenum outBlitErr = glGetError();
    if (diagnostics) {
        unsigned char inPx[4];
        unsigned char outPx[4];
        unsigned char depthPx[4];
        probeSurface(gInSurface, width / 2, height / 2, inPx);
        probeSurface(gOutSurface, width / 2, height / 2, outPx);
        probeSurface(gDepthSurface, width / 2, height / 2, depthPx);
        unsigned inMax = surfaceMax(gInSurface, width, height);
        unsigned outMax = surfaceMax(gOutSurface, width, height);
        unsigned depthMax = surfaceMax(gDepthSurface, width, height);
        unsigned inGlMax = glMaxOfFbo(gInFbo, width, height);
        unsigned outGlMax = glMaxOfFbo(gOutFbo, width, height);
        unsigned gameMax = glMaxOfFbo((GLuint)gameFbo, width, height);
        gPixelStats = [NSString stringWithFormat:
            @"mode=%.0f copyColor=%d colorTex=%d copyErr=%u outBlitErr=%u cmdErr=%@ "
            @"inCenter=%u,%u,%u inMax=%u inGlMax=%u "
            @"outCenter=%u,%u,%u outMax=%u outGlMax=%u "
            @"depthCenter=%u,%u,%u depthMax=%u gameMax=%u",
            u.debugMode,
            (int)copyColor,
            (int)colorTex,
            (unsigned)copyErr,
            (unsigned)outBlitErr,
            cmdErr,
            (unsigned)inPx[0], (unsigned)inPx[1], (unsigned)inPx[2], inMax, inGlMax,
            (unsigned)outPx[0], (unsigned)outPx[1], (unsigned)outPx[2], outMax, outGlMax,
            (unsigned)depthPx[0], (unsigned)depthPx[1], (unsigned)depthPx[2], depthMax,
            gameMax];
    }
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, prevDraw);
    glBindFramebuffer(GL_READ_FRAMEBUFFER, prevRead);
}
