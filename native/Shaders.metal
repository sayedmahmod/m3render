#include <metal_stdlib>
using namespace metal;

struct Uniforms {
    packed_float2 invSize;
    packed_float3 fogColor;
    packed_float3 sunView;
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
    float invProj0;
    float invProj1;
    float invProj2;
    float invProj3;
    float invProj4;
    float invProj5;
    float invProj6;
    float invProj7;
    float invProj8;
    float invProj9;
    float invProj10;
    float invProj11;
    float invProj12;
    float invProj13;
    float invProj14;
    float invProj15;
    float debugMode;
    packed_float3 camPos;
    packed_float3 sunWorld;
    float casterCount;
    float caster0;
    float caster1;
    float caster2;
    float caster3;
    float caster4;
    float caster5;
    float caster6;
    float caster7;
    float caster8;
    float caster9;
    float caster10;
    float caster11;
    float caster12;
    float caster13;
    float caster14;
    float caster15;
    float caster16;
    float caster17;
    float caster18;
    float caster19;
    float caster20;
    float caster21;
    float caster22;
    float caster23;
    float invView0;
    float invView1;
    float invView2;
    float invView3;
    float invView4;
    float invView5;
    float invView6;
    float invView7;
    float invView8;
    float invView9;
    float invView10;
    float invView11;
    float invView12;
    float invView13;
    float invView14;
    float invView15;
    float proj0;
    float proj1;
    float proj2;
    float proj3;
    float proj4;
    float proj5;
    float proj6;
    float proj7;
    float proj8;
    float proj9;
    float proj10;
    float proj11;
    float proj12;
    float proj13;
    float proj14;
    float proj15;
    packed_float3 voxelOrigin;
    packed_float3 voxelDim;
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
    packed_float3 waterColor;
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
    packed_float2 probeSize;
    float camSky;
    float pad0;
    float waterDistance;
    float waterMapReady;
    packed_float2 waterMapCenter;
    float opaqueReady;
    float oceanTime;
    float wind;
    packed_float2 windDir;
    float foamAmount;
    float camWaterClass;
    float camWaterType;
    float waterPad0;
    float waterTypes[72];
    // Per body class, 8 floats: wave height, colour (-1 auto, 0..7 type,
    // 8 custom), custom rgb, clarity, inflow ring height, inflow reach.
    float waterBodies[40];
    // Significant height of the sea's swell in blocks, the world y of the
    // flat sea surface, the breaking setting and the factor the spectrum's
    // swell cascades were scaled by.
    float oceanHeight;
    float seaY;
    float breaking;
    float swellScale;
    // Depth of the cobblestone relief, 0 = flat.
    float stoneRelief;
    // Rain water (RainPuddles.java): seconds since the last simulated frame,
    // rain on open ground (1 rain, 1.5 storm), the level a lasting rain
    // reaches, the fill time constant, the drying factor, the level and film
    // a column starts from, the spacing of low spots, the wetness look, a
    // test level (-1 off), whether the rain map is there, a reset and a
    // frame counter.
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
    // sets), seconds between sets and the surf clock (wraps after 64 sets).
    float surfHeight;
    float surfEvery;
    float surfTime;
    float surfPeriod;   // seconds crest to crest
    float surfBreak;    // breaks at this height over depth
    float surfSpread;   // how much smaller a set may be
    float surfWaves;    // waves per set, give or take one
    float surfTrigger;  // seconds since a set was sent in by hand, below 0 none
    float perfSkip;     // shader lab only: bit mask of parts to skip, for timing
    float lightScale;   // lighting grid over the frame, 1 at full resolution
    float wetActive;    // whether any ground may be wet; else the wet ground is skipped
    float cloudBase;    // world Y of the cloud deck's base
    float cloudThick;   // deck thickness in blocks
    float cloudType;    // 0 flat stratocumulus .. 1 towering cumulus
    float cloudWind;    // drift in blocks per second
    float cloudDir;     // drift direction, radians in the xz plane
    float cirrus;       // high ice cloud amount
    float cloudSteps;   // march steps (quality)
    float cloudDetail;  // edge erosion by the fine noise
    // Colour grade of the picked look (ColorGrade.java): white balance,
    // tone, colour and split toning, and how much of the look is applied.
    float gradeTemp;      // -1 cool .. 1 warm
    float gradeTint;      // -1 green .. 1 magenta
    float gradeSat;       // saturation factor
    float gradeVibrance;  // lifts muted colours, leaves strong ones
    float gradeContrast;  // slope of the tone curve at mid grey
    float gradeMid;       // -1 darker .. 1 brighter mid tones
    float gradeBlack;     // > 0 lifted, faded blacks; < 0 crushed
    float gradeHigh;      // -1 soft .. 1 bright highlights
    packed_float3 gradeShadowTint;  // colour offset in the shade, no luminance
    packed_float3 gradeLightTint;   // colour offset in the light
    float gradeAmount;    // 0 none .. 1 the full look
    float gradePad;
    float shadowSoft;     // penumbra width, 0 hard
    float shadowDist;     // blocks from the camera the sun is traced for
    // Ray tracing (off by default): on, indirect light strength, rays per
    // probe, reach in blocks, reflections on polished blocks.
    float rtOn;
    float rtGi;
    float rtRays;
    float rtDist;
    float rtRefl;
    float seaNear;      // whether the water map holds any open sea within reach
    float reliefDistance; // blocks are carved up to here, flat beyond (BlockRelief)
    float cloudShadows;   // how much of the sun a cloud takes from the ground, 0..1
    float worldKind;    // 0 overworld, 1 Nether, 2 End (Atmosphere.java)
    packed_float3 hazeColor; // vanilla's fog colour in the Nether and the End
    float hazeEnd;      // distance at which vanilla's fog closed, in any world
    float moonPhase;    // 0 full, 4 new
    float stars;        // brightness of stars and Milky Way
    float aurora;       // northern lights, 0 outside cold biomes
    float rainbow;      // fades after rain
    // Where the loaded world ends in open sea, 32 directions from +x toward
    // +z, and the optical type of that sea (WaterMap.rim).
    float rimSea[32];
    float rimType;
    float farLand[24];  // average colour of the land, 8 directions (FarLand.java)
    float dof;          // depth of field, 0 off, 1 as much as a real lens
    float dofStop;      // f-number of the opening
    float dofFocus;     // distance in focus, 0 follows the middle of the picture
    float dofBlades;    // blades of the opening, 0 round
    float dofSamples;   // samples per pixel
    float boltKind[2];  // -1 a flash inside the clouds, else where its channel starts among the GlowLines
    float rainHaze;     // how thick rain hangs in the air, 1 as designed
    float boltData[8];  // two strokes: where they hit, and how bright now (LightningFx.java)
    float lampGlow;     // light of lamps and fires as seen themselves, 0 off
    float lampPad[3];
    // Set by m3metal.mm for the sky dome (prepareSky).
    float skyPhase;     // frame counter: whose turn it is
    float skyWhole;     // 1 while the whole map catches up after a jump
    float skyFull;      // 1 when it also covers directions down
    float skyKeep;      // share of the old value a renewed texel keeps
    float skyMirror;    // 1 with water in view: mirrored directions count too
};

// ------------------------------------------------------------------- variants
// m3metal.mm builds the two big kernels again for the state of the frame, with
// everything the settings, the weather or the place rule out compiled away.
// Until a variant is ready, and for the debug views, the general kernel runs:
// it has kVariant off and reads the uniforms.
constant bool kVariant [[function_constant(0)]];
constant uint kState [[function_constant(1)]];

constant uint kStateUnderwater = 1u;    // the camera is under water
constant uint kStateRayTracing = 2u;    // Ray Tracing is on
constant uint kStateRain = 4u;          // it rains, or has just stopped
constant uint kStateWet = 8u;           // some ground may be wet
constant uint kStateSurf = 16u;         // surf sets are on
constant uint kStateExplosions = 32u;   // an explosion is still visible, or lightning strikes
constant uint kStateBehind = 64u;       // the pass behind falling water
constant uint kStateSea = 128u;         // open sea within reach
constant uint kStateLoaded = 256u;      // voxels, water map and capture are there

static inline bool stateIs(uint bit) {
    return (kState & bit) != 0u;
}

static inline bool underwater(constant Uniforms& u) {
    return kVariant ? stateIs(kStateUnderwater) : u.water > 0.5;
}

static inline bool rayTracing(constant Uniforms& u) {
    return kVariant ? stateIs(kStateRayTracing) : u.rtOn > 0.5;
}

static inline float rainNow(constant Uniforms& u) {
    return kVariant && !stateIs(kStateRain) ? 0.0 : u.rain;
}

static inline bool groundWet(constant Uniforms& u) {
    return kVariant ? stateIs(kStateWet) : u.wetness > 0.001 && u.wetActive > 0.5;
}

static inline bool surfOn(constant Uniforms& u) {
    return kVariant ? stateIs(kStateSurf) : u.surfHeight > 0.01;
}

static inline float explosionsNow(constant Uniforms& u) {
    return kVariant && !stateIs(kStateExplosions) ? 0.0 : u.explosionCount;
}

static inline bool boltsNow(constant Uniforms& u) {
    return !(kVariant && !stateIs(kStateExplosions)) && (u.boltData[3] > 0.004 || u.boltData[7] > 0.004);
}

static inline bool seaNear(constant Uniforms& u) {
    return kVariant ? stateIs(kStateSea) : u.seaNear > 0.5;
}

static inline bool voxelsReady(constant Uniforms& u) {
    return (kVariant && stateIs(kStateLoaded)) || u.voxelReady > 0.5;
}

static inline bool waterMapReady(constant Uniforms& u) {
    return (kVariant && stateIs(kStateLoaded)) || u.waterMapReady > 0.5;
}

static inline bool opaqueReady(constant Uniforms& u) {
    return (kVariant && stateIs(kStateLoaded)) || u.opaqueReady > 0.5;
}

/** Whether this dispatch lights the frame behind falling water. */
static inline bool behindFall(constant float& passKind) {
    return kVariant ? stateIs(kStateBehind) : passKind > 0.5;
}

/** The debug view, 0 for the picture. */
static inline float debugView(constant Uniforms& u) {
    return kVariant ? 0.0 : u.debugMode;
}

/** Shader lab timing switches, 0 in play. */
static inline int labSkip(constant Uniforms& u) {
    return kVariant ? 0 : int(u.perfSkip);
}

static inline float luma(float3 c) {
    return dot(c, float3(0.2126, 0.7152, 0.0722));
}

static inline float3 acesMap(float3 x) {
    x = max(x, float3(0.0));
    return saturate((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14));
}

// Depth beyond which a pixel shows open sky. Near one, a step in depth is a
// long way: 0.99995 took everything past 430 blocks for sky, which is the land
// below someone flying in the clouds.
constant float kOpenSky = 0.999995;

/** Depth as the lighting reads it, 0 near and 1 far; written by depthCopy. */
static inline float unpackDepth(float4 enc) {
    return enc.r;
}

/** The game keeps depth the other way round, 1 near and 0 far, in a texture of its own. */
kernel void depthCopy(
    depth2d<float, access::read> from [[texture(0)]],
    texture2d<float, access::write> to [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    to.write(float4(min(1.0 - from.read(gid), 0.99999994)), gid);
}

static inline float4x4 viewInv(constant Uniforms& u) {
    return float4x4(
        float4(u.invView0, u.invView1, u.invView2, u.invView3),
        float4(u.invView4, u.invView5, u.invView6, u.invView7),
        float4(u.invView8, u.invView9, u.invView10, u.invView11),
        float4(u.invView12, u.invView13, u.invView14, u.invView15)
    );
}

static inline bool rayBox(float3 ro, float3 rd, float3 bmin, float3 bmax, thread float& tHit) {
    float3 invRd = 1.0 / max(abs(rd), float3(1e-6)) * sign(rd);
    float3 t0 = (bmin - ro) * invRd;
    float3 t1 = (bmax - ro) * invRd;
    float3 tn = min(t0, t1);
    float3 tf = max(t0, t1);
    float tNear = max(max(tn.x, tn.y), tn.z);
    float tFar = min(min(tf.x, tf.y), tf.z);
    if (tNear > tFar || tFar < 0.05) {
        return false;
    }
    tHit = tNear > 0.05 ? tNear : tFar;
    return tHit > 0.06 && tHit < 64.0;
}

static inline float3 casterMin(constant Uniforms& u, int i) {
    if (i == 0) {
        return float3(u.caster0, u.caster1, u.caster2);
    }
    if (i == 1) {
        return float3(u.caster6, u.caster7, u.caster8);
    }
    if (i == 2) {
        return float3(u.caster12, u.caster13, u.caster14);
    }
    return float3(u.caster18, u.caster19, u.caster20);
}

static inline float3 casterMax(constant Uniforms& u, int i) {
    if (i == 0) {
        return float3(u.caster3, u.caster4, u.caster5);
    }
    if (i == 1) {
        return float3(u.caster9, u.caster10, u.caster11);
    }
    if (i == 2) {
        return float3(u.caster15, u.caster16, u.caster17);
    }
    return float3(u.caster21, u.caster22, u.caster23);
}

static inline float4x4 projMatrix(constant Uniforms& u) {
    return float4x4(
        float4(u.proj0, u.proj1, u.proj2, u.proj3),
        float4(u.proj4, u.proj5, u.proj6, u.proj7),
        float4(u.proj8, u.proj9, u.proj10, u.proj11),
        float4(u.proj12, u.proj13, u.proj14, u.proj15)
    );
}

static inline float4x4 invMatrix(constant Uniforms& u) {
    return float4x4(
        float4(u.invProj0, u.invProj1, u.invProj2, u.invProj3),
        float4(u.invProj4, u.invProj5, u.invProj6, u.invProj7),
        float4(u.invProj8, u.invProj9, u.invProj10, u.invProj11),
        float4(u.invProj12, u.invProj13, u.invProj14, u.invProj15)
    );
}

static inline float3 viewPos(float2 uv, float depth, float4x4 invProj) {
    float2 ndc = uv * 2.0 - 1.0;
    float4 clip = float4(ndc, depth * 2.0 - 1.0, 1.0);
    float4 view = invProj * clip;
    return view.xyz / max(view.w, 1e-6);
}

/**
 * Vanilla bakes a fixed per-face tint into terrain vertex colours (top 1.0,
 * bottom 0.5, north/south 0.8, east/west 0.6). With the lightmap flattened that
 * tint is the last piece of vanilla shading left in the albedo, and it fights
 * the real sun term, so it is divided back out.
 */
static inline float vanillaFaceShade(float3 n) {
    float3 a = abs(n);
    if (a.y >= a.x && a.y >= a.z) {
        return n.y >= 0.0 ? 1.0 : 0.5;
    }
    if (a.z >= a.x) {
        return 0.8;
    }
    return 0.6;
}

static inline float hash21(float2 p) {
    return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453);
}


constexpr sampler voxSampler(coord::normalized, address::clamp_to_edge, filter::linear);
constexpr sampler voxelCellSampler(coord::normalized, address::clamp_to_edge, filter::nearest);
constexpr sampler depthSampler(coord::normalized, address::clamp_to_edge, filter::nearest);

static inline float3 worldToVoxel(constant Uniforms& u, float3 world) {
    return world - float3(u.voxelOrigin);
}

static inline bool voxelInside(float3 v, float3 dim) {
    return all(v >= float3(0.0)) && all(v < dim);
}

static inline float4 voxelFetch(texture3d<float, access::sample> vox, float3 v, float3 dim) {
    return vox.sample(voxSampler, v / dim);
}

/** Exact material lookup. Linear filtering makes a fluid id bleed into banks and lava. */
static inline float voxelMaterial(texture3d<float, access::sample> vox, float3 v, float3 dim) {
    float3 cell = (floor(v) + 0.5) / dim;
    return vox.sample(voxelCellSampler, cell).a;
}

static inline bool voxelIsPlant(texture3d<float, access::sample> vox, float3 v, float3 dim) {
    // VoxelGrid reserves alpha=64/255 for crossed BushBlock models. Fluids use
    // 128/255 and 1, leaving this range unambiguous.
    float material = voxelMaterial(vox, v, dim);
    return material > 0.22 && material < 0.28;
}

static inline float3 plantLightingNormal() {
    // Depth-derived normals are unstable on thin, crossed alpha-cutout quads.
    // Treat their diffuse response as foliage lit from the sky hemisphere;
    // this avoids black faces at a high sun while sun visibility still comes
    // from the same shadow rays as the rest of the world.
    return float3(0.0, 1.0, 0.0);
}

static inline float voxelOpacity(texture3d<float, access::sample> vox, float3 v, float3 dim) {
    if (!voxelInside(v, dim)) {
        return 0.0;
    }
    float3 cell = (floor(v) + 0.5) / dim;
    return vox.sample(voxelCellSampler, cell).r;
}

// Stone relief for cobblestone, one block wide, 64x64, 0 = grout.
// BEGIN GENERATED cobble height (scripts/gen_cobble_height.py)
constant uchar cobbleHeightMap[4096] = {
    38,30,36,49,63,75,83,91,100,111,121,131,138,139,134,121,102,80,56,35,24,27,46,73,102,127,146,159,168,175,181,186,190,193,194,192,187,175,155,125,92,62,46,49,71,103,137,165,186,202,215,228,239,245,244,236,224,212,201,187,166,136,100,64,
    42,37,49,69,90,106,118,127,136,146,156,164,169,169,163,149,128,102,72,45,30,33,53,85,118,145,165,178,187,194,198,202,205,206,206,203,197,187,170,143,110,76,52,45,58,87,120,151,174,192,206,218,229,235,236,231,222,212,202,189,169,140,103,66,
    44,44,63,90,117,137,151,160,168,175,182,187,190,189,182,168,147,117,84,53,35,37,59,93,129,158,178,191,200,207,212,216,218,219,216,212,205,195,181,158,126,90,59,44,49,71,102,133,159,178,193,205,215,221,224,221,216,208,199,186,166,135,98,64,
    44,51,76,109,139,161,175,184,190,196,201,204,204,201,194,180,158,128,91,58,38,40,63,99,137,166,187,200,210,219,226,231,233,232,228,220,211,201,188,169,139,103,67,45,41,57,84,113,139,159,176,189,199,206,210,210,207,202,194,180,157,125,88,58,
    44,59,89,124,155,177,191,200,206,211,214,216,214,209,201,187,165,134,96,61,41,43,67,105,143,172,192,206,217,229,238,245,247,244,237,227,215,205,193,175,148,112,74,45,35,43,64,89,113,134,153,168,180,189,195,198,198,195,187,171,145,110,76,51,
    47,68,101,137,167,188,201,211,218,222,224,223,220,213,203,190,168,137,100,64,43,45,70,109,147,176,195,209,222,235,247,254,255,250,241,229,217,206,195,179,153,117,78,46,29,30,43,63,84,104,123,140,155,167,175,181,185,184,176,159,130,95,63,45,
    51,77,113,147,175,194,208,217,224,228,228,225,219,212,202,189,168,137,100,65,44,47,73,111,149,178,196,209,222,235,247,254,254,248,237,226,214,204,194,178,153,118,78,44,24,19,25,38,54,71,89,106,122,136,148,157,164,166,161,144,115,81,53,42,
    54,84,120,154,179,197,209,218,224,226,224,219,213,205,196,183,163,133,97,63,43,47,73,111,149,177,195,207,218,230,240,246,245,238,228,218,209,200,189,172,146,112,74,41,20,12,14,22,32,43,57,72,86,100,113,125,135,141,138,124,98,68,45,39,
    54,86,122,154,178,195,206,213,217,217,214,208,201,193,184,170,150,121,87,56,40,44,70,107,144,172,190,202,212,221,229,233,231,225,217,209,201,192,179,159,132,98,64,37,21,15,15,19,23,29,36,45,55,66,77,88,99,108,109,99,78,54,37,36,
    50,81,116,147,170,187,198,204,205,204,199,193,185,175,163,148,127,101,71,46,33,39,63,98,133,162,181,194,204,211,217,220,218,213,206,199,190,178,161,138,110,80,53,35,28,28,31,33,33,33,34,36,40,44,50,57,66,73,76,70,55,38,27,30,
    41,70,101,131,155,172,184,189,190,187,180,172,161,148,133,117,97,75,52,34,25,31,52,82,115,144,166,183,194,202,207,209,207,203,195,186,173,157,137,112,85,62,46,41,45,53,60,63,61,57,52,49,46,44,42,42,43,46,46,42,32,21,16,22,
    29,52,80,107,130,149,162,168,167,162,154,143,129,114,99,83,68,53,38,28,23,27,41,64,91,119,144,166,181,192,198,199,197,192,182,168,150,130,107,84,64,51,48,56,71,86,97,102,100,94,87,80,73,64,55,46,38,32,27,21,14,7,6,12,
    17,34,54,77,99,117,130,136,136,129,120,108,94,81,68,58,50,43,38,34,32,32,38,50,68,92,118,143,163,178,186,189,186,177,163,143,121,98,78,61,52,52,63,81,102,121,134,140,139,134,127,119,110,98,84,67,49,33,20,10,4,0,0,5,
    10,19,32,48,65,81,92,98,97,92,84,74,65,57,52,51,51,53,56,57,55,51,47,47,54,69,90,115,139,158,170,174,170,158,138,114,90,70,56,50,54,66,86,110,134,152,164,170,170,167,162,155,146,134,117,94,68,43,23,9,3,1,2,5,
    14,15,20,27,37,47,56,60,61,59,56,53,52,53,57,64,73,81,88,92,90,82,70,59,52,55,67,87,110,132,147,153,148,133,110,85,64,51,48,55,70,91,115,140,161,176,186,191,192,190,186,180,173,162,144,118,87,55,29,14,9,10,12,13,
    29,25,22,22,23,26,29,33,36,41,46,52,59,69,80,93,106,118,126,130,128,118,101,82,64,53,53,63,81,102,118,125,120,104,82,60,47,45,55,73,96,120,144,165,181,193,201,206,207,205,200,195,189,178,160,132,98,62,35,21,20,26,31,32,
    55,48,40,32,25,20,18,20,27,39,54,69,84,99,114,129,142,153,160,163,160,150,133,110,85,64,51,49,57,72,86,93,89,75,56,42,39,50,71,98,125,148,168,183,195,206,214,219,220,216,210,203,196,184,165,135,99,63,39,30,35,46,55,58,
    86,80,69,57,43,29,21,21,31,50,73,96,116,133,147,160,171,179,185,186,184,175,160,138,111,83,59,45,42,48,56,61,58,48,36,31,39,61,91,122,149,170,184,195,205,215,224,230,231,225,216,207,197,184,162,130,93,60,41,39,52,69,82,88,
    120,114,104,88,69,49,33,29,40,64,94,123,145,161,173,183,191,197,201,202,199,192,179,160,134,104,75,51,36,31,32,34,31,25,21,25,42,71,106,139,165,182,193,202,210,220,231,238,237,230,219,208,195,179,154,120,84,56,44,51,70,93,110,119,
    149,146,136,120,98,71,49,39,48,74,108,140,164,180,189,197,204,209,213,214,211,203,192,175,152,123,91,61,37,23,17,15,13,10,12,22,43,75,111,144,169,185,195,203,211,221,231,238,237,229,217,205,191,171,143,108,74,52,49,64,90,117,136,147,
    173,171,163,147,122,92,63,48,54,79,114,148,173,189,198,204,211,218,223,224,220,211,200,185,164,136,103,69,40,20,10,6,4,4,8,19,40,71,105,137,162,179,191,199,207,216,225,231,230,223,213,200,184,161,129,94,65,50,56,79,110,138,159,170,
    190,189,181,166,141,108,75,55,56,78,113,148,174,190,200,207,214,222,228,229,225,216,204,189,169,141,107,71,40,19,9,6,7,8,11,18,34,59,88,117,143,163,178,190,199,208,216,221,221,215,206,194,176,149,115,81,57,51,66,95,128,157,176,187,
    202,200,192,177,152,119,84,59,55,73,106,141,169,187,198,205,212,219,225,227,224,215,203,188,167,138,103,67,38,20,14,15,19,21,20,22,30,45,66,91,116,139,158,174,187,198,206,211,211,208,200,188,167,137,101,69,52,55,77,111,144,171,189,199,
    210,207,198,183,159,126,90,62,53,66,95,129,158,178,190,198,205,212,217,220,218,211,200,184,161,130,93,59,34,22,23,30,38,41,38,34,33,38,49,66,87,109,131,151,170,184,195,201,204,202,195,182,158,125,89,60,49,61,89,125,158,182,198,207,
    214,210,201,186,163,131,95,64,49,56,80,111,140,162,176,186,194,201,207,210,209,204,194,177,152,118,81,50,31,27,36,49,61,66,63,56,49,44,45,51,63,80,100,123,146,166,182,191,196,196,190,175,149,114,79,54,49,67,100,137,168,190,204,212,
    215,210,200,185,162,131,95,63,45,45,63,89,115,137,153,166,177,187,195,200,200,196,186,167,138,103,68,42,32,36,52,71,85,93,92,86,76,66,57,51,52,59,74,95,119,143,163,177,186,188,182,166,138,103,69,48,49,72,108,145,174,194,207,214,
    211,205,194,178,155,124,90,59,39,36,46,65,86,105,122,138,153,168,179,187,189,186,174,152,122,87,56,38,36,49,70,92,110,120,122,119,110,97,83,68,58,54,58,71,91,115,138,156,169,175,170,154,125,90,59,43,49,76,112,148,176,194,206,211,
    203,196,183,164,139,109,78,51,35,31,37,48,61,74,89,105,123,141,156,167,172,169,156,133,102,70,46,37,45,65,90,114,133,145,150,150,144,132,116,97,79,64,56,57,68,86,107,128,144,154,152,137,109,76,49,38,49,76,112,146,172,190,200,204,
    191,182,166,143,116,88,64,47,39,38,40,45,49,55,62,74,90,109,126,139,146,144,131,108,80,54,40,42,58,83,111,135,154,167,174,176,172,162,148,130,109,87,69,57,56,63,78,95,113,125,128,116,91,62,39,33,46,73,106,137,162,179,189,194,
    174,162,142,117,91,69,55,50,53,58,61,60,57,54,53,56,65,78,92,105,112,112,101,81,59,43,40,51,75,103,131,155,173,186,194,196,193,186,174,159,139,116,91,71,57,52,56,66,80,93,97,89,70,46,29,26,39,63,91,119,142,160,172,177,
    148,135,114,90,70,58,56,65,78,89,94,91,83,72,62,55,53,57,64,72,77,77,69,55,41,36,45,65,93,122,149,171,189,202,210,213,210,203,193,181,164,143,119,93,71,55,47,47,53,61,66,61,47,31,20,18,29,47,69,92,113,132,145,152,
    115,103,85,67,57,58,69,88,108,124,130,127,117,103,87,71,60,53,51,51,51,49,42,34,30,36,53,80,110,139,164,184,200,213,222,226,223,216,207,197,183,166,145,120,94,70,51,39,35,37,38,36,29,20,14,14,21,32,46,63,80,97,111,118,
    79,71,60,53,56,69,91,116,139,154,161,160,151,137,119,100,82,68,57,49,42,35,27,22,25,38,63,93,124,151,173,191,206,218,228,232,231,226,217,207,196,183,165,144,118,89,62,40,27,21,21,21,21,20,19,20,22,26,32,41,51,63,75,81,
    48,45,44,50,66,89,117,143,164,178,185,184,177,166,150,132,114,96,79,64,50,37,25,19,24,41,69,100,131,156,176,192,205,216,225,231,232,229,222,213,202,191,177,158,133,103,71,43,24,15,15,20,27,33,38,39,39,37,35,35,37,41,46,49,
    28,30,39,58,84,113,142,166,183,195,201,201,196,187,175,161,144,127,109,90,70,50,32,22,25,42,69,99,127,151,170,185,197,207,216,222,225,224,220,212,202,192,179,161,136,105,72,43,24,16,20,32,46,59,68,71,69,64,56,49,42,36,33,30,
    23,27,43,69,102,135,162,182,197,208,214,214,210,202,192,181,167,152,135,114,90,64,41,26,24,37,60,87,113,135,155,170,183,193,202,209,213,214,211,205,196,185,171,153,127,97,65,38,24,23,34,53,73,91,103,109,107,101,91,78,65,51,38,28,
    29,31,48,79,115,149,174,192,206,216,222,223,218,210,201,191,180,167,150,129,103,74,46,27,20,28,45,66,88,109,128,145,160,173,183,191,196,198,197,192,183,172,157,137,111,81,52,32,25,33,52,77,102,123,137,144,144,139,129,115,98,79,58,40,
    41,38,52,82,119,153,178,196,208,217,223,224,219,212,203,194,184,171,155,132,105,74,45,24,15,18,29,44,60,77,94,112,128,143,157,167,175,178,178,173,166,154,138,116,90,62,39,26,29,46,72,102,129,150,164,171,173,169,161,149,133,111,86,60,
    57,45,53,79,114,148,174,192,203,212,216,217,213,207,199,190,180,167,149,125,96,66,39,21,14,14,20,28,38,49,62,76,92,108,123,136,145,151,152,149,142,131,115,93,68,44,28,24,36,60,91,123,150,170,184,191,192,190,184,175,161,140,113,83,
    72,52,52,71,102,135,162,181,193,200,203,203,200,195,188,179,169,154,134,109,81,53,32,21,18,21,25,28,31,35,41,49,60,73,86,99,109,116,119,118,114,104,89,69,47,30,22,27,46,75,109,140,166,185,198,205,207,205,200,192,180,162,136,103,
    87,61,51,61,85,116,143,163,175,181,183,182,180,175,169,161,150,134,113,88,62,41,29,27,32,39,43,44,43,41,40,41,44,49,57,65,73,79,83,84,81,74,61,45,30,20,21,34,59,91,125,155,179,197,210,217,220,217,210,202,192,176,152,121,
    102,72,53,52,68,93,118,137,149,154,155,154,151,146,141,133,122,107,87,65,46,34,32,40,53,66,73,74,71,66,59,53,48,45,44,46,48,50,52,52,50,45,36,25,17,15,25,45,74,107,139,167,189,207,221,230,232,228,219,210,199,186,165,136,
    116,82,57,46,52,69,89,105,114,118,119,117,114,110,105,98,89,76,59,44,34,34,44,61,80,97,107,110,108,102,94,83,72,62,54,47,42,38,35,33,29,24,17,11,9,16,33,59,90,122,152,177,198,215,229,239,241,236,226,214,203,191,174,148,
    124,89,59,42,39,49,62,73,80,82,82,80,78,74,70,64,56,47,36,30,31,42,62,85,109,127,139,144,144,139,132,121,108,95,81,69,58,48,39,31,23,15,8,4,7,20,42,72,104,136,163,185,204,220,233,242,245,239,228,216,205,194,179,155,
    123,89,58,39,33,38,47,54,58,60,59,58,55,52,47,41,34,26,21,23,35,56,83,111,135,153,165,172,173,170,165,156,144,132,118,104,89,75,61,47,33,19,8,4,9,25,52,84,116,146,171,191,206,219,231,238,240,235,225,214,204,193,178,154,
    113,80,54,39,37,43,51,57,60,60,60,59,56,52,46,38,28,19,16,24,43,71,103,133,156,174,185,192,194,193,189,182,174,164,153,140,125,110,93,74,54,34,17,9,13,30,58,91,124,153,176,193,205,215,223,228,229,225,218,209,200,188,170,145,
    97,68,50,45,52,63,74,81,84,85,84,83,81,76,67,54,38,24,19,28,51,84,118,149,172,188,200,207,211,210,207,201,195,187,179,169,157,143,126,105,80,54,30,16,17,33,61,94,127,154,176,191,201,208,213,216,217,215,209,202,192,178,157,128,
    79,58,51,58,75,94,108,116,120,121,121,120,118,111,100,82,59,38,27,33,57,91,127,158,181,198,210,220,225,226,222,216,210,204,197,190,181,169,153,132,105,73,44,24,20,32,58,90,121,149,170,184,193,198,202,204,205,204,201,193,181,163,138,108,
    63,53,58,77,102,125,142,151,156,157,157,156,153,147,133,111,82,54,36,38,58,93,130,162,186,203,217,229,237,239,236,230,223,216,210,204,196,186,172,152,124,90,56,31,21,28,49,78,107,133,154,168,177,183,187,191,193,193,190,181,166,143,115,86,
    54,55,72,98,127,152,168,178,183,184,184,183,180,173,159,135,103,69,45,40,58,91,129,162,187,205,220,233,243,247,245,239,232,226,219,212,205,196,184,165,138,102,66,36,21,22,37,60,85,108,128,142,152,159,165,171,175,177,174,164,145,120,91,67,
    52,66,91,121,149,172,187,196,201,203,203,201,196,189,175,151,118,82,53,42,55,86,124,159,185,203,218,231,241,246,245,241,235,229,222,216,210,202,190,173,146,110,72,39,20,16,25,41,60,78,95,108,118,126,134,141,148,151,149,139,120,94,69,54,
    59,83,113,143,168,186,199,208,214,216,216,212,206,198,184,162,130,93,61,45,53,81,119,155,182,200,213,224,232,236,236,232,228,224,219,215,209,202,192,175,148,112,73,40,20,14,18,28,40,52,63,73,81,88,96,105,112,117,116,107,90,69,53,48,
    72,103,135,162,182,197,208,217,223,225,223,218,211,202,190,170,140,103,68,48,51,76,113,149,177,195,207,215,220,222,221,219,216,214,211,208,204,199,189,171,144,107,69,39,22,18,22,28,34,40,45,50,54,58,64,70,76,79,79,73,61,49,43,51,
    88,122,152,176,192,204,213,221,226,227,224,219,211,203,192,175,147,111,75,51,49,70,105,141,170,188,198,204,206,207,205,203,201,200,199,198,195,190,180,162,133,97,62,38,27,30,37,44,47,49,50,50,49,48,48,49,50,51,50,45,38,34,39,58,
    101,136,165,185,198,206,213,219,222,221,218,213,207,200,191,176,150,116,79,53,47,63,95,129,158,176,186,190,191,189,187,184,183,182,181,181,179,175,164,145,117,83,54,37,36,47,60,71,76,76,75,72,67,61,56,51,46,41,35,29,25,27,40,67,
    109,145,172,189,199,205,209,212,212,210,207,202,197,192,185,172,149,117,82,54,44,55,81,113,140,157,167,170,169,166,162,158,156,155,155,154,153,149,138,120,94,66,45,39,48,67,88,103,111,113,112,108,101,92,83,73,63,51,40,29,22,26,43,72,
    109,145,171,188,197,201,202,202,199,195,190,186,181,177,170,160,141,114,82,54,40,45,66,92,115,130,137,140,138,133,128,123,120,119,119,119,118,114,104,89,68,49,39,44,62,88,114,133,144,149,149,145,139,130,119,108,94,77,59,42,29,28,43,72,
    100,136,163,181,189,192,190,187,181,174,167,161,155,150,145,137,124,103,77,51,36,36,49,68,85,96,101,102,100,95,89,85,82,81,82,82,81,78,70,58,45,36,37,52,78,109,137,157,169,175,176,174,169,162,154,142,128,109,87,63,43,34,41,66,
    86,119,147,165,174,175,171,164,155,145,135,127,120,115,111,106,97,84,65,44,29,26,33,45,55,62,65,66,64,61,57,55,55,56,57,58,56,53,46,37,29,28,40,63,94,127,154,174,186,192,194,193,190,186,179,170,157,139,115,87,60,42,40,56,
    68,96,122,139,148,148,142,133,122,110,99,89,82,78,74,71,67,59,47,32,21,17,20,27,34,39,41,43,43,43,43,45,49,53,55,56,54,49,41,31,24,27,43,72,106,139,166,184,195,201,205,206,205,202,197,189,178,162,139,110,79,54,42,48,
    51,70,90,105,112,112,106,97,86,76,67,60,55,52,50,47,43,38,30,20,12,10,13,20,27,33,38,42,45,48,52,59,67,73,77,78,74,67,54,40,29,30,46,75,111,144,171,189,200,207,213,216,217,215,211,203,193,179,159,132,100,69,48,42,
    39,47,59,70,77,77,73,67,60,55,51,50,49,49,46,41,36,29,21,13,8,9,15,26,37,47,55,62,68,74,81,91,100,108,113,113,108,97,80,58,40,34,46,72,107,142,170,189,201,211,219,226,229,229,224,216,205,192,175,151,121,88,60,42,
    33,31,37,46,52,55,54,53,53,55,58,63,67,68,65,57,47,36,24,15,10,13,24,40,58,73,86,95,103,111,119,128,138,145,149,148,143,130,108,81,56,41,44,65,98,133,163,185,200,211,222,232,239,241,236,226,215,202,187,168,141,108,75,48,
    34,26,30,39,48,54,58,63,68,76,85,94,101,102,98,88,73,55,38,23,16,20,36,58,81,102,118,130,139,147,154,162,169,174,176,175,169,156,134,104,73,50,44,56,85,119,152,177,195,208,221,233,243,247,244,234,221,209,196,180,156,125,89,56,
};
// END GENERATED cobble height

/** Height of the cobblestone relief at a face position in blocks, 0 = grout, 1 = stone top. */
static inline float cobbleHeight(float2 t) {
    float2 g = t * 64.0 - 0.5;
    float2 f = fract(g);
    int2 i = int2(floor(g));
    int x0 = i.x & 63;
    int y0 = i.y & 63;
    int x1 = (x0 + 1) & 63;
    int y1 = (y0 + 1) & 63;
    float a = float(cobbleHeightMap[y0 * 64 + x0]);
    float b = float(cobbleHeightMap[y0 * 64 + x1]);
    float c = float(cobbleHeightMap[y1 * 64 + x0]);
    float d = float(cobbleHeightMap[y1 * 64 + x1]);
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y) / 255.0;
}

/**
 * Texture position and texture axes of an axis aligned block face, as
 * Minecraft maps a full-block texture without explicit UVs (FaceBakery's
 * default: up u=x v=z, down u=x v=1-z, sides v=1-y).
 */
struct StoneFace {
    float2 uv;
    float3 t;
    float3 b;
};

static inline StoneFace stoneFace(float3 world, float3 n) {
    float3 f = fract(world);
    StoneFace s;
    s.b = float3(0.0, -1.0, 0.0);
    if (n.y > 0.5) {
        s.uv = float2(f.x, f.z);
        s.t = float3(1.0, 0.0, 0.0);
        s.b = float3(0.0, 0.0, 1.0);
    } else if (n.y < -0.5) {
        s.uv = float2(f.x, 1.0 - f.z);
        s.t = float3(1.0, 0.0, 0.0);
        s.b = float3(0.0, 0.0, -1.0);
    } else if (n.x > 0.5) {
        s.uv = float2(1.0 - f.z, 1.0 - f.y);
        s.t = float3(0.0, 0.0, -1.0);
    } else if (n.x < -0.5) {
        s.uv = float2(f.z, 1.0 - f.y);
        s.t = float3(0.0, 0.0, 1.0);
    } else if (n.z > 0.5) {
        s.uv = float2(f.x, 1.0 - f.y);
        s.t = float3(1.0, 0.0, 0.0);
    } else {
        s.uv = float2(1.0 - f.x, 1.0 - f.y);
        s.t = float3(-1.0, 0.0, 0.0);
    }
    return s;
}

/**
 * Stone relief on a cobblestone face. The mod carves the block mesh with the
 * same height map (CobbleRelief.java), so the normal comes from the geometry.
 * This adds what the depth buffer cannot resolve: the self shadow of the
 * stones toward the sun and the cavity occlusion of the grout. relief is the
 * height of a stone top above the grout in blocks.
 */
static inline void cobbleRelief(
    float3 world, float3 n, float3 toSun, float relief,
    thread float& height, thread float& selfShadow, thread float& cavity
) {
    StoneFace f = stoneFace(world, n);
    height = cobbleHeight(f.uv);

    // March the height field toward the sun. A low sun lets every stone cast
    // a short shadow into the grout beside it.
    selfShadow = 1.0;
    float3 ls = float3(dot(toSun, f.t), dot(toSun, f.b), dot(toSun, n));
    float across = length(ls.xy);
    if (ls.z > 0.0 && across > 1.0e-3) {
        float2 dir = ls.xy / across;
        float rise = ls.z / across;
        float range = clamp(relief * 1.1 / rise, 0.01, 0.30);
        float h0 = height * relief;
        for (int i = 1; i <= 10; i++) {
            float s = range * float(i) / 10.0;
            float over = cobbleHeight(f.uv + dir * s) * relief - (h0 + s * rise);
            selfShadow = min(selfShadow, 1.0 - saturate(over / (0.18 * relief)));
        }
    }
    // Sky light reaches the bottom of a grout line only from straight above.
    cavity = mix(0.50, 1.0, smoothstep(0.0, 0.55, height));
}

/**
 * Kind of carved block under a pixel (BlockRelief.java): 0 none, 1 cobblestone,
 * 2 other carved blocks (40 stone, 42 wood, 44 dirt path), 3 sand dunes. axisN is the block face the pixel
 * belongs to: the dominant axis of the geometric normal, which tilts on the
 * carving.
 */
static inline int carvedSurface(
    texture3d<float, access::sample> vox, constant Uniforms& u, float3 world, float3 n, float3 dim,
    thread float3& axisN
) {
    float3 an = abs(n);
    axisN = an.x >= an.y && an.x >= an.z ? float3(sign(n.x), 0.0, 0.0)
        : (an.y >= an.z ? float3(0.0, sign(n.y), 0.0) : float3(0.0, 0.0, sign(n.z)));
    if (!voxelsReady(u)) {
        return 0;
    }
    float3 v = worldToVoxel(u, world) - axisN * 0.25;
    if (!voxelInside(v, dim)) {
        return 0;
    }
    float m = voxelMaterial(vox, v, dim) * 255.0;
    int kind = abs(m - 32.0) < 2.0 ? (u.stoneRelief > 0.01 ? 1 : 0)
        : ((m > 38.0 && m < 46.0) ? 2 : (abs(m - 48.0) < 2.0 ? 3 : 0));
    if (kind == 0) {
        return 0;
    }
    // Near a block's edge a bulging stone tilts past 45 degrees and its
    // normal points at the neighbouring face. Vanilla shaded the quad by the
    // face it belongs to, so a wrong axis divided out the wrong face tint and
    // left dark wedges with bright rims along every carved corner. The face
    // a point belongs to is the open one whose plane it lies closest under.
    float3 cell = floor(worldToVoxel(u, world) - axisN * 0.02);
    float3 f = worldToVoxel(u, world) - cell;
    float best = 1.0e3;
    float3 bestAxis = axisN;
    for (int k = 0; k < 6; k++) {
        float3 a = float3(0.0);
        a[k >> 1] = (k & 1) == 0 ? 1.0 : -1.0;
        float facing = dot(n, a);
        if (facing < 0.2) {
            continue;
        }
        float fi = f[k >> 1];
        float depth = (k & 1) == 0 ? 1.0 - fi : fi;
        if (depth < -0.02 || depth > 0.3) {
            continue;
        }
        float3 nb = cell + 0.5 + a;
        if (voxelInside(nb, dim) && voxelFetch(vox, nb, dim).r > 0.5) {
            continue;
        }
        float score = depth - 0.03 * facing;
        if (score < best) {
            best = score;
            bestAxis = a;
        }
    }
    axisN = bestAxis;
    return kind;
}

/**
 * Marches the occupancy volume toward the sun and returns transmittance.
 * Partial voxels (leaves, water) attenuate instead of blocking, which is what
 * gives dappled shade rather than a hard binary mask.
 */
/**
 * Shadows from everything that moves, as analytic ray-ellipsoid intersections.
 *
 * <p>Mobs are ellipsoid-shaped, so this is exact where a voxel volume was
 * quantised, and the chord length through the body gives a soft edge for free:
 * the ray grazing the silhouette passes through almost nothing, dead centre it
 * passes through the full diameter.
 */
static inline float4x4 lightMatrix(constant Uniforms& u) {
    return float4x4(
        float4(u.lightMatrix[0], u.lightMatrix[1], u.lightMatrix[2], u.lightMatrix[3]),
        float4(u.lightMatrix[4], u.lightMatrix[5], u.lightMatrix[6], u.lightMatrix[7]),
        float4(u.lightMatrix[8], u.lightMatrix[9], u.lightMatrix[10], u.lightMatrix[11]),
        float4(u.lightMatrix[12], u.lightMatrix[13], u.lightMatrix[14], u.lightMatrix[15])
    );
}

/**
 * Entity shadows from a depth map rendered out of the sun.
 *
 * <p>This is the real geometry, so limbs, heads and held items all cast what
 * their mesh describes. A 3x3 PCF tap softens the edge; without it a 1024 map
 * over 48 blocks shows its texels.
 */
static inline float sampleEntityShadow(
    texture2d<float, access::sample> shadowTex,
    constant Uniforms& u,
    float3 worldRelCam,
    float ndl
) {
    if (u.shadowReady < 0.5) {
        return -1.0;
    }
    float4 lc = lightMatrix(u) * float4(worldRelCam, 1.0);
    if (lc.w <= 0.0) {
        return -1.0;
    }
    float3 ndc = lc.xyz / lc.w;
    float2 uv = ndc.xy * 0.5 + 0.5;
    if (any(uv < float2(0.004)) || any(uv > float2(0.996))) {
        return -1.0;
    }
    float ref = ndc.z * 0.5 + 0.5;
    if (ref <= 0.0 || ref >= 1.0) {
        return -1.0;
    }
    float bias = 0.00035 + 0.002 * (1.0 - saturate(ndl));
    float texel = max(u.shadowTexel, 1e-5);
    float lit = 0.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 tap = uv + float2(float(x), float(y)) * texel;
            float d = unpackDepth(shadowTex.sample(depthSampler, tap));
            lit += (ref - bias <= d) ? 1.0 : 0.0;
        }
    }
    return lit / 9.0;
}

static inline float traceEntityShadows(constant Uniforms& u, float3 world, float3 dir) {
    int n = min(int(u.entityCount + 0.5), 16);
    float shadow = 1.0;
    for (int i = 0; i < 16; i++) {
        if (i >= n) {
            break;
        }
        int b = i * 6;
        float3 centre = float3(u.entityData[b], u.entityData[b + 1], u.entityData[b + 2]);
        float3 radius = float3(u.entityData[b + 3], u.entityData[b + 4], u.entityData[b + 5]);
        // Squash the ray into the space where the ellipsoid is a unit sphere.
        float3 ro = (world - centre) / radius;
        float3 rd = dir / radius;
        float a = dot(rd, rd);
        float hb = dot(ro, rd);
        float c = dot(ro, ro) - 1.0;
        if (c < 0.0) {
            // Receiver is inside this body; it cannot shadow itself.
            continue;
        }
        float disc = hb * hb - a * c;
        if (disc <= 0.0) {
            continue;
        }
        float sq = sqrt(disc);
        float t0 = (-hb - sq) / a;
        float t1 = (-hb + sq) / a;
        if (t1 <= 0.02) {
            continue;
        }
        float enter = max(t0, 0.02);
        float chord = t1 - enter;
        if (chord <= 0.0) {
            continue;
        }
        // Normalise by the body size so a chicken and a cow both saturate.
        float thickness = 2.0 * min(radius.x, min(radius.y, radius.z));
        float occ = saturate(chord / max(thickness, 0.05));
        // Contact hardening: the shadow softens and fades with distance.
        float fade = saturate(1.0 - enter / 26.0);
        shadow *= 1.0 - occ * 0.97 * fade;
        if (shadow < 0.02) {
            return 0.0;
        }
    }
    return shadow;
}

static inline float applyEntityShadow(
    texture2d<float, access::sample> shadowTex,
    constant Uniforms& u,
    float3 world,
    float3 worldRelCam,
    float3 dir,
    float ndl
) {
    float mapped = sampleEntityShadow(shadowTex, u, worldRelCam, ndl);
    if (mapped >= 0.0) {
        return mapped;
    }
    // The analytic ellipsoid fallback produced the conspicuous dark circles
    // under every mob. A missing/disabled mesh map is preferable to a fake
    // blob, so only real geometry contributes now.
    return 1.0;
}

static inline bool rayHitsPlantPlane(
    float3 rayOrigin,
    float3 dir,
    float3 cellPos,
    float tEnter,
    float tExit,
    bool oppositeDiagonal
) {
    float3 localOrigin = rayOrigin - cellPos;
    float planeAtOrigin = oppositeDiagonal
        ? localOrigin.x + localOrigin.z - 1.0
        : localOrigin.x - localOrigin.z;
    float planeRate = oppositeDiagonal ? dir.x + dir.z : dir.x - dir.z;
    float hitT;
    if (abs(planeRate) < 1e-6) {
        // A ray parallel to a plane still intersects it when the segment lies
        // on the plane. Check its midpoint so cell-edge entry cannot invent a
        // hit at the edge of the crossed model.
        hitT = 0.5 * (tEnter + tExit);
        if (abs(planeAtOrigin + planeRate * hitT) > 0.01) {
            return false;
        }
    } else {
        hitT = -planeAtOrigin / planeRate;
        if (hitT < tEnter - 1e-4 || hitT > tExit + 1e-4) {
            return false;
        }
    }
    float3 hit = localOrigin + dir * hitT;
    return hit.x > 0.01 && hit.x < 0.99
        && hit.z > 0.01 && hit.z < 0.99
        && hit.y > 0.02 && hit.y < 0.98;
}

/**
 * Tests a sun ray against the real baked quads of one plant cell and the block
 * atlas alpha at each hit. The table layout is documented in PlantModels.java.
 * Returns -1 when the cell has no usable model, so the caller can fall back.
 */
static inline float plantModelBlocks(
    texture3d<uint, access::read> plantIds,
    texture2d<float, access::sample> atlas,
    const device float4* plantModels,
    int3 cellPos,
    float3 rayOrigin,
    float3 dir,
    float tEnter,
    float tExit,
    float tMin
) {
    constexpr sampler texel(filter::nearest, address::clamp_to_edge, coord::normalized);
    uint4 cell = plantIds.read(uint3(cellPos));
    uint id = cell.r | ((cell.g & 15u) << 8);
    uint modelCount = uint(plantModels[0].x);
    if (id == 0u || id > modelCount) {
        return -1.0;
    }
    // Offsets as Minecraft's getOffset produced them for this position.
    float3 offset = float3(
        float(as_type<char>(uchar(cell.b))) / 256.0,
        -float(cell.g >> 4) / 60.0,
        float(as_type<char>(uchar(cell.a))) / 256.0);
    float3 local = rayOrigin - float3(cellPos) - offset;
    float4 header = plantModels[id];
    int first = int(header.x);
    int count = min(int(header.y), 32);
    // The offset can push a quad slightly into the next cell; widen the ray
    // segment so that part still casts. Each cell is visited once per ray, so
    // a plant cannot be counted twice.
    float tLo = max(tEnter - 0.5, tMin);
    float tHi = tExit + 0.5;
    for (int q = 0; q < count; q++) {
        int base = first + q * 4;
        float4 a = plantModels[base];
        float4 b = plantModels[base + 1];
        float4 c = plantModels[base + 2];
        float4 d = plantModels[base + 3];
        float3 e1 = b.xyz;
        float3 e2 = c.xyz;
        float3 n = cross(e1, e2);
        float denom = dot(dir, n);
        if (abs(denom) < 1e-7) {
            continue;
        }
        float t = dot(a.xyz - local, n) / denom;
        if (t < tLo || t > tHi) {
            continue;
        }
        float3 h = local + dir * t - a.xyz;
        float s = dot(h, e1) / max(dot(e1, e1), 1e-8);
        float w = dot(h, e2) / max(dot(e2, e2), 1e-8);
        if (s < 0.0 || s > 1.0 || w < 0.0 || w > 1.0) {
            continue;
        }
        float2 uv = float2(a.w, b.w) + s * float2(c.w, d.x) + w * float2(d.y, d.z);
        if (atlas.sample(texel, uv, level(0.0)).r > 0.5) {
            return 1.0;
        }
    }
    return 0.0;
}

static inline float traceSun(
    texture3d<float, access::sample> vox,
    texture3d<uint, access::read> plantIds,
    texture2d<float, access::sample> atlas,
    const device float4* plantModels,
    float3 startVoxel,
    float3 dir,
    float3 dim,
    int steps,
    float jitter,
    int3 ignoreReceiverCell,
    thread float& blocker
) {
    // blocker: distance to the first cell that takes most of the light, 0
    // when nothing does. The soft shadow filter widens the penumbra with it.
    blocker = 0.0;
    // Walk voxel boundaries instead of sampling a gradually growing distance.
    // The old adaptive samples could jump across an entire grass/flower cell;
    // their thin crossed planes then contributed no shadow at all.
    float trans = 1.0;
    float3 rayOrigin = startVoxel + dir * (0.02 + jitter * 0.12);
    int3 cellPos = int3(floor(rayOrigin));
    int3 axisStep = int3(dir.x >= 0.0 ? 1 : -1, dir.y >= 0.0 ? 1 : -1, dir.z >= 0.0 ? 1 : -1);
    float3 absDir = abs(dir);
    float3 tDelta = float3(
        absDir.x < 1e-6 ? 1e6 : 1.0 / absDir.x,
        absDir.y < 1e-6 ? 1e6 : 1.0 / absDir.y,
        absDir.z < 1e-6 ? 1e6 : 1.0 / absDir.z
    );
    float3 nextBoundary = float3(cellPos) + float3(
        dir.x >= 0.0 ? 1.0 : 0.0,
        dir.y >= 0.0 ? 1.0 : 0.0,
        dir.z >= 0.0 ? 1.0 : 0.0
    );
    float3 tMax = float3(
        absDir.x < 1e-6 ? 1e6 : (nextBoundary.x - rayOrigin.x) / dir.x,
        absDir.y < 1e-6 ? 1e6 : (nextBoundary.y - rayOrigin.y) / dir.y,
        absDir.z < 1e-6 ? 1e6 : (nextBoundary.z - rayOrigin.z) / dir.z
    );
    float tEnter = 0.0;

    for (int i = 0; i < steps; i++) {
        if (any(cellPos < int3(0)) || any(float3(cellPos) >= dim)) {
            break;
        }

        float tExit = min(tMax.x, min(tMax.y, tMax.z));
        if (tExit < tEnter) {
            break;
        }

        float3 cell = float3(cellPos) + 0.5;
        // The ray starts in open air in front of a surface the camera sees. What
        // else stands in that cell, a slab or a path, does not reach that far;
        // whether the cell counts as the receiver's hangs on the last bit of
        // the depth, which drew barcodes on the wall behind.
        bool receiverCell = i == 0 || all(cellPos == ignoreReceiverCell);
        bool plantCell = voxelIsPlant(vox, cell, dim);
        // Real plant quads are tested even in the receiver's cell: ground
        // right under a flower must see its stem, and a petal may shade the
        // stem of the same plant. A minimum distance in the receiver's cell
        // keeps a plant pixel from hitting its own quad (shadow acne).
        float modelHit = plantCell
            ? plantModelBlocks(plantIds, atlas, plantModels, cellPos, rayOrigin, dir, tEnter, tExit,
                receiverCell ? 0.12 : 0.0)
            : -1.0;
        if (modelHit >= 0.0) {
            // Opaque texels of leaves and petals pass almost no direct sun.
            trans *= modelHit > 0.5 ? 0.06 : 1.0;
        } else if (receiverCell) {
            // The receiver's own cell is excluded to prevent self-shadowing.
        } else {
            if (plantCell) {
                // Minecraft's crossed flower/grass models are two diagonal
                // planes. Intersect each plane over this exact voxel segment,
                // then apply cutout coverage once per real plane crossing.
                int planeHits = 0;
                if (rayHitsPlantPlane(rayOrigin, dir, float3(cellPos), tEnter, tExit, false)) {
                    planeHits++;
                }
                if (rayHitsPlantPlane(rayOrigin, dir, float3(cellPos), tEnter, tExit, true)) {
                    planeHits++;
                }

                for (int hit = 0; hit < planeHits; hit++) {
                    // Approximate the plant texture's transparent pixels as
                    // partial transmittance while preserving the plane shape.
                    trans *= 0.42;
                }
            } else {
                float occ = voxelOpacity(vox, cell, dim);
                // Plain water does not cast a shadow. The light it absorbs on
                // the way down is worked out from the depth in lightScene.
                if (occ < 0.2 && voxelMaterial(vox, cell, dim) > 0.75) {
                    occ = 0.0;
                }
                if (occ > 0.003) {
                    float cellLength = max(tExit - tEnter, 0.0);
                    trans *= pow(max(1.0 - occ, 0.0), cellLength);
                }
            }
        }

        if (blocker == 0.0 && trans < 0.5) {
            blocker = max(tEnter, 0.05);
        }
        if (trans < 0.02) {
            return 0.0;
        }

        float nextT = tExit + 1e-4;
        if (tMax.x <= tExit + 1e-4) {
            cellPos.x += axisStep.x;
            tMax.x += tDelta.x;
        }
        if (tMax.y <= tExit + 1e-4) {
            cellPos.y += axisStep.y;
            tMax.y += tDelta.y;
        }
        if (tMax.z <= tExit + 1e-4) {
            cellPos.z += axisStep.z;
            tMax.z += tDelta.z;
        }
        tEnter = nextT;
    }
    return trans;
}

/** Orthonormal basis from a normal (Duff et al.), branch free. */
static inline void basisFromNormal(float3 n, thread float3& t, thread float3& b) {
    float sgn = n.z >= 0.0 ? 1.0 : -1.0;
    float a = -1.0 / (sgn + n.z);
    float bb = n.x * n.y * a;
    t = float3(1.0 + sgn * n.x * n.x * a, sgn * bb, -sgn * n.x);
    b = float3(bb, sgn + n.y * n.y * a, -n.y);
}

static inline float3 sunColorFor(float sunElev) {
    // Only a low sun turns orange. From about 25 degrees up it stays a slightly
    // warm white: fully neutral sunlight left sand and paths grey next to
    // Complementary. With the ramp ending at 42 degrees the morning light
    // tinted white walls peach.
    return mix(float3(1.30, 0.52, 0.20), float3(1.03, 0.96, 0.85), saturate(sunElev * 2.4));
}

/**
 * Hemisphere occlusion plus one bounce of indirect light, sharing the rays.
 *
 * <p>The directions live in the tangent frame of the surface, so a wall, a
 * floor and a ceiling all get the same cosine weighted coverage; the old fixed
 * set pointed up and starved every non-floor face. Occlusion falls off with
 * distance, so a block five voxels away darkens far less than one touching.
 *
 * <p>Where a ray hits, the voxel just before the hit tells how much sky light
 * that surface receives, and if the hit lands on screen its albedo is read
 * straight out of the frame. That is a one bounce, colour bleeding
 * approximation to global illumination for the price of the AO rays it rides
 * on: a sunlit sandstone wall warms the shadow beside it, a torch-lit wall
 * spills orange, and deep overhangs stay dark because nothing near them is lit.
 */
static inline float traceAoGi(
    texture3d<float, access::sample> vox,
    texture2d<float, access::sample> src,
    texture2d<float, access::sample> depthTex,
    constant Uniforms& u,
    float3 startVoxel,
    float3 n,
    float3 dim,
    int rays,
    thread float3& bounce
) {
    float3 t;
    float3 b;
    basisFromNormal(n, t, b);
    // Five around the normal at 40 degrees elevation, one straight up, and
    // three grazing ones for the high setting. Angles are offset so no ray
    // aligns with the voxel grid.
    const float3 kDirs[9] = {
        float3(0.0, 0.0, 1.0),
        float3(0.740, 0.198, 0.643),
        float3(0.040, 0.765, 0.643),
        float3(-0.716, 0.275, 0.643),
        float3(-0.482, -0.595, 0.643),
        float3(0.418, -0.642, 0.643),
        float3(0.966, 0.000, 0.259),
        float3(-0.483, 0.837, 0.259),
        float3(-0.483, -0.837, 0.259)
    };
    float4x4 toWorld = viewInv(u);
    float4x4 proj = projMatrix(u);
    float3 sunDir = normalize(float3(u.sunWorld));
    float day = saturate(sunDir.y * 3.2);
    float3 sunCol = sunColorFor(sunDir.y) * day;
    float3 torchCol = float3(1.15, 0.60, 0.24);
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);

    float open = 0.0;
    float total = 0.0;
    bounce = float3(0.0);
    int count = clamp(rays, 1, 9);
    for (int i = 0; i < 9; i++) {
        if (i >= count) {
            break;
        }
        float3 ld = kDirs[i];
        float3 d = normalize(t * ld.x + b * ld.y + n * ld.z);
        float w = ld.z;
        total += w;
        float trans = 1.0;
        float dist = 0.7;
        float4 prev = voxelFetch(vox, startVoxel, dim);
        bool hit = false;
        for (int k = 0; k < 5; k++) {
            float3 p = startVoxel + d * dist;
            if (!voxelInside(p, dim)) {
                break;
            }
            float4 cell = voxelFetch(vox, p, dim);
            // Distance falloff: contact occludes fully, five blocks out barely.
            trans *= max(0.0, 1.0 - cell.r * (0.90 - 0.13 * float(k)));
            if (!hit && cell.r > 0.45) {
                hit = true;
                float3 hitWorld = p + float3(u.voxelOrigin);
                float3 albedo = float3(0.42);
                float4 vp = float4(hitWorld - float3(u.camPos), 1.0);
                float3 view = float3(dot(vp.xyz, toWorld[0].xyz), dot(vp.xyz, toWorld[1].xyz), dot(vp.xyz, toWorld[2].xyz));
                if (view.z < -0.05) {
                    float4 clip = proj * float4(view, 1.0);
                    if (clip.w > 0.001) {
                        float2 huv = clip.xy / clip.w * 0.5 + 0.5;
                        if (all(huv > float2(0.0)) && all(huv < float2(1.0))) {
                            float hd = unpackDepth(depthTex.sample(depthSampler, huv));
                            float3 hp = viewPos(huv, hd, invMatrix(u));
                            if (abs(-hp.z + view.z) < 1.2) {
                                albedo = pow(saturate(src.sample(s, huv).rgb), 2.2);
                            }
                        }
                    }
                }
                float fade = 1.0 / (1.0 + dist * 0.45);
                // Sky light alone does not mean sunlight: the ground under a
                // roof sees the sky too. Without this test every roof lit its
                // own underside with the sun it was blocking. A short march
                // toward the sun from the air cell in front of the hit.
                float3 front = p - d;
                float sunVis = 1.0;
                for (int j = 0; j < 6; j++) {
                    float3 q = front + sunDir * (0.8 + 1.4 * float(j));
                    if (!voxelInside(q, dim)) {
                        break;
                    }
                    if (voxelFetch(vox, q, dim).r > 0.45) {
                        sunVis = 0.0;
                        break;
                    }
                }
                float torchDay = 1.0 - 0.85 * day * prev.b;
                float3 incident = sunCol * (sunVis * prev.b * 0.55) + torchCol * pow(prev.g, 1.45) * 0.6 * torchDay;
                bounce += w * fade * albedo * incident;
            }
            if (trans < 0.05) {
                break;
            }
            prev = cell;
            dist += 1.0;
        }
        open += trans * w;
    }
    if (total > 0.001) {
        bounce /= total;
        return saturate(open / total);
    }
    return 1.0;
}

// ------------------------------------------------------------- ray tracing
// Settings: Light > Ray Tracing, off by default. The rays walk the voxel copy
// of the world cell by cell, so they see every block within their reach, on
// screen or not.

/**
 * Walks the voxel grid cell by cell (DDA) from ro along rd. Returns the
 * distance to the first opaque cell, -1 when the reach ran out and -2 when the
 * ray left the volume. n is the face that was hit, open the last open cell
 * before it (its sky and block light light the hit).
 */
static inline float rtMarch(
    texture3d<float, access::sample> vox,
    float3 ro,
    float3 rd,
    float3 dim,
    float maxT,
    thread float3& n,
    thread float4& open
) {
    int3 cellPos = int3(floor(ro));
    int3 stepI = int3(rd.x >= 0.0 ? 1 : -1, rd.y >= 0.0 ? 1 : -1, rd.z >= 0.0 ? 1 : -1);
    float3 ad = abs(rd);
    float3 tDelta = float3(ad.x < 1e-6 ? 1e6 : 1.0 / ad.x, ad.y < 1e-6 ? 1e6 : 1.0 / ad.y, ad.z < 1e-6 ? 1e6 : 1.0 / ad.z);
    float3 edge = float3(cellPos) + float3(stepI.x > 0 ? 1.0 : 0.0, stepI.y > 0 ? 1.0 : 0.0, stepI.z > 0 ? 1.0 : 0.0);
    float3 tMax = float3(
        ad.x < 1e-6 ? 1e6 : (edge.x - ro.x) / rd.x,
        ad.y < 1e-6 ? 1e6 : (edge.y - ro.y) / rd.y,
        ad.z < 1e-6 ? 1e6 : (edge.z - ro.z) / rd.z);
    open = vox.sample(voxelCellSampler, (float3(cellPos) + 0.5) / dim);
    for (int i = 0; i < 160; i++) {
        int axis = tMax.x < tMax.y ? (tMax.x < tMax.z ? 0 : 2) : (tMax.y < tMax.z ? 1 : 2);
        float t = tMax[axis];
        if (t > maxT) {
            return -1.0;
        }
        cellPos[axis] += stepI[axis];
        tMax[axis] += tDelta[axis];
        if (any(cellPos < int3(0)) || any(float3(cellPos) >= dim)) {
            return -2.0;
        }
        float4 cell = vox.sample(voxelCellSampler, (float3(cellPos) + 0.5) / dim);
        if (cell.r > 0.45) {
            n = float3(0.0);
            n[axis] = -float(stepI[axis]);
            return t;
        }
        open = cell;
    }
    return -1.0;
}

/**
 * Albedo of a block the volume only knows by its material, for bounce light
 * off surfaces the screen does not show. Linear colour.
 */
static inline float3 rtMaterialAlbedo(float m, float3 faceN) {
    if (m > 118.0 && m < 122.0) return float3(0.55, 0.52, 0.48);   // metal blocks
    if (m > 110.0 && m < 114.0) return float3(0.62, 0.60, 0.57);   // quartz, polished stone
    if (m > 100.0 && m < 108.0) return float3(0.80, 0.84, 0.88);   // snow, ice
    if (m > 92.0) return float3(0.10, 0.20, 0.06);                  // leaves
    if (m > 84.0) return float3(0.30, 0.28, 0.26);                  // gravel
    if (m > 76.0) return faceN.y > 0.5 ? float3(0.16, 0.26, 0.07)   // grass top
                                       : float3(0.22, 0.15, 0.09);  // dirt
    if (m > 46.0 && m < 50.0) return float3(0.62, 0.55, 0.38);     // sand
    if (m > 43.0 && m < 45.0) return float3(0.36, 0.27, 0.14);     // path
    if (m > 41.0 && m < 43.0) return float3(0.34, 0.23, 0.12);     // wood
    if (m > 38.0 && m < 41.0) return float3(0.30, 0.20, 0.16);     // bricks
    return float3(0.26, 0.26, 0.25);                                // stone
}

/**
 * Ray traced sky visibility and one bounce of indirect light, for Ray
 * Tracing. Cosine weighted rays, stratified around the normal, walk the
 * volume up to the reach. A ray that escapes sees the sky (weighted by the
 * sky light where it ended, so a long tunnel stays dark); a ray that hits
 * brings back the light of the face it hit: the sun where a short march finds
 * it, the sky and the torches of the cell in front. The albedo comes from the
 * screen when the hit is visible there, else from the block's material.
 *
 * <p>Few rays per probe are noisy; probeFilter smooths them out. The seed
 * comes from probePass (interleaved gradient noise per probe).
 */
static inline float traceRtGi(
    texture3d<float, access::sample> vox,
    texture2d<float, access::sample> src,
    texture2d<float, access::sample> depthTex,
    constant Uniforms& u,
    float3 startVoxel,
    float3 n,
    float3 dim,
    int rays,
    float reach,
    float2 seed,
    thread float3& bounce
) {
    float3 t;
    float3 b;
    basisFromNormal(n, t, b);
    float4x4 toWorld = viewInv(u);
    float4x4 proj = projMatrix(u);
    float4x4 invProj = invMatrix(u);
    float3 sunDir = normalize(float3(u.sunWorld));
    float day = saturate(sunDir.y * 3.2);
    float3 sunCol = sunColorFor(sunDir.y) * day * mix(1.0, 0.10, saturate(rainNow(u)));
    float3 skyRaw = pow(max(float3(u.fogColor), 0.0), 2.2);
    float3 skyAmb = mix(float3(0.05, 0.065, 0.10), mix(float3(luma(skyRaw)), skyRaw, 0.45), day);
    float skyShare = (0.30 + 0.24 * day) * (1.0 + 1.5 * saturate(rainNow(u)));
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);

    float visible = 0.0;
    bounce = float3(0.0);
    int count = clamp(rays, 1, 16);
    for (int i = 0; i < 16; i++) {
        if (i >= count) {
            break;
        }
        // Stratified: each ray owns a slice of azimuth and of cos^2.
        float r1 = fract(seed.x + float(i) * 0.618034);
        float r2 = fract(seed.y + (float(i) + 0.5) / float(count));
        float phi = 2.0 * M_PI_F * (float(i) + r1) / float(count);
        float cosT = sqrt(max(1.0 - r2, 0.0));
        float sinT = sqrt(max(r2, 0.0));
        float3 d = normalize(t * (cos(phi) * sinT) + b * (sin(phi) * sinT) + n * cosT);
        float3 hitN;
        float4 open;
        float hitT = rtMarch(vox, startVoxel, d, dim, reach, hitN, open);
        if (hitT < 0.0) {
            // Escaped. Out of the top of the volume it is open sky; else the
            // sky light where the reach ended says how open it is there.
            visible += (hitT < -1.5 && d.y > 0.0) ? 1.0 : open.b;
            continue;
        }
        float3 hitVox = startVoxel + d * hitT;
        float3 front = hitVox + hitN * 0.5;
        // Sun on the face that was hit.
        float ndl = saturate(dot(hitN, sunDir));
        float sunVis = 0.0;
        if (ndl > 0.0 && day > 0.0) {
            sunVis = 1.0;
            for (int j = 0; j < 12; j++) {
                float3 q = front + sunDir * (0.6 + 1.5 * float(j));
                if (!voxelInside(q, dim)) {
                    break;
                }
                if (vox.sample(voxelCellSampler, q / dim).r > 0.45) {
                    sunVis = 0.0;
                    break;
                }
            }
        }
        float3 hitWorld = hitVox + float3(u.voxelOrigin);
        float m = voxelMaterial(vox, hitVox - hitN * 0.5, dim) * 255.0;
        float3 albedo = rtMaterialAlbedo(m, hitN);
        float4 vp = float4(hitWorld - float3(u.camPos), 1.0);
        float3 view = float3(dot(vp.xyz, toWorld[0].xyz), dot(vp.xyz, toWorld[1].xyz), dot(vp.xyz, toWorld[2].xyz));
        if (view.z < -0.05) {
            float4 clip = proj * float4(view, 1.0);
            if (clip.w > 0.001) {
                float2 huv = clip.xy / clip.w * 0.5 + 0.5;
                if (all(huv > float2(0.0)) && all(huv < float2(1.0))) {
                    float hd = unpackDepth(depthTex.sample(depthSampler, huv));
                    float3 hp = viewPos(huv, hd, invProj);
                    if (abs(-hp.z + view.z) < 0.6) {
                        float3 alb = pow(saturate(src.sample(s, huv).rgb), 2.2);
                        albedo = alb / mix(1.0, vanillaFaceShade(hitN), 0.9);
                    }
                }
            }
        }
        float torchDay = 1.0 - 0.88 * day * smoothstep(0.25, 0.85, open.b);
        float3 incident = sunCol * (ndl * sunVis * 1.5)
                        + skyAmb * open.b * skyShare
                        + float3(1.15, 0.60, 0.24) * pow(open.g, 1.45) * 1.05 * torchDay;
        bounce += saturate(albedo) * incident;
    }
    bounce /= float(count);
    return visible / float(count);
}

/** Screen-space normal from the depth buffer, choosing the smaller step per axis so edges stay clean. */
static inline float3 reconstructNormal(
    texture2d<float, access::sample> depthTex,
    float2 uv,
    float depth,
    float3 pos,
    float4x4 invProj,
    float2 invSize
) {
    float2 dx = float2(invSize.x, 0.0);
    float2 dy = float2(0.0, invSize.y);
    float dxp = unpackDepth(depthTex.sample(depthSampler, uv + dx));
    float dxm = unpackDepth(depthTex.sample(depthSampler, uv - dx));
    float dyp = unpackDepth(depthTex.sample(depthSampler, uv + dy));
    float dym = unpackDepth(depthTex.sample(depthSampler, uv - dy));
    float dxp2 = unpackDepth(depthTex.sample(depthSampler, uv + dx * 2.0));
    float dxm2 = unpackDepth(depthTex.sample(depthSampler, uv - dx * 2.0));
    float dyp2 = unpackDepth(depthTex.sample(depthSampler, uv + dy * 2.0));
    float dym2 = unpackDepth(depthTex.sample(depthSampler, uv - dy * 2.0));
    // Pick the side whose plane runs through this pixel. Window depth is
    // linear across the screen on a plane, so two samples extrapolate it
    // exactly. The smaller step alone picks the wrong face in an inside
    // corner, where the ground next to a wall took the wall's normal and
    // lit up as a dotted line.
    float ex = abs(2.0 * dxp - dxp2 - depth);
    float exm = abs(2.0 * dxm - dxm2 - depth);
    float ey = abs(2.0 * dyp - dyp2 - depth);
    float eym = abs(2.0 * dym - dym2 - depth);
    float3 ddx = ex <= exm
        ? viewPos(uv + dx, dxp, invProj) - pos
        : pos - viewPos(uv - dx, dxm, invProj);
    float3 ddy = ey <= eym
        ? viewPos(uv + dy, dyp, invProj) - pos
        : pos - viewPos(uv - dy, dym, invProj);
    return normalize(cross(ddx, ddy));
}


// ---------------------------------------------------------------- sky + clouds

static inline float hash13(float3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}

static inline float noise3(float3 p) {
    float3 i = floor(p);
    float3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float n000 = hash13(i + float3(0, 0, 0));
    float n100 = hash13(i + float3(1, 0, 0));
    float n010 = hash13(i + float3(0, 1, 0));
    float n110 = hash13(i + float3(1, 1, 0));
    float n001 = hash13(i + float3(0, 0, 1));
    float n101 = hash13(i + float3(1, 0, 1));
    float n011 = hash13(i + float3(0, 1, 1));
    float n111 = hash13(i + float3(1, 1, 1));
    return mix(mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
               mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y), f.z);
}

static inline float fbm3(float3 p, int octaves) {
    float sum = 0.0;
    float amp = 0.5;
    for (int i = 0; i < octaves; i++) {
        sum += amp * noise3(p);
        p *= 2.03;
        amp *= 0.5;
    }
    return sum;
}

/**
 * Analytic sky. Not a full Rayleigh integral: a zenith-to-horizon gradient with
 * separate day, dusk and night palettes, plus a Henyey-Greenstein forward lobe
 * for the glow around the sun. The lobe is what makes golden hour read, so it
 * widens and warms as the sun approaches the horizon.
 */
static inline float3 skyRadiance(float3 dir, float3 sunDir, float rain) {
    float sunElev = sunDir.y;
    float mu = clamp(dot(dir, sunDir), -1.0, 1.0);
    float up = clamp(dir.y, -1.0, 1.0);

    float dayW = saturate(sunElev * 1.9 - 0.06);
    float duskW = saturate(1.0 - abs(sunElev) * 2.1);
    float nightW = saturate(-sunElev * 3.0);
    float total = max(dayW + duskW + nightW, 1e-3);
    dayW /= total;
    duskW /= total;
    nightW /= total;

    float3 zenith = float3(0.055, 0.145, 0.42) * dayW
                  + float3(0.075, 0.105, 0.26) * duskW
                  + float3(0.004, 0.007, 0.020) * nightW;
    float3 horizon = float3(0.42, 0.60, 0.90) * dayW
                   + float3(1.15, 0.42, 0.14) * duskW
                   + float3(0.022, 0.033, 0.065) * nightW;

    // Thicker air near the horizon: warmer and less saturated.
    float grad = pow(1.0 - saturate(up), 4.0);
    float3 col = mix(zenith, horizon, grad);

    // Forward scattering lobe. Tighter and whiter overhead, wide and orange low.
    float g = 0.70 + 0.16 * duskW;
    float g2 = g * g;
    float mie = (1.0 - g2) / (4.0 * 3.14159265 * pow(max(1.0 + g2 - 2.0 * g * mu, 1e-4), 1.5));
    float3 glow = mix(float3(1.0, 0.93, 0.80), float3(1.30, 0.50, 0.16), duskW);
    col += glow * mie * (0.35 + 2.2 * duskW) * saturate(sunElev * 8.0 + 0.75);

    // A low sun also spills warmth along the whole horizon band.
    col += glow * grad * duskW * 0.55 * saturate(sunElev * 12.0 + 0.9);

    // The sun and moon discs are added at full resolution by sunDisc(); they are
    // narrower than a texel of the quarter resolution sky pass and would come
    // back as rings after the bilinear upsample.

    // Real air scatters white as well as blue: pull the clear sky well toward
    // grey, or it reads as a painted poster blue. At a fifth the sky and the
    // sky light in every shadow were still far bluer than a photo's.
    col = mix(float3(luma(col)), col, 0.62);

    if (rain > 0.01) {
        float3 overcast = mix(float3(0.16, 0.18, 0.21), float3(0.30, 0.32, 0.35), saturate(up));
        col = mix(col, overcast * (0.25 + 0.75 * dayW), saturate(rain) * 0.85);
    }
    return max(col, 0.0);
}

/**
 * Where the sun sits on screen, plus whether it is in front of the camera.
 * Returned in uv space; x/y outside 0..1 means off screen but still usable as a
 * direction for the shaft march.
 */
static inline float3 sunScreenPos(constant Uniforms& u) {
    float4x4 toWorld = viewInv(u);
    float3 sunDir = normalize(float3(u.sunWorld));
    // The rotation part of viewInv is orthonormal, so its transpose takes a
    // world direction back into view space.
    float3 view = float3(dot(sunDir, toWorld[0].xyz),
                         dot(sunDir, toWorld[1].xyz),
                         dot(sunDir, toWorld[2].xyz));
    if (view.z >= -0.001) {
        return float3(0.5, 0.5, 0.0);
    }
    float4 clip = projMatrix(u) * float4(view, 0.0);
    if (clip.w <= 0.0001) {
        return float3(0.5, 0.5, 0.0);
    }
    return float3(clip.xy / clip.w * 0.5 + 0.5, 1.0);
}

/** Turns a direction with the sky: the stars go round with the sun. */
static inline float3 celestial(float3 dir, float3 sunDir) {
    return float3(dot(dir, sunDir), dir.x * sunDir.y - dir.y * sunDir.x, dir.z);
}

/** The glow of the Milky Way with its dust lanes; dir in celestial(). */
static inline float3 milkyWay(float3 dir) {
    float across = dot(dir, float3(0.36, 0.48, 0.80));
    float band = exp(-across * across * 11.0);
    if (band < 0.02) {
        return float3(0.0);
    }
    float gas = fbm3(dir * 4.5 + 11.0, 4);
    float dust = smoothstep(0.42, 0.62, fbm3(dir * 7.0 + 3.0, 4)) * exp(-across * across * 60.0);
    float core = band * (0.25 + 2.2 * gas * gas);
    return mix(float3(0.013, 0.015, 0.024), float3(0.026, 0.021, 0.020), gas) * core * (1.0 - 0.75 * dust);
}

/**
 * Stars at full resolution. A grid lies on the six faces of a cube, some of
 * its cells hold a star, few of them bright. pixel is the angle one covers:
 * a star never gets smaller, or it would flicker as the camera turns.
 */
static inline float3 starField(float3 dir, float pixel, float time) {
    float3 a = abs(dir);
    float major = max(a.x, max(a.y, a.z));
    float2 p;
    float face;
    if (a.x == major) {
        p = dir.yz;
        face = dir.x > 0.0 ? 1.0 : 2.0;
    } else if (a.y == major) {
        p = dir.xz;
        face = dir.y > 0.0 ? 3.0 : 4.0;
    } else {
        p = dir.xy;
        face = dir.z > 0.0 ? 5.0 : 6.0;
    }
    p /= major;
    float3 sum = float3(0.0);
    float size = max(pixel * 0.8, 0.0007);
    for (int layer = 0; layer < 2; layer++) {
        float grid = layer == 0 ? 34.0 : 96.0;
        float2 at = (p * 0.5 + 0.5) * grid;
        float3 cell = float3(floor(at), face + float(layer) * 8.0) * 7.13;
        float pick = hash13(cell);
        if (pick > 0.42) {
            continue;
        }
        float2 star = 0.12 + 0.76 * float2(hash13(cell + 17.7), hash13(cell + 41.3));
        float off = length((fract(at) - star) * 2.0 / grid) * major;
        float shape = exp(-off * off / (size * size));
        if (shape < 0.004) {
            continue;
        }
        float mag = hash13(cell + 71.9);
        float bright = layer == 0 ? 0.10 + 1.5 * pow(mag, 7.0) : 0.02 + 0.09 * mag * mag;
        float twinkle = 1.0 + 0.25 * sin(time * (2.0 + 4.0 * mag) + pick * 200.0);
        float warm = hash13(cell + 97.1);
        float3 tint = mix(float3(0.72, 0.83, 1.12), float3(1.15, 0.90, 0.68), warm * warm);
        sum += tint * shape * bright * twinkle;
    }
    return sum;
}

/** Northern lights: curtains of light, green below and violet above. */
static inline float3 auroraGlow(float3 dir, float time) {
    if (dir.y < 0.03) {
        return float3(0.0);
    }
    float3 sum = float3(0.0);
    float t = time * 0.035;
    float2 along = dir.xz / (dir.y + 0.18);
    for (int i = 0; i < 16; i++) {
        float up = float(i) / 16.0;
        float2 p = along * (1.0 + up * 0.55);
        float2 bend = float2(noise3(float3(p * 0.55, t)), noise3(float3(p * 0.55 + 19.0, t))) * 2.4;
        float fold = noise3(float3(p.x * 0.35 + bend.x, p.y * 0.9 + bend.y, t * 0.7));
        float curtain = pow(saturate(1.0 - abs(fold - 0.5) * 7.0), 3.0);
        // Rays: fine stripes that run up the curtain.
        float ray = 0.55 + 0.9 * noise3(float3((p + bend) * 5.0, t * 3.0));
        float3 tint = mix(float3(0.10, 1.00, 0.42), float3(0.48, 0.16, 0.90), smoothstep(0.15, 0.95, up));
        sum += tint * curtain * ray * exp(-up * 2.2);
    }
    float area = smoothstep(0.36, 0.62, noise3(float3(along * 0.22 + 5.0, t * 0.5)));
    return sum * (0.018 * area * smoothstep(0.03, 0.22, dir.y));
}

/** Rainbow around the point opposite the sun, with the faint second bow. */
static inline float3 rainbowAt(float3 dir, float3 sunDir) {
    float angle = acos(clamp(dot(dir, -sunDir), -1.0, 1.0)) * 57.29578;
    float3 sum = float3(0.0);
    float inner = (angle - 39.6) / 3.0;
    if (inner > -0.2 && inner < 1.2) {
        float3 c = float3(smoothstep(0.45, 0.80, inner), 1.0 - abs(inner - 0.52) * 2.6, 1.0 - smoothstep(0.15, 0.55, inner));
        sum += saturate(c) * smoothstep(-0.2, 0.15, inner) * (1.0 - smoothstep(0.85, 1.2, inner));
    }
    float outer = (54.0 - angle) / 4.2;
    if (outer > -0.2 && outer < 1.2) {
        float3 c = float3(smoothstep(0.45, 0.80, outer), 1.0 - abs(outer - 0.52) * 2.6, 1.0 - smoothstep(0.15, 0.55, outer));
        sum += saturate(c) * smoothstep(-0.2, 0.15, outer) * (1.0 - smoothstep(0.85, 1.2, outer)) * 0.18;
    }
    // The drops send light back inside the bow: the sky is a little lighter there.
    sum += float3(0.10) * (1.0 - smoothstep(36.0, 41.0, angle));
    return sum * smoothstep(-0.02, 0.10, dir.y) * saturate(sunDir.y * 6.0);
}

/** The haze of the Nether and the sky of the End, in any direction. */
static inline float3 otherSky(constant Uniforms& u, float3 dir) {
    if (u.worldKind < 1.5) {
        float3 haze = pow(max(float3(u.hazeColor), 0.0), 2.2);
        // Smoke drifts through it, and the lava below lights it from underneath.
        float smoke = fbm3(dir * float3(2.0, 4.0, 2.0) + float3(u.time * 0.02, -u.time * 0.03, 0.0), 3);
        return haze * (0.55 + 1.0 * smoke) * mix(1.4, 0.7, saturate(dir.y * 0.5 + 0.5));
    }
    float warp = fbm3(dir * 1.7 + 7.3, 3);
    float3 q = dir * 2.4 + warp * 1.8;
    float gas = smoothstep(0.36, 0.78, fbm3(q, 5));
    float dust = smoothstep(0.40, 0.72, fbm3(q.zxy * 1.9 + 21.0, 4));
    float across = dot(dir, float3(0.35, 0.80, 0.48));
    float band = exp(-across * across * 2.6);
    float3 col = float3(0.010, 0.007, 0.018);
    col += mix(float3(0.115, 0.035, 0.200), float3(0.025, 0.095, 0.140), dust) * gas * (0.25 + 0.9 * band);
    col += float3(0.30, 0.16, 0.34) * pow(gas * band, 3.0) * 0.5;
    return col + float3(0.034, 0.018, 0.050) * exp(-abs(dir.y) * 4.0);
}

/** The moon in its phase: light in rgb, what it covers in alpha. */
static inline float4 moonDisc(constant Uniforms& u, float3 dir, float3 sunDir) {
    float3 to = -sunDir;
    float mu = dot(dir, to);
    if (mu < 0.95) {
        return float4(0.0);
    }
    const float radius = 0.026;
    float3 side = normalize(cross(to, abs(to.z) < 0.9 ? float3(0.0, 0.0, 1.0) : float3(1.0, 0.0, 0.0)));
    float2 p = float2(dot(dir, cross(side, to)), dot(dir, side)) / radius;
    float r = length(p);
    float angle = u.moonPhase * (M_PI_F / 4.0);
    float share = 0.5 + 0.5 * cos(angle);
    float3 light = float3(0.60, 0.65, 0.80);
    float3 col = light * share * 0.055 * exp(-max(r - 1.0, 0.0) * 0.55);
    float cover = 1.0 - smoothstep(0.97, 1.03, r);
    if (cover > 0.0) {
        float3 n = float3(p, sqrt(max(1.0 - r * r, 0.0)));
        float lit = smoothstep(-0.04, 0.22, dot(n, float3(sin(angle), 0.0, cos(angle))));
        float seas = smoothstep(0.38, 0.58, fbm3(n * 2.1 + 4.0, 4));
        float rough = 0.85 + 0.3 * fbm3(n * 9.0, 3);
        float3 ground = light * 1.15 * mix(0.42, 1.0, seas) * rough;
        col = mix(col, ground * lit + light * 0.012, cover);
    }
    return float4(col, cover);
}

/** Moon, stars and rainbow at full resolution, seen past the clouds. */
static inline float3 skyDetail(constant Uniforms& u, float3 dir, float3 sunDir, float rain, float cover) {
    float pixel = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3) / max(u.lightScale, 0.25);
    if (u.worldKind > 0.5) {
        return u.worldKind > 1.5 && u.stars > 0.01 ? starField(dir, pixel, u.time) * u.stars * 0.8 : float3(0.0);
    }
    float3 col = float3(0.0);
    float nightW = saturate(-sunDir.y * 3.0) * (1.0 - saturate(rain) * 0.98) * (1.0 - saturate(cover));
    if (nightW > 0.0) {
        float4 moon = moonDisc(u, dir, sunDir);
        col += moon.rgb * nightW;
        if (u.stars > 0.01 && moon.a < 1.0 && dir.y > 0.0) {
            // The thick air near the horizon swallows the faint ones.
            float seen = smoothstep(0.0, 0.25, dir.y) * (1.0 - moon.a);
            col += starField(celestial(dir, sunDir), pixel, u.time) * (u.stars * seen * nightW);
        }
    }
    if (u.rainbow > 0.01) {
        col += rainbowAt(dir, sunDir) * (u.rainbow * 0.22);
    }
    return col;
}

/** The sun's disc, evaluated at full resolution over the sky pass result. */
static inline float3 sunDisc(float3 dir, float3 sunDir, float rain) {
    float sunElev = sunDir.y;
    float duskW = saturate(1.0 - abs(sunElev) * 2.1);
    float mu = clamp(dot(dir, sunDir), -1.0, 1.0);
    float3 glow = mix(float3(1.0, 0.93, 0.80), float3(1.30, 0.50, 0.16), duskW);
    float3 col = float3(0.0);
    float disc = smoothstep(0.9994, 0.99975, mu);
    col += glow * disc * mix(26.0, 8.0, duskW) * saturate(sunElev * 14.0 + 0.5);
    return col * (1.0 - saturate(rain) * 0.98);
}

// ---------------------------------------------------------------- water

/**
 * Estimate wave fetch from the water body's horizontal extent. Four cardinal
 * rays at 8 and 28 blocks distinguish a bounded pond from a lake or open sea
 * without relying on biome tint (which is also used for rivers and swamps).
 * Outside the voxel volume is treated as open water because the water may
 * continue beyond the renderable volume.
 */
static inline float waterBodyFetch(
    texture3d<float, access::sample> vox,
    constant Uniforms& u,
    float3 world,
    float3 dim,
    bool haveVoxels
) {
    if (!haveVoxels) {
        return 0.55;
    }

    float covered = 0.0;
    for (int i = 0; i < 4; i++) {
        float2 dir = i == 0 ? float2(1.0, 0.0)
                   : i == 1 ? float2(-1.0, 0.0)
                   : i == 2 ? float2(0.0, 1.0)
                            : float2(0.0, -1.0);
        float3 nearSample = worldToVoxel(u, world + float3(dir.x * 8.0, 0.0, dir.y * 8.0));
        float3 farSample = worldToVoxel(u, world + float3(dir.x * 28.0, 0.0, dir.y * 28.0));
        covered += !voxelInside(nearSample, dim) || voxelMaterial(vox, nearSample, dim) > 0.75 ? 1.0 : 0.0;
        covered += !voxelInside(farSample, dim) || voxelMaterial(vox, farSample, dim) > 0.75 ? 1.0 : 0.0;
    }
    return smoothstep(0.20, 0.95, covered * 0.125);
}

/**
 * Six incommensurate directional waves packed into two vector cosine calls.
 * Their wavelengths and headings deliberately have no short common period.
 * Bounded water shifts toward shorter, lower-energy ripples; open water keeps
 * the longer, stronger swell.
 */
static inline float2 waveGradient(float2 p, float time, float macroVariation, float fetch) {
    p *= mix(1.7, 1.0, saturate(fetch));
    const float4 dx0 = float4(0.970, -0.624, 0.196, 0.781);
    const float4 dz0 = float4(0.243,  0.781, 0.981, -0.624);
    const float4 fq0 = float4(0.115, 0.231, 0.437, 0.823);
    const float4 sp0 = float4(0.290, -0.443, 0.677, -0.931);
    float warp = (macroVariation - 0.5) * 1.4;
    float4 ph0 = (p.x * dx0 + p.y * dz0) * fq0 + time * sp0
               + warp * float4(1.0, 0.71, -0.53, 1.29);
    float4 cg0 = fast::cos(ph0) * float4(0.240, 0.185, 0.125, 0.074);

    const float2 dx1 = float2(-0.913, 0.514);
    const float2 dz1 = float2( 0.408, 0.858);
    const float2 fq1 = float2(1.527, 2.713);
    const float2 sp1 = float2(1.237, -1.719);
    float2 ph1 = (p.x * dx1 + p.y * dz1) * fq1 + time * sp1
               + warp * float2(-1.17, 0.83);
    float2 cg1 = fast::cos(ph1) * float2(0.043, 0.022);

    return float2(dot(cg0, dx0) + dot(cg1, dx1),
                  dot(cg0, dz0) + dot(cg1, dz1));
}

/**
 * Wave height from stacked value noise.
 *
 * A sum of sines repeats at the least common multiple of its frequencies, which
 * on an open lake reads as visible diagonal banding. Noise octaves have no such
 * period. The third noise axis is time, so crests evolve instead of only
 * sliding.
 */
static inline float waterHeight(float2 p, float time, float fetch) {
    float h = 0.0;
    float amp = 1.0;
    float2 q = p * (0.115 * mix(1.7, 1.0, saturate(fetch)));
    float2 drift = float2(0.055, 0.038) * time;
    for (int i = 0; i < 3; i++) {
        h += amp * (noise3(float3(q + drift, time * (0.16 + 0.09 * float(i)))) - 0.5);
        q = q * 2.17 + float2(3.1, -1.7);
        drift *= -1.45;
        amp *= 0.52;
    }
    return h;
}

static inline float3 waterNormal(float2 p, float time, float strength, float fetch) {
    const float e = 0.45;
    float h0 = waterHeight(p, time, fetch);
    float hx = waterHeight(p + float2(e, 0.0), time, fetch);
    float hz = waterHeight(p + float2(0.0, e), time, fetch);
    float2 grad = float2(hx - h0, hz - h0) / e;
    return normalize(float3(-grad.x * strength, 1.0, -grad.y * strength));
}

/**
 * Caustic pattern: the bright web light makes when it refracts through a wavy
 * surface. Two offset noise fields ridged against each other, which reads much
 * closer to the real thing than a plain noise blob.
 */
static inline float caustics(float2 p, float time) {
    float2 q = p * 0.62;
    float a = noise3(float3(q, time * 0.55));
    float b = noise3(float3(q * 1.87 + 5.2, time * 0.79));
    float v = abs(a - 0.5) + abs(b - 0.5);
    return pow(1.0 - saturate(v * 2.5), 3.0);
}

static inline float waterVariation(float2 p) {
    // Smooth value noise on an ~80 block scale. hash13 is multiplication-only,
    // so this costs much less than another octave of trigonometric waves.
    p *= 0.0125;
    float2 i = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash13(float3(i, 11.0));
    float b = hash13(float3(i + float2(1.0, 0.0), 11.0));
    float c = hash13(float3(i + float2(0.0, 1.0), 11.0));
    float d = hash13(float3(i + 1.0, 11.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

/**
 * One canonical body colour for water seen from either side of the surface.
 * World variation changes only brightness, never hue, so diving through the
 * surface cannot turn the selected blue into an unrelated green.
 */
static inline float3 waterBodyColor(constant Uniforms& u, float variation) {
    float3 picked = pow(max(float3(u.waterColor), 0.0), 2.2);
    return picked * mix(1.08, 0.90, saturate(variation));
}

/** Sparse, slowly drifting sediment suspended in the water volume. */
static inline float suspendedMote(float3 world, float time) {
    float3 q = world * 0.58 + float3(time * 0.018, -time * 0.030, time * 0.011);
    float3 cell = floor(q);
    float3 local = fract(q);
    float alive = step(0.82, hash13(cell + 23.17));
    float3 centre = float3(
        hash13(cell + 1.31),
        hash13(cell + 7.73),
        hash13(cell + 14.19));
    float d = length(local - centre);
    return alive * smoothstep(0.19, 0.035, d);
}

/** Approximate the local water column for absorption and shoreline foam. */
static inline float waterColumnDepth(
    texture3d<float, access::sample> vox,
    float3 surfaceVoxel,
    float3 dim,
    bool haveVoxels,
    float quality
) {
    if (!haveVoxels) {
        return 4.0;
    }
    float3 cell = floor(surfaceVoxel) + 0.5;
    float depth = 0.5;
    int maxSteps = quality > 0.85 ? 12 : 7;
    for (int i = 1; i <= 12; i++) {
        if (i > maxSteps) {
            break;
        }
        float3 p = cell - float3(0.0, float(i), 0.0);
        if (!voxelInside(p, dim) || voxelMaterial(vox, p, dim) < 0.75) {
            break;
        }
        depth += 1.0;
    }
    return depth;
}


// ---------------------------------------------------------------- water bodies

/** One column of the WaterMap; see WaterMap.java for the packing. */
struct WaterColumn {
    bool valid;
    float top;
    float depth;
    float size;
    // Sea only: 1 in open water, towards 0 in narrow channels and harbours
    // that the wind cannot build waves in (WaterMap.markShelter).
    float shelter;
    int type;
    int cls;
    bool falling;
    bool flowing;
    bool inflow;
    float2 flow;
    float inflowDist;
};

static inline WaterColumn noWaterColumn() {
    WaterColumn c;
    c.valid = false;
    c.top = 0.0;
    c.depth = 0.0;
    c.size = 0.0;
    c.shelter = 1.0;
    c.type = 3;
    c.cls = 2;
    c.falling = false;
    c.flowing = false;
    c.inflow = false;
    c.flow = float2(0.0);
    c.inflowDist = 0.0;
    return c;
}

static inline WaterColumn waterColumnAt(texture2d<uint, access::read> map, constant Uniforms& u, float2 xz) {
    WaterColumn c = noWaterColumn();
    float2 rel = xz - float2(u.waterMapCenter);
    if (!waterMapReady(u) || any(abs(rel) > float2(500.0))) {
        return c;
    }
    int2 cell = int2(floor(xz));
    uint4 v = map.read(uint2(cell & int2(1023)));
    uint y9 = v.r & 511u;
    if (y9 == 0u) {
        return c;
    }
    c.valid = true;
    c.top = float(int(y9) - 129) + float((v.r >> 9) & 15u) / 15.0;
    c.falling = ((v.r >> 13) & 1u) != 0u;
    c.flowing = ((v.r >> 14) & 1u) != 0u;
    c.inflow = ((v.r >> 15) & 1u) != 0u;
    c.depth = float(v.g & 255u);
    c.size = float(v.g >> 8) / 16.0;
    c.flow = (float2(float(v.b & 255u), float(v.b >> 8)) - 128.0) / 127.0;
    c.type = int(v.a & 15u);
    c.cls = int((v.a >> 4) & 3u) | int(((v.a >> 14) & 1u) << 2);
    c.shelter = c.cls == 3 ? float(v.g >> 8) / 255.0 : 1.0;
    c.inflowDist = float((v.a >> 6) & 255u) * 0.25;
    return c;
}

/**
 * Distance to where water enters the body, filtered between the four nearest
 * columns, and its gradient: the direction the rings run. Columns without a
 * distance (the shore, other bodies) take the mean of the others, so the
 * field stays smooth up to the bank. Returns -1 off the field.
 */
static inline float inflowField(texture2d<uint, access::read> map, float2 xz, thread float2& grad) {
    float2 q = xz - 0.5;
    int2 c0 = int2(floor(q));
    float2 f = q - float2(c0);
    float v[4];
    bool ok[4];
    float sum = 0.0;
    float count = 0.0;
    for (int k = 0; k < 4; k++) {
        int2 c = c0 + int2(k & 1, k >> 1);
        uint4 t = map.read(uint2(c & int2(1023)));
        ok[k] = (t.r & 511u) != 0u && ((t.r >> 15) & 1u) != 0u;
        v[k] = float((t.a >> 6) & 255u) * 0.25;
        if (ok[k]) {
            sum += v[k];
            count += 1.0;
        }
    }
    grad = float2(0.0);
    if (count < 0.5) {
        return -1.0;
    }
    float mean = sum / count;
    for (int k = 0; k < 4; k++) {
        v[k] = ok[k] ? v[k] : mean;
    }
    grad = float2(mix(v[1] - v[0], v[3] - v[2], f.y), mix(v[2] - v[0], v[3] - v[1], f.x));
    return mix(mix(v[0], v[1], f.x), mix(v[2], v[3], f.x), f.y);
}

/**
 * Surface slope from the rings where water falls or flows into a body: two
 * wave trains running out from the entry with deep water dispersion,
 * spreading and dying out over the body's reach, with a slow beat so the
 * rings come in groups the way a steady splash sends them. Height is the
 * body's inflow setting in blocks.
 */
static inline float2 inflowSlope(float d, float2 grad, float height, float reach, float time) {
    float gl = length(grad);
    if (height < 0.001 || d < 0.0 || gl < 1.0e-4) {
        return float2(0.0);
    }
    float2 dir = grad / gl;
    float env = height * exp(-d / max(reach, 0.5)) * rsqrt(1.0 + d * 0.6);
    const float k1 = 5.2;
    const float k2 = 8.4;
    float w1 = sqrt(9.81 * k1);
    float w2 = sqrt(9.81 * k2);
    float beat = 0.62 + 0.38 * sin(d * 0.85 - time * 2.9);
    float dh = -(k1 * sin(k1 * d - w1 * time) * 0.62 + k2 * sin(k2 * d - w2 * time + 1.7) * 0.38);
    return dir * dh * env * beat;
}

/**
 * How each kind of water moves. The sea and lakes sample the wind-driven
 * ocean simulation, but only the wavelengths they can hold: a lake gets chop
 * but no long swell, and the open sea gets everything plus whitecaps and
 * breaking foam at the shore. Fountains, ponds and pools are too small and
 * sheltered for the wind; they only move where water falls or flows in
 * (see inflowSlope).
 */
struct WaterStyle {
    float3 cascade;
    float whitecap;
    float shore;
};

static inline WaterStyle waterStyle(constant Uniforms& u, int cls) {
    WaterStyle s;
    if (cls == 3) {
        // The sea's height is in the spectrum itself (oceanHeight).
        s.cascade = float3(1.0, 1.0, 1.0);
        s.whitecap = 1.0;
        s.shore = 1.0;
        return s;
    }
    if (cls == 2) {
        // The 48 block cascade is scaled with the sea's height; a lake keeps
        // its own chop whatever the sea does.
        float unscale = u.swellScale > 1.0e-3 ? min(1.0 / u.swellScale, 8.0) : 0.0;
        s.cascade = float3(0.0, 0.45 * unscale, 0.75);
        s.whitecap = 0.30;
        s.shore = 0.35;
    } else {
        s.cascade = float3(0.0);
        s.whitecap = 0.0;
        s.shore = 0.0;
    }
    // The lake's own wave height setting; whitecaps need waves to break.
    float height = u.waterBodies[clamp(cls, 0, 4) * 8];
    s.cascade *= height;
    s.whitecap *= saturate(height);
    s.shore *= saturate(height * 1.5);
    return s;
}

/**
 * Absorption, backscatter and scattering per metre for water of a body class
 * (cls -1: none). The body's colour setting picks the type: auto keeps the
 * one the WaterMap chose from biome and size, 0..7 force a WaterOptics type,
 * and custom derives coefficients whose deep water shows the picked colour.
 * Clarity divides all three, so it changes how far one sees, not the colour.
 */
static inline void waterOptics(constant Uniforms& u, int type, int cls, thread float3& a, thread float3& bb, thread float3& b) {
    float choice = -1.0;
    float clarity = 1.0;
    int bo = clamp(cls, 0, 4) * 8;
    if (cls >= 0) {
        choice = u.waterBodies[bo + 1];
        clarity = max(u.waterBodies[bo + 5], 0.05);
    }
    if (choice > 7.5) {
        float3 picked = pow(saturate(float3(u.waterBodies[bo + 2], u.waterBodies[bo + 3], u.waterBodies[bo + 4])), 2.2);
        float mx = max(picked.r, max(picked.g, picked.b));
        float3 hue = picked / max(mx, 1.0e-3);
        // Deep reflectance R = 0.33 bb / (a + bb) set to the picked colour
        // on the scale of real water (0.3 %..3.5 %).
        float3 R = min(picked / 20.0, float3(0.25));
        a = 0.06 + 0.45 * (1.0 - hue);
        bb = R * a / (0.33 - R) + 1.0e-5;
        b = bb * 25.0 + 0.01;
    } else {
        int o = clamp(choice > -0.5 ? int(choice + 0.5) : type, 0, 7) * 9;
        a = float3(u.waterTypes[o], u.waterTypes[o + 1], u.waterTypes[o + 2]);
        bb = float3(u.waterTypes[o + 3], u.waterTypes[o + 4], u.waterTypes[o + 5]);
        b = float3(u.waterTypes[o + 6], u.waterTypes[o + 7], u.waterTypes[o + 8]);
    }
    a /= clarity;
    bb /= clarity;
    b /= clarity;
}

/**
 * Colour of infinitely deep water under unit light, R = 0.33 bb / (a + bb).
 * The light of clear water, 440 to 500 nm, lies outside what a screen can
 * show; its nearest colour has a good share of green. Without that the three
 * bands alone turn the open sea violet.
 */
static inline float3 waterDeepReflectance(float3 a, float3 bb) {
    float3 r = 0.33 * bb / max(a + bb, float3(1.0e-4));
    r.g = max(r.g, r.b * 0.34 * saturate(1.0 - 3.0 * r.r / max(r.b, 1.0e-5)));
    return r;
}

/** Unpolarised Fresnel reflectance from air into water (n = 1.333). */
static inline float fresnelWater(float cosI) {
    cosI = saturate(cosI);
    const float n = 1.333;
    float sinT2 = (1.0 - cosI * cosI) / (n * n);
    float cosT = sqrt(max(1.0 - sinT2, 0.0));
    float rs = (cosI - n * cosT) / (cosI + n * cosT);
    float rp = (cosT - n * cosI) / (cosT + n * cosI);
    return 0.5 * (rs * rs + rp * rp);
}

/**
 * The water the camera is in: absorption and scattering per block and the hue
 * of its deep colour. density varies the water a little from place to place.
 */
static inline void underwaterMedium(constant Uniforms& u, float density,
                                    thread float3& sigmaA, thread float3& sigmaS, thread float3& tint) {
    float3 picked = waterBodyColor(u, waterVariation(float3(u.camPos).xz));
    float maxc = max(picked.r, max(picked.g, picked.b));
    float3 tintN = picked / max(maxc, 1.0e-3);
    sigmaA = ((float3(1.0) - tintN) * 0.14 + 0.02) * (0.5 + 0.5 * u.underwater) * density;
    sigmaS = float3(0.052) * (0.5 + 0.5 * u.underwater) * density;
    tint = picked;
    if (u.camWaterType > -0.5) {
        // The water the camera is in, from its physical make-up. Pure
        // coefficients would let a clear sea see 60 blocks; a floor keeps
        // the underwater world readable at Minecraft's scale.
        float3 absorbW;
        float3 backW;
        float3 scatterW;
        waterOptics(u, int(u.camWaterType + 0.5), int(u.camWaterClass + 0.5), absorbW, backW, scatterW);
        float scale = (0.5 + 0.5 * u.underwater) * density;
        sigmaA = (absorbW * 0.55 + 0.006) * scale;
        sigmaS = (scatterW * 0.3 + 0.01) * scale;
        float3 deepW = waterDeepReflectance(absorbW, backW);
        tint = deepW / max(max(deepW.r, max(deepW.g, deepW.b)), 1.0e-4) * 0.30;
    }
}

/**
 * Light the open water sends back along direction d, seen from a camera
 * camDepth blocks under the surface. Daylight comes from above: looking up is
 * bright, looking down fades to dark, and the whole column dims with depth,
 * red first. The sun shows as a glow at its refracted position.
 */
static inline float3 underwaterRadiance(float3 tint, float3 sigmaA, float3 d, float3 toSun,
                                        float3 sunL, float3 skyAmbient, float camSky, float camDepth) {
    float3 base = tint * (skyAmbient * 4.0 + sunL * 0.55) * (0.15 + 0.85 * camSky);
    float grad = mix(0.25, 1.35, smoothstep(-0.8, 0.95, d.y));
    float3 sunIn = refract(-toSun, float3(0.0, 1.0, 0.0), 1.0 / 1.333);
    float mu = toSun.y > 0.0 ? saturate(dot(d, -sunIn)) : 0.0;
    float halo = pow(mu, 10.0) * 0.5 + pow(mu, 90.0) * 1.8;
    float3 col = base * grad + tint * sunL * halo * camSky;
    return col * exp(-sigmaA * camDepth * 0.7);
}

/**
 * Sky light under water. Minecraft takes one level off per block of water,
 * which would leave a sea floor 15 blocks down pitch black. The sky that
 * reaches the surface above the point counts instead; a roof of rock or an
 * overhang still darkens it, found as sky light lower than water alone
 * would leave.
 */
static inline float underwaterSkyVis(texture3d<float, access::sample> vox, constant Uniforms& u,
                                     float3 p, float top, float3 dim) {
    float3 vs = worldToVoxel(u, float3(p.x, top + 0.5, p.z));
    float surf = voxelInside(vs, dim) ? voxelFetch(vox, vs, dim).b : 1.0;
    float3 vp = worldToVoxel(u, p);
    float local = voxelInside(vp, dim) ? voxelFetch(vox, vp, dim).b : surf;
    float expected = surf - max(top - p.y, 0.0) / 15.0;
    float occl = expected < 0.1 ? 1.0 : saturate(local / expected);
    return surf * occl;
}

/** Beckmann slope distribution; alpha2 is the total slope variance. */
static inline float beckmannD(float nh, float alpha2) {
    float c2 = max(nh * nh, 1.0e-4);
    return exp((c2 - 1.0) / (alpha2 * c2)) / (M_PI_F * alpha2 * c2 * c2);
}

constant float kOceanN = 256.0;

/** Patch sizes in blocks; keep in step with OceanSpectrum.PATCH. */
static inline float oceanPatch(uint c) {
    return c == 0u ? 256.0 : (c == 1u ? 48.0 : 9.0);
}

constexpr sampler waveSampler(coord::normalized, address::repeat, filter::linear, mip_filter::linear);

/**
 * One cascade of the ocean: (slope x, slope z, mean squared slope, foam). The
 * mip level follows the pixel footprint, and what the mip averages away comes
 * back as roughness, so distant water turns into a broad sun glitter path
 * instead of shimmering noise.
 */
static inline float4 sampleCascade(texture2d_array<float, access::sample> wave, float2 p, uint c, float footprint) {
    float patch = oceanPatch(c);
    float lod = log2(max(footprint * kOceanN / patch, 1.0));
    return wave.sample(waveSampler, p / patch, c, level(lod));
}

static inline float4 sampleOcean(texture2d_array<float, access::sample> wave, float2 p, float3 weights, float footprint) {
    float4 acc = float4(0.0);
    const float foamShare[3] = {1.0, 0.8, 0.0};
    for (uint c = 0u; c < 3u; c++) {
        float w = weights[c];
        if (w < 0.001) {
            continue;
        }
        float4 t = sampleCascade(wave, p, c, footprint);
        acc.xy += t.xy * w;
        acc.z += max(t.z - dot(t.xy, t.xy), 0.0) * w * w;
        acc.w += t.w * min(w, 1.0) * foamShare[c];
    }
    return acc;
}

constexpr sampler waveSlantSampler(coord::normalized, address::repeat, filter::linear, mip_filter::linear, max_anisotropy(6));

/**
 * The ocean under a pixel that is long and narrow: across is its width on the
 * water, along how far it reaches in the direction it is seen from (view, a
 * unit vector). A round footprint either blurs waves that are still wide
 * enough to see or lets the ones behind each other flicker. crest, 0..1, says
 * how high up a long wave the point is.
 */
static inline float4 sampleOceanSlant(
    texture2d_array<float, access::sample> wave, float2 p, float3 weights, float across, float along, float2 view, float crest
) {
    float4 acc = float4(0.0);
    // The short waves break where a long one lifts and squeezes them.
    const float foamShare[3] = {1.0, crest, 0.0};
    for (uint c = 0u; c < 3u; c++) {
        float w = weights[c];
        if (w < 0.001) {
            continue;
        }
        float inv = 1.0 / oceanPatch(c);
        float2 dx = float2(-view.y, view.x) * (across * inv);
        float2 dy = view * (along * inv);
        float4 t = wave.sample(waveSlantSampler, p * inv, c, gradient2d(dx, dy));
        acc.xy += t.xy * w;
        acc.z += max(t.z - dot(t.xy, t.xy), 0.0) * w * w;
        acc.w += t.w * min(w, 1.0) * foamShare[c];
    }
    return acc;
}

constexpr sampler swellSampler(coord::normalized, address::repeat, filter::linear);

/** How high the swell stands at a column, 0 off the sea (see WaterMap). */
static inline float swellAt(texture2d<float, access::sample> swellTex, constant Uniforms& u, float2 xz) {
    if (!waterMapReady(u) || any(abs(xz - float2(u.waterMapCenter)) > float2(500.0))) {
        return 0.0;
    }
    return swellTex.sample(swellSampler, xz / 1024.0).r;
}

/** The whole swell and surf map at a column (see WaterMap), 0 past its rim. */
static inline float4 seaMapAt(texture2d<float, access::sample> swellTex, constant Uniforms& u, float2 xz) {
    if (!waterMapReady(u) || any(abs(xz - float2(u.waterMapCenter)) > float2(500.0))) {
        return float4(0.0);
    }
    return swellTex.sample(swellSampler, xz / 1024.0);
}

/** Most the swell raises the sea where it stands at full height, blocks. */
static inline float swellTop(constant Uniforms& u) {
    return u.oceanHeight * 1.25 + 0.05;
}

/** Height of the swell cascades above the flat sea, before the local swell factor. */
static inline float seaSwellHeight(texture2d_array<float, access::sample> heightTex, float2 xz, float footprint) {
    float h = 0.0;
    for (uint c = 0u; c < 2u; c++) {
        float patch = oceanPatch(c);
        float lod = log2(max(footprint * kOceanN / patch, 1.0));
        h += heightTex.sample(waveSampler, xz / patch, c, level(lod)).r;
    }
    return h;
}

/** Seconds of travel out from the shore the surf map covers; WaterMap.SURF_REACH. */
constant float kSurfReach = 20.0;
/** Seconds of travel out where a set sent in by hand first stands; Surf.TRIGGER_REACH. */
constant float kSurfTrigger = 12.0;
/** Blocks inland the surf map covers; WaterMap.LAND_REACH. */
constant float kLandReach = 12.0;

/** Integer hash to 0..1; PostPipeline.surfHash does the same on the CPU. */
static inline float surfHash(uint x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    return float(x >> 8) * (1.0 / 16777216.0);
}

/**
 * Breaker height of wave k of a set of n (0 outside the set): how tall it
 * stands when it breaks. The middle waves of a set are the biggest.
 */
static inline float surfWaveAmp(uint jm, float k, float n, float setAmp) {
    if (k < -0.5 || k > n - 0.5) {
        return 0.0;
    }
    return setAmp * (0.65 + 0.35 * sin(M_PI_F * (k + 0.5) / n)) * (0.88 + 0.12 * surfHash(1000u + jm * 8u + uint(k)));
}

/**
 * Height at this depth of a wave that breaks at hb: it grows as the water
 * gets shallow (Green's law, H ~ h^-1/4) and reaches hb just where it stands
 * gamma of the depth. Out at sea it keeps three quarters of that. Past the break
 * depth the value runs on above the limit; the caller caps it.
 */
static inline float surfShoal(float hb, float depth, float gamma) {
    return hb * clamp(sqrt(sqrt(hb / (gamma * depth))), 0.75, 3.0);
}

/**
 * Where the set stands at a column that is T seconds of travel from the
 * shore (T = 0 on land). Sets come every surfEvery seconds with a random
 * offset, surfWaves give or take one each; crest k reaches the shore at
 * local (k + 0.5) Tp. Surf.java keeps the same schedule on the CPU. A set
 * sent in by hand starts kSurfTrigger seconds out when the key is pressed
 * and comes in at full height.
 */
struct SurfSet {
    bool on;       // a set is near this column in time
    uint jm;       // set index mod 64
    float n;       // waves in the set
    float setAmp;  // deep-water height of the set
    float local;   // seconds since the set began at this column
};

static inline SurfSet surfSet(constant Uniforms& u, float T) {
    SurfSet r;
    const float Tp = u.surfPeriod;
    // Surf.every() already keeps the sets from running into each other.
    float every = u.surfEvery;
    float s = u.surfTime + T;
    float j = floor(s / every);
    r.jm = uint(j - 64.0 * floor(j / 64.0));
    r.n = clamp(u.surfWaves - 1.0 + floor(surfHash(r.jm * 4u + 1u) * 2.999), 1.0, 9.0);
    float start = surfHash(r.jm * 4u) * max(every - r.n * Tp - kSurfReach - 2.0, 0.0);
    r.local = s - j * every - start;
    r.setAmp = u.surfHeight * (1.0 - u.surfSpread * surfHash(r.jm * 4u + 2u));
    r.on = r.local >= -Tp && r.local <= r.n * Tp + 15.0;
    if (u.surfTrigger >= 0.0) {
        float lm = u.surfTrigger + T - kSurfTrigger + 0.5 * Tp;
        if (lm >= -Tp && lm <= u.surfWaves * Tp + 15.0) {
            r.on = true;
            r.jm = 64u;
            r.n = u.surfWaves;
            r.local = lm;
            r.setAmp = u.surfHeight;
        }
    }
    return r;
}

/**
 * The breaker's cross-section, drawn by hand at eleven moments of its life and
 * blended in between. Lengths are in wave heights H, crest to trough: X runs
 * from the crest toward the shore, Y up from the still sea. The phase counts
 * -1 a low swell, 0 the face stands upright, 1 the thrown lip lands and has
 * closed the tube, 1.7 the tube has collapsed, 3 a low bore of white water.
 * The outline goes from the back over the crest, along the lip to its tip,
 * back under it round the tube, down the face and out over the trough.
 */
constant float kBreakerKeys[11] = {-1, -0.4, 0, 0.3, 0.6, 0.85, 1, 1.3, 1.7, 2.2, 3};
constant float2 kPlungeShape[176] = {
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.27}, {-0.9, 0.66}, {0, 0.88}, {0.35, 0.83}, {0.6, 0.74}, {0.75, 0.67}, {0.9, 0.59}, {1.05, 0.51}, {1.25, 0.41}, {1.6, 0.25}, {2.1, 0.1}, {3, -0.04}, {4.5, -0.06}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.25}, {-0.85, 0.63}, {0, 0.9}, {0.2, 0.87}, {0.34, 0.78}, {0.42, 0.68}, {0.5, 0.58}, {0.57, 0.49}, {0.68, 0.37}, {0.88, 0.2}, {1.25, 0.03}, {2, -0.1}, {4, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.25}, {-0.85, 0.65}, {-0.05, 0.93}, {0.1, 0.935}, {0.21, 0.87}, {0.23, 0.76}, {0.21, 0.66}, {0.21, 0.55}, {0.27, 0.4}, {0.44, 0.2}, {0.8, 0}, {1.6, -0.13}, {3.5, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.25}, {-0.85, 0.64}, {-0.08, 0.93}, {0.24, 0.93}, {0.52, 0.79}, {0.5, 0.735}, {0.36, 0.79}, {0.2, 0.74}, {0.06, 0.5}, {0.16, 0.2}, {0.55, -0.02}, {1.5, -0.13}, {3.5, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.24}, {-0.85, 0.62}, {-0.1, 0.91}, {0.48, 0.875}, {1, 0.5}, {0.94, 0.46}, {0.57, 0.67}, {0.27, 0.765}, {-0.02, 0.46}, {0.1, 0.12}, {0.5, -0.06}, {1.5, -0.12}, {3.5, -0.07}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.24}, {-0.85, 0.6}, {-0.12, 0.88}, {0.62, 0.795}, {1.29, 0.12}, {1.2, 0.09}, {0.74, 0.54}, {0.32, 0.715}, {-0.04, 0.4}, {0.1, 0.07}, {0.55, -0.08}, {1.6, -0.11}, {3.5, -0.06}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.24}, {-0.85, 0.58}, {-0.12, 0.85}, {0.7, 0.72}, {1.5, -0.16}, {1.32, -0.2}, {0.84, 0.4}, {0.36, 0.64}, {-0.02, 0.34}, {0.12, 0.04}, {0.6, -0.1}, {1.75, -0.1}, {3.5, -0.05}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.23}, {-0.85, 0.53}, {-0.05, 0.78}, {0.74, 0.66}, {1.56, 0.02}, {1.45, -0.22}, {0.94, 0.2}, {0.55, 0.42}, {0.22, 0.24}, {0.32, 0.03}, {0.7, -0.12}, {2, -0.08}, {3.5, -0.04}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.22}, {-0.85, 0.48}, {0, 0.71}, {0.55, 0.68}, {1.12, 0.44}, {1.4, 0.14}, {1.5, -0.02}, {1.5, -0.12}, {1.5, -0.2}, {1.5, -0.2}, {1.6, -0.12}, {2.2, -0.05}, {3.5, -0.03}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.2}, {-0.85, 0.42}, {0, 0.6}, {0.45, 0.59}, {0.85, 0.42}, {1.08, 0.18}, {1.16, 0.05}, {1.2, -0.02}, {1.2, -0.1}, {1.2, -0.15}, {1.4, -0.08}, {2, -0.03}, {3.5, -0.01}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.18}, {-0.85, 0.35}, {0, 0.47}, {0.32, 0.46}, {0.58, 0.34}, {0.74, 0.16}, {0.82, 0.04}, {0.85, -0.02}, {0.85, -0.1}, {0.85, -0.12}, {1.05, -0.06}, {1.7, -0.02}, {3.5, 0}, {8, 0},
};
constant float kBreakerWhite[176] = {
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0.2, 0.3, 0.3, 0.1, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0.2, 0.2, 0.8, 0.7, 0.1, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0.05, 0.25, 0.3, 1, 1, 0.25, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0.1, 0.3, 0.4, 1, 1, 0.4, 0.05, 0, 0, 0.05, 0.1, 0, 0,
    0, 0, 0, 0.15, 0.35, 0.5, 1, 1, 0.5, 0.1, 0, 0.05, 0.5, 0.8, 0, 0,
    0, 0, 0, 0.3, 0.5, 0.8, 1, 1, 0.9, 0.8, 0.6, 0.8, 1, 0.9, 0, 0,
    0, 0, 0.1, 0.45, 0.8, 1, 1, 1, 1, 1, 1, 1, 1, 0.7, 0, 0,
    0, 0, 0.1, 0.4, 0.8, 1, 1, 1, 1, 1, 1, 1, 0.9, 0.4, 0, 0,
    0, 0, 0.1, 0.35, 0.65, 0.95, 1, 1, 1, 1, 1, 1, 0.8, 0.3, 0, 0,
};
constant float2 kSpillShape[176] = {
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.27}, {-0.9, 0.66}, {0, 0.88}, {0.35, 0.83}, {0.6, 0.74}, {0.75, 0.67}, {0.9, 0.59}, {1.05, 0.51}, {1.25, 0.41}, {1.6, 0.25}, {2.1, 0.1}, {3, -0.04}, {4.5, -0.06}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.25}, {-0.85, 0.63}, {0, 0.9}, {0.2, 0.87}, {0.34, 0.78}, {0.42, 0.68}, {0.5, 0.58}, {0.57, 0.49}, {0.68, 0.37}, {0.88, 0.2}, {1.25, 0.03}, {2, -0.1}, {4, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.25}, {-0.85, 0.64}, {0, 0.92}, {0.14, 0.89}, {0.25, 0.79}, {0.32, 0.69}, {0.39, 0.59}, {0.46, 0.49}, {0.57, 0.36}, {0.78, 0.19}, {1.15, 0.02}, {1.9, -0.1}, {4, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.25}, {-0.85, 0.63}, {0, 0.9}, {0.19, 0.88}, {0.33, 0.77}, {0.39, 0.67}, {0.42, 0.58}, {0.48, 0.48}, {0.58, 0.35}, {0.78, 0.18}, {1.15, 0.02}, {1.9, -0.1}, {4, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.24}, {-0.85, 0.61}, {0, 0.87}, {0.26, 0.85}, {0.44, 0.72}, {0.51, 0.59}, {0.53, 0.48}, {0.56, 0.39}, {0.64, 0.28}, {0.82, 0.14}, {1.15, 0}, {1.9, -0.09}, {4, -0.08}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.24}, {-0.85, 0.59}, {0, 0.83}, {0.32, 0.81}, {0.55, 0.66}, {0.64, 0.49}, {0.67, 0.36}, {0.7, 0.27}, {0.75, 0.19}, {0.88, 0.09}, {1.17, -0.01}, {1.9, -0.08}, {4, -0.07}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.24}, {-0.85, 0.57}, {0, 0.8}, {0.36, 0.78}, {0.63, 0.61}, {0.75, 0.41}, {0.78, 0.27}, {0.81, 0.18}, {0.85, 0.11}, {0.95, 0.05}, {1.2, -0.02}, {1.9, -0.07}, {4, -0.06}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.23}, {-0.85, 0.52}, {0, 0.74}, {0.42, 0.72}, {0.76, 0.52}, {0.92, 0.3}, {0.96, 0.17}, {0.98, 0.09}, {1, 0.03}, {1.08, 0}, {1.3, -0.04}, {1.9, -0.05}, {4, -0.04}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.22}, {-0.85, 0.47}, {0, 0.67}, {0.44, 0.65}, {0.82, 0.46}, {1.02, 0.23}, {1.08, 0.1}, {1.1, 0.02}, {1.1, -0.05}, {1.15, -0.08}, {1.35, -0.06}, {2, -0.04}, {3.5, -0.03}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.2}, {-0.85, 0.42}, {0, 0.6}, {0.45, 0.59}, {0.85, 0.42}, {1.08, 0.18}, {1.16, 0.05}, {1.2, -0.02}, {1.2, -0.1}, {1.2, -0.15}, {1.4, -0.08}, {2, -0.03}, {3.5, -0.01}, {8, 0},
    {-8, 0}, {-3.5, 0.05}, {-1.9, 0.18}, {-0.85, 0.35}, {0, 0.47}, {0.32, 0.46}, {0.58, 0.34}, {0.74, 0.16}, {0.82, 0.04}, {0.85, -0.02}, {0.85, -0.1}, {0.85, -0.12}, {1.05, -0.06}, {1.7, -0.02}, {3.5, 0}, {8, 0},
};

/** A point of a smooth curve through the 16 points of an outline, part t past point i. */
static inline float2 breakerCurve(thread const float2* pts, int i, float t) {
    float2 b = pts[i];
    float2 c = pts[i + 1];
    float2 a = pts[max(i - 1, 0)];
    float2 d = pts[min(i + 2, 15)];
    float len = length(c - b);
    // Tangents no longer than the shorter side, so the curve cannot overshoot.
    float2 m1 = (c - a) / max(length(c - a), 1.0e-6) * min(len, i > 0 ? length(b - a) : len);
    float2 m2 = (d - b) / max(length(d - b), 1.0e-6) * min(len, i < 14 ? length(d - c) : len);
    float t2 = t * t;
    float t3 = t2 * t;
    return b * (2.0 * t3 - 3.0 * t2 + 1.0) + m1 * (t3 - 2.0 * t2 + t) + c * (3.0 * t2 - 2.0 * t3) + m2 * (t3 - t2);
}

/** Signed distance to an outline, below zero in the water; .y is where along it, 0..15. */
static inline float2 breakerOutline(thread const float2* pts, float2 p) {
    const int steps = 6;
    float best = 1.0e9;
    float where = 0.0;
    int winding = 0;
    // Past its two ends the sea goes on level.
    p.x = clamp(p.x, pts[0].x + 0.01, pts[15].x - 0.01);
    float2 a = float2(pts[0].x, -9.0);
    for (int k = 0; k <= 15 * steps + 2; k++) {
        // The outline, closed far below the sea.
        float2 b = k <= 15 * steps ? breakerCurve(pts, min(k / steps, 14), k == 15 * steps ? 1.0 : float(k % steps) / float(steps))
                 : k == 15 * steps + 1 ? float2(pts[15].x, -9.0) : float2(pts[0].x, -9.0);
        float2 ab = b - a;
        float2 ap = p - a;
        if (k > 0 && k <= 15 * steps) {
            float h = saturate(dot(ap, ab) / max(dot(ab, ab), 1.0e-9));
            float d = length_squared(ap - ab * h);
            if (d < best) {
                best = d;
                where = (float(k - 1) + h) / float(steps);
            }
        }
        // Counted turns, not crossings: where the lip has fallen into the
        // trough the outline lies over itself and is still all water.
        float side = ab.x * ap.y - ab.y * ap.x;
        if (a.y <= p.y && b.y > p.y && side > 0.0) {
            winding++;
        } else if (a.y > p.y && b.y <= p.y && side < 0.0) {
            winding--;
        }
        a = b;
    }
    return float2(winding != 0 ? -sqrt(best) : sqrt(best), where);
}

/** Where the atlas keeps a point of the cross-section: fine near the crest, reaching far out. */
constant float3 kBreakerSize = float3(256.0, 128.0, 64.0);

static inline float3 breakerUvw(float x, float y, float q) {
    // The lip moves fast between 0 and 1.3: most slices lie there.
    float slice = q < 0.0 ? (q + 1.0) * 10.0 : q < 1.3 ? 10.0 + q * (40.0 / 1.3) : 50.0 + (q - 1.3) * (13.0 / 1.7);
    return float3(0.5 + 0.5 * x / (abs(x) + 2.5), (clamp(y, -0.4, 1.5) + 0.4) / 1.9, (clamp(slice, 0.0, 63.0) + 0.5) / kBreakerSize.z);
}

/**
 * Builds the atlas of cross-sections, once. Red: signed distance to a
 * plunging wave, in wave heights. Alpha: the same for a spilling one, whose
 * crest slides down its own face without a lip. Blue and green: how much of
 * the surface there is white water, for the two.
 */
kernel void breakerGen(texture3d<float, access::write> dst [[texture(0)]], uint3 gid [[thread_position_in_grid]]) {
    float3 g = (float3(gid) + 0.5) / kBreakerSize;
    float w = g.x * 2.0 - 1.0;
    float2 p = float2(2.5 * w / (1.0 - abs(w)), g.y * 1.9 - 0.4);
    float slice = float(gid.z);
    float q = slice < 10.0 ? slice / 10.0 - 1.0 : slice < 50.0 ? (slice - 10.0) * (1.3 / 40.0) : 1.3 + (slice - 50.0) * (1.7 / 13.0);
    int key = 0;
    while (key < 9 && q >= kBreakerKeys[key + 1]) {
        key++;
    }
    float f = saturate((q - kBreakerKeys[key]) / (kBreakerKeys[key + 1] - kBreakerKeys[key]));
    float2 plunge[16];
    float2 spill[16];
    for (int i = 0; i < 16; i++) {
        plunge[i] = mix(kPlungeShape[key * 16 + i], kPlungeShape[key * 16 + 16 + i], f);
        spill[i] = mix(kSpillShape[key * 16 + i], kSpillShape[key * 16 + 16 + i], f);
    }
    float2 a = breakerOutline(plunge, p);
    float2 b = breakerOutline(spill, p);
    int at = clamp(int(a.y), 0, 14);
    float along = a.y - float(at);
    float white = mix(mix(kBreakerWhite[key * 16 + at], kBreakerWhite[key * 16 + at + 1], along),
                      mix(kBreakerWhite[key * 16 + 16 + at], kBreakerWhite[key * 16 + 17 + at], along), f);
    // Where the lip has landed it throws the water up again, ahead of it.
    float splash = (q - 0.98) / 0.85;
    if (splash > 0.0 && splash < 1.0) {
        float2 foot = float2(1.25 + 0.2 * splash, -0.15);
        float2 tip = float2(1.4 + 0.75 * splash, 0.62 * sin(M_PI_F * pow(splash, 0.75)) - 0.15);
        float2 ab = tip - foot;
        float h = saturate(dot(p - foot, ab) / max(dot(ab, ab), 1.0e-6));
        float d = length(p - foot - ab * h) - mix(0.34, 0.07, h) * smoothstep(0.0, 0.15, splash) * (1.0 - 0.5 * splash);
        float k = saturate(0.5 + 0.5 * (a.x - d) / 0.2);
        a.x = mix(a.x, d, k) - 0.2 * k * (1.0 - k);
        white = mix(white, 1.0, smoothstep(0.55, 1.0, k));
    }
    // On a spilling wave the roller is white, from the crest to its foot.
    float roller = smoothstep(0.05, 0.6, q) * smoothstep(3.2, 4.2, b.y) * (1.0 - smoothstep(11.0, 12.5, b.y));
    float behind = smoothstep(0.5, 1.6, q) * smoothstep(1.0, 4.0, b.y) * step(b.y, 4.2) * 0.8;
    dst.write(float4(a.x, max(roller, behind), white, b.x), gid);
}

constexpr sampler breakerSampler(coord::normalized, address::clamp_to_edge, filter::linear);

/**
 * What stands at a sea column of a surf set (the surf map, written every
 * frame by surfMap): how far the wave plunges rather than spills, how far
 * ahead of the crest the column is, in wave heights of that wave, the wave's
 * height in blocks and its phase.
 */
static inline float4 surfStateAt(texture2d<float, access::sample> surfTex, float2 xz) {
    return surfTex.sample(swellSampler, xz / 1024.0);
}

/** Share of the surf's height left this far from the camera, where the water map ends. */
static inline float surfNear(constant Uniforms& u, float camDist) {
    return 1.0 - smoothstep(u.waterDistance * 0.92, u.waterDistance * 1.1, camDist);
}

/** How far a breaking wave runs in over the land, blocks. */
constant float kSurfInland = 3.5;

/** Seconds of travel from the shore at a column of the surf map; below zero on land. */
static inline float surfTravel(float4 m) {
    return m.a >= 0.5 ? max(m.g, 0.0) : min(m.g, 0.0) * 0.3;
}

/**
 * The surf over the water map, one cell a block. The swell map holds how many
 * seconds a wave still needs to the shore from every column, so a crest that
 * reaches the shore at time A stands where surfTime + T = A, and every column
 * reads the same set in its own time. Everything about a wave is worked out
 * where its crest is, so its cross-section holds together from the back to
 * the trough: how high it stands (surfShoal), and how long ago it reached the
 * depth it breaks in, found by following its way back out. After that the
 * height, the phase and the kind of breaker are all a pixel has to look up.
 *
 * The second map holds what the surf leaves on the water: foam behind broken
 * crests, churn at the foot of a wall, and the speed of the wave.
 */
kernel void surfMap(
    texture2d<float, access::write> state [[texture(0)]],
    texture2d<float, access::write> left [[texture(1)]],
    texture2d<float, access::sample> swellTex [[texture(13)]],
    constant Uniforms& u [[buffer(0)]],
    constant int2& origin [[buffer(5)]],
    uint2 gid [[thread_position_in_grid]]
) {
    int2 cell = origin + int2(gid);
    uint2 at = uint2(cell & 1023);
    float2 xz = float2(cell) + 0.5;
    float4 m = seaMapAt(swellTex, u, xz);
    float T = surfTravel(m);
    // Land takes part a little way in, so the wave does not bend at the edge.
    bool land = m.a < 0.5;
    if (land && (m.g >= 0.0 || m.g < -kSurfInland || m.b < -8.0)) {
        state.write(float4(0.0, 60.0, 0.0, -1.0), at);
        left.write(float4(0.0), at);
        return;
    }
    if (land) {
        // A rock out in the water is no shore: the wave goes on into it as it
        // stands at the nearest water, or the blend between the cells would
        // leave steps along its walls.
        float best = 1.5;
        float2 to = float2(0.0);
        for (int i = 0; i < 24; i++) {
            const float2 around[8] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}, {1, 1}, {-1, 1}, {1, -1}, {-1, -1}};
            float2 o = around[i % 8] * float(i / 8 + 1);
            float4 mi = seaMapAt(swellTex, u, xz + o);
            if (mi.a >= 0.5 && mi.g > 1.5 && (best == 1.5 || dot(o, o) < best)) {
                best = dot(o, o);
                to = o;
            }
        }
        if (dot(to, to) > 0.0) {
            xz += to;
            m = seaMapAt(swellTex, u, xz);
            T = surfTravel(m);
            land = false;
        }
    }
    SurfSet ss = surfSet(u, T);
    const float Tp = u.surfPeriod;
    const float gamma = u.surfBreak;
    float kf = ss.local / Tp - 0.5;
    if (!ss.on) {
        // Still to come, or long past.
        state.write(float4(0.0, ss.local < 0.0 ? 60.0 : -60.0, 0.0, -1.0), at);
        left.write(float4(0.0), at);
        return;
    }
    float4 near;
    for (int i = 0; i < 4; i++) {
        float4 mi = seaMapAt(swellTex, u, xz + (i < 2 ? float2(1.0 - 2.0 * float(i), 0.0) : float2(0.0, 5.0 - 2.0 * float(i))));
        near[i] = mi.a < 0.5 && T > 1.5 ? T : surfTravel(mi);
    }
    // Where waves that came round a rock on both sides meet, the times jump
    // and no crest runs through.
    float4 jumps = abs(near - T);
    float torn = 1.0 - smoothstep(0.7, 1.3, max(max(jumps.x, jumps.y), max(jumps.z, jumps.w)));
    float2 gradT = float2(near.x - near.y, near.z - near.w) * 0.5;
    float slow = max(length(gradT), 1.0e-4);
    float2 out = gradT / slow;
    float c = clamp(1.0 / slow, 1.0, 14.0);
    float wall = max(m.a - 1.0, 0.0);
    float wallHit = smoothstep(1.2, 2.2, wall);

    float k = clamp(round(kf), 0.0, max(ss.n - 1.0, 0.0));
    float t = (kf - k) * Tp;
    float hb = surfWaveAmp(ss.jm, k, ss.n, ss.setAmp);
    float4 wave = float4(0.0, clamp(-t * c, -60.0, 60.0), 0.0, -1.0);
    if (hb > 0.01 && abs(t) < 0.43 * Tp) {
        // To the crest by secants: the wave runs faster over deeper water, so
        // one step with the speed found here would stop short of it, and the
        // columns ahead would each see another crest.
        float target = T - t;
        float xi = 0.0;
        float at0 = T;
        float speed = c;
        float4 mc = m;
        for (int i = 0; i < 4; i++) {
            float step = clamp((target - at0) * speed, -34.0, 34.0);
            float next = clamp(xi + step, -40.0, 40.0);
            mc = seaMapAt(swellTex, u, xz + out * next);
            // Across a rock the times say nothing: on as before.
            float at1 = mc.a >= 0.5 || next < xi ? surfTravel(mc) : at0 + (next - xi) / speed;
            if (abs(at1 - at0) > 0.02 && abs(next - xi) > 0.05) {
                speed = clamp((next - xi) / (at1 - at0), 0.7, 14.0);
            }
            xi = next;
            at0 = at1;
        }
        float off = abs(surfTravel(mc) - target);
        // Behind a rock the crest does not lie straight out: the wave comes
        // round it, bent. Go by the time and the speed found here.
        float found = 1.0 - smoothstep(0.35, 0.9, off / max(1.0, abs(t) * 0.5));
        if (found < 1.0) {
            xi = mix(clamp(-t * c, -40.0, 40.0), xi, found);
            mc = seaMapAt(swellTex, u, xz + out * xi);
        }
        if (mc.a < 0.5 && !land && T > 1.5) {
            mc = m;
        }
        float2 crest = xz + out * xi;

        // A single block standing up from the floor does not break a wave: the
        // water to both sides counts. The map has already evened out small
        // mounds (WaterMap.sinkMounds).
        const float aside = 3.0;
        float2 beside = float2(-out.y, out.x);
        float4 md = seaMapAt(swellTex, u, crest + beside * aside);
        float4 me = seaMapAt(swellTex, u, crest - beside * aside);
        float depth = mc.a >= 0.5 ? max((mc.b * 2.0 + (md.a < 0.5 ? mc.b : md.b) + (me.a < 0.5 ? mc.b : me.b)) * 0.25, 0.25) : 0.25;
        float open = 1.0 - smoothstep(kSurfReach * 0.6, kSurfReach, target);
        float tall = surfShoal(hb, depth, gamma) * open;
        float limit = gamma * depth;
        float ratio = tall / limit;
        // Back along the crest's way to where it began to break.
        const float stride = 0.42;
        float since = 0.0;
        float lastRatio = ratio;
        float lastT = target;
        float before = limit;
        float bottom = 0.0;
        bool broken = ratio >= 1.0;
        float reformed = -1.0;
        for (int i = 1; i <= 9; i++) {
            float4 mi = seaMapAt(swellTex, u, crest + out * (c * stride * float(i)));
            if (mi.a < 0.5) {
                // Come round a rock: long broken, and what is left is lower.
                since = broken ? max(since, 2.6) : since;
                break;
            }
            // Nor does it feel a single block: the bottom to both sides counts.
            float4 ma = seaMapAt(swellTex, u, crest + out * (c * stride * float(i)) + beside * aside);
            float4 mb = seaMapAt(swellTex, u, crest + out * (c * stride * float(i)) - beside * aside);
            float di = max((mi.b * 2.0 + (ma.a < 0.5 ? mi.b : ma.b) + (mb.a < 0.5 ? mi.b : mb.b)) * 0.25, 0.25);
            float ti = max(mi.g, target);
            float ri = surfShoal(hb, di, gamma) * open / (gamma * di);
            if (i == 2) {
                // The water it stood in a moment ago still holds it up.
                before = max(limit, gamma * di * 0.9);
            }
            if (i == 4) {
                bottom = max(di - depth, 0.0) / (c * stride * 4.0);
            }
            if (broken) {
                if (ri < 1.0) {
                    since = mix(lastT, ti, saturate((lastRatio - 1.0) / max(lastRatio - ri, 1.0e-4))) - target;
                    break;
                }
                since = ti - target;
            } else if (ri >= 1.0 && reformed < 0.0) {
                reformed = ti - target;
            }
            lastRatio = ri;
            lastT = ti;
        }
        // How it breaks follows the surf similarity (Iribarren) number: bottom
        // slope over the root of the wave's steepness. On a flat bottom the
        // crest only spills, on a steeper one the lip plunges over a tube.
        float similarity = bottom / sqrt(max(hb, 0.05) / (1.56 * Tp * Tp));
        float plunge = smoothstep(0.2, 0.55, similarity) * (1.0 - smoothstep(0.5, 1.4, max(mc.a - 1.0, 0.0)));
        // Time the lip takes to be thrown and to fall to the trough.
        float fall = 0.35 + 0.9 * sqrt(2.0 * hb / 9.81);
        // The break never runs even along the crest: it peaks here, lags
        // there, and the tube opens toward the shoulder.
        float2 qn = crest * 0.036;
        float ragged = (noise3(float3(qn, float(ss.jm) * 3.7 + k * 1.3)) - 0.5) * 1.5
                     + (noise3(float3(crest * 0.17, float(ss.jm) + k * 2.3)) - 0.5) * 0.22;
        float s = ratio < 1.0 ? (ratio - 1.0) * 2.4 : since / fall;
        s += ragged * smoothstep(-0.7, 0.1, s) * (1.0 - 0.6 * smoothstep(1.0, 2.0, s));
        float q = s < 1.0 ? s : 1.0 + (s - 1.0) * fall / (0.75 + 0.22 * sqrt(hb));
        float height = min(tall, max(before, limit));
        if (!broken && reformed > 0.0) {
            // It broke on a bar further out and runs on over deeper water.
            float spent = 1.0 - smoothstep(1.0, 3.6, reformed);
            q = max(q, mix(-0.6, 2.6, spent));
            height *= 0.75;
        }
        // At the water line every wave has fallen over: nothing is left to
        // throw another lip onto the sand.
        q = max(q, mix(2.3, -1.0, smoothstep(0.3, 1.5, target)) * (1.0 - wallHit) - wallHit);
        q = clamp(q, -1.0, 3.0);
        // In the lee of a rock little of the wave arrives, neither where the
        // crest has come past it nor on the near side while it goes through.
        float lee = 0.0;
        float closes = 1.0 - smoothstep(8.0, 14.0, abs(xi));
        for (int i = 0; i < 15; i++) {
            // Wide and with soft ends, or the crest would stand up in horns
            // beside the rock.
            float across = float(i / 3 - 2);
            float2 p = out * (1.5 + 3.0 * float(i % 3)) + beside * (across * 2.2);
            float weight = (1.0 - abs(across) * 0.3) / 9.6;
            lee += (1.0 - smoothstep(0.3, 0.7, seaMapAt(swellTex, u, crest + p).a)) * weight * 0.7;
            lee += (1.0 - smoothstep(0.3, 0.7, seaMapAt(swellTex, u, xz + p).a)) * weight * closes;
        }
        lee = land ? 0.0 : lee;
        height *= 1.0 - 0.85 * smoothstep(0.0, 0.75, lee);
        // Long and low out at sea, as steep as it is tall where it breaks.
        float stretch = mix(1.0, clamp(c * Tp / (9.0 * max(height, 0.3)), 1.0, 5.0), smoothstep(0.0, 1.0, -q));
        float x = xi / max(height * stretch, 0.15);
        // On a beach the bore runs out into the swash over its last second.
        // A wall takes it at full height.
        float reach = mix(smoothstep(-0.35, 0.9, target), 1.0, wallHit);
        float apart = 1.0 - smoothstep(0.30, 0.42, abs(t) / Tp);
        // Over the land it thins out.
        float inland = land ? smoothstep(-kSurfInland + 0.6, -0.4, m.g) : 1.0;
        wave = float4(plunge, clamp(x, -60.0, 60.0), height * reach * apart * mix(0.6, 1.0, found) * inland * torn, q);
    }
    state.write(wave, at);

    // Foam on the water behind this crest and behind the one before it, where
    // they had broken by the time they came past.
    float depthHere = land ? 0.25 : max(m.b, 0.25);
    float foam = 0.0;
    float churn = 0.0;
    float kPrev = floor(kf);
    for (int i = 0; i < 2; i++) {
        float kk = kPrev - float(i);
        if (kk < 0.0 || kk > ss.n - 0.5) {
            continue;
        }
        float ago = (kf - kk) * Tp;
        float amp = surfWaveAmp(ss.jm, kk, ss.n, ss.setAmp);
        float over = surfShoal(amp, depthHere, gamma) / (gamma * depthHere);
        foam = max(foam, smoothstep(1.0, 1.5, over) * exp(-ago / 3.6));
        churn = max(churn, wallHit * saturate(amp) * exp(-ago / 1.6));
    }
    left.write(float4(foam, churn, c, wallHit), at);
}

/** One lookup in the breaker's cross-section: the distance to the water in blocks and how white it is. */
struct Breaker {
    float d;
    float white;
};

/**
 * How far the trough of a wave is pressed together, 1 for not at all: over
 * shallow ground it cannot fall as deep as the wave is tall, or it would lay
 * the floor bare. depth is that of the water at rest, blocks.
 */
static inline float breakerSqueeze(float height, float depth) {
    return clamp(1.7 * depth / height, 0.05, 1.0);
}

/**
 * y is the height over the sea without the surf, wave the state from
 * surfStateAt with a height above 0, squeeze from breakerSqueeze.
 */
static inline Breaker breakerAt(texture3d<float, access::sample> atlas, float4 wave, float y, float squeeze) {
    Breaker b;
    float ym = y / (y < 0.0 ? wave.z * squeeze : wave.z);
    float4 a = atlas.sample(breakerSampler, breakerUvw(wave.y, ym, wave.w), level(0.0));
    float past = max(ym - 1.5, 0.0) + max(-0.4 - ym, 0.0) * -1.0;
    b.d = (mix(a.a, a.r, wave.x) + past) * wave.z;
    b.white = mix(a.g, a.b, wave.x) * saturate(wave.z * 2.5);
    return b;
}

/** Lowest wave worth its own shape, blocks. */
constant float kSurfLeast = 0.04;

/** Cells of noise along one side of the lump volume, after which it repeats. */
constant int kLumpCells = 16;
constexpr sampler lumpSampler(coord::normalized, address::repeat, filter::linear);

/**
 * Builds the noise the white water is made of, once: noise3 on a lattice that
 * wraps around, eight texels a cell. The surf reads a dozen of these for every
 * pixel and every step of a ray near the foam, and one filtered read costs a
 * small part of the eight hashes behind it.
 */
kernel void lumpGen(texture3d<float, access::write> dst [[texture(0)]], uint3 gid [[thread_position_in_grid]]) {
    float3 p = (float3(gid) + 0.5) * (float(kLumpCells) / float(dst.get_width()));
    float3 cell = floor(p);
    float3 f = p - cell;
    f = f * f * (3.0 - 2.0 * f);
    float sum = 0.0;
    for (int i = 0; i < 8; i++) {
        int3 o = int3(i & 1, (i >> 1) & 1, i >> 2);
        float3 w = select(1.0 - f, f, o == 1);
        sum += w.x * w.y * w.z * hash13(float3((int3(cell) + o) % kLumpCells));
    }
    dst.write(float4(sum), gid);
}

/** noise3 from the volume, 0..1. */
static inline float lumpNoise(texture3d<float, access::sample> noiseTex, float3 p) {
    return noiseTex.sample(lumpSampler, p / float(kLumpCells), level(0.0)).r;
}

/** Noise folded into round heads with creases between them, 0..1. */
static inline float foldNoise(texture3d<float, access::sample> noiseTex, float3 p) {
    return 1.0 - abs(2.0 * lumpNoise(noiseTex, p) - 1.0);
}

/**
 * Lumps of tumbling white water, how far they stand out from the breaker,
 * blocks. While the lip falls it is a curtain drawn out downward; once it has
 * landed the roller tumbles in round heads. Where the splash ahead of the
 * wave flies up, noise tears it into tongues. `fine` adds what is too small to
 * change where a ray lands but catches the light.
 */
static inline float breakerLumps(texture3d<float, access::sample> noiseTex, constant Uniforms& u, float3 p, float white, float4 wave, bool fine) {
    float height = min(wave.z, 5.0);
    // One size for the whole surf: a scale that followed the height along the
    // crest would drag the pattern sideways.
    float size = 1.1 / sqrt(max(u.surfHeight, 1.0));
    float3 q = float3(p.x, p.y * 1.2 - u.surfTime * 0.9, p.z) * size;
    // Turned out of the lattice of the noise, which would show on a face.
    q = float3(0.8 * q.x + 0.6 * q.z, 0.8 * q.y - 0.36 * q.x + 0.48 * q.z, 0.6 * q.y + 0.48 * q.x - 0.64 * q.z);
    float round = smoothstep(1.05, 1.7, wave.w);
    float sum = foldNoise(noiseTex, q) * 0.62 - 0.55;
    if (round > 0.0) {
        float heads = foldNoise(noiseTex, q * 2.3 + 5.0) * 0.38;
        heads += fine ? 0.16 * (foldNoise(noiseTex, q * 5.3 + 11.0) - 0.5) + 0.08 * (foldNoise(noiseTex, q * 11.7 + 3.0) - 0.5) : 0.0;
        sum += heads * round;
    }
    if (round < 1.0) {
        float3 f = float3(0.8 * p.x + 0.6 * p.z, p.y * 0.22 + u.surfTime * 1.1, 0.8 * p.z - 0.6 * p.x) * (size * 3.0);
        float curtain = foldNoise(noiseTex, f) * 0.38;
        curtain += fine ? 0.14 * (foldNoise(noiseTex, f * 2.7 + 4.0) - 0.5) + 0.06 * (foldNoise(noiseTex, f * float3(6.1, 9.0, 6.1) + 9.0) - 0.5) : 0.0;
        sum += curtain * (1.0 - round);
    }
    // The falling curtain is thin: noise only adds to it.
    float lumps = white * (sum + 0.30 * (1.0 - round)) * height * mix(0.13, 0.20, round);
    float splash = smoothstep(0.9, 1.4, wave.y) * smoothstep(0.95, 1.1, wave.w) * (1.0 - smoothstep(1.7, 1.95, wave.w)) * wave.x;
    if (splash > 0.01) {
        float high = saturate((p.y - u.seaY) / max(height, 0.5));
        float gaps = smoothstep(0.30, 0.70, lumpNoise(noiseTex, float3(p.x * 0.55, p.y * 0.3 - u.surfTime * 1.5, p.z * 0.55)))
                   + 0.6 * smoothstep(0.35, 0.75, lumpNoise(noiseTex, float3(p.x * 1.7, p.y * 0.8 - u.surfTime * 3.0, p.z * 1.7)));
        lumps -= splash * height * (0.02 + 0.55 * high) * gaps;
    }
    return lumps;
}

/**
 * The swash on a beach: after a broken wave reaches the water line, a thin
 * sheet of water runs up the sand, slows, stops and slides back, with foam
 * along its front. The run-up height follows the bore at the water line;
 * the sand it covered stays dark and wet for a while. `height` is how far
 * the surface stands over the sea, `dist` the blocks inland.
 */
struct Swash {
    float cover;   // water sheet over the sand, 0..1
    float wet;     // wet sand behind a receded sheet, 0..1
    float foam;    // foam on the sheet, mostly at its front
};

static inline Swash swashAt(texture2d<float, access::sample> swellTex, constant Uniforms& u, float3 world) {
    Swash r;
    r.cover = 0.0;
    r.wet = 0.0;
    r.foam = 0.0;
    if (!surfOn(u) || !waterMapReady(u) || any(abs(world.xz - float2(u.waterMapCenter)) > float2(500.0))) {
        return r;
    }
    float4 m = swellTex.sample(swellSampler, world.xz / 1024.0);
    // Land near the sea only: the map holds minus the blocks inland there.
    // Blue below -8 marks land that only a lake or a closed bay reaches.
    // The last half block before the water blends with the sea beside it.
    if (m.a > 0.6 || (m.g >= 0.0 && m.a < 0.05) || m.b < -8.0) {
        return r;
    }
    float dist = max(-m.g, 0.0);
    float height = world.y - u.seaY;
    if (dist > kLandReach - 1.0 || height > 3.0 || height < -0.6) {
        return r;
    }
    SurfSet ss = surfSet(u, 0.0);
    if (!ss.on) {
        return r;
    }
    const float Tp = u.surfPeriod;
    float kLast = clamp(floor(ss.local / Tp - 0.5), -1.0, ss.n - 1.0);
    for (int i = 0; i < 2; i++) {
        float k = kLast - float(i);
        if (k < 0.0) {
            break;
        }
        float tau = ss.local - (k + 0.5) * Tp;
        float amp = surfWaveAmp(ss.jm, k, ss.n, ss.setAmp);
        // The bore at the water line (depth about a block); the bigger the
        // breaker, the more water it still carries there.
        float bore = min(0.35 * amp + 0.1, 1.4);
        float rise = 0.9 * bore + 0.12;
        float reach = min(kLandReach - 2.0, 1.5 + 6.0 * bore);
        float dur = 2.2 + 0.45 * reach;
        float x = tau / dur;
        // How far the sheet gets here: the height it can climb and the
        // distance it can run, whichever stops it first.
        bool reached = dist < reach && height < rise;
        if (x > 0.0 && x < 1.0) {
            float s = sin(M_PI_F * x);
            float front = reach * s;
            float lift = rise * s;
            float inside = saturate((front - dist) * 3.0) * saturate((lift - height) * 10.0);
            // Thin toward its front, thicker near the water line.
            r.cover = max(r.cover, inside * (0.55 + 0.45 * saturate(1.0 - dist / max(front, 0.1))));
            float band = exp(-max(front - dist, 0.0) * (x < 0.5 ? 2.2 : 1.2));
            r.foam = max(r.foam, inside * max(band * (x < 0.5 ? 1.0 : 0.6), 0.45) * saturate(bore * 3.0));
        }
        if (reached && x > 0.0) {
            // The front passes back over this spot at x = 1 - asin(d / reach) / pi.
            float back = dur * (1.0 - asin(saturate(dist / reach)) / M_PI_F);
            float dry = tau < back ? 1.0 : exp(-(tau - back) / 10.0);
            r.wet = max(r.wet, dry);
        }
    }
    float fade = 1.0 - smoothstep(ss.n * Tp + 6.0, ss.n * Tp + 15.0, ss.local);
    r.cover *= fade;
    r.wet *= fade;
    r.foam *= fade;
    return r;
}

/**
 * Spray where a wave slams into a wall, a cliff or anything standing in the
 * sea: a sheet thrown up the face and out, torn into clumps, falling back.
 * Returns the density (per block) at a point in the air.
 */
static inline float sprayAt(texture2d<float, access::sample> swellTex, constant Uniforms& u, float3 p) {
    float4 m = swellTex.sample(swellSampler, p.xz / 1024.0);
    float wall = m.a - 1.0;
    if (wall < 1.2) {
        return 0.0;
    }
    float T = max(m.g, 0.0);
    float depth = max(m.b, 0.2);
    SurfSet ss = surfSet(u, T);
    if (!ss.on) {
        return 0.0;
    }
    const float Tp = u.surfPeriod;
    float kf = ss.local / Tp - 0.5;
    float kPrev = clamp(floor(kf), 0.0, ss.n - 1.0);
    // Seconds since that crest passed here, a moment before it hits the wall.
    float tau = (kf - kPrev) * Tp - 0.1;
    if (tau < 0.0 || tau > 4.0) {
        return 0.0;
    }
    // Only the side the waves run against: the wall must lie ahead of the
    // wave, where the wall value (falling off away from it) grows.
    float gx = swellTex.sample(swellSampler, (p.xz + float2(0.7, 0.0)) / 1024.0).g
             - swellTex.sample(swellSampler, (p.xz - float2(0.7, 0.0)) / 1024.0).g;
    float gz = swellTex.sample(swellSampler, (p.xz + float2(0.0, 0.7)) / 1024.0).g
             - swellTex.sample(swellSampler, (p.xz - float2(0.0, 0.7)) / 1024.0).g;
    float2 dir = length(float2(gx, gz)) > 1.0e-5 ? -normalize(float2(gx, gz)) : float2(0.0);
    float ahead = swellTex.sample(swellSampler, (p.xz + dir * 1.0) / 1024.0).a;
    float facing = saturate((ahead - m.a) * 1.5 + 0.15);
    if (facing < 0.01) {
        return 0.0;
    }
    float hk = min(surfShoal(surfWaveAmp(ss.jm, kPrev, ss.n, ss.setAmp), depth, u.surfBreak), u.surfBreak * depth);
    float hit = smoothstep(1.2, 2.2, wall);
    // Thrown up by the impact, well over a low wall, then falling back
    // under gravity.
    // Ragged along the wall: jets where the crest hit square, gaps between.
    float jets = noise3(float3(p.xz * 0.55, float(ss.jm) * 2.3 + kPrev)) * 0.65 + noise3(float3(p.xz * 1.7, kPrev * 3.1)) * 0.35;
    float peak = min(wall + 1.0 + 1.2 * hk, 0.8 + 3.2 * hk) * hit * smoothstep(0.12, 0.75, jets);
    float top = peak * (1.0 - exp(-tau / 0.22)) - 0.5 * 9.81 * 0.3 * max(tau - 0.7, 0.0) * max(tau - 0.7, 0.0);
    float y = p.y - u.seaY;
    if (top <= 0.05 || y < -0.1 || y > top) {
        return 0.0;
    }
    // Close to the face first, then blown out from it. The wall value falls
    // by a quarter of the wall's height per block (WaterMap.wallHeight), so
    // its growth toward the wall gives the distance to it.
    float slope = max(ahead - m.a, 0.05);
    float d = max(5.0 - wall / slope, 0.5);
    float near = 1.0 - smoothstep(1.0 + 1.5 * tau, 2.2 + 2.5 * tau, d);
    float body = smoothstep(0.0, 0.25 * top + 0.05, top - y) * mix(0.6, 1.0, saturate(1.0 - y / top));
    float fadeT = exp(-tau / 1.1);
    float clump = noise3(float3(p.x * 1.1, p.y * 0.6 - tau * 2.5, p.z * 1.1) + u.surfTime * 0.3);
    float fine = noise3(float3(p.x * 3.7, p.y * 2.1 - tau * 5.0, p.z * 3.7));
    // A sheet at first, torn into clots and drops on the way up.
    float torn = saturate(tau * 0.9 + 0.5 * y / top);
    float n = smoothstep(0.20 + 0.22 * torn, 0.75, clump * 0.6 + fine * 0.4);
    return 7.0 * facing * hit * near * body * fadeT * n * saturate(hk * 2.0);
}

/**
 * The spray along a view ray, marched through the few blocks over the sea
 * where it can be. Returns how much light it scatters toward the eye (x, to
 * be multiplied by the light on it) and what it lets through (y). Runs at
 * quarter resolution in rayPass; composite lights and blends it.
 */
static inline float2 sprayVolume(texture2d<float, access::sample> swellTex, constant Uniforms& u,
                                 float3 ro, float3 rd, float tEnd, float jitter) {
    float2 r = float2(0.0, 1.0);
    if (!surfOn(u) || !waterMapReady(u) || underwater(u)) {
        return r;
    }
    float y0 = u.seaY - 0.1;
    float y1 = u.seaY + max(9.0, 1.0 + 3.5 * u.surfHeight);
    float t0 = 0.0;
    float t1 = min(tEnd, 60.0);
    if (abs(rd.y) > 1.0e-5) {
        float ta = (y0 - ro.y) / rd.y;
        float tb = (y1 - ro.y) / rd.y;
        t0 = max(t0, min(ta, tb));
        t1 = min(t1, max(ta, tb));
    } else if (ro.y < y0 || ro.y > y1) {
        return r;
    }
    if (t1 <= t0) {
        return r;
    }
    // Spray only stands next to walls. Probe the ray every block and a half
    // for a wall in the surf map, and march finely only through those bits.
    const float coarse = 2.5;
    float across = max(length(rd.xz), 0.05);
    for (int i = 0; i < 24; i++) {
        float tc = t0 + float(i) * coarse;
        if (tc >= t1) {
            break;
        }
        float3 pc = ro + rd * (tc + coarse * 0.5);
        float4 m = swellTex.sample(swellSampler, pc.xz / 1024.0);
        if (m.a - 1.0 < 0.9) {
            // Over land: whole probes at a time to the edge of the sea.
            i += int(max(-m.g * 0.9 - coarse, 0.0) / (coarse * across));
            continue;
        }
        const int fine = 6;
        float dt = coarse / float(fine);
        for (int k = 0; k < fine; k++) {
            float d = sprayAt(swellTex, u, ro + rd * (tc + (float(k) + jitter) * dt));
            if (d > 0.0) {
                float a = 1.0 - exp(-d * dt);
                r.x += r.y * a;
                r.y *= 1.0 - a;
            }
        }
        if (r.y < 0.03) {
            break;
        }
    }
    return r;
}

/**
 * Deep-water height of the biggest set anywhere on the surf map right now.
 * The map spans less time than lies between two sets, so the columns at its
 * two ends name every set that can stand on it.
 */
static inline float surfTopAmp(constant Uniforms& u) {
    if (!surfOn(u)) {
        return 0.0;
    }
    if (u.surfTrigger >= 0.0) {
        return u.surfHeight;
    }
    return max(surfSet(u, 0.0).setAmp, surfSet(u, kSurfReach).setAmp);
}

/**
 * The most a set of this height can raise the sea over a column: the breaker
 * limit of its depth, and where waves break room for the splash and the lumps
 * of white water. Further out nothing stands over the smooth crest.
 */
static inline float surfTopAt(constant Uniforms& u, float amp, float4 m) {
    float depth = max(m.b, 0.25);
    float limit = u.surfBreak * depth;
    float hk = surfShoal(amp, depth, u.surfBreak) * (1.0 - smoothstep(kSurfReach * 0.6, kSurfReach, m.g));
    // A breaking wave still stands on the deeper water it comes from, and its
    // lip hangs over the shallower water ahead: allow for some way of it.
    bool breaks = limit < amp * 1.6;
    return breaks ? min(hk, limit + 0.25 * amp) * 1.08 : min(hk, amp * 1.1);
}

/** Whether the surf may stand over a column of the swell map: the sea and the first blocks of the shore. */
static inline bool surfColumn(constant Uniforms& u, float4 m) {
    return surfOn(u) && (m.a >= 0.5 || (m.g < 0.0 && m.g > -kSurfInland && m.b > -8.0));
}

/**
 * How far a point is from the raised sea, in blocks, negative in the water,
 * and in `reach` how far a ray may go from there without going through: the
 * swell is a height field, the surf a cross-section with a lip and a tube.
 */
static inline float seaGapAt(
    texture2d_array<float, access::sample> heightTex,
    texture2d<float, access::sample> surfTex,
    texture3d<float, access::sample> atlas,
    texture3d<float, access::sample> noiseTex,
    constant Uniforms& u,
    float3 p,
    float4 m,
    float down,
    float footprint,
    float camDist,
    float fadeFrom,
    float fadeTo,
    thread float& reach
) {
    float y = p.y - u.seaY;
    if (m.r >= 0.004 && u.oceanHeight > 0.01) {
        y -= seaSwellHeight(heightTex, p.xz, footprint) * m.r * (1.0 - smoothstep(fadeFrom, fadeTo, camDist));
    }
    if (surfColumn(u, m)) {
        float4 wave = surfStateAt(surfTex, p.xz);
        // Surf crests are long; they fade out only near the far water edge.
        wave.z *= surfNear(u, camDist);
        if (wave.z > kSurfLeast) {
            float squeeze = breakerSqueeze(wave.z, m.b);
            Breaker b = breakerAt(atlas, wave, y, squeeze);
            if (b.white > 0.03) {
                // Further off than the lumps can stand out, their bound will do.
                float most = 0.1 * b.white * min(wave.z, 5.0);
                b.d -= b.d > most + 0.25 ? most : breakerLumps(noiseTex, u, p, b.white, wave, false);
            }
            // Over the land there is only the wave, no sea under it.
            b.d = m.a >= 0.5 ? b.d : max(b.d, 0.03 - y);
            reach = abs(b.d) * (y < 0.3 ? 0.72 * max(squeeze, 0.3) : 0.72);
            return b.d;
        }
    }
    if (m.r < 0.004 && m.a < 0.5) {
        reach = 0.6 / (down + 0.5);
        return 0.6;
    }
    reach = abs(y) / (down + 0.5);
    return y;
}

/** What marchSea returns for a ray that came all the way without meeting the sea. */
constant float kSeaPassed = -2.0;

/**
 * The first point where a view ray meets the raised sea: relaxed sphere
 * tracing through the slab the swell can reach, stepping by the gap to the
 * surface over a bound on its slope, then a secant refine. Columns off the
 * sea have no surface, so a ray passes over the land behind the beach. The
 * far water fades back to the flat plane, where the swell would only alias.
 *
 * With a surf set coming in the slab is several blocks high, and a camera on
 * the shore stands inside it: every ray of the frame is marched. So the wave
 * itself, by far the most expensive part, is only worked out where the ray is
 * below the most a wave can reach over this column's depth, land is crossed
 * by the map's distance to the sea, and `from` skips the part seaBeam already
 * found empty for the whole tile.
 */
static inline float marchSea(
    texture2d_array<float, access::sample> heightTex,
    texture2d<float, access::sample> swellTex,
    texture2d<float, access::sample> surfTex,
    texture3d<float, access::sample> atlas,
    texture3d<float, access::sample> noiseTex,
    constant Uniforms& u,
    float3 ro,
    float3 rd,
    float tMax,
    float pixAngle,
    float from
) {
    if (from >= tMax) {
        return -1.0;
    }
    float swellMax = swellTop(u);
    float amp = surfTopAmp(u);
    float hmax = swellMax + amp * 1.2;
    float yTop = u.seaY + hmax;
    float yBot = u.seaY - hmax;
    float t0 = 0.0;
    float t1 = tMax;
    if (abs(rd.y) < 1.0e-5) {
        if (ro.y > yTop || ro.y < yBot) {
            return -1.0;
        }
    } else {
        float ta = (yTop - ro.y) / rd.y;
        float tb = (yBot - ro.y) / rd.y;
        t0 = max(min(ta, tb), 0.0);
        t1 = min(t1, max(ta, tb));
    }
    if (t0 >= t1) {
        return -1.0;
    }
    float fadeFrom = u.waterDistance * 0.55;
    float fadeTo = u.waterDistance * 0.92;
    float across = max(length(rd.xz), 0.05);
    float inland = surfOn(u) ? kSurfInland : 0.0;
    float t = max(t0, from);
    if (t >= t1) {
        return -1.0;
    }
    float prevT = t;
    float prevGap = 1.0;
    bool first = true;
    for (int i = 0; i < 96; i++) {
        float3 p = ro + rd * t;
        float4 m = seaMapAt(swellTex, u, p.xz);
        float gap;
        float bound = 0.5;
        float reach = 6.0;
        bool breaks = surfColumn(u, m);
        if (m.r < 0.004 && m.a < 0.5 && !breaks) {
            // Over land (or off the map): straight on to half a block short
            // of the sea or its surf. The map's distance reads up to a tenth
            // too long.
            gap = 0.6;
            reach = max(gap / (abs(rd.y) + bound), min(max(-m.g * 0.9 - 0.7 - inland, 0.0) / across, 64.0));
        } else {
            // The most the water can stand here: a wave over depth h breaks
            // at surfBreak h, and shoals to no more than surfShoal lets it.
            float top = m.r >= 0.004 ? swellMax : 0.0;
            if (amp > 0.0 && breaks) {
                top += surfTopAt(u, amp, m) + 0.2;
                bound = 1.2;
            }
            // Close to that limit the wave itself, mostly far below it, lets
            // the ray go on faster than creeping up to the limit would.
            gap = p.y - u.seaY - top;
            reach = gap / (abs(rd.y) + bound);
            if (gap < 1.0 + t * 0.01) {
                gap = seaGapAt(heightTex, surfTex, atlas, noiseTex, u, p, m, abs(rd.y), t * pixAngle, length(p.xz - ro.xz), fadeFrom, fadeTo, reach);
            }
            reach = clamp(reach, 0.03 + t * 0.003, 6.0);
        }
        if (gap < 0.0) {
            if (first) {
                if (t > t0) {
                    // The tile's beam stepped over a thin crest: this ray
                    // looks for itself.
                    t = t0;
                    prevT = t0;
                    continue;
                }
                // The eye itself is under a crest: leave the sea flat.
                return -1.0;
            }
            float a = prevT;
            float b = t;
            float ga = prevGap;
            float gb = gap;
            int kept = 0;
            for (int k = 0; k < 10; k++) {
                // Six steps land on any smooth surface. Where it is torn (the
                // end of a wave, a wall) only halving closes in on it.
                if (k >= 6 && b - a < 0.02 + a * 0.002) {
                    break;
                }
                float mid = k < 6 ? a + (b - a) * ga / max(ga - gb, 1.0e-4) : 0.5 * (a + b);
                float3 q = ro + rd * mid;
                float4 qm = seaMapAt(swellTex, u, q.xz);
                float gm = 0.6;
                if (qm.r >= 0.004 || qm.a >= 0.5 || surfColumn(u, qm)) {
                    float unused;
                    gm = seaGapAt(heightTex, surfTex, atlas, noiseTex, u, q, qm, abs(rd.y), mid * pixAngle, length(q.xz - ro.xz), fadeFrom, fadeTo, unused);
                }
                // Closer to the surface than a pixel can show.
                if (abs(gm) < 0.001 + mid * pixAngle * 0.12) {
                    return mid;
                }
                // An end that stays twice counts half, or the false position
                // would creep up from the other side only.
                if (gm < 0.0) {
                    b = mid;
                    gb = gm;
                    ga *= kept == 1 ? 0.5 : 1.0;
                    kept = 1;
                } else {
                    a = mid;
                    ga = gm;
                    gb *= kept == 2 ? 0.5 : 1.0;
                    kept = 2;
                }
            }
            return a + (b - a) * ga / max(ga - gb, 1.0e-4);
        }
        if (t >= t1) {
            break;
        }
        first = false;
        prevT = t;
        prevGap = gap;
        // A ray that has been creeping along a face for long may be bolder.
        t = min(t + reach * (1.0 + 0.03 * float(max(i - 30, 0))), t1);
    }
    if (t >= t1) {
        return t1 >= tMax && !first ? kSeaPassed : -1.0;
    }
    // Out of steps while creeping along the water: close enough.
    return prevGap < 0.15 + t * 0.012 ? t : -1.0;
}

/** Pixels of the light pass along one side of a seaBeam tile. */
constant uint kBeamTile = 8u;
/** What seaBeam writes where no ray of the tile can meet the sea. */
constant float kBeamNone = 1.0e6;

/**
 * How far every ray of a tile can go before one of them may meet the raised
 * sea: marchSea for the tile's middle ray, keeping clear of the water by the
 * width of the cone around all of them. One of these saves its 64 pixels most
 * of their steps, and in a street by the sea the whole march.
 */
kernel void seaBeam(
    texture2d<float, access::write> dst [[texture(0)]],
    texture2d_array<float, access::sample> oceanHeightTex [[texture(12)]],
    texture2d<float, access::sample> swellTex [[texture(13)]],
    texture3d<float, access::sample> breakerTex [[texture(19)]],
    texture3d<float, access::sample> lumpTex [[texture(22)]],
    texture2d<float, access::sample> surfTex [[texture(20)]],
    constant Uniforms& u [[buffer(0)]],
    constant float2& litSize [[buffer(5)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    float4x4 invProj = invMatrix(u);
    float4x4 toWorld = viewInv(u);
    float3 ro = float3(u.camPos);
    float2 mid = (float2(gid) + 0.5) * float(kBeamTile);
    float3 rd = normalize((toWorld * float4(normalize(viewPos(mid / litSize, 0.5, invProj)), 0.0)).xyz);
    // Half a tile and half a pixel more: the pass behind falling water has
    // its own, coarser grid.
    float spread = 0.0;
    for (int k = 0; k < 4; k++) {
        float2 o = float2(k & 1 ? 1.0 : -1.0, k & 2 ? 1.0 : -1.0) * (0.5 * float(kBeamTile) + 0.5);
        float3 corner = normalize((toWorld * float4(normalize(viewPos((mid + o) / litSize, 0.5, invProj)), 0.0)).xyz);
        spread = max(spread, length(corner - rd));
    }
    float swellMax = swellTop(u);
    float amp = surfTopAmp(u);
    float hmax = swellMax + amp * 1.2;
    float yTop = u.seaY + hmax;
    float yBot = u.seaY - hmax;
    // The steepest and the shallowest ray of the tile bound the slab.
    float low = rd.y - spread;
    float high = rd.y + spread;
    float t = 0.0;
    float t1 = u.waterDistance * 1.5;
    if (ro.y > yTop) {
        if (low > -1.0e-5) {
            dst.write(float4(kBeamNone), gid);
            return;
        }
        t = (yTop - ro.y) / low;
    } else if (ro.y < yBot) {
        dst.write(float4(0.0), gid);
        return;
    } else if (low > 1.0e-5) {
        t1 = min(t1, (yTop - ro.y) / low);
    }
    if (high < -1.0e-5) {
        t1 = min(t1, (yBot - ro.y) / high);
    }
    float fadeFrom = u.waterDistance * 0.55;
    float fadeTo = u.waterDistance * 0.92;
    float pixAngle = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
    float across = max(length(rd.xz), 0.05);
    float clear = t;
    float inland = surfOn(u) ? kSurfInland : 0.0;
    for (int i = 0; i < 96; i++) {
        if (t >= t1) {
            clear = kBeamNone;
            break;
        }
        float3 p = ro + rd * t;
        float4 m = seaMapAt(swellTex, u, p.xz);
        float r = t * spread;
        float gap;
        float bound = 0.5;
        float reach;
        bool breaks = surfColumn(u, m);
        if (m.r < 0.004 && m.a < 0.5 && !breaks) {
            gap = 0.6;
            reach = max(gap / (abs(rd.y) + bound), min(max(-m.g * 0.9 - 0.7 - inland - r, 0.0) / (across + spread), 64.0));
        } else {
            float top = m.r >= 0.004 ? swellMax : 0.0;
            if (amp > 0.0 && breaks) {
                top += surfTopAt(u, amp, m) + 0.2;
                bound = 1.2;
            }
            // Close to that limit the wave itself, mostly far below it, lets
            // the ray go on faster than creeping up to the limit would.
            gap = p.y - u.seaY - top - r * (1.0 + bound);
            reach = gap / (abs(rd.y) + spread + bound);
            if (gap < 1.0 + t * 0.01) {
                gap = seaGapAt(oceanHeightTex, surfTex, breakerTex, lumpTex, u, p, m, abs(rd.y) + spread, t * pixAngle, length(p.xz - ro.xz),
                               fadeFrom, fadeTo, reach) - r * 1.8 - 0.04;
                reach = min(reach, max(gap, 0.0)) * 0.9;
            }
            reach = min(reach, 6.0);
        }
        if (gap < 0.0) {
            break;
        }
        clear = t;
        if (reach < 0.03 + t * 0.002) {
            break;
        }
        t += reach;
    }
    dst.write(float4(clear), gid);
}

/**
 * Whether a drawn point lies on the flat sea vanilla draws. depth is the one
 * of the frame there: the sand along the shore lies as high as the water, but
 * is already drawn before it.
 */
static inline bool isRasterSea(texture2d<float, access::sample> swellTex, texture2d<float, access::sample> opaqueDepthTex,
                               constant Uniforms& u, float2 uv, float depth, float3 world) {
    if (abs(world.y - u.seaY) >= 0.35) {
        return false;
    }
    if (opaqueReady(u) && unpackDepth(opaqueDepthTex.sample(depthSampler, uv)) <= depth) {
        return false;
    }
    float4 m = seaMapAt(swellTex, u, world.xz);
    return m.r > 0.004 || (surfOn(u) && m.a > 0.5);
}

/**
 * Where a pixel shows the sea, -1 for nowhere. A ray through flat water that
 * reached the floor without meeting the raised surface looks into a trough
 * that lays the floor bare: the last film of water lies on it.
 */
static inline float seaOrFloor(constant Uniforms& u, float t, float reach, bool rasterSea) {
    return t == kSeaPassed && rasterSea && reach < u.waterDistance * 0.5 ? reach - 0.01 : t;
}

/** How far to look for the raised sea along a ray that meets the drawn world at rasterT. */
static inline float seaRayEnd(texture2d<float, access::sample> opaqueDepthTex, constant Uniforms& u, float4x4 invProj,
                              float2 uv, float rasterT, bool rasterSea) {
    float far = u.waterDistance * 1.5;
    if (rasterSea && opaqueReady(u)) {
        // Past the flat surface the ray may still reach a trough, down to
        // the floor under the water.
        float od = unpackDepth(opaqueDepthTex.sample(depthSampler, uv));
        return od > kOpenSky ? far : max(length(viewPos(uv, od, invProj)), rasterT);
    }
    return min(rasterT, far);
}

/**
 * Distance at which each pixel's ray meets the raised sea, -1 where it does
 * not. A pass of its own because the march is a lot of code that most pixels
 * never run: inside lightScene it cost every pixel of the frame more than a
 * millisecond in registers, wave or no wave.
 */
kernel void seaTrace(
    texture2d<float, access::write> dst [[texture(0)]],
    texture2d<float, access::read> beamTex [[texture(1)]],
    texture2d<float, access::sample> depthTex [[texture(2)]],
    texture2d<uint, access::read> waterMap [[texture(9)]],
    texture2d<float, access::sample> opaqueDepthTex [[texture(11)]],
    texture2d_array<float, access::sample> oceanHeightTex [[texture(12)]],
    texture2d<float, access::sample> swellTex [[texture(13)]],
    texture3d<float, access::sample> breakerTex [[texture(19)]],
    texture3d<float, access::sample> lumpTex [[texture(22)]],
    texture2d<float, access::sample> surfTex [[texture(20)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    float from = beamTex.read(gid / kBeamTile).r;
    float far = u.waterDistance * 1.5;
    if (from >= far) {
        dst.write(float4(-1.0), gid);
        return;
    }
    float2 uv = (float2(gid) + 0.5) / float2(dst.get_width(), dst.get_height());
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    float4x4 invProj = invMatrix(u);
    float4x4 toWorld = viewInv(u);
    float3 pos = viewPos(uv, depth, invProj);
    float rasterT = 1.0e6;
    bool rasterSea = false;
    if (depth <= kOpenSky) {
        rasterT = length(pos);
        float3 world = (toWorld * float4(pos, 1.0)).xyz;
        rasterSea = isRasterSea(swellTex, opaqueDepthTex, u, uv, depth, world);
        if (rasterSea) {
            // Not the lowest band of a waterfall's side; see lightScene.
            float3 n = reconstructNormal(depthTex, uv, depth, pos, invProj, float2(u.invSize));
            float3 worldNormal = normalize((toWorld * float4(n, 0.0)).xyz);
            if (abs(worldNormal.y) < 0.5) {
                WaterColumn b = waterColumnAt(waterMap, u, world.xz - worldNormal.xz * 0.3);
                rasterSea = !(b.valid && b.falling);
            }
        }
    }
    float reach = seaRayEnd(opaqueDepthTex, u, invProj, uv, rasterT, rasterSea);
    if (from >= reach) {
        dst.write(float4(seaOrFloor(u, kSeaPassed, reach, rasterSea)), gid);
        return;
    }
    float3 rd = normalize((toWorld * float4(normalize(pos), 0.0)).xyz);
    float pixAngle = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
    float t = marchSea(oceanHeightTex, swellTex, surfTex, breakerTex, lumpTex, u, float3(u.camPos), rd, reach, pixAngle, from);
    dst.write(float4(seaOrFloor(u, t, reach, rasterSea)), gid);
}

/** Expanding rings from raindrops, as a slope offset. */
static inline float2 rainRipples(float2 p, float time) {
    float2 g = float2(0.0);
    float2 q = p * 1.7;
    float2 base = floor(q);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            float2 cell = base + float2(float(i), float(j));
            float h = hash13(float3(cell, 3.7));
            float2 centre = cell + float2(hash13(float3(cell, 9.1)), hash13(float3(cell, 5.3)));
            float phase = fract(time * 0.8 + h);
            float2 d = q - centre;
            float r = length(d);
            float x = r - phase * 1.1;
            float ring = sin(x * 22.0) * exp(-x * x * 60.0) * (1.0 - phase);
            g += d / max(r, 1.0e-3) * ring;
        }
    }
    return g * 0.35;
}

/** Blocks one tile of the foam map covers where the sea uses it. */
constant float kFoamTile = 12.0;

/** Two nearest distances to the points of a jittered grid of n cells that repeats. */
static inline float2 foamWorley(float2 p, float n, float seed) {
    p *= n;
    float2 b = floor(p);
    float f1 = 9.0;
    float f2 = 9.0;
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            float2 cell = b + float2(float(i), float(j));
            float2 w = cell - n * floor(cell / n);
            float2 centre = cell + 0.08 + 0.84 * float2(hash13(float3(w, seed + 1.7)), hash13(float3(w, seed + 8.3)));
            float d = length(p - centre);
            if (d < f1) {
                f2 = f1;
                f1 = d;
            } else if (d < f2) {
                f2 = d;
            }
        }
    }
    return float2(f1, f2);
}

/** Smooth noise on a grid of n cells that repeats, 0..1. */
static inline float foamNoise(float2 p, float n, float seed) {
    p *= n;
    float2 b = floor(p);
    float2 f = p - b;
    f = f * f * (3.0 - 2.0 * f);
    float v[4];
    for (int k = 0; k < 4; k++) {
        float2 cell = b + float2(float(k & 1), float(k >> 1));
        v[k] = hash13(float3(cell - n * floor(cell / n), seed));
    }
    return mix(mix(v[0], v[1], f.x), mix(v[2], v[3], f.x), f.y);
}

/**
 * The foam map, built once; it tiles. Red is the order in which foam gives
 * way: threads between the bubbles hold longest, the middles of the big holes
 * go first. Cutting it at one minus the cover turns a full blanket into lace
 * and then into loose threads, as foam on the sea does. Green holds fine
 * bubbles, blue the billows of white water, alpha a soft drift noise.
 */
kernel void foamGen(texture2d<float, access::write> dst [[texture(0)]], uint2 gid [[thread_position_in_grid]]) {
    float2 p = (float2(gid) + 0.5) / float2(dst.get_width(), dst.get_height());
    // Two rounds of bending keep the cell borders from being straight lines.
    float2 bend = float2(foamNoise(p, 7.0, 1.0), foamNoise(p, 7.0, 2.0)) - 0.5;
    float2 q = p + bend * 0.075;
    q += (float2(foamNoise(q, 23.0, 3.0), foamNoise(q, 23.0, 4.0)) - 0.5) * 0.028;
    q += (float2(foamNoise(p, 71.0, 5.0), foamNoise(p, 71.0, 6.0)) - 0.5) * 0.008;
    const float cells[4] = {9.0, 21.0, 47.0, 101.0};
    const float share[4] = {0.36, 0.30, 0.20, 0.14};
    float keep = 0.0;
    float f1fine = 0.0;
    for (int k = 0; k < 4; k++) {
        float2 f = foamWorley(q, cells[k], float(k) * 13.0);
        float edge = f.y - f.x;
        keep += share[k] * (1.0 - smoothstep(0.0, 0.75, edge));
        f1fine = f.x;
    }
    float drift = foamNoise(p, 4.0, 21.0) * 0.5 + foamNoise(p, 9.0, 22.0) * 0.3 + foamNoise(p, 19.0, 23.0) * 0.2;
    keep = keep * 0.78 + (drift - 0.5) * 0.55 + 0.17;
    float bubbles = 1.0 - saturate(f1fine * 1.5);
    float billow = 0.0;
    float weight = 0.55;
    for (int k = 0; k < 4; k++) {
        float2 f = foamWorley(p + bend * 0.03, float(5 << k), 61.0 + float(k) * 7.0);
        billow += weight * saturate(1.0 - f.x * f.x * 1.3);
        weight *= 0.52;
    }
    dst.write(float4(saturate(keep), bubbles, saturate(billow), drift), gid);
}

constexpr sampler foamSampler(coord::normalized, address::repeat, filter::linear, mip_filter::linear);

/**
 * Foam of a given cover at a point, 0..1. Seen from far off a pixel holds
 * many threads and shows their mean instead.
 */
static inline float foamLace(texture2d<float, access::sample> foamTex, float2 xz, float cover, float footprint) {
    float lod = log2(max(footprint / kFoamTile * float(foamTex.get_width()), 1.0));
    float keep = foamTex.sample(foamSampler, xz / kFoamTile, level(lod)).r;
    // A turned second layer at another scale hides the repeat.
    float2 t = float2(xz.x * 0.766 + xz.y * 0.643, xz.y * 0.766 - xz.x * 0.643);
    keep = keep * 0.6 + foamTex.sample(foamSampler, t / (kFoamTile * 2.7) + 0.31, level(max(lod - 1.4, 0.0))).r * 0.4;
    float soft = 0.07 + 0.1 * saturate(lod * 0.25);
    // The layers' values gather around a half: spread the cut to match.
    float cut = 0.86 - 0.72 * cover;
    float a = smoothstep(cut - soft, cut + soft, keep);
    return mix(a, cover, saturate(lod * 0.22 - 0.25)) * saturate(cover * 5.0);
}

/** How a patch of foam looks: how much of the pixel it hides, how bright it is, and how milky the water below. */
struct FoamLook {
    float cover;
    float light;
    float milk;
};

/**
 * Foam left by a breaking crest. fresh is 1 where it breaks and falls as the
 * foam ages: a dense white core first, then a net with growing holes, last
 * loose threads. The bubbles stirred under it keep the water pale for longer.
 */
static inline FoamLook foamLook(texture2d<float, access::sample> foamTex, float2 xz, float fresh, float footprint) {
    FoamLook f;
    f.cover = 0.0;
    f.light = 1.0;
    f.milk = saturate(fresh * 1.12);
    // Below this the cover further down is 0 wherever the point lies, and
    // most of a calm sea is.
    if (fresh < 0.027) {
        return f;
    }
    float size = float(foamTex.get_width());
    float lod = log2(max(footprint / kFoamTile * size, 1.0));
    float2 t = float2(xz.x * 0.766 + xz.y * 0.643, xz.y * 0.766 - xz.x * 0.643);
    float4 a = foamTex.sample(foamSampler, xz / kFoamTile, level(lod));
    float4 c = foamTex.sample(foamSampler, t / (kFoamTile * 3.1) + 0.67, level(max(lod - 1.6, 0.0)));
    f.milk = saturate(fresh * 1.4) * (0.6 + 0.4 * c.a);
    // Broad patches thin out unevenly, so no sheet keeps one density.
    // The finer drift frays the edge of a fresh patch, or it lies there as an egg.
    float cover = saturate(fresh * (0.10 + 0.70 * c.a + 0.75 * a.a) - 0.04 * (1.0 - fresh));
    // Seen from far off a pixel holds many threads and shows their mean.
    float far = saturate(lod * 0.22 - 0.25);
    float mean = cover * cover * (3.0 - 2.0 * cover) * saturate(cover * 6.0);
    if (cover < 0.002 || far > 0.99) {
        f.cover = mean;
        f.light = 0.92;
        return f;
    }
    float4 b = foamTex.sample(foamSampler, t / (kFoamTile * 0.37) + 0.31, level(lod + 1.4));
    float keep = a.r * 0.62 + b.r * 0.38;
    float soft = 0.09 + 0.1 * saturate(lod * 0.25);
    float cut = 0.80 - 0.56 * cover;
    float lace = smoothstep(cut - soft, cut + soft, keep);
    f.cover = mix(lace * saturate(cover * 6.0), mean, far);
    f.light = mix(0.62 + 0.30 * b.b + 0.22 * smoothstep(cut, cut + 0.35, keep), 0.92, far);
    return f;
}

/** Distance to the nearest cell border of a jittered grid: foam's lace. */
static inline float foamCells(float2 p) {
    float2 b = floor(p);
    float f1 = 9.0;
    float f2 = 9.0;
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            float2 cell = b + float2(float(i), float(j));
            float2 centre = cell + float2(hash13(float3(cell, 1.7)), hash13(float3(cell, 8.3)));
            float d = length(p - centre);
            if (d < f1) {
                f2 = f1;
                f1 = d;
            } else if (d < f2) {
                f2 = d;
            }
        }
    }
    return f2 - f1;
}

/**
 * Bubbly foam texture: soft patches first, with lace and fine bubbles only
 * breaking up their edges. Thin cover shows as scattered patches, not as a
 * web of lines over the whole surface.
 */
static inline float foamPattern(float2 p, float t) {
    float2 drift = float2(t * 0.05, -t * 0.03);
    float blob = noise3(float3(p * 0.45, t * 0.08)) * 0.6 + noise3(float3(p * 1.3 + 4.1, t * 0.15)) * 0.4;
    float lace = 1.0 - smoothstep(0.02, 0.22, foamCells(p * 1.4 + drift));
    float fine = 1.0 - smoothstep(0.02, 0.16, foamCells(p * 3.7 - drift * 1.7));
    return saturate(blob * 0.75 + lace * 0.18 + fine * 0.14);
}

/**
 * Screen space reflection for water: a view space march through the depth
 * buffer with a binary refine. Returns the hit uv and a confidence that fades
 * toward the screen edges and with distance.
 */
static inline float3 screenReflection(
    texture2d<float, access::sample> depthTex,
    float3 start,
    float3 dir,
    float4x4 proj,
    float4x4 invProj,
    float dist
) {
    // Far water needs no centimetre steps; start coarser with distance.
    float t = 0.25 + dist * 0.01;
    float stepLen = 0.35 + dist * 0.012;
    float prevT = 0.0;
    for (int i = 0; i < 26; i++) {
        float3 p = start + dir * t;
        if (p.z > -0.1) {
            return float3(0.0);
        }
        float4 c = proj * float4(p, 1.0);
        float2 suv = c.xy / c.w * 0.5 + 0.5;
        if (any(suv < float2(0.0)) || any(suv > float2(1.0))) {
            return float3(0.0);
        }
        float d = unpackDepth(depthTex.sample(depthSampler, suv));
        if (d < kOpenSky) {
            float sceneZ = viewPos(suv, d, invProj).z;
            float behind = sceneZ - p.z;
            if (behind > 0.0 && behind < stepLen * 2.0 + 0.4) {
                float lo = prevT;
                float hi = t;
                for (int k = 0; k < 5; k++) {
                    float mid = (lo + hi) * 0.5;
                    float3 q = start + dir * mid;
                    float4 qc = proj * float4(q, 1.0);
                    float2 quv = qc.xy / qc.w * 0.5 + 0.5;
                    float qd = unpackDepth(depthTex.sample(depthSampler, quv));
                    if (viewPos(quv, qd, invProj).z - q.z > 0.0) {
                        hi = mid;
                        suv = quv;
                    } else {
                        lo = mid;
                    }
                }
                float edge = saturate(min(min(suv.x, suv.y), min(1.0 - suv.x, 1.0 - suv.y)) * 10.0);
                return float3(suv, edge * (1.0 - saturate(t / 260.0)));
            }
        }
        prevT = t;
        t += stepLen;
        stepLen *= 1.22;
    }
    return float3(0.0);
}

/**
 * What a lamp or fire block gives off by itself. The bright, coloured part of
 * the texture is the flame or the glass, the dark part its frame.
 */
static inline float3 lampEmission(
    constant Uniforms& u,
    texture3d<float, access::sample> vox,
    float3 albedo,
    float3 cell,
    float3 dim,
    float daylight
) {
    if (u.lampGlow < 0.001 || !voxelInside(cell, dim)) {
        return float3(0.0);
    }
    float lm = voxelMaterial(vox, cell, dim) * 255.0;
    if (lm < 144.5 || lm > 160.5) {
        return float3(0.0);
    }
    float power = (lm - 144.0) / 15.0;
    float high = max3(albedo.r, albedo.g, albedo.b);
    float low = min3(albedo.r, albedo.g, albedo.b);
    // Grey stone around a furnace fire stays stone, pale glass glows.
    float flame = smoothstep(0.10, 0.42, high)
                * max(smoothstep(0.30, 0.62, (high - low) / max(high, 1.0e-3)), smoothstep(0.50, 0.72, high));
    return albedo * (flame * power * power * mix(5.0, 1.6, daylight) * u.lampGlow);
}

/**
 * Lamp light on a surface seen in a mirror: the light its block receives and
 * what it gives off. Without it a lit street stood black in the river.
 */
static inline float3 mirroredLamps(
    constant Uniforms& u,
    texture3d<float, access::sample> vox,
    float3 albedo,
    float3 hitWorld,
    float3 dir,
    float3 dim,
    float day
) {
    float3 front = worldToVoxel(u, hitWorld - dir * 0.6);
    if (!voxelInside(front, dim)) {
        return float3(0.0);
    }
    float4 cell = voxelFetch(vox, front, dim);
    float outside = day * smoothstep(0.25, 0.85, cell.b);
    return albedo * float3(1.15, 0.60, 0.24) * (pow(cell.g, 1.45) * 1.05 * (1.0 - 0.88 * outside))
         + lampEmission(u, vox, albedo, worldToVoxel(u, hitWorld + dir * 0.06), dim, outside);
}

/**
 * Traces a reflection through the occupancy volume. On a hit the terrain is
 * approximated from the volume's own light channels, since it stores no albedo;
 * a miss falls through to the sky, which is the dominant term on water anyway.
 */
static inline float3 traceReflection(
    texture3d<float, access::sample> vox,
    float3 startVoxel,
    float3 dir,
    float3 dim,
    float3 skyCol,
    bool haveVoxels
) {
    if (!haveVoxels || dir.y < -0.35) {
        return skyCol;
    }
    float t = 0.9;
    for (int i = 0; i < 18; i++) {
        float3 p = startVoxel + dir * t;
        if (!voxelInside(p, dim)) {
            break;
        }
        float4 cell = voxelFetch(vox, p, dim);
        if (cell.r > 0.35) {
            // No albedo in the volume, so approximate the surface from its own
            // sky and block light. Reflected terrain is dark and low contrast,
            // which is close enough to sell the reflection.
            float3 lit = skyCol * cell.b * 0.28
                       + float3(1.10, 0.58, 0.24) * cell.g * 0.35;
            float lm = voxelMaterial(vox, p, dim) * 255.0;
            if (lm > 144.5 && lm < 160.5) {
                float power = (lm - 144.0) / 15.0;
                lit += float3(1.6, 0.95, 0.42) * power * power;
            }
            float fade = saturate(1.0 - t / 40.0);
            return mix(skyCol, lit, fade * 0.85);
        }
        t += 1.0 + t * 0.05;
    }
    return skyCol;
}



// ------------------------------------------------------------------ rain water
// RainPuddles.java has the model. One cell per world column, addressed like
// the water map; puddleUpdate advances the cells around the camera once per
// frame and lightScene reads them.

struct PuddleCell {
    float level;  // standing water relative to the top of the block, blocks
    float film;   // wetness of the surface itself, 0..1
    float sun;    // sun reaching the top of the column, 0..1
    uint tag;     // which world column holds the cell, 0 = none yet
};

constant float kPuddleDry = -0.10;

static inline uint puddleTag(int x, int z) {
    return ((uint((x >> 10) & 2047) << 11) | uint((z >> 10) & 2047)) + 1u;
}

static inline uint puddleIndex(int x, int z) {
    return uint(z & 1023) * 1024u + uint(x & 1023);
}

/**
 * Rain map entry of a column: y + 129 of the top block in the low 10 bits
 * (0 = unknown), bits 12-13 what falls there (0 nothing, 1 rain, 2 snow).
 */
static inline uint rainColumnAt(texture2d<uint, access::read> map, constant Uniforms& u, int x, int z) {
    if (u.rainMapReady < 0.5) {
        return 0u;
    }
    float2 c = float2(u.waterMapCenter);
    if (abs(float(x) - c.x) > 500.0 || abs(float(z) - c.y) > 500.0) {
        return 0u;
    }
    return map.read(uint2(uint(x & 1023), uint(z & 1023))).r;
}

/** Whether rain reaches a block's top at cell y: it is the column's top block. */
static inline bool rainReaches(uint col, int y) {
    if (col == 0u) {
        return true;
    }
    return ((col >> 12) & 3u) == 1u && y >= int(col & 1023u) - 129;
}

/**
 * Falling raindrops in front of the scene. The drops sit on six cylinders
 * around the camera, 0.9 to 15 blocks out. Each cylinder carries columns of
 * streaks falling at about ten blocks a second, leaning with the wind. A
 * drop shows only in front of what the pixel sees and where rain reaches:
 * above the top block of its column, in a biome where it rains. Returns how
 * much of the pixel the drops cover, already scaled by the rain.
 */
static inline float rainDropCover(
    texture2d<uint, access::read> rainMap,
    constant Uniforms& u,
    float3 camPos,
    float3 rd,
    float sceneDist,
    float pixAngle
) {
    float amount = saturate(rainNow(u)) * u.rainDrops;
    if (amount < 0.002 || underwater(u)) {
        return 0.0;
    }
    // Wind drives the drops sideways: up to a lean of 0.5 in a gale. The
    // cylinders lean with them, so every drop falls straight along its column
    // and all of them run toward the point they come from. (Leaning the drops
    // on upright cylinders bent them into arcs, worse the higher the camera.)
    float2 lean = float2(u.windDir) * min(u.wind, 20.0) * 0.025;
    float2 out = rd.xz + lean * rd.y;
    float horiz = length(out);
    if (horiz < 0.02) {
        return 0.0;
    }
    float heading = atan2(out.y, out.x);
    float cover = 0.0;
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        float r = 0.9 * pow(1.75, fi);
        float t = r / horiz;
        if (t > sceneDist) {
            break;
        }
        float3 p = camPos + rd * t;
        // Columns about 0.3 blocks apart along the cylinder, each at its own
        // spot and speed. A whole number of them goes round, so the last one
        // meets the first behind the seam of the angle.
        float around = max(round(2.0 * M_PI_F * r / 0.3), 1.0);
        float spacing = 2.0 * M_PI_F * r / around;
        float a = heading * r;
        float colId = floor(a / spacing);
        colId -= around * floor(colId / around);
        float h1 = hash13(float3(colId, fi, 3.1));
        float h2 = hash13(float3(colId, fi, 7.7));
        float dx = abs(fract(a / spacing) - (0.2 + 0.6 * h1)) * spacing;
        float width = 0.005 * (1.0 + fi * 0.6);
        float foot = pixAngle * t;
        float w = max(width, foot * 0.75);
        float across = (width / w) * (1.0 - smoothstep(w * 0.5, w, dx));
        if (across < 0.001) {
            continue;
        }
        // Down the column: one drop per period, of the chosen length.
        float period = 2.2 + 1.6 * h2;
        float len = 0.35 * u.rainDropLength * (0.7 + 0.6 * h1);
        float v = (p.y + u.oceanTime * (9.0 + 3.0 * h2)) / period + h1 * 7.0;
        float cell = floor(v);
        float present = step(hash13(float3(colId, cell, fi + 11.0)), 0.55 * min(amount, 2.0));
        float along = fract(v) * period / len;
        if (present < 0.5 || along > 1.0) {
            continue;
        }
        float taper = sin(along * M_PI_F);
        uint col = rainColumnAt(rainMap, u, int(floor(p.x)), int(floor(p.z)));
        bool open = col == 0u ? u.camSky > 0.5 : (((col >> 12) & 3u) == 1u && p.y > float(int(col & 1023u) - 129) + 1.0);
        if (!open) {
            continue;
        }
        // Far layers blend into a soft veil.
        float fade = 1.0 - smoothstep(10.0, 16.0, t);
        cover = max(cover, across * taper * fade);
    }
    return saturate(cover * u.rainDropOpacity * min(amount, 1.0) * 2.0);
}

/**
 * What a drop shows: a small lens that gathers the light around it. It
 * brightens toward the sky light, keeps a little of the scene behind and
 * carries a hint of the water colour.
 */
static inline float3 rainDropColour(constant Uniforms& u, float3 behind, float3 skyLight, float3 waterTint) {
    float3 drop = behind * 0.55 + skyLight * 0.9;
    return mix(drop, drop * waterTint, u.rainDropTint);
}

/** Share of sunlight reaching a point, through the occupancy volume. */
static inline float columnSun(texture3d<float, access::sample> vox, float3 start, float3 dir, float3 dim) {
    float trans = 1.0;
    float t = 0.4;
    for (int i = 0; i < 48; i++) {
        float3 p = start + dir * t;
        if (!voxelInside(p, dim)) {
            break;
        }
        trans *= 1.0 - voxelOpacity(vox, p, dim) * 0.9;
        if (trans < 0.03) {
            return 0.0;
        }
        t += 0.7;
    }
    return trans;
}

kernel void puddleUpdate(
    texture3d<float, access::sample> voxels [[texture(3)]],
    texture2d<uint, access::read> rainMap [[texture(14)]],
    device PuddleCell* cells [[buffer(2)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= 512u || gid.y >= 512u) {
        return;
    }
    int x = int(floor(u.camPos[0])) - 256 + int(gid.x);
    int z = int(floor(u.camPos[2])) - 256 + int(gid.y);
    uint idx = puddleIndex(x, z);
    PuddleCell c = cells[idx];
    uint tag = puddleTag(x, z);
    if (c.tag != tag || u.puddleReset > 0.5) {
        c.level = u.puddleLevel0;
        c.film = u.puddleFilm0;
        c.sun = 0.6;
        c.tag = tag;
    }
    uint col = rainColumnAt(rainMap, u, x, z);
    uint falls = (col >> 12) & 3u;
    float rain = u.puddleRain * (col == 0u || falls == 1u ? 1.0 : 0.0);
    float3 toSun = normalize(float3(u.sunWorld));

    // The sun check walks the volume; each column takes its turn every
    // eighth frame, which is plenty for a shadow that moves with the day.
    // In blocks of 8x8 columns: whole SIMD groups either walk or do not.
    if (((gid.x / 8u + gid.y / 8u * 3u + uint(u.puddleFrame)) & 7u) == 0u) {
        float vis = 0.0;
        if (toSun.y > 0.02) {
            vis = 1.0;
            float3 dim = float3(u.voxelDim);
            if (col != 0u && voxelsReady(u)) {
                float top = float(int(col & 1023u) - 129) + 1.05;
                float3 start = worldToVoxel(u, float3(float(x) + 0.5, top, float(z) + 0.5));
                if (voxelInside(start, dim)) {
                    vis = columnSun(voxels, start, toSun, dim);
                }
            }
        }
        c.sun = vis;
    }

    float dt = u.puddleDt;
    if (u.puddleForce >= 0.0) {
        c.level = col == 0u || falls == 1u ? mix(kPuddleDry, u.puddleMax, u.puddleForce) : kPuddleDry;
        c.film = c.level > kPuddleDry ? 1.0 : 0.0;
    } else if (dt > 0.0) {
        if (rain > 0.001) {
            // Rain fills toward the level the ground can hold, fast at first
            // and slower as the water spreads over the flat.
            c.level += (u.puddleMax - c.level) * (1.0 - exp(-dt * rain / u.puddleTau));
            c.film += (1.0 - c.film) * (1.0 - exp(-dt * rain / 6.0));
        } else {
            // Evaporation: a trickle at night, more by day, most in the sun.
            float day = saturate(toSun.y * 4.0 + 0.3);
            float sunPower = c.sun * saturate(toSun.y * 2.5);
            float evap = (1.0e-5 + 1.5e-5 * day + 5.0e-5 * sunPower) * u.puddleDry;
            c.level = max(c.level - evap * dt, kPuddleDry);
            c.film = max(c.film - dt * (1.0 / 3600.0 + day / 2400.0 + sunPower / 480.0) * u.puddleDry, 0.0);
        }
    }
    cells[idx] = c;
}

/** Level and film of the columns around a point, blended between column centres. */
static inline float2 puddleState(const device PuddleCell* cells, constant Uniforms& u, float2 xz) {
    float2 g = xz - 0.5;
    int2 i0 = int2(floor(g));
    float2 f = g - float2(i0);
    float2 v[4];
    for (int k = 0; k < 4; k++) {
        int x = i0.x + (k & 1);
        int z = i0.y + (k >> 1);
        PuddleCell c = cells[puddleIndex(x, z)];
        v[k] = c.tag == puddleTag(x, z) ? float2(c.level, c.film) : float2(u.puddleLevel0, u.puddleFilm0);
    }
    return mix(mix(v[0], v[1], f.x), mix(v[2], v[3], f.x), f.y);
}

/**
 * Height of a spot on a block top above the water level at which it floods,
 * in blocks. No real floor is flat; this is the gentle unevenness puddles
 * gather in. The deepest percent holds small puddles after a minute of rain
 * (level -0.03), about a third of the floor is under water at the level a
 * lasting rain brings (0.035).
 */
static inline float puddleBasin(float2 p, float size) {
    float2 q = p / size;
    float n = noise3(float3(q, 1.7)) * 0.60
            + noise3(float3(q * 2.21 + 5.3, 4.1)) * 0.28
            + noise3(float3(p * 1.9, 7.7)) * 0.12;
    // n has mean 0.50 and deviation 0.12; its 1 % point floods at level
    // -0.03 and its 30 % point at 0.035. Linear all the way down, so a low
    // spot still fills from its deepest point instead of all at once.
    return max((n - 0.320) * 0.325, -0.06);
}

kernel void extractBloom(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 uv = (float2(gid) + 0.5) / float2(dst.get_width(), dst.get_height());
    float3 c = src.sample(s, uv).rgb;
    float l = luma(c);
    float t = max(u.bloomThreshold, 0.05) * 1.6;
    float w = saturate((l - t) / max(t, 0.05));
    dst.write(float4(c * w, 1.0), gid);
}

kernel void blurH(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    constexpr sampler s(coord::pixel, address::clamp_to_edge, filter::linear);
    float2 p = float2(gid) + 0.5;
    float3 a = src.sample(s, p + float2(-2.0, 0.0)).rgb;
    float3 b = src.sample(s, p + float2(-1.0, 0.0)).rgb;
    float3 c = src.sample(s, p).rgb;
    float3 d = src.sample(s, p + float2(1.0, 0.0)).rgb;
    float3 e = src.sample(s, p + float2(2.0, 0.0)).rgb;
    dst.write(float4((a + b * 4.0 + c * 6.0 + d * 4.0 + e) / 16.0, 1.0), gid);
}

kernel void blurV(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    constexpr sampler s(coord::pixel, address::clamp_to_edge, filter::linear);
    float2 p = float2(gid) + 0.5;
    float3 a = src.sample(s, p + float2(0.0, -2.0)).rgb;
    float3 b = src.sample(s, p + float2(0.0, -1.0)).rgb;
    float3 c = src.sample(s, p).rgb;
    float3 d = src.sample(s, p + float2(0.0, 1.0)).rgb;
    float3 e = src.sample(s, p + float2(0.0, 2.0)).rgb;
    dst.write(float4((a + b * 4.0 + c * 6.0 + d * 4.0 + e) / 16.0, 1.0), gid);
}

/**
 * Lighting pass. Reads vanilla's flattened albedo plus the depth and the world
 * volume, and writes a linear HDR radiance image. This is the pass that
 * replaces Minecraft's lighting rather than tinting it.
 */

// ---------------------------------------------------------------- clouds

/*
 * Volumetric clouds. All sizes below are in metres of a real sky; the whole
 * deck is shrunk by CloudLayer.scale so that it keeps its look from the
 * ground while its base hangs low enough to fly to.
 *
 * The shape is a field, positive inside a cloud: a weather map says where
 * clouds stand and how strong they are, strong ones rise to high domes, weak
 * ones stay flat, and tiling billow noise pushes turrets out of the domes.
 * Outside, the field tells about how far the next cloud is, so a ray crosses
 * clear air in a few long steps. Sunlight and skylight inside the clouds are
 * kept in three boxes of cells around the camera (cloudLightFill) and renewed
 * bit by bit, so a step along a view ray needs no march of its own to the sun.
 */

constexpr sampler cloudSampler(coord::normalized, address::repeat, filter::linear, mip_filter::linear);
constexpr sampler cloudLightSampler(coord::normalized, s_address::repeat, t_address::clamp_to_edge,
                                    r_address::repeat, filter::linear);

// Tiles of the noise maps, in metres. Each divides the one before.
constant float kWeatherTile = 38400.0;
constant float kShapeTile = 4800.0;
constant float kFineTile = 480.0;
constant float kCirrusTile = 52000.0;
// Light boxes: cells across and up, metres per cell of the finest one. Each
// further box has cells three times as wide.
constant float kLightAcross = 160.0;
constant float kLightUp = 32.0;
constant float kLightCell = 50.0;
// Extinction of a dense cloud per metre.
constant float kCloudSigma = 0.034;

static inline float3 cloudHash3(float3 p) {
    p = float3(dot(p, float3(127.1, 311.7, 74.7)),
               dot(p, float3(269.5, 183.3, 246.1)),
               dot(p, float3(113.5, 271.9, 124.6)));
    return fract(sin(p) * 43758.5453123);
}

/**
 * Tiling bumps like the heads of a cauliflower: round on top, creased where
 * two meet, and no two of the same size. 0..1.
 */
static inline float billowTile(float3 p, float period) {
    float3 cell = floor(p * period);
    float3 f = p * period - cell;
    float best = 0.0;
    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                float3 o = float3(x, y, z);
                float3 wrapped = fmod(cell + o + period, period);
                float3 r = cloudHash3(wrapped);
                float3 feature = o + r - f;
                float size = 0.62 + 0.38 * fract(r.x * 17.0 + r.y * 31.0);
                best = max(best, size * (1.0 - dot(feature, feature)));
            }
        }
    }
    return saturate(best);
}

/** Tiling gradient noise in -1..1. */
static inline float perlinTile(float3 p, float period) {
    float3 pp = p * period;
    float3 i = floor(pp);
    float3 f = pp - i;
    float3 w = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    float n[8];
    for (int k = 0; k < 8; k++) {
        float3 o = float3(k & 1, (k >> 1) & 1, (k >> 2) & 1);
        float3 g = normalize(cloudHash3(fmod(i + o + period, period)) * 2.0 - 1.0);
        n[k] = dot(g, f - o);
    }
    return mix(mix(mix(n[0], n[1], w.x), mix(n[2], n[3], w.x), w.y),
               mix(mix(n[4], n[5], w.x), mix(n[6], n[7], w.x), w.y), w.z);
}

static inline float perlinFbm(float3 p, float period, int octaves) {
    float sum = 0.0;
    float amp = 0.5;
    for (int i = 0; i < octaves; i++) {
        sum += amp * perlinTile(p, period);
        amp *= 0.5;
        period *= 2.0;
    }
    return sum;
}

/** The shape volume, 128 cubed: R turrets, G soft swells. */
kernel void cloudShapeGen(texture3d<float, access::write> dst [[texture(0)]],
                          uint3 gid [[thread_position_in_grid]]) {
    uint n = dst.get_width();
    if (any(gid >= uint3(n))) {
        return;
    }
    float3 p = (float3(gid) + 0.5) / float(n);
    // Bent a little, or the bumps line up with the grid they come from.
    float3 q = p + 0.030 * float3(perlinTile(p, 4.0), perlinTile(p.yzx, 4.0), perlinTile(p.zxy, 4.0));
    float turrets = billowTile(q, 4.0) * 0.40 + billowTile(q, 9.0) * 0.32 + billowTile(q, 21.0) * 0.28;
    float swell = saturate(perlinFbm(p, 3.0, 5) + 0.5);
    dst.write(float4(turrets, swell, 0.0, 1.0), gid);
}

/** The fine volume, 64 cubed: R small heads, G torn wisps. */
kernel void cloudDetailGen(texture3d<float, access::write> dst [[texture(0)]],
                           uint3 gid [[thread_position_in_grid]]) {
    uint n = dst.get_width();
    if (any(gid >= uint3(n))) {
        return;
    }
    float3 p = (float3(gid) + 0.5) / float(n);
    float heads = billowTile(p, 4.0) * 0.50 + billowTile(p, 9.0) * 0.30 + billowTile(p, 18.0) * 0.20;
    // Ridges of a bent noise: threads, not blobs.
    float3 q = p + 0.11 * float3(perlinTile(p, 3.0), perlinTile(p.zxy, 3.0), perlinTile(p.yzx, 3.0));
    float wisps = 0.0;
    float amp = 0.55;
    float period = 3.0;
    for (int o = 0; o < 3; o++) {
        wisps += amp * (1.0 - saturate(abs(perlinTile(q, period)) * 2.6));
        amp *= 0.5;
        period *= 2.0;
    }
    dst.write(float4(heads, saturate(wisps), 0.0, 1.0), gid);
}

/** Patches of one size on the tiling weather map; 1 in the middle of one, falling without end outside. */
static inline float cloudPatches(float2 p, float period, float seed) {
    float2 cell = floor(p * period);
    float2 f = p * period - cell;
    float best = -4.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 o = float2(x, y);
            float3 r = cloudHash3(float3(fmod(cell + o + period, period), seed));
            float2 to = o + 0.1 + 0.8 * r.xy - f;
            float size = 0.40 + 0.55 * r.z;
            float v = (0.55 + 0.45 * r.z) - dot(to, to) / (size * size);
            // Neighbours melt into one cloud with a soft waist.
            float k = saturate(0.5 + 0.5 * (v - best) / 0.25);
            best = mix(best, v, k) + 0.25 * k * (1.0 - k);
        }
    }
    return best;
}

/**
 * The weather map: R how much cloud there is (negative: how far from one),
 * G how tall it may grow, B banks and clear spells.
 */
kernel void cloudWeatherGen(texture2d<float, access::write> dst [[texture(0)]],
                            uint2 gid [[thread_position_in_grid]]) {
    uint n = dst.get_width();
    if (any(gid >= uint2(n))) {
        return;
    }
    float2 p = (float2(gid) + 0.5) / float(n);
    float3 a = float3(p, 0.13);
    float3 b = float3(p, 0.57);
    float2 bend = float2(perlinFbm(a, 14.0, 4), perlinFbm(b, 14.0, 4));
    // The fine bend frays the outlines.
    float2 rough = float2(perlinTile(a, 60.0), perlinTile(b, 60.0)) * 0.6
                 + float2(perlinTile(a.yxz, 130.0), perlinTile(b.yxz, 130.0)) * 0.4;
    float2 q = p + bend * 0.034 + rough * 0.012;
    float big = cloudPatches(q, 18.0, 3.0);
    float middle = cloudPatches(q + 0.37, 33.0, 11.0) * 0.80;
    float small = cloudPatches(q + 0.71, 71.0, 23.0) * 0.58;
    float bank = saturate(perlinFbm(a.yxz, 4.0, 3) * 1.1 + 0.5);
    float tall = saturate(perlinFbm(b.yxz, 9.0, 3) * 1.2 + 0.5);
    float cover = max(big, max(middle, small)) + (bank - 0.5) * 0.55;
    dst.write(float4(cover, tall, bank, 1.0), gid);
}

/**
 * High ice clouds, one tile seen from below: R fibres, G thin veil. The fibres
 * are noise smeared along a bent flow, which is how the wind draws them.
 */
kernel void cirrusGen(texture2d<float, access::write> dst [[texture(0)]],
                      uint2 gid [[thread_position_in_grid]]) {
    uint n = dst.get_width();
    if (any(gid >= uint2(n))) {
        return;
    }
    float2 p = (float2(gid) + 0.5) / float(n);
    float fibres = 0.0;
    float weight = 0.0;
    for (int side = -1; side <= 1; side += 2) {
        float2 q = p;
        for (int i = 0; i < 28; i++) {
            float w = 1.0 - float(i) / 28.0;
            // Heads of the streaks: small dense spots, sparse on the tile.
            float spots = 0.8 * perlinTile(float3(q, 0.31), 37.0) + 0.7 * perlinTile(float3(q + 0.013, 0.77), 101.0)
                        + 0.6 * perlinTile(float3(q + 0.029, 0.17), 211.0);
            fibres += w * spots;
            weight += w;
            float bend = 1.7 * perlinTile(float3(q, 0.43), 5.0) + 1.5 * perlinTile(float3(q, 0.91), 13.0) + 0.8 * perlinTile(float3(q, 0.29), 31.0);
            q += float(side) * float2(cos(bend), sin(bend)) * 0.0042;
        }
    }
    fibres = fibres / weight;
    float patches = saturate(perlinFbm(float3(p, 0.63), 4.0, 4) * 1.5 + 0.46);
    float veil = saturate(perlinFbm(float3(p, 0.21), 6.0, 5) * 1.3 + 0.5);
    dst.write(float4(saturate(0.5 + fibres * 1.9), veil, patches, 1.0), gid);
}

struct CloudLayer {
    float base;
    float top;
    float scale;    // blocks per metre
    float level;    // how much of the weather map lies above the clouds' edge
    float gain;
    float type;
    float rain;
    float2 drift;
    float2 dir;
};

struct CloudMaps {
    texture2d<float, access::sample> weather;
    texture3d<float, access::sample> shape;
    texture3d<float, access::sample> fine;
};

struct CloudLight {
    texture3d<float, access::sample> near;
    texture3d<float, access::sample> middle;
    texture3d<float, access::sample> far;
};

static inline CloudLayer cloudLayer(constant Uniforms& u) {
    CloudLayer l;
    float rain = saturate(rainNow(u));
    // Seen from the sea a deck twice as high with everything twice as large
    // looks the same, so the size of the clouds follows their height.
    float lift = max(u.cloudBase - 64.0, 60.0);
    l.scale = lift / 1000.0;
    // Rain lowers and thickens the deck and closes it; the towers grow.
    l.base = u.cloudBase - rain * 0.15 * lift;
    l.top = l.base + u.cloudThick * (1.0 + rain * 0.5);
    l.level = mix(0.96 - 0.36 * u.cloudiness, -1.15, rain);
    // Not steeper than this, or the few clouds of a fair day become smooth loaves.
    l.gain = min(1.0 / (1.0 - l.level), 1.9);
    l.type = saturate(u.cloudType + rain * 0.35);
    l.rain = rain;
    float a = u.cloudDir;
    l.dir = float2(cos(a), sin(a));
    l.drift = l.dir * (u.cloudWind * l.scale * u.time);
    return l;
}

/**
 * The cloud field at a point: above 0 inside, and outside about a two
 * hundredth of the metres to the next cloud. h is the height in the deck,
 * 0..1; lod picks coarser noise for wide cells and far away.
 */
static inline float cloudField(CloudMaps m, thread const CloudLayer& l, float3 p, float lod, thread float& h, thread float4& lumps) {
    lumps = float4(0.6, 0.5, 1.0, 0.0);
    float up = (p.y - l.base) / l.scale;
    h = (p.y - l.base) / (l.top - l.base);
    // The towers lean downwind by a fixed amount. (A lean proportional to the
    // drift grew without bound and smeared the clouds into streaks.)
    float2 xz = (p.xz + l.drift) / l.scale + l.dir * (saturate(h) * 420.0);
    float4 w = m.weather.sample(cloudSampler, xz / kWeatherTile, level(lod));
    float c = (w.r - l.level) * l.gain;
    // Strong clouds are domes that reach far up, weak ones stay flat.
    float reach = mix(0.20, 1.0, saturate(l.type * (0.45 + 1.1 * w.g)));
    float y = max(h, 0.0) / reach;
    float f = min(c, 1.0) - y * y * 0.95;
    float base = up * 0.005;
    float4 s = m.shape.sample(cloudSampler, float3(xz.x, up, xz.y) / kShapeTile, level(lod));
    f += (s.r - 0.60) * 1.55 + (s.g - 0.5) * 0.9;
    // The base is where the air reaches its dew point: nearly flat, with a
    // slow swell, and dense within a few dozen metres. A closed rain deck
    // sags where it is thick.
    float sag = saturate(w.r * 0.8 + 0.35);
    lumps = float4(s.rg, mix(c, 1.0, l.rain), sag);
    return min(f, base + (s.g - 0.55) * 0.9 * (0.35 + 0.65 * l.rain) + (sag - 0.6) * 0.9 * l.rain);
}

/**
 * Density 0..1. fine adds the small heads and torn edges, only the skin of a
 * cloud needs them. crease tells heads (1) from the folds between them (0).
 */
static inline float cloudDensity(CloudMaps m, constant Uniforms& u, thread const CloudLayer& l, float3 p,
                                 float lod, bool fine, thread float& f, thread float& h, thread float& crease) {
    float4 lumps;
    f = cloudField(m, l, p, lod, h, lumps);
    crease = smoothstep(0.38, 0.80, lumps.x);
    if (f <= 0.0) {
        return 0.0;
    }
    float d = f;
    float fringe = 0.0;
    if (fine && f < 0.55) {
        float3 q = (p + float3(l.drift.x, 0.0, l.drift.y)) / l.scale;
        float2 n = m.fine.sample(cloudSampler, q / kFineTile, level(lod)).rg;
        // Heads where the cloud grows, threads where it dries up: under the
        // base and in the softer parts of the swell.
        float dry = max(1.0 - saturate((p.y - l.base) / (110.0 * l.scale)), smoothstep(0.52, 0.66, lumps.y) * 0.8);
        float skin = mix(n.r, n.g, dry);
        // Small clouds are little more than rags.
        d -= (1.0 - skin) * (0.52 + 0.42 * saturate(1.0 - lumps.z * 2.2)) * u.cloudDetail * (1.0 - f * 1.1);
        crease = crease * 0.55 + 0.45 * smoothstep(0.30, 0.78, skin);
        // Under rain clouds the thick, dark parts are far wider than the folds.
        crease = mix(crease, crease * 0.45 + 0.75 * (1.0 - lumps.w), l.rain);
        fringe = dry * saturate(f * 6.0) * saturate(n.g * 2.4 - 1.25) * 0.10;
    }
    return max(saturate(d * 13.0), fringe) * mix(0.55, 1.0, saturate(h * 3.0));
}

static inline float cloudHG(float mu, float g) {
    float g2 = g * g;
    return (1.0 - g2) / (4.0 * M_PI_F * pow(max(1.0 + g2 - 2.0 * g * mu, 1.0e-4), 1.5));
}

/** Where the clouds' light comes from: the sun, some way past sunset still, then the moon. */
static inline float3 cloudLampDir(float3 sunDir) {
    if (sunDir.y > -0.11) {
        return normalize(float3(sunDir.x, max(sunDir.y, -0.045), sunDir.z));
    }
    return -sunDir;
}

/**
 * One column of a light box: how many metres of dense cloud lie between each
 * cell and the sun (R) and the open sky above (G). The cells lie still in the
 * drifting clouds and wrap around the camera. st: box 0..2, frame, 1 to fill
 * every column at once.
 */
kernel void cloudLightFill(
    texture3d<float, access::write> dst [[texture(0)]],
    texture2d<float, access::sample> weather [[texture(1)]],
    texture3d<float, access::sample> shape [[texture(2)]],
    texture3d<float, access::sample> fine [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    constant packed_float3& st [[buffer(5)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint2 column = gid;
    if (st[2] < 0.5) {
        // One of 16 x 8 columns each frame, neighbours far apart in time.
        uint k = (uint(st[1]) * 53u) & 127u;
        column = gid * uint2(16, 8) + uint2(k & 15u, k >> 4);
    }
    if (any(column >= uint2(uint(kLightAcross)))) {
        return;
    }
    CloudMaps m = {weather, shape, fine};
    CloudLayer l = cloudLayer(u);
    float cell = kLightCell * (st[0] < 0.5 ? 1.0 : st[0] < 1.5 ? 3.0 : 9.0) * l.scale;
    float2 centre = (float3(u.camPos).xz + l.drift) / cell;
    float2 at = float2(column) + 0.5;
    at += kLightAcross * round((centre - at) / kLightAcross);
    at = at * cell - l.drift;
    float3 lamp = cloudLampDir(normalize(float3(u.sunWorld)));
    float lod = st[0];
    float tall = (l.top - l.base) / kLightUp;
    float first = max(45.0 * l.scale, cell * 0.45);
    float above = 0.0;
    for (int y = int(kLightUp) - 1; y >= 0; y--) {
        float3 p = float3(at.x, l.base + (float(y) + 0.5) * tall, at.y);
        float f;
        float h;
        float crease;
        float here = cloudDensity(m, u, l, p, lod, false, f, h, crease) * tall;
        above += here * 0.5;
        float od = 0.0;
        float len = first;
        float t = 0.0;
        for (int k = 0; k < 8; k++) {
            float3 q = p + lamp * (t + len * 0.5);
            if (q.y > l.top || q.y < l.base) {
                break;
            }
            float fq;
            float hq;
            od += cloudDensity(m, u, l, q, lod, false, fq, hq, crease) * len;
            t += len;
            len *= 1.38;
        }
        dst.write(float4(od / l.scale, above / l.scale, 0.0, 0.0), uint3(column.x, uint(y), column.y));
        above += here * 0.5;
    }
}

/** Metres of cloud toward the sun and the sky, from the finest light box that reaches. */
static inline float2 cloudLightAt(CloudLight v, constant Uniforms& u, thread const CloudLayer& l, float3 p, float pick) {
    float2 off = abs(p.xz - float3(u.camPos).xz);
    float reach = max(off.x, off.y) * (1.0 + 0.12 * pick);
    float cell = kLightCell * l.scale;
    float half0 = cell * kLightAcross * 0.42;
    float3 q = float3(p.x + l.drift.x, (p.y - l.base) / (l.top - l.base), p.z + l.drift.y);
    float wide = cell * kLightAcross;
    if (reach < half0) {
        q.xz /= wide;
        return v.near.sample(cloudLightSampler, q).rg;
    }
    if (reach < half0 * 3.0) {
        q.xz /= wide * 3.0;
        return v.middle.sample(cloudLightSampler, q).rg;
    }
    if (reach < half0 * 9.0) {
        q.xz /= wide * 9.0;
        return v.far.sample(cloudLightSampler, q).rg;
    }
    float below = saturate(1.0 - q.y);
    return float2(250.0, 350.0) * below;
}

struct CloudLook {
    float3 sun;      // sunlight on a cloud, phase left out
    float3 sky;      // light from above
    float3 ground;   // light from below
    float3 lamp;     // where the sun or the moon stands
};

static inline CloudLook cloudLook(constant Uniforms& u, float3 sunDir) {
    CloudLook k;
    float rain = saturate(rainNow(u));
    float elev = sunDir.y;
    k.lamp = cloudLampDir(sunDir);
    // Clouds stay lit a while after sunset: they stand high enough to see it.
    float up = smoothstep(-0.11, 0.03, elev);
    float3 sun = sunColorFor(max(elev, 0.0));
    // By day a cloud is white, whatever tint the sunlight has on the ground.
    sun = mix(sun, float3(luma(sun)) * float3(0.985, 1.0, 1.02), 0.88 * saturate(elev * 2.6));
    // A low sun lights them through the evening's air: pink over orange.
    float dusk = saturate(1.0 - elev * 3.2);
    sun = mix(sun, float3(1.22, 0.60, 0.36), dusk * 0.55);
    k.sun = sun * up * mix(1.0, 0.16, rain);
    if (elev < -0.11) {
        float share = 0.5 + 0.5 * cos(u.moonPhase * (M_PI_F / 4.0));
        k.sun = float3(0.62, 0.74, 1.0) * (0.014 * (0.15 + 0.85 * share) * smoothstep(0.11, 0.30, -elev) * (1.0 - 0.8 * rain));
    }
    // Sky light inside a cloud has been scattered many times: it is much less
    // blue than the sky it came from.
    float3 over = skyRadiance(float3(0.0, 1.0, 0.0), sunDir, rain);
    float3 side = skyRadiance(normalize(float3(-sunDir.x, 0.35, -sunDir.z)), sunDir, rain);
    float3 sky = over * 0.55 + side * 0.45;
    k.sky = mix(float3(luma(sky)), sky, 0.70);
    float day = saturate(elev * 3.2);
    k.ground = (k.sun * max(elev, 0.0) * 0.55 + k.sky) * float3(0.20, 0.205, 0.19) * (0.4 + 0.6 * day);
    return k;
}

/** Whether a ray stays below or above all clouds. */
static inline bool cloudsMissed(CloudLayer l, float3 ro, float3 dir) {
    float low = l.base - (60.0 + 130.0 * l.rain) * l.scale;
    return (ro.y < low && dir.y < 0.0005) || (ro.y > l.top && dir.y > -0.0005);
}

/**
 * Light that reaches the eye from the clouds along a ray up to a distance, and
 * how much they cover (alpha). coarse widens the steps. where returns how far away they are: their
 * middle as the eye sees it, and where they begin.
 */
static inline float4 cloudMarch(CloudMaps m, CloudLight v, constant Uniforms& u, float3 ro, float3 dir,
                                float tTo, float3 sunDir, float jitter, float3 haze, float coarse, thread float2& where) {
    CloudLayer l = cloudLayer(u);
    where = float2(0.0);
    // Ray against the slab between base and top. The base swells a little.
    float low = l.base - (60.0 + 130.0 * l.rain) * l.scale;
    float tA = 0.0;
    float tB = 60000.0 * l.scale;
    if (abs(dir.y) < 1.0e-4) {
        if (ro.y < low || ro.y > l.top) {
            return float4(0.0);
        }
    } else {
        float t0 = (low - ro.y) / dir.y;
        float t1 = (l.top - ro.y) / dir.y;
        tA = max(min(t0, t1), 0.0);
        tB = min(max(t0, t1), tB);
    }
    tB = min(tB, tTo);
    if (tB <= tA) {
        return float4(0.0);
    }
    CloudLook look = cloudLook(u, sunDir);
    float mu = dot(dir, look.lamp);
    // Droplets throw light forward: bright rims in front of the sun. Light
    // scattered again and again forgets where it came from.
    float phase0 = mix(cloudHG(mu, 0.82), cloudHG(mu, -0.18), 0.32);
    float phase1 = mix(cloudHG(mu, 0.45), cloudHG(mu, -0.12), 0.45);
    float phase2 = mix(cloudHG(mu, 0.15), 0.25 / M_PI_F, 0.7);

    float quality = 64.0 / max(u.cloudSteps, 16.0) * coarse;
    // Only rays level with the deck need this many; short of steps, the clouds
    // far away dissolve into dots.
    int most = int(u.cloudSteps * 2.2);
    float metre = l.scale;
    float fineStep = 15.0 * metre * quality;
    float T = 1.0;
    float3 L = float3(0.0);
    float seen = 0.0;
    float front = -1.0;
    float t = tA + fineStep * jitter;
    float skin = 0.0;
    for (int i = 0; i < most && t < tB; i++) {
        float3 p = ro + dir * t;
        float lod = clamp(log2(max(t / metre, 1.0) / 3500.0), 0.0, 4.0);
        float f;
        float h;
        float crease;
        float d = cloudDensity(m, u, l, p, lod, true, f, h, crease);
        // Steps widen with the distance, like the texels of the sky map.
        float least = max(fineStep, t * 0.0065 * quality);
        if (d <= 0.004) {
            float stride = f < 0.0 ? max(-f * 300.0 * metre, max(least, t * 0.012 * quality)) : least;
            t += stride * (1.0 + 0.012 * float(i)) * (0.85 + 0.3 * jitter);
            continue;
        }
        // Around the eye the inside of a cloud is no even fog: denser and
        // thinner wisps drift past, and there is more light than a camera set
        // for the sunny side would show.
        float close = 1.0 - smoothstep(80.0 * metre, 480.0 * metre, t);
        float wisp = 0.5;
        if (close > 0.0) {
            float3 q = (p + float3(l.drift.x, 0.0, l.drift.y)) / l.scale;
            wisp = m.fine.sample(cloudSampler, q / (kFineTile * 0.8) + 0.31, level(0.0)).g;
            d *= mix(1.0, 0.12 + 1.9 * smoothstep(0.38, 0.72, wisp), close);
        }
        float dt = least * (1.0 + 1.8 * (1.0 - T));
        float2 od = cloudLightAt(v, u, l, p + look.lamp * (48.0 * metre), jitter);
        // The small heads shade each other: one more look right beside the
        // point, finer than the cells of the light box. Further in, where
        // little of the light gets out, the last look has to do.
        if (T > 0.3) {
            float fs;
            float hs;
            float cs;
            skin = cloudDensity(m, u, l, p + look.lamp * (30.0 * metre), lod, true, fs, hs, cs);
        }
        float tau = (od.x + (skin * 0.8 + d * 0.3) * 45.0) * kCloudSigma;
        float3 sun = look.sun * (exp(-tau) * phase0 * 11.0 + exp(-tau * 0.32) * phase1 * 6.5
                                 + exp(-tau * 0.09) * phase2 * 2.6 * float3(0.93, 0.99, 1.08));
        // Little light finds its way into the folds between two heads.
        float fold = mix(0.42, 1.0, crease);
        sun *= mix(0.55, 1.08, crease);
        float open = exp(-od.y * kCloudSigma * 0.22) * fold;
        // From below, a deck shows soft bellies: lighter where it bulges down.
        float belly = mix(mix(0.74, 0.50, l.rain), mix(1.15, 1.45, l.rain), crease);
        float3 sky = look.sky * (0.17 * belly + 0.95 * open)
                   + look.ground * ((1.0 - saturate(h * 1.6)) * 0.9 * belly);
        float3 S = sun + sky + look.sky * (close * (0.22 + 0.55 * wisp));
        // Right around the eye the fog is thinner than it should be, or a
        // flight through a cloud would be plain white.
        float thick = kCloudSigma * mix(0.28, 1.0, smoothstep(0.0, 520.0 * metre, t));
        float trans = exp(-d * thick * dt / metre);
        front = front < 0.0 ? t : front;
        float w = T * (1.0 - trans);
        L += w * S;
        seen += w * t;
        T *= trans;
        if (T < 0.03) {
            // What is left would look much the same.
            L /= 1.0 - T;
            seen /= 1.0 - T;
            T = 0.0;
            break;
        }
        t += dt;
    }
    float alpha = 1.0 - T;
    if (alpha > 0.0005) {
        float away = seen / max(alpha, 1.0e-4);
        where = float2(away, front);
        // Distance haze: far clouds sink into the sky colour at the horizon,
        // all the way before the march ends, or the deck stops at an edge.
        float metres = away / metre;
        float air = 1.0 - exp(-metres / mix(30000.0, 9000.0, l.rain));
        L = mix(L, haze * alpha, air);
        float gone = 1.0 - smoothstep(26000.0, 56000.0, metres);
        L *= gone;
        alpha *= gone;
    }
    return float4(L, alpha);
}

/** High thin ice cloud: fibres that catch the sun long after it has set. */
static inline float4 cirrusLayer(texture2d<float, access::sample> ice, constant Uniforms& u,
                                 float3 ro, float3 dir, float3 sunDir, float3 skyCol) {
    if (u.cirrus < 0.01 || dir.y < 0.015) {
        return float4(0.0);
    }
    float scale = max(u.cloudBase - 64.0, 60.0) / 1000.0;
    float t = (64.0 + 8200.0 * scale - ro.y) / dir.y;
    if (t <= 0.0) {
        return float4(0.0);
    }
    float2 xz = (ro.xz + dir.xz * t) / scale;
    float a = u.cloudDir;
    float2 along = float2(cos(a), sin(a));
    float2 across = float2(-along.y, along.x);
    xz += along * (u.cloudWind * 1.6 * u.time);
    float2 q = float2(dot(xz, along), dot(xz, across)) / kCirrusTile;
    float lod = clamp(log2(max(t / scale, 1.0) / 26000.0), 0.0, 5.0);
    float3 n = ice.sample(cloudSampler, q, level(lod)).rgb;
    float rain = saturate(rainNow(u));
    float cover = u.cirrus * (1.0 - rain * 0.7);
    float where = smoothstep(0.80 - cover * 0.75, 1.15 - cover * 0.45, n.b);
    // A second look at another size breaks the regular comb of the fibres.
    float3 n2 = ice.sample(cloudSampler, q.yx * float2(-2.7, 2.7) + 0.37, level(lod + 1.0)).rgb;
    float strands = smoothstep(0.28, 1.12, n.r) * (0.35 + 0.65 * n2.g);
    float dens = where * (0.60 * strands * smoothstep(0.15, 0.85, n.g) + 0.15 * n.g * n2.g + 0.10 * strands * n2.r);
    dens *= smoothstep(0.015, 0.14, dir.y);
    if (dens <= 0.002) {
        return float4(0.0);
    }
    float elev = sunDir.y;
    float mu = dot(dir, sunDir);
    float3 sun = sunColorFor(max(elev, 0.0)) * smoothstep(-0.16, 0.0, elev);
    sun = mix(sun, float3(luma(sun)), 0.6 * saturate(elev * 3.0));
    // Low sun: the sheet turns orange and pink.
    float dusk = saturate(1.0 - elev * 4.0);
    sun = mix(sun, sun * float3(1.15, 0.72, 0.62), dusk * 0.5);
    float3 amb = skyRadiance(float3(0.0, 1.0, 0.0), sunDir, rain) * 0.9;
    float3 col = sun * (0.85 + cloudHG(mu, 0.6) * 3.2) + amb;
    float alpha = 1.0 - exp(-dens * 1.3);
    float haze = 1.0 - exp(-t / scale / 60000.0);
    col = mix(col, skyCol, haze * 0.6);
    return float4(col * alpha, alpha);
}


// Blocks along each side of a cloud shadow texel, measured where the sun's
// ray enters the clouds.
constant float kShadeTexel = 10.0;

/**
 * Direction to dome position and back. The dome is an octahedral map of the
 * upper half of the sky, centre up, border on the horizon; near or above the
 * clouds it holds the whole sphere, because there are clouds below as well.
 */
static inline float2 domeUv(float3 d, bool full) {
    d /= abs(d.x) + abs(d.y) + abs(d.z);
    float2 p;
    if (full) {
        p = d.y >= 0.0 ? d.xz : (1.0 - abs(d.zx)) * select(float2(-1.0), float2(1.0), d.xz >= 0.0);
    } else {
        p = float2(d.x + d.z, d.x - d.z);
    }
    return p * 0.5 + 0.5;
}

static inline float3 domeDir(float2 uv, bool full) {
    float2 p = uv * 2.0 - 1.0;
    float2 xz = full ? p : float2(p.x + p.y, p.x - p.y) * 0.5;
    float y = 1.0 - abs(xz.x) - abs(xz.y);
    if (full && y < 0.0) {
        xz = (1.0 - abs(xz.yx)) * select(float2(-1.0), float2(1.0), xz >= 0.0);
    }
    return normalize(float3(xz.x, y, xz.y));
}

/**
 * The air in one direction. Looking down past the loaded world from high up,
 * the land shows through the haze, the clearer the steeper the look.
 */
static inline float3 airColour(constant Uniforms& u, float3 ro, float3 dir, float3 sunDir) {
    float rain = rainNow(u);
    float3 col = skyRadiance(dir, sunDir, rain);
    float high = smoothstep(90.0, 300.0, ro.y) * (1.0 - 0.7 * saturate(rain));
    if (dir.y < 0.0 && high > 0.0) {
        float day = saturate(sunDir.y * 3.2);
        float3 land = float3(0.062, 0.092, 0.118) * (0.06 + 0.94 * day);
        col = mix(col, land, high * 0.94 * exp(0.13 / min(dir.y, -1.0e-3)));
    }
    return col;
}

/** Sky with clouds in any direction; alpha is how much the clouds cover. */
static inline float4 skyAt(texture2d<float, access::sample> dome, constant Uniforms& u, float3 dir, float3 toSun) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    bool full = u.skyFull > 0.5;
    if (dir.y <= 0.0 && !full) {
        return float4(airColour(u, float3(u.camPos), dir, toSun), 0.0);
    }
    return dome.sample(s, domeUv(dir, full));
}

/**
 * Middle of the map of cloud shadows, in the plane of the cloud base. It
 * serves the ground around the camera, which is far below someone flying: with
 * a low sun the shadows there come from another part of the sky.
 */
static inline float2 shadeCentre(constant Uniforms& u, CloudLayer l, float2 lean) {
    float3 cam = float3(u.camPos);
    return cam.xz + lean * (l.base - min(cam.y, 160.0));
}

/** Share of the sun the clouds let through to a point. */
static inline float cloudShade(texture2d<float, access::sample> shade, constant Uniforms& u, float3 world, float3 toSun) {
    constexpr sampler s(coord::normalized, address::repeat, filter::linear);
    float strength = u.cloudShadows * smoothstep(0.08, 0.22, toSun.y) * (1.0 - saturate(rainNow(u)));
    if (strength < 0.01) {
        return 1.0;
    }
    CloudLayer l = cloudLayer(u);
    // Up in the clouds there is less and less of them left above.
    strength *= 1.0 - saturate((world.y - l.base) / (l.top - l.base));
    float2 lean = toSun.xz / toSun.y;
    float2 at = world.xz + lean * (l.base - world.y);
    float reach = kShadeTexel * float(shade.get_width());
    float2 off = abs(at - shadeCentre(u, l, lean));
    float fade = 1.0 - smoothstep(0.38, 0.46, max(off.x, off.y) / reach);
    return mix(1.0, shade.sample(s, at / reach).r, strength * fade);
}

/** The sky behind the clouds in one direction: air, Milky Way, northern lights and ice clouds. */
static inline float4 clearSky(texture2d<float, access::sample> ice, constant Uniforms& u, float3 ro, float3 dir,
                              float3 sunDir, float3 air) {
    float3 col = air;
    float nightW = saturate(-sunDir.y * 3.0) * (1.0 - saturate(rainNow(u)));
    if (nightW > 0.0 && dir.y > 0.0) {
        col += milkyWay(celestial(dir, sunDir)) * (u.stars * nightW * smoothstep(0.0, 0.3, dir.y));
        if (u.aurora > 0.01) {
            col += auroraGlow(dir, u.time) * (u.aurora * nightW);
        }
    }
    float4 ci = cirrusLayer(ice, u, ro, dir, sunDir, col);
    return float4(col * (1.0 - ci.a) + ci.rgb, ci.a * 0.5);
}

static inline float rayJitter(uint2 at, int turn) {
    return fract(52.9829189 * fract(dot(float2(at), float2(0.06711056, 0.00583715))) + float(turn & 1023) * 0.618034);
}

/**
 * The sky in a map of directions. Reflections and shafts read it, so they see
 * the clouds outside the screen too, and so does whatever fades into the sky.
 * A frame renews a sixteenth of what the water mirrors and a sixty-fourth of
 * the rest.
 *
 * <p>The clouds in view are drawn on the screen instead (cloudView): they hang
 * low enough to move as the player does, and a map of directions would smear
 * them. For those the second map keeps the sky without its clouds. Where no
 * clouds are drawn on the screen (under water, in the Nether and the End), a
 * sixteenth of the sky in view is renewed here as well.
 *
 * <p>One thread looks after a cell of 4x4 texels. A renewed texel is averaged
 * with what it held, with another step offset each time round: the grain of
 * the march averages out. After a jump of the time or a changed setting the
 * whole map follows within four frames, without averaging.
 */
constant uchar2 kCellOrder[16] = {
    uchar2(0, 0), uchar2(2, 2), uchar2(2, 0), uchar2(0, 2), uchar2(1, 1), uchar2(3, 3), uchar2(3, 1), uchar2(1, 3),
    uchar2(1, 0), uchar2(3, 2), uchar2(3, 0), uchar2(1, 2), uchar2(0, 1), uchar2(2, 3), uchar2(2, 1), uchar2(0, 3)
};

static inline bool domeOnScreen(float4x4 toWorld, float4x4 proj, float3 dir) {
    float4 clip = proj * float4(dot(dir, toWorld[0].xyz), dot(dir, toWorld[1].xyz), dot(dir, toWorld[2].xyz), 0.0);
    return clip.w > 0.0 && all(abs(clip.xy) < clip.w * 1.1);
}

/** Whether open sky shows in a direction, or close beside it. */
static inline bool domeSeen(texture2d<float, access::sample> depthTex, float4x4 toWorld, float4x4 proj, float3 dir) {
    constexpr sampler nearest(coord::normalized, address::clamp_to_edge, filter::nearest);
    float4 clip = proj * float4(dot(dir, toWorld[0].xyz), dot(dir, toWorld[1].xyz), dot(dir, toWorld[2].xyz), 0.0);
    if (clip.w <= 0.0 || any(abs(clip.xy) > clip.w * 1.1)) {
        return false;
    }
    float2 uv = clip.xy / clip.w * 0.5 + 0.5;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            if (unpackDepth(depthTex.sample(nearest, uv + float2(float(x), float(y)) * float2(0.006, 0.010))) > kOpenSky) {
                return true;
            }
        }
    }
    return false;
}

kernel void skyDome(
    texture2d<float, access::read_write> dome [[texture(0)]],
    texture2d<float, access::sample> weather [[texture(1)]],
    texture3d<float, access::sample> shape [[texture(2)]],
    texture3d<float, access::sample> fine [[texture(3)]],
    texture2d<float, access::sample> ice [[texture(4)]],
    texture3d<float, access::sample> light0 [[texture(5)]],
    texture3d<float, access::sample> light1 [[texture(6)]],
    texture3d<float, access::sample> light2 [[texture(7)]],
    texture2d<float, access::sample> depthTex [[texture(8)]],
    texture2d<float, access::read_write> clearDome [[texture(9)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint size = dome.get_width();
    if (gid.x >= size / 4 || gid.y >= size / 4) {
        return;
    }
    bool whole = u.skyWhole > 0.5;
    bool full = u.skyFull > 0.5;
    int phase = int(u.skyPhase);
    float4x4 toWorld = viewInv(u);
    float4x4 proj = projMatrix(u);
    float3 sunDir = normalize(float3(u.sunWorld));
    float3 ro = float3(u.camPos);
    int count = whole ? 4 : 1;
    bool clouds = u.cloudiness > 0.01;
    if (!whole) {
        float3 mid = domeDir((float2(gid * 4) + 2.0) / float(size), full);
        bool mirrored = u.skyMirror > 0.5 && mid.y > 0.0
            && domeOnScreen(toWorld, proj, float3(mid.x, -mid.y, mid.z));
        // In blocks of 8x8 cells, so that whole SIMD groups go home early
        // instead of waiting for the quarter of them that works.
        uint2 block = gid / 8;
        if (!mirrored && ((int(block.x + block.y * 2) + (phase >> 4)) & 3) != 0) {
            bool apart = clouds && u.worldKind < 0.5 && u.water < 0.5;
            if (apart || !domeSeen(depthTex, toWorld, proj, mid)) {
                return;
            }
        }
    }
    CloudMaps m = {weather, shape, fine};
    CloudLight v = {light0, light1, light2};
    for (int j = 0; j < count; j++) {
        int k = (phase + j * (16 / count)) & 15;
        uint2 texel = gid * 4 + uint2(kCellOrder[k]);
        float3 dir = domeDir((float2(texel) + 0.5) / float(size), full);
        if (u.worldKind > 0.5) {
            float4 other = float4(otherSky(u, dir), 0.0);
            dome.write(whole ? other : mix(other, dome.read(texel), u.skyKeep), texel);
            continue;
        }
        float3 air = airColour(u, ro, dir, sunDir);
        float4 now = clearSky(ice, u, ro, dir, sunDir, air);
        clearDome.write(whole ? now : mix(now, clearDome.read(texel), u.skyKeep), texel);
        if (clouds) {
            float2 where;
            float4 cl = cloudMarch(m, v, u, ro, dir, 1.0e6, sunDir, rayJitter(texel, phase >> 4), air, 1.5, where);
            now = float4(now.rgb * (1.0 - cl.a) + cl.rgb, max(now.a, cl.a));
        }
        dome.write(whole ? now : mix(now, dome.read(texel), u.skyKeep), texel);
    }
}

/**
 * How much sun comes through the clouds, on a grid that lies in the cloud
 * base and wraps around the camera. A coarse march is enough: far below the
 * cloud its shadow has no fine edge left.
 */
/** Share of the sun that the smoke of an explosion leaves, taken as a soft ball. */
static inline float smokeShade(constant Uniforms& u, float3 world, float3 toSun) {
    float open = 1.0;
    int count = min(int(explosionsNow(u) + 0.5), 4);
    for (int i = 0; i < count; i++) {
        int b = i * 8;
        float thick = u.explosionData[b + 7];
        float3 to = float3(u.explosionData[b], u.explosionData[b + 1], u.explosionData[b + 2]) - world;
        float along = dot(to, toSun);
        float r = u.explosionData[b + 4] * 1.35;
        if (along > -r && thick > 0.01) {
            float3 off = to - toSun * along;
            float inside = saturate(1.15 - dot(off, off) / (r * r));
            open *= exp(-thick * inside * saturate(along / r + 0.6));
        }
    }
    return open;
}

kernel void cloudShadeMap(
    texture2d<float, access::write> dst [[texture(0)]],
    texture2d<float, access::sample> weather [[texture(1)]],
    texture3d<float, access::sample> shape [[texture(2)]],
    texture3d<float, access::sample> fine [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    float size = float(dst.get_width());
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    float3 sun = normalize(float3(u.sunWorld));
    if (sun.y < 0.06) {
        dst.write(float4(1.0), gid);
        return;
    }
    CloudMaps m = {weather, shape, fine};
    CloudLayer l = cloudLayer(u);
    float2 centre = shadeCentre(u, l, sun.xz / sun.y) / kShadeTexel;
    float2 cell = float2(gid) + 0.5;
    cell += size * round((centre - cell) / size);
    float3 p = float3(cell.x * kShadeTexel, l.base, cell.y * kShadeTexel);
    constexpr int kSteps = 10;
    float len = (l.top - l.base) / sun.y / float(kSteps);
    float od = 0.0;
    for (int i = 0; i < kSteps; i++) {
        // Closer together near the base, where every cloud has a part.
        float s0 = float(i) / float(kSteps);
        float s1 = float(i + 1) / float(kSteps);
        float f;
        float h;
        float crease;
        float at = mix(s0 * s0, s1 * s1, 0.5) * float(kSteps);
        od += cloudDensity(m, u, l, p + sun * (len * at), 0.0, false, f, h, crease) * (s1 * s1 - s0 * s0);
    }
    dst.write(float4(exp(-od * float(kSteps) * len / l.scale * 0.008)), gid);
}

/** What the passes that draw the clouds in view need to know about the frame before. */
struct CloudStep {
    float4x4 wasInvView;
    float4x4 wasProj;
    float2 drift;   // blocks the clouds moved since, in xz
    float turn;     // counts frames: which pixel of 2x2 is drawn anew
    float restart;  // 1 when there is no frame before
    float halved;   // 1 when each frame draws every other block of rays only, 0 while the view turns
};

/** Whether the ray of a cell is drawn this frame, and which of its 2x2 pixels it drew last. */
static inline bool cloudCellFresh(constant CloudStep& st, uint2 cell, thread int& turn) {
    turn = int(st.turn);
    if (st.halved < 0.5) {
        return true;
    }
    bool now = ((cell.x / 8 + cell.y / 8 + uint(turn)) & 1u) == 0u;
    turn = (now ? turn : turn + 1023) >> 1;
    return now;
}

constant uchar2 kCloudTurn[4] = {uchar2(0, 0), uchar2(1, 1), uchar2(1, 0), uchar2(0, 1)};

/**
 * The clouds in view, one ray for each 2x2 pixels of the grid cloudResolve
 * fills, another one of them each time. Below ULTRA the blocks of rays take
 * turns, half of them each frame. A ray ends at the farthest thing
 * nearby, so that pixels at the edge of a tree find the clouds behind it.
 * dst: light the clouds send, already weighted, and cover; where: distance of
 * their middle and of their near side.
 */
kernel void cloudView(
    texture2d<float, access::write> dst [[texture(0)]],
    texture2d<float, access::sample> weather [[texture(1)]],
    texture3d<float, access::sample> shape [[texture(2)]],
    texture3d<float, access::sample> fine [[texture(3)]],
    texture2d<float, access::write> whereTex [[texture(4)]],
    texture3d<float, access::sample> light0 [[texture(5)]],
    texture3d<float, access::sample> light1 [[texture(6)]],
    texture3d<float, access::sample> light2 [[texture(7)]],
    texture2d<float, access::sample> depthTex [[texture(8)]],
    constant Uniforms& u [[buffer(0)]],
    constant CloudStep& st [[buffer(5)]],
    device uint* seen [[buffer(4)]],
    uint2 gid [[thread_position_in_grid]]
) {
    float2 size = float2(dst.get_width(), dst.get_height());
    if (any(float2(gid) >= size)) {
        return;
    }
    int turn;
    if (!cloudCellFresh(st, gid, turn)) {
        return;
    }
    float2 uv = (float2(gid) + 0.25 + 0.5 * float2(kCloudTurn[turn & 3])) / size;
    float3 ro = float3(u.camPos);
    float4x4 invProj = invMatrix(u);
    float3 dir = normalize((viewInv(u) * float4(normalize(viewPos(uv, 0.5, invProj)), 0.0)).xyz);
    if (cloudsMissed(cloudLayer(u), ro, dir)) {
        dst.write(float4(0.0), gid);
        whereTex.write(float4(0.0), gid);
        return;
    }
    float far = 0.0;
    float2 mid = (float2(gid) + 0.5) / size;
    for (int y = 0; y < 4 && far < kOpenSky; y++) {
        for (int x = 0; x < 4; x++) {
            float2 tap = mid + (float2(float(x), float(y)) - 1.5) * 0.52 / size;
            far = max(far, unpackDepth(depthTex.sample(depthSampler, tap)));
        }
    }
    bool open = far > kOpenSky;
    float3 sunDir = normalize(float3(u.sunWorld));
    CloudMaps m = {weather, shape, fine};
    CloudLight v = {light0, light1, light2};
    float2 where;
    float4 cl = cloudMarch(m, v, u, ro, dir, open ? 1.0e6 : length(viewPos(uv, far, invProj)), sunDir, rayJitter(gid, turn),
                           airColour(u, ro, dir, sunDir), 1.0, where);
    // Water beyond the loaded land has no depth of its own (seaTrace).
    if (cl.a > 0.004 && (!open || (dir.y < 0.0 && u.seaNear > 0.5))) {
        seen[2] = 1u;
    }
    dst.write(cl, gid);
    whereTex.write(float4(where, 0.0, 0.0), gid);
}

/** Sharper than bilinear, so that a picture carried from frame to frame stays crisp. */
static inline float4 sampleSharp(texture2d<float, access::sample> tex, float2 uv) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 size = float2(tex.get_width(), tex.get_height());
    float2 at = uv * size;
    float2 mid = floor(at - 0.5) + 0.5;
    float2 f = at - mid;
    float2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
    float2 w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
    float2 w2 = f * (0.5 + f * (2.0 - 1.5 * f));
    float2 w3 = f * f * (-0.5 + 0.5 * f);
    float2 w12 = w1 + w2;
    float2 p0 = (mid - 1.0) / size;
    float2 p3 = (mid + 2.0) / size;
    float2 p12 = (mid + w2 / w12) / size;
    float4 sum = tex.sample(s, float2(p12.x, p0.y)) * (w12.x * w0.y)
               + tex.sample(s, float2(p0.x, p12.y)) * (w0.x * w12.y)
               + tex.sample(s, p12) * (w12.x * w12.y)
               + tex.sample(s, float2(p3.x, p12.y)) * (w3.x * w12.y)
               + tex.sample(s, float2(p12.x, p3.y)) * (w12.x * w3.y);
    float weight = w12.x * w0.y + w0.x * w12.y + w12.x * w12.y + w3.x * w12.y + w12.x * w3.y;
    return max(sum / weight, 0.0);
}

/**
 * Puts the clouds in view together: a quarter of the pixels come from this
 * frame's rays, the others from the last picture, moved to where the clouds
 * stand now. What the fresh rays nearby rule out is not carried along.
 */
kernel void cloudResolve(
    texture2d<float, access::sample> fresh [[texture(0)]],
    texture2d<float, access::sample> whereTex [[texture(1)]],
    texture2d<float, access::sample> before [[texture(2)]],
    texture2d<float, access::write> dst [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    constant CloudStep& st [[buffer(5)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint2 size = uint2(dst.get_width(), dst.get_height());
    if (any(gid >= size)) {
        return;
    }
    int2 last = int2(fresh.get_width(), fresh.get_height()) - 1;
    int2 cell = min(int2(gid / 2), last);
    float4 here = fresh.read(uint2(cell));
    float4 low = here;
    float4 high = here;
    float away = here.a > 0.002 ? whereTex.read(uint2(cell)).x : 0.0;
    const int2 beside[4] = {int2(-1, 0), int2(1, 0), int2(0, -1), int2(0, 1)};
    for (int i = 0; i < 4; i++) {
        uint2 at = uint2(clamp(cell + beside[i], int2(0), last));
        float4 c = fresh.read(at);
        low = min(low, c);
        high = max(high, c);
        if (away <= 0.0 && c.a > 0.002) {
            away = whereTex.read(at).x;
        }
    }
    if (high.a < 0.002) {
        dst.write(float4(0.0), gid);
        return;
    }
    int drawn;
    bool now = cloudCellFresh(st, uint2(cell), drawn);
    uchar2 turn = kCloudTurn[drawn & 3];
    bool mine = now && all((gid & 1) == uint2(turn));
    float2 uv = (float2(gid) + 0.5) / float2(size);
    float3 dir = normalize((viewInv(u) * float4(normalize(viewPos(uv, 0.5, invMatrix(u))), 0.0)).xyz);
    float3 p = float3(u.camPos) + dir * away;
    p.xz += st.drift;
    float3 rel = p - st.wasInvView[3].xyz;
    float4 clip = st.wasProj * float4(dot(rel, st.wasInvView[0].xyz), dot(rel, st.wasInvView[1].xyz),
                                      dot(rel, st.wasInvView[2].xyz), 1.0);
    float2 was = clip.xy / max(clip.w, 1.0e-4) * 0.5 + 0.5;
    bool known = st.restart < 0.5 && clip.w > 0.0 && all(was > 0.0) && all(was < 1.0);
    if (!known) {
        constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
        float2 at = (float2(gid) - float2(turn)) * 0.5 + 0.5;
        dst.write(fresh.sample(s, at / float2(last + 1)), gid);
        return;
    }
    float4 slack = (high - low) * 0.15 + 0.004;
    float4 old = clamp(sampleSharp(before, was), max(low - slack, 0.0), high + slack);
    dst.write(mine ? mix(old, here, 0.35) : old, gid);
}

/**
 * Lays the clouds over the land they hang in front of: from above the deck,
 * inside it, and on peaks that reach into it. lightScene draws the clouds
 * before open sky itself.
 */
kernel void cloudOver(
    texture2d<float, access::read_write> lit [[texture(0)]],
    texture2d<float, access::sample> clouds [[texture(1)]],
    texture2d<float, access::sample> whereTex [[texture(2)]],
    texture2d<float, access::sample> depthTex [[texture(3)]],
    texture2d<float, access::sample> seaTex [[texture(4)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint2 size = uint2(lit.get_width(), lit.get_height());
    if (any(gid >= size)) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 uv = (float2(gid) + 0.5) / float2(size);
    float4 c = clouds.sample(s, uv);
    if (c.a < 0.003) {
        return;
    }
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    float sea = seaTex.sample(depthSampler, uv).r;
    if (depth > kOpenSky && sea <= 0.0) {
        return;
    }
    float2 where = whereTex.sample(depthSampler, uv).xy;
    float dist = depth > kOpenSky ? sea : length(viewPos(uv, depth, invMatrix(u)));
    // How much of the cloud lies on this side of the surface.
    float share = saturate((dist - where.y) / (2.0 * max(where.x - where.y, 0.0) + 1.0));
    if (share <= 0.0 || where.x <= 0.0) {
        return;
    }
    float cover = 1.0 - pow(1.0 - min(c.a, 0.999), share);
    float4 old = lit.read(gid);
    lit.write(float4(old.rgb * (1.0 - cover) + c.rgb * (cover / c.a), old.a), gid);
}

/**
 * Volumetric sun shafts.
 *
 * Marches each pixel toward the sun's screen position and counts how much of
 * that path is open sky. Runs at quarter resolution: shafts are low frequency,
 * and a per-pixel march at full resolution does not fit the frame budget.
 */
kernel void rayPass(
    texture2d<float, access::sample> depthTex [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    texture3d<float, access::sample> voxels [[texture(2)]],
    texture2d<float, access::sample> swellTex [[texture(3)]],
    texture2d<float, access::sample> skyTex [[texture(4)]],
    texture2d<float, access::sample> seaTex [[texture(5)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint w = dst.get_width();
    uint h = dst.get_height();
    if (gid.x >= w || gid.y >= h) {
        return;
    }
    float2 uv = (float2(gid) + 0.5) / float2(w, h);
    float3 sunDirW = normalize(float3(u.sunWorld));
    if (underwater(u)) {
        // Submerged: real volumetric light. Sun light that reaches a point in
        // the water column (the voxel sky light, so an overhang or a deep
        // trench really is darker) is scattered toward the camera with a
        // forward lobe, and the caustic web of the surface modulates it, so
        // the beams flicker the way light does under a wavy surface.
        bool shaftsEnabled = u.underwaterRays > 0.01 && sunDirW.y > 0.02 && voxelsReady(u);
        float depth = unpackDepth(depthTex.sample(depthSampler, uv));
        float4x4 invProj = invMatrix(u);
        float3 pos = viewPos(uv, depth, invProj);
        float sceneDist = depth > kOpenSky ? 64.0 : length(pos);
        float3 dir = normalize((viewInv(u) * float4(normalize(pos), 0.0)).xyz);
        float tEnd = min(sceneDist, 32.0);
        float mu = dot(dir, sunDirW);
        const float g = 0.62;
        float g2 = g * g;
        float phase = (1.0 - g2) / (4.0 * 3.14159265 * pow(max(1.0 + g2 - 2.0 * g * mu, 1e-4), 1.5));
        const int steps = 12;
        float dt = tEnd / float(steps);
        float jitter = hash21(uv * 311.7 + float2(u.time * 0.1, 0.0));
        float3 ro = float3(u.camPos);
        float3 dim = float3(u.voxelDim);
        float acc = 0.0;
        float t = dt * jitter;
        for (int i = 0; i < steps; i++) {
            float3 p = ro + dir * t;
            float3 v = worldToVoxel(u, p);
            float skyL = shaftsEnabled && voxelInside(v, dim)
                ? underwaterSkyVis(voxels, u, p, ro.y + u.camDepth, dim) : 0.0;
            float caus = caustics(p.xz + p.y * 0.35, u.time);
            float shaft = skyL * skyL * (0.30 + 0.70 * caus);
            acc += shaft * exp(-t * 0.055) * dt;
            // Six sparse volume probes are enough at quarter resolution. The
            // field is world anchored and drifts slowly, so these read as
            // suspended sediment rather than screen-space film grain.
            t += dt;
        }
        float out = shaftsEnabled
            ? acc / 32.0 * (0.18 + phase * 2.2) * u.underwaterRays * saturate(sunDirW.y * 4.0)
            : 0.0;
        dst.write(float4(out, 0.0, 0.0, 0.0), gid);
        return;
    }
    // Spray of waves slamming into walls (G: light it scatters, B: what it
    // lets through). Soft and a block or more across, so quarter resolution
    // is plenty; composite lights it.
    float2 spray = float2(0.0, 1.0);
    if (surfOn(u) && waterMapReady(u)) {
        float depthS = unpackDepth(depthTex.sample(depthSampler, uv));
        float3 posS = viewPos(uv, depthS, invMatrix(u));
        float3 rdS = normalize((viewInv(u) * float4(normalize(posS), 0.0)).xyz);
        float tEnd = depthS > kOpenSky ? 60.0 : length(posS);
        // A wave in front hides the spray behind it.
        float sea = seaTex.sample(depthSampler, uv).r;
        tEnd = sea > 0.0 ? min(tEnd, sea) : tEnd;
        spray = sprayVolume(swellTex, u, float3(u.camPos), rdS, tEnd, hash21(float2(gid) * 1.37));
    }
    float3 sun = sunScreenPos(u);
    if (sun.z < 0.5 || normalize(float3(u.sunWorld)).y < 0.02) {
        dst.write(float4(0.0, spray, 0.0), gid);
        return;
    }
    float2 delta = (sun.xy - uv);
    // Fade out well before the sun leaves the frame, or shafts pop on and off.
    float onScreen = saturate(1.0 - length(max(abs(sun.xy - 0.5) - 0.5, 0.0)) * 6.0);
    if (onScreen <= 0.001) {
        dst.write(float4(0.0, spray, 0.0), gid);
        return;
    }
    // Points at one depth: between them directions change like the screen does.
    float4x4 toWorldR = viewInv(u);
    float4x4 invProjR = invMatrix(u);
    float3 rayHere = (toWorldR * float4(viewPos(uv, 0.5, invProjR), 0.0)).xyz;
    float3 raySun = (toWorldR * float4(viewPos(sun.xy, 0.5, invProjR), 0.0)).xyz;
    const int steps = 24;
    delta /= float(steps);
    float2 p = uv;
    float weight = 1.0;
    float sum = 0.0;
    float total = 0.0;
    float jitter = hash21(uv * 411.7);
    p += delta * jitter;
    for (int i = 0; i < steps; i++) {
        p += delta;
        if (any(p < float2(0.0)) || any(p > float2(1.0))) {
            break;
        }
        float d = unpackDepth(depthTex.sample(depthSampler, p));
        // Clouds hold the light back too: shafts fall through their gaps.
        if (d > kOpenSky) {
            float along = (float(i) + 1.0 + jitter) / float(steps);
            sum += (1.0 - 0.85 * saturate(skyAt(skyTex, u, normalize(mix(rayHere, raySun, along)), sunDirW).a)) * weight;
        }
        total += weight;
        weight *= 0.94;
    }
    float shaft = total > 0.0 ? sum / total : 0.0;
    // Strongest looking straight at the sun, gone when it is behind you.
    float aim = saturate(1.0 - length(sun.xy - uv) * 1.15);

    // Is the sun disc itself actually visible, or is a block/mountain standing
    // in front of it? Glare and the disc must vanish the moment terrain
    // occludes the sun, not just fade with screen distance from it. A 3x3 tap
    // around the sun's own screen position (not this pixel's) turns a hard
    // pop into a soft edge as the sun grazes a silhouette. Every texel of this
    // pass recomputes the same value; it is one extra texture read at quarter
    // resolution and lets composite pick it up for free from the alpha channel
    // it already samples for the shaft.
    float2 texel = float2(u.invSize) * 2.0;
    float visible = 0.0;
    for (int ty = -1; ty <= 1; ty++) {
        for (int tx = -1; tx <= 1; tx++) {
            float2 tap = clamp(sun.xy + float2(tx, ty) * texel, 0.0, 1.0);
            float sd = unpackDepth(depthTex.sample(depthSampler, tap));
            visible += sd > kOpenSky ? 1.0 : 0.0;
        }
    }
    visible /= 9.0;
    // A cloud over the sun takes the glare with it.
    float veil = 1.0 - saturate(skyAt(skyTex, u, sunDirW, sunDirW).a);
    visible *= veil * veil;

    dst.write(float4(shaft * aim * onScreen, spray, visible), gid);
}

// ---------------------------------------------------------------- explosions
// ExplosionFx.java moves the parts of a blast (balls of fire and smoke, the
// ring of dust along the ground, the jets of thrown earth) and stops them at
// walls. Here they become one volume per blast: blastField fills it with the
// distance to the nearest part and what burns there, blastShade adds the light
// that reaches it, blastMarch walks the view rays through it with the cloud
// noise carving the billows, and blastOver lays the result over the lit frame.

constant int kBlastSlots = 4;           // blasts at a time, ExplosionFx.MAX
constant int kBlastCells = 64;          // cells along an edge of a blast's volume
constant int kBlastShadeCells = 32;

struct BlastBox {
    float4 centre;  // middle of the volume in the world, w age in seconds
    float4 extent;  // half its size, w size of the billows
    float4 anchor;  // where the billows hang: they travel with the cloud, w seed
    float4 dust;    // colour of the ground, w softness of the edge in blocks
    float4 info;    // first part, number of parts, depth of the billows, brightness of the fire
};

struct BlastPart {
    float4 a;       // one end, w its radius
    float4 b;       // the other end, w its radius
    float4 look;    // heat 0..1, density, share of dust, weight
};

struct BlastFrame {
    BlastBox boxes[4];
    BlastPart parts[1];
};

/**
 * Colour and brightness of something glowing, heat 0..1 for 900 to 3400 K:
 * Planck's law at three wavelengths. A cooling fireball goes from blinding
 * white over orange to a dull red by itself, and is dark soon after.
 */
static inline float3 blastGlow(float heat) {
    float kelvin = 900.0 + 2500.0 * saturate(heat);
    float3 x = 14388.0 / (float3(0.610, 0.549, 0.468) * kelvin);
    return exp(float3(10.45, 10.25, 10.00) - x);
}

static inline float blastDensity(float sd, float soft) {
    return smoothstep(0.0, 1.0, saturate(-sd / max(soft, 0.02)));
}

/** Position in the atlas of volumes, kept half a cell away from the next blast's. */
static inline float3 blastUvw(float3 cell, int slot, float cells) {
    float edge = 0.5 / cells;
    cell = clamp(cell, float3(edge), float3(1.0 - edge));
    return float3(cell.xy, (cell.z + float(slot)) / float(kBlastSlots));
}

kernel void blastField(
    texture3d<float, access::write> dst [[texture(0)]],
    constant Uniforms& u [[buffer(0)]],
    const device BlastFrame& blasts [[buffer(7)]],
    uint3 gid [[thread_position_in_grid]]
) {
    int slot = int(gid.z) / kBlastCells;
    const device BlastBox& box = blasts.boxes[slot];
    float3 cell = (float3(gid.x, gid.y, gid.z % uint(kBlastCells)) + 0.5) / float(kBlastCells);
    float3 p = box.centre.xyz + (cell * 2.0 - 1.0) * box.extent.xyz;
    float sd = 1.0e3;
    float weight = 1.0e-5;
    float3 look = float3(0.0);
    int first = int(box.info.x);
    int last = first + int(box.info.y);
    for (int i = first; i < last; i++) {
        float4 a = blasts.parts[i].a;
        float4 b = blasts.parts[i].b;
        float4 l = blasts.parts[i].look;
        float3 along = b.xyz - a.xyz;
        float3 to = p - a.xyz;
        float h = saturate(dot(to, along) / max(dot(along, along), 1.0e-4));
        float r = mix(a.w, b.w, h);
        float d = length(to - along * h) - r;
        // Balls that touch grow into each other.
        float k = 0.32 * r;
        float m = saturate(0.5 + 0.5 * (sd - d) / k);
        sd = mix(sd, d, m) - k * m * (1.0 - m);
        float w = l.w * exp(-2.6 * max(d / r + 1.0, 0.0));
        look += l.xyz * w;
        weight += w;
    }
    dst.write(float4(sd, look / weight), gid);
}

kernel void blastShade(
    texture3d<float, access::write> dst [[texture(0)]],
    texture3d<float, access::sample> field [[texture(1)]],
    texture3d<float, access::sample> voxels [[texture(2)]],
    constant Uniforms& u [[buffer(0)]],
    const device BlastFrame& blasts [[buffer(7)]],
    uint3 gid [[thread_position_in_grid]]
) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    int slot = int(gid.z) / kBlastShadeCells;
    const device BlastBox& box = blasts.boxes[slot];
    float3 cell = (float3(gid.x, gid.y, gid.z % uint(kBlastShadeCells)) + 0.5) / float(kBlastShadeCells);
    float3 p = box.centre.xyz + (cell * 2.0 - 1.0) * box.extent.xyz;
    float3 lamp = cloudLampDir(normalize(float3(u.sunWorld)));
    float soft = box.dust.w;
    // How deep in the smoke this point lies, as seen from the sun and the sky.
    float2 depth = float2(0.0);
    for (int way = 0; way < 2; way++) {
        float3 dir = way == 0 ? lamp : normalize(float3(0.2, 1.0, 0.1));
        float t = 0.0;
        float leap = 0.28 * box.extent.w + 0.10;
        for (int i = 0; i < 9; i++) {
            t += leap;
            float3 c = (p + dir * t - box.centre.xyz) / box.extent.xyz * 0.5 + 0.5;
            if (any(c < 0.0) || any(c > 1.0)) {
                break;
            }
            float4 f = field.sample(s, blastUvw(c, slot, float(kBlastCells)), level(0.0));
            depth[way] += blastDensity(f.x, soft + 0.2) * f.z * leap;
            leap *= 1.25;
        }
    }
    // Blocks in the way of the sun, and how much sky reaches this place at all.
    float open = 1.0;
    float sky = 1.0;
    if (voxelsReady(u)) {
        float3 dim = float3(u.voxelDim);
        float3 v = worldToVoxel(u, p);
        sky = voxelInside(v, dim) ? saturate(voxelFetch(voxels, v, dim).b * 1.15) : 1.0;
        for (int i = 1; i <= 14 && open > 0.05; i++) {
            open *= 1.0 - 0.85 * voxelOpacity(voxels, v + lamp * (float(i) * 1.1), dim);
        }
    }
    // Light from the fire inside, through the smoke around it.
    float glow = 0.0;
    int first = int(box.info.x);
    int last = first + int(box.info.y);
    for (int i = first; i < last; i++) {
        float heat = blasts.parts[i].look.x;
        if (heat < 0.12) {
            continue;
        }
        float4 a = blasts.parts[i].a;
        float d2 = dot(p - a.xyz, p - a.xyz);
        float r2 = a.w * a.w;
        glow += luma(blastGlow(heat * 0.8)) * r2 / (r2 + 1.6 * d2) * exp(-0.28 * sqrt(d2) / a.w);
    }
    dst.write(float4(exp(-0.62 * depth.x) * 0.72 + exp(-0.16 * depth.x) * 0.28, exp(-0.42 * depth.y) * sky,
                     min(glow, 60.0), open * smoothstep(0.02, 0.3, sky)), gid);
}

/** What one blast has at a point: density, heat, share of dust, how deep a crease. */
struct BlastSample {
    float density;
    float heat;
    float dust;
    float crease;
    float gap;      // distance to the cloud, for the length of the next step
};

static inline BlastSample blastAt(
    const device BlastBox& box, int slot, float3 p, float size,
    texture3d<float, access::sample> field,
    texture3d<float, access::sample> shapeTex,
    texture3d<float, access::sample> detailTex
) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    constexpr sampler tiled(coord::normalized, address::repeat, filter::linear, mip_filter::linear);
    BlastSample o;
    o.density = 0.0;
    o.heat = 0.0;
    o.dust = 0.0;
    o.crease = 0.0;
    float3 c = (p - box.centre.xyz) / box.extent.xyz * 0.5 + 0.5;
    if (any(c < 0.0) || any(c > 1.0)) {
        float3 out = max(abs(p - box.centre.xyz) - box.extent.xyz, 0.0);
        o.gap = max(length(out), 0.05) + 0.05;
        return o;
    }
    float4 f = field.sample(s, blastUvw(c, slot, float(kBlastCells)), level(0.0));
    float scale = box.extent.w;
    // Dust above 1 marks the thin jets, which the billows would tear apart.
    float amp = box.info.z * (1.0 - 0.82 * saturate(f.w - 1.0));
    o.gap = f.x - amp * 1.5;
    if (o.gap > 0.0 || f.z < 0.004) {
        o.gap = max(o.gap, 0.12);
        return o;
    }
    float age = box.centre.w;
    float3 q = (p - box.anchor.xyz) / scale;
    // The billows roll outward and up as long as the ball is hot.
    float3 seed = float3(box.anchor.w, box.anchor.w * 2.7, box.anchor.w * 5.3);
    float roll = 0.30 * (1.0 - exp(-age * 0.8)) + 0.018 * age;
    float3 at = q * 0.30 + seed - float3(0.0, roll, 0.0);
    float lod = log2(max(size / scale * 0.30 * 128.0, 1.0));
    float2 big = shapeTex.sample(tiled, at, level(lod)).rg;
    float2 fine = detailTex.sample(tiled, q * 0.85 + seed.zxy + float3(0.0, -roll * 1.7, 0.0), level(max(lod - 0.5, 0.0))).rg;
    float bumps = (big.r - 0.5) * 2.2 + (fine.r - 0.5) * 1.3;
    if (lod < 2.0) {
        float finest = detailTex.sample(tiled, q * 2.7 + seed.yzx - float3(0.0, roll * 3.0, 0.0), level(lod + 1.0)).r;
        bumps += (finest - 0.5) * 0.7 * (1.0 - 0.5 * lod);
    }
    float sd = f.x - amp * clamp(bumps, -1.8, 1.5);
    // Old smoke frays: the threads between the billows open up.
    float fray = saturate(age * 0.10);
    sd += amp * fray * ((0.55 - big.g) * 1.4 + 0.6 * (fine.g - 0.4));
    o.gap = max(sd, 0.0);
    o.density = blastDensity(sd, box.dust.w) * f.z;
    o.crease = saturate(0.45 - 0.75 * bumps);
    // Outside the ball has met cold air: soot over the glow, which shows
    // where the billows part.
    float inside = saturate(-sd / (0.42 * scale));
    o.heat = f.y * (0.56 + 0.34 * inside + 0.52 * o.crease + 0.34 * (fine.g - 0.45));
    o.dust = min(f.w, 1.0);
    return o;
}

kernel void blastMarch(
    texture2d<float, access::write> dst [[texture(0)]],
    texture2d<float, access::write> whereTex [[texture(1)]],
    texture2d<float, access::sample> depthTex [[texture(2)]],
    texture2d<float, access::sample> seaTex [[texture(3)]],
    texture3d<float, access::sample> field [[texture(4)]],
    texture3d<float, access::sample> shade [[texture(5)]],
    texture3d<float, access::sample> shapeTex [[texture(6)]],
    texture3d<float, access::sample> detailTex [[texture(7)]],
    constant Uniforms& u [[buffer(0)]],
    const device BlastFrame& blasts [[buffer(7)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint2 size = uint2(dst.get_width(), dst.get_height());
    if (any(gid >= size)) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 uv = (float2(gid) + 0.5) / float2(size);
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    float3 pos = viewPos(uv, min(depth, 0.9999), invMatrix(u));
    float reach = depth > kOpenSky ? 4000.0 : length(pos);
    float sea = seaTex.sample(depthSampler, uv).r;
    if (sea > 0.0) {
        reach = min(reach, sea);
    }
    float3 ro = float3(u.camPos);
    float3 rd = normalize((viewInv(u) * float4(normalize(pos), 0.0)).xyz);
    int count = min(int(explosionsNow(u) + 0.5), kBlastSlots);
    bool live[4];
    float tNear = 1.0e6;
    float tFar = 0.0;
    for (int i = 0; i < count; i++) {
        float3 toBox = (blasts.boxes[i].centre.xyz - ro) / rd;
        float3 wide = blasts.boxes[i].extent.xyz / abs(rd);
        float3 low = toBox - wide;
        float3 high = toBox + wide;
        float in = max(max(low.x, max(low.y, low.z)), 0.0);
        float out = min(min(high.x, min(high.y, high.z)), reach);
        live[i] = out > in;
        if (live[i]) {
            tNear = min(tNear, in);
            tFar = max(tFar, out);
        }
    }
    if (tFar <= tNear) {
        dst.write(float4(0.0), gid);
        whereTex.write(float4(0.0), gid);
        return;
    }
    float3 sunDir = normalize(float3(u.sunWorld));
    CloudLook look = cloudLook(u, sunDir);
    // Smoke scatters forward, and bright from every side.
    float mu = dot(rd, look.lamp);
    float phase = 0.62 + 0.55 * cloudHG(mu, 0.45) * 4.0;
    float pixel = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3) * 2.0;
    float jitter = rayJitter(gid, 0);
    float t = tNear + 0.25 * jitter;
    float trans = 1.0;
    float3 light = float3(0.0);
    float whereSum = 0.0;
    for (int i = 0; i < 144 && t < tFar && trans > 0.025; i++) {
        float3 p = ro + rd * t;
        float gap = 1.0e3;
        float sigma = 0.0;
        float3 scatter = float3(0.0);
        float finest = 1.0e3;
        float edge = 1.0e3;
        for (int k = 0; k < count; k++) {
            if (!live[k]) {
                continue;
            }
            const device BlastBox& box = blasts.boxes[k];
            BlastSample at = blastAt(box, k, p, pixel * t, field, shapeTex, detailTex);
            gap = min(gap, at.gap);
            finest = min(finest, box.extent.w);
            edge = min(edge, box.dust.w);
            if (at.density < 0.002) {
                continue;
            }
            float3 c = (p - box.centre.xyz) / box.extent.xyz * 0.5 + 0.5;
            float4 lit = shade.sample(s, blastUvw(c, k, float(kBlastShadeCells)), level(0.0));
            float ao = 1.0 - 0.72 * at.crease;
            // Soot swallows most of the light that meets it, dust little.
            float3 albedo = mix(float3(0.17, 0.16, 0.155), box.dust.rgb, at.dust);
            albedo *= 1.0 - 0.75 * smoothstep(0.10, 0.45, at.heat);
            float3 in = look.sun * (lit.r * lit.a * phase * mix(ao, 1.0, 0.35)) + look.sky * (lit.g * ao * 0.95 + 0.012);
            in += float3(1.0, 0.43, 0.13) * (lit.b * 0.60 * box.info.w * mix(ao, 1.0, 0.5));
            float3 fire = blastGlow(at.heat) * box.info.w * smoothstep(0.02, 0.16, at.heat);
            scatter += at.density * (albedo * in + fire);
            sigma += at.density;
        }
        float dt;
        if (sigma < 0.002) {
            dt = clamp(gap * 0.75, 0.05 + 0.0012 * t, 6.0);
        } else {
            // Shorter than the edge of the billows is soft, or its layers show.
            dt = clamp(0.38 / sigma, 0.022 * finest + 0.0010 * t, 0.55 * edge + 0.03 + 0.0010 * t);
            // Uneven steps, or their ends draw rings through the smoke.
            dt *= 0.70 + 0.60 * fract(jitter + float(i) * 0.618034);
            dt = min(dt, tFar - t + 1.0e-3);
            float through = exp(-sigma * dt);
            light += trans * (1.0 - through) * scatter / sigma;
            whereSum += trans * (1.0 - through) * t;
            trans *= through;
        }
        t += dt;
    }
    float cover = trans < 0.03 ? 1.0 : 1.0 - trans;
    dst.write(float4(light, cover), gid);
    whereTex.write(float4(cover > 0.01 ? whereSum / max(1.0 - trans, 0.01) : 0.0), gid);
}

/** Lays the blasts, marched at half size, over the lit frame. */
kernel void blastOver(
    texture2d<float, access::read_write> lit [[texture(0)]],
    texture2d<float, access::sample> blast [[texture(1)]],
    texture2d<float, access::sample> whereTex [[texture(2)]],
    texture2d<float, access::sample> depthTex [[texture(3)]],
    texture2d<float, access::sample> seaTex [[texture(4)]],
    texture2d<float, access::write> distanceTex [[texture(5)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint2 size = uint2(lit.get_width(), lit.get_height());
    if (any(gid >= size)) {
        return;
    }
    float2 uv = (float2(gid) + 0.5) / float2(size);
    float2 low = float2(blast.get_width(), blast.get_height());
    float4x4 invProj = invMatrix(u);
    float d0 = unpackDepth(depthTex.sample(depthSampler, uv));
    float z0 = d0 > kOpenSky ? 4000.0 : -viewPos(uv, d0, invProj).z;
    float2 lc = uv * low - 0.5;
    float2 base = floor(lc);
    float2 f = lc - base;
    float4 sum = float4(0.0);
    float where = 0.0;
    float weight = 0.0;
    for (int j = 0; j < 2; j++) {
        for (int i = 0; i < 2; i++) {
            float2 at = (clamp(base + float2(i, j), float2(0.0), low - 1.0) + 0.5) / low;
            float d = unpackDepth(depthTex.sample(depthSampler, at));
            float z = d > kOpenSky ? 4000.0 : -viewPos(at, d, invProj).z;
            float w = (i == 0 ? 1.0 - f.x : f.x) * (j == 0 ? 1.0 - f.y : f.y) + 1.0e-3;
            float far = whereTex.sample(depthSampler, at).r;
            // Smoke in front of both surfaces is the same whatever stands behind.
            bool front = far > 0.0 && far < 0.8 * min(z, z0);
            w *= front ? 1.0 : 1.0 / (1.0 + 40.0 * abs(z - z0) / max(z0, 0.1));
            sum += blast.sample(depthSampler, at) * w;
            where += far * w;
            weight += w;
        }
    }
    sum /= weight;
    where /= weight;
    float sea = seaTex.sample(depthSampler, uv).r;
    distanceTex.write(float4(sum.a > 0.4 ? where : sea), gid);
    if (sum.a < 0.002 && sum.r < 0.0005) {
        return;
    }
    float4 old = lit.read(gid);
    if (underwater(u) && u.underwater > 0.01) {
        // The water between the camera and the blast swallows its light, red
        // first, and puts its own glow in front, as it does for all else.
        float3 sigmaA;
        float3 sigmaS;
        float3 tint;
        underwaterMedium(u, 1.08, sigmaA, sigmaS, tint);
        float3 clear = mix(float3(1.0), exp(-where * (sigmaA + sigmaS)), saturate(u.underwater));
        sum.rgb = sum.rgb * clear + old.rgb * (1.0 - clear) * sum.a;
    }
    lit.write(float4(old.rgb * (1.0 - sum.a) + sum.rgb, old.a * (1.0 - sum.a)), gid);
}

/** Share of the light of a lamp in the world that gets past the blocks to a point. */
static inline float lampReaches(texture3d<float, access::sample> voxels, constant Uniforms& u, float3 world, float3 normal,
                                float3 lamp, int most) {
    if (!voxelsReady(u)) {
        return 1.0;
    }
    float3 dim = float3(u.voxelDim);
    float3 from = worldToVoxel(u, world + normal * 0.06);
    float3 dir = lamp - world;
    float away = length(dir);
    dir /= max(away, 1.0e-3);
    int3 cell = int3(floor(from));
    int3 own = cell;
    int3 stride = int3(sign(dir));
    float3 slope = 1.0 / max(abs(dir), 1.0e-6);
    float3 next = select(from - float3(cell), float3(cell) + 1.0 - from, dir > 0.0) * slope;
    float open = 1.0;
    float t = 0.0;
    for (int i = 0; i < most; i++) {
        // The last blocks before the lamp are the ones a blast tears away.
        if (t > away - 2.2) {
            break;
        }
        if (any(cell < int3(0)) || any(float3(cell) >= dim)) {
            break;
        }
        if (any(cell != own)) {
            float solid = voxelOpacity(voxels, float3(cell) + 0.5, dim);
            open *= solid > 0.9 ? 0.0 : 1.0 - 0.6 * solid;
            if (open < 0.02) {
                return 0.0;
            }
        }
        t = min(next.x, min(next.y, next.z));
        if (next.x <= t) {
            cell.x += stride.x;
            next.x += slope.x;
        } else if (next.y <= t) {
            cell.y += stride.y;
            next.y += slope.y;
        } else {
            cell.z += stride.z;
            next.z += slope.z;
        }
    }
    return open;
}

/** Light of the blasts on a surface; blocks throw shadows in it. */
static inline float3 explodeLight(
    constant Uniforms& u,
    texture3d<float, access::sample> voxels,
    float3 world,
    float3 worldNormal,
    float3 viewDir,
    float3 albedoLin
) {
    float n = explosionsNow(u);
    if (n < 0.5) {
        return float3(0.0);
    }
    int count = min(int(n + 0.5), kBlastSlots);
    float3 extra = float3(0.0);
    for (int i = 0; i < count; i++) {
        int b = i * 8;
        float power = u.explosionData[b + 5];
        if (power < 0.02) {
            continue;
        }
        float3 centre = float3(u.explosionData[b], u.explosionData[b + 1] + 0.8, u.explosionData[b + 2]);
        float3 L = centre - world;
        float d2 = dot(L, L);
        float size = u.explosionData[b + 4];
        // Ends where it no longer shows, so the far land need not look for its shadow.
        float strength = power * size * size / (size * size + d2) - 0.012;
        if (strength <= 0.0) {
            continue;
        }
        float3 dir = L * rsqrt(max(d2, 0.05));
        float facing = saturate(dot(worldNormal, dir) * 0.85 + 0.15);
        strength *= lampReaches(voxels, u, world, worldNormal, centre, 40);
        float3 colour = mix(float3(1.0, 0.42, 0.12), float3(1.0, 0.86, 0.66), u.explosionData[b + 6]);
        extra += colour * strength * (albedoLin * facing
            + 0.10 * pow(saturate(dot(reflect(-dir, worldNormal), viewDir)), 28.0));
    }
    return extra;
}

/** The shock front bends the light: a ring that runs out from a fresh blast. */
static inline float2 explodeWarp(constant Uniforms& u, float2 uv) {
    float n = explosionsNow(u);
    if (n < 0.5) {
        return uv;
    }
    int count = min(int(n + 0.5), kBlastSlots);
    float4x4 toWorld = viewInv(u);
    float2 outUv = uv;
    float aspect = u.invSize.y / max(u.invSize.x, 1e-6);
    for (int i = 0; i < count; i++) {
        int b = i * 8;
        float age = u.explosionData[b + 3];
        if (age > 0.30) {
            continue;
        }
        float3 rel = float3(u.explosionData[b], u.explosionData[b + 1], u.explosionData[b + 2]) - float3(u.camPos);
        float3 view = float3(dot(rel, toWorld[0].xyz), dot(rel, toWorld[1].xyz), dot(rel, toWorld[2].xyz));
        if (view.z >= -0.02) {
            continue;
        }
        float4 clip = projMatrix(u) * float4(view, 1.0);
        if (clip.w <= 0.001) {
            continue;
        }
        float2 at = clip.xy / clip.w * 0.5 + 0.5;
        // Fast at first, then the speed of sound, slowed down to be seen.
        float front = u.explosionData[b + 4] * 1.2 + 110.0 * age;
        float radius = front / max(length(rel), 1.0) * 0.5 * projMatrix(u)[1][1];
        float2 d = (uv - at) * float2(aspect, 1.0);
        float dist = length(d);
        float ring = 1.0 - saturate(abs(dist - radius) / (0.02 + 0.05 * radius));
        ring *= ring * saturate(1.0 - age / 0.30);
        float2 dir = dist > 1e-4 ? d / dist : float2(0.0);
        outUv += dir * float2(1.0 / max(aspect, 1e-4), 1.0) * ring * 0.010 * u.explosionStrength;
    }
    return clamp(outUv, float2(0.0), float2(1.0));
}

// ----------------------------------------------------------------- lightning
// LightningFx.java grows the channel. glowVertex and glowFragment draw it, and
// the sparks of explosions, as lines of light: a core at least a pixel wide
// and a soft hem around it; the bloom does the rest.

struct GlowLine {
    float4 a;       // one end in the world, w radius of the core
    float4 b;       // the other end, w radius there
    float4 colour;  // w 1 for lightning, which clouds swallow, 0 for sparks
};

constant int kBoltPieces = 256;         // straight pieces of a channel, LightningFx.PIECES

struct GlowPoint {
    float4 at [[position]];
    float across;
    float away;
    float height;
    float thin;
    float3 colour [[flat]];
    float bolt [[flat]];
};

static inline float3 toView(constant Uniforms& u, float3 world) {
    float4x4 toWorld = viewInv(u);
    float3 rel = world - float3(u.camPos);
    return float3(dot(rel, toWorld[0].xyz), dot(rel, toWorld[1].xyz), dot(rel, toWorld[2].xyz));
}

vertex GlowPoint glowVertex(
    const device GlowLine* lines [[buffer(1)]],
    constant Uniforms& u [[buffer(0)]],
    uint corner [[vertex_id]],
    uint which [[instance_id]]
) {
    GlowPoint o;
    GlowLine line = lines[which];
    float3 a = toView(u, line.a.xyz);
    float3 b = toView(u, line.b.xyz);
    const float near = -0.06;
    o.across = 0.0;
    o.away = 0.0;
    o.height = 0.0;
    o.thin = 1.0;
    o.colour = line.colour.rgb;
    o.bolt = line.colour.w;
    if (a.z > near && b.z > near) {
        o.at = float4(0.0, 0.0, -2.0, 1.0);
        return o;
    }
    if (a.z > near) {
        a = mix(b, a, (near - b.z) / (a.z - b.z));
    } else if (b.z > near) {
        b = mix(a, b, (near - a.z) / (b.z - a.z));
    }
    float4x4 proj = projMatrix(u);
    float4 ca = proj * float4(a, 1.0);
    float4 cb = proj * float4(b, 1.0);
    float2 pa = ca.xy / ca.w * 0.5 / float2(u.invSize);
    float2 pb = cb.xy / cb.w * 0.5 / float2(u.invSize);
    float2 along = pb - pa;
    float len = length(along);
    along = len > 1.0e-4 ? along / len : float2(1.0, 0.0);
    float2 side = float2(-along.y, along.x);
    bool end = (corner & 1u) != 0u;
    float hand = (corner & 2u) != 0u ? 1.0 : -1.0;
    float3 view = end ? b : a;
    float4 clip = end ? cb : ca;
    // Width in pixels. A line thinner than a pixel stays one wide and dims.
    float radius = (end ? line.b.w : line.a.w) * proj[1][1] / max(-view.z, 0.05) * 0.5 / u.invSize.y;
    float least = 0.55 * max(1.0 / (u.invSize.y * 1080.0), 1.0);
    o.thin = min(radius / least, 1.0);
    radius = max(radius, least);
    float2 p = (end ? pb : pa) + side * hand * radius * 3.0 + along * (end ? 1.0 : -1.0) * radius * 0.6;
    o.at = float4(p * 2.0 * float2(u.invSize), 0.5, 1.0);
    // The frame is stored upside down compared to clip space in Metal.
    o.at.y = -o.at.y;
    o.across = hand * 3.0;
    o.away = length(view);
    o.height = (viewInv(u) * float4(view, 0.0)).y + u.camPos[1];
    return o;
}

/** Share of the light of a stroke that comes through weather over a distance. */
static inline float stormAir(constant Uniforms& u, float away) {
    return exp(-away * (0.00035 + 0.0011 * saturate(rainNow(u))));
}

fragment float4 glowFragment(
    GlowPoint in [[stage_in]],
    texture2d<float, access::sample> depthTex [[texture(0)]],
    texture2d<float, access::sample> seaTex [[texture(1)]],
    texture2d<float, access::sample> clouds [[texture(2)]],
    constant Uniforms& u [[buffer(0)]]
) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 uv = in.at.xy * float2(u.invSize) / max(u.lightScale, 0.05);
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    float reach = depth > kOpenSky ? 1.0e6 : length(viewPos(uv, depth, invMatrix(u)));
    float sea = seaTex.sample(depthSampler, uv).r;
    if (sea > 0.0) {
        reach = min(reach, sea);
    }
    if (in.away > reach + 0.15) {
        discard_fragment();
    }
    float x = abs(in.across);
    float core = 1.0 - smoothstep(0.55, 1.25, x);
    float hem = exp(-x * x * 0.9) * 0.10;
    float3 light = in.colour * in.thin * (core + hem);
    if (in.bolt > 0.5) {
        CloudLayer l = cloudLayer(u);
        // Up in the cloud only a glow is left of the channel.
        float cloud = clouds.sample(s, uv).a;
        float up = smoothstep(l.base - 20.0 * l.scale, l.base + 60.0 * l.scale, in.height);
        bool under = u.camPos[1] < l.base;
        light *= under ? 1.0 - saturate(cloud * 1.02) * up : 1.0 - 0.97 * cloud;
        light *= stormAir(u, in.away);
    }
    return float4(light, 0.0);
}

/** Flash of the strokes in the uniforms: xyz where they hit, w how bright now. */
static inline float4 boltAt(constant Uniforms& u, int i) {
    return float4(u.boltData[i * 4], u.boltData[i * 4 + 1], u.boltData[i * 4 + 2], u.boltData[i * 4 + 3]);
}

constant float3 kBoltColour = float3(0.56, 0.71, 1.0);

/** Light of the lightning on a surface: a long lamp from the ground to the clouds. */
static inline float3 boltLight(
    constant Uniforms& u,
    texture3d<float, access::sample> voxels,
    float3 world,
    float3 worldNormal,
    float3 mirrorNormal,
    float3 viewDir,
    float3 albedoLin,
    float gloss,
    float open
) {
    float3 extra = float3(0.0);
    for (int i = 0; i < 2; i++) {
        float4 bolt = boltAt(u, i);
        if (bolt.w < 0.004) {
            continue;
        }
        float2 flat = bolt.xz - world.xz;
        float away = length(flat);
        float top = max(u.cloudBase - 20.0, bolt.y + 40.0);
        // Most of the light comes from the stretch about as high up as it is far.
        float3 lamp = float3(bolt.x, clamp(world.y + 0.55 * away + 6.0, bolt.y, top), bolt.z);
        if (u.boltKind[i] < -0.5) {
            lamp.y = top;
        }
        float3 L = normalize(lamp - world);
        float strength = bolt.w * 5.5 / (1.0 + away * 0.045) * stormAir(u, away);
        float facing = saturate(dot(worldNormal, L));
        float seen = facing > 0.0 ? lampReaches(voxels, u, world, worldNormal, lamp, 44) : 0.0;
        // The lit clouds light everything a little, from above.
        float around = (0.16 + 0.10 * worldNormal.y) * open;
        extra += kBoltColour * albedoLin * strength * (facing * seen + around);
        // Mirrored in water and on wet ground: the glance that comes closest to
        // the channel.
        if (gloss > 0.01) {
            float3 r = reflect(-viewDir, mirrorNormal);
            float2 way = r.xz;
            float along = max(dot(flat, way) / max(dot(way, way), 1.0e-4), 0.0);
            float miss = length(flat - way * along);
            float high = world.y + r.y * along;
            float spread = 1.0 + 0.05 * along;
            float streak = exp(-miss * miss / (spread * spread)) * step(bolt.y - 1.0, high) * step(high, top);
            extra += kBoltColour * bolt.w * gloss * open * (streak * 7.0 / spread + 0.25);
        }
    }
    return extra;
}

struct SkyPoint {
    float4 at [[position]];
};

vertex SkyPoint flashVertex(uint corner [[vertex_id]]) {
    SkyPoint o;
    o.at = float4(corner == 1u ? 3.0 : -1.0, corner == 2u ? 3.0 : -1.0, 0.5, 1.0);
    return o;
}

/** What a stroke lights up: the clouds from inside, and the rain between here and there. */
fragment float4 flashFragment(
    SkyPoint in [[stage_in]],
    texture2d<float, access::sample> depthTex [[texture(0)]],
    texture2d<float, access::sample> seaTex [[texture(1)]],
    texture2d<float, access::sample> clouds [[texture(2)]],
    texture3d<float, access::sample> shapeTex [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    const device GlowLine* lines [[buffer(1)]]
) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    constexpr sampler tiled(coord::normalized, address::repeat, filter::linear, mip_filter::linear);
    float2 uv = in.at.xy * float2(u.invSize) / max(u.lightScale, 0.05);
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    float3 pos = viewPos(uv, min(depth, 0.9999), invMatrix(u));
    float sea = seaTex.sample(depthSampler, uv).r;
    bool sky = depth > kOpenSky && sea <= 0.0;
    float reach = sky ? 1.0e6 : (sea > 0.0 ? sea : length(pos));
    float3 ro = float3(u.camPos);
    float3 rd = normalize((viewInv(u) * float4(normalize(pos), 0.0)).xyz);
    CloudLayer l = cloudLayer(u);
    float4 cloud = clouds.sample(s, uv);
    float3 light = float3(0.0);
    for (int i = 0; i < 2; i++) {
        float4 bolt = boltAt(u, i);
        if (bolt.w < 0.004) {
            continue;
        }
        if (sky && cloud.a > 0.01) {
            float deck = l.base + 40.0 * l.scale;
            float t = abs(rd.y) > 0.004 ? (deck - ro.y) / rd.y : -1.0;
            if (t <= 0.0 || t > 9000.0) {
                t = 9000.0;
            }
            float2 at = ro.xz + rd.xz * t;
            bool inside = u.boltKind[i] < -0.5;
            float d = length(at - bolt.xz) / ((260.0 * l.scale + 60.0) * (inside ? 2.6 : 1.0));
            float heart = 1.0 / (1.0 + 5.0 * d * d);
            float wide = exp(-0.55 * d);
            // Thick billows stay dark against the thin places between them.
            float3 q = float3(at.x - l.drift.x, 0.37 * l.base, at.y - l.drift.y) / (1500.0 * l.scale);
            float lod = log2(max(t * 0.0012 / (1500.0 * l.scale) * 128.0 / max(abs(rd.y), 0.05), 1.0));
            float2 n = shapeTex.sample(tiled, q, level(lod)).rg * 0.7 + shapeTex.sample(tiled, q * 2.7 + 0.31, level(lod + 1.4)).rg * 0.3;
            float thin = 0.22 + 2.4 * pow(saturate(1.25 - n.r - 0.25 * n.g), 2.2);
            light += kBoltColour * cloud.a * bolt.w * (0.72 * heart + 0.14 * wide) * thin * exp(-t * 0.00012);
        }
        // The air glows around the channel, more in rain: what a haze scatters
        // from a line of light falls with one over the distance to it.
        if (u.boltKind[i] > -0.5) {
            const device GlowLine* channel = lines + int(u.boltKind[i] + 0.5);
            float near = 1.0e6;
            float along = 0.0;
            float3 a = channel[0].a.xyz - ro;
            for (int k = 0; k < kBoltPieces; k += 8) {
                // Closest approach of the view ray and one stretch of the channel.
                float3 e = channel[k + 7].b.xyz - ro - a;
                float ed = dot(e, rd);
                float ee = dot(e, e);
                float q = saturate((dot(a, rd) * ed - dot(a, e)) / max(ee - ed * ed, 1.0e-3));
                float t = clamp(dot(a + e * q, rd), 0.0, reach);
                float d = length(a + e * q - rd * t);
                if (d < near) {
                    near = d;
                    along = t;
                }
                a += e;
            }
            float high = ro.y + rd.y * along;
            float under = 1.0 - smoothstep(l.base, l.base + 80.0 * l.scale, high);
            float air = (0.35 + 0.65 * saturate(rainNow(u))) * stormAir(u, along);
            light += kBoltColour * bolt.w * air * under * (0.75 / (1.0 + near * near * 0.30) + 0.22 / (1.0 + near * 0.10));
        }
    }
    return float4(light, 0.0);
}

/**
 * Half resolution lighting probes: sun shadow, occlusion and bounce light.
 *
 * <p>These terms are the expensive part of the frame (voxel marches per pixel)
 * and they carry little high frequency detail of their own; the geometry edges
 * come from the depth buffer at full resolution when they are sampled back.
 * Each probe texel evaluates the full resolution pixel at twice its index, so
 * the upsample can compare depths without storing them twice.
 */
/**
 * Whether this pixel of the frame captured before the translucent terrain
 * can show through the side of falling or flowing water: that water stands
 * in front of it here, or close enough for the sheet's bend to reach it.
 * The passes that light the captured frame skip every other pixel.
 */
static inline bool behindFallNeeded(
    texture2d<float, access::sample> frontDepth,
    texture2d<float, access::sample> backDepth,
    texture2d<uint, access::read> waterMap,
    constant Uniforms& u,
    float2 uv
) {
    if (!waterMapReady(u) || !opaqueReady(u) || underwater(u)) {
        return false;
    }
    float4x4 invProj = invMatrix(u);
    float4x4 toWorld = viewInv(u);
    float4x4 proj = projMatrix(u);
    // The bend is at most about 0.016 x fallWobble x the projection scale.
    float2 r = 0.02 * max(u.fallWobble, 0.3) * float2(proj[0][0], proj[1][1]);
    for (int k = 0; k < 5; k++) {
        float2 o = k == 0 ? float2(0.0) : k == 1 ? float2(r.x, 0.0) : k == 2 ? float2(-r.x, 0.0)
            : k == 3 ? float2(0.0, r.y) : float2(0.0, -r.y);
        float2 q = clamp(uv + o, float2(0.0), float2(1.0));
        float fd = unpackDepth(frontDepth.sample(depthSampler, q));
        if (fd > kOpenSky) {
            continue;
        }
        float bd = unpackDepth(backDepth.sample(depthSampler, q));
        float3 fp = viewPos(q, fd, invProj);
        if (bd <= kOpenSky && length(viewPos(q, bd, invProj)) < length(fp) + 0.05) {
            continue;
        }
        float3 fw = (toWorld * float4(fp, 1.0)).xyz;
        for (int d = 0; d < 4; d++) {
            float2 e = d == 0 ? float2(0.3, 0.0) : d == 1 ? float2(-0.3, 0.0) : d == 2 ? float2(0.0, 0.3) : float2(0.0, -0.3);
            WaterColumn c = waterColumnAt(waterMap, u, fw.xz + e);
            if (c.valid && (c.falling || (c.flowing && fw.y < c.top - 0.15))) {
                return true;
            }
        }
    }
    return false;
}

kernel void probePass(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::sample> depthTex [[texture(1)]],
    texture3d<float, access::sample> voxels [[texture(2)]],
    texture2d<float, access::sample> entityShadowTex [[texture(3)]],
    texture2d<float, access::write> probeA [[texture(4)]],
    texture2d<float, access::write> probeB [[texture(5)]],
    texture2d<float, access::sample> atlas [[texture(6)]],
    texture3d<uint, access::read> plantIds [[texture(7)]],
    texture2d<uint, access::read> waterMap [[texture(8)]],
    texture2d<float, access::sample> frontDepth [[texture(9)]],
    constant Uniforms& u [[buffer(0)]],
    const device float4* plantModels [[buffer(1)]],
    constant float& passKind [[buffer(3)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint w = probeA.get_width();
    uint h = probeA.get_height();
    if (gid.x >= w || gid.y >= h) {
        return;
    }
    // Each probe takes one full resolution pixel: every second one at half
    // resolution, fewer when the render scale shrinks the grid.
    float2 full = 1.0 / float2(u.invSize);
    float2 uv = (floor(float2(gid) * full / float2(w, h)) + 0.5) * float2(u.invSize);
    if (behindFall(passKind) && !behindFallNeeded(frontDepth, depthTex, waterMap, u, uv)) {
        return;
    }
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    if (depth > kOpenSky) {
        probeA.write(float4(1.0, 1.0, 1.0e6, 0.0), gid);
        probeB.write(float4(0.0), gid);
        return;
    }
    float4x4 invProj = invMatrix(u);
    float3 pos = viewPos(uv, depth, invProj);
    float3 n = reconstructNormal(depthTex, uv, depth, pos, invProj, float2(u.invSize));
    float4x4 toWorld = viewInv(u);
    float3 toSun = normalize(float3(u.sunWorld));
    float3 world = (toWorld * float4(pos, 1.0)).xyz;
    float3 worldNormal = normalize((toWorld * float4(n, 0.0)).xyz);
    float3 dim = float3(u.voxelDim);
    bool haveVoxels = voxelsReady(u);
    float3 receiverCell = floor(worldToVoxel(u, world)) + 0.5;
    bool plantSurface = haveVoxels && voxelInside(receiverCell, dim)
        && voxelIsPlant(voxels, receiverCell, dim);
    if (plantSurface) {
        worldNormal = plantLightingNormal();
    }
    // A carved block tilts its normal up to 45 degrees. Offsetting along that
    // would push rays near a block edge into the neighbour and shade the grout.
    float3 stoneAxis;
    float3 surfaceVox = worldToVoxel(u, world);
    int3 receiverVox = int3(floor(surfaceVox));
    if (!plantSurface && carvedSurface(voxels, u, world, worldNormal, dim, stoneAxis) > 0) {
        worldNormal = stoneAxis;
        // The carving sinks the surface into its block, up to half a block on
        // sand, while the volume still holds full cubes. Rays from the sunken
        // point would hit the neighbouring cubes, so they start on the block
        // face instead.
        float3 cell = floor(surfaceVox - stoneAxis * 0.25);
        float3 face = cell + max(stoneAxis, 0.0);
        surfaceVox = mix(surfaceVox, face, abs(stoneAxis));
        receiverVox = int3(cell);
    }
    float3 voxelPos = surfaceVox + worldNormal * 0.75;
    // AO needs a large offset to leave the surface. Sun rays use a small,
    // angle-aware offset and skip the receiver cell in the exact grid walk, so
    // the first flower/grass cell above a ground block remains detectable.
    float3 shadowVoxelPos = surfaceVox;
    bool haveCell = haveVoxels && voxelInside(voxelPos, dim);

    float ao = 1.0;
    float3 bounce = float3(0.0);
    bool rayTraced = rayTracing(u) && !behindFall(passKind);
    if (haveCell && !plantSurface && rayTraced) {
        // Ray Tracing: real sky visibility and bounce light over the reach.
        // The seed is interleaved gradient noise per probe, so neighbours in
        // probeFilter hold different rays. A seed per 1/16 block gave whole
        // texels the same rays and left blotches the filter could not average.
        float2 fg = float2(gid);
        float2 seed = float2(fract(52.9829189 * fract(dot(fg, float2(0.06711056, 0.00583715)))),
                             fract(52.9829189 * fract(dot(fg + float2(5.588238, 3.1), float2(0.06711056, 0.00583715)))));
        int rays = int(clamp(u.rtRays, 1.0, 16.0));
        float3 rtStart = surfaceVox + worldNormal * 0.04;
        float traced = traceRtGi(voxels, src, depthTex, u, rtStart, worldNormal, dim, rays,
            clamp(u.rtDist, 4.0, 64.0), seed, bounce);
        ao = mix(1.0, traced, saturate(u.ssao));
    } else if (rayTraced && plantSurface) {
        // Plants get no rays; with ray tracing the lighting reads the sky
        // visibility from here, so hand it the sky light of the cell.
        ao = voxelFetch(voxels, receiverCell, dim).b;
    } else if (haveCell && !plantSurface && u.ssao > 0.01) {
        int rays = u.aoQuality > 1.5 ? 9 : (u.aoQuality > 0.5 ? 6 : 4);
        float traced = traceAoGi(voxels, src, depthTex, u, voxelPos, worldNormal, dim, rays, bounce);
        ao = mix(1.0, traced, saturate(u.ssao));
    }

    float ndl = saturate(dot(worldNormal, toSun));
    float shadow = 1.0;
    float blocker = 0.0;
    // Past Shadow Distance the sun is not traced; the last eighth fades out.
    float camDist = length(world - float3(u.camPos));
    float traceFade = 1.0 - smoothstep(u.shadowDist * 0.875, u.shadowDist, camDist);
    if (u.shadows > 0.01 && ndl > 0.0 && toSun.y > 0.015) {
        if (haveCell && traceFade > 0.0) {
            float jitter = hash21(world.xz * 3.17 + float2(world.y * 1.91, world.y * -0.73));
            int steps = u.shadowQuality > 1.5 ? 64 : (u.shadowQuality > 0.5 ? 48 : 32);
            float receiverBias = max(0.12, 0.62 * (1.0 - ndl));
            shadowVoxelPos += worldNormal * receiverBias;
            int3 ignoreReceiverCell = receiverVox;
            shadow = traceSun(
                voxels, plantIds, atlas, plantModels, shadowVoxelPos, toSun, dim, steps, jitter * 0.18,
                ignoreReceiverCell, blocker);
            shadow = mix(1.0, shadow, traceFade);
        }
        shadow *= applyEntityShadow(
            entityShadowTex, u, world + worldNormal * 0.05,
            world - float3(u.camPos) + worldNormal * 0.03, toSun, ndl);
    }
    // The filter only blends probes that face the same way: 0..5 the axis of
    // the normal, 6 plants.
    float3 an = abs(worldNormal);
    float face = plantSurface ? 6.0
        : (an.y >= an.x && an.y >= an.z ? (worldNormal.y > 0.0 ? 0.0 : 1.0)
        : (an.x >= an.z ? (worldNormal.x > 0.0 ? 2.0 : 3.0) : (worldNormal.z > 0.0 ? 4.0 : 5.0)));
    probeA.write(float4(shadow, ao, -pos.z, blocker), gid);
    probeB.write(float4(bounce, face), gid);
}

constant float2 kDisk16[16] = {
    float2(-0.942, -0.399), float2(0.946, -0.769), float2(-0.094, -0.929), float2(0.345, 0.294),
    float2(-0.916, 0.458), float2(-0.815, -0.879), float2(-0.383, 0.277), float2(0.975, 0.756),
    float2(0.443, -0.975), float2(0.537, -0.474), float2(-0.265, -0.419), float2(0.792, 0.191),
    float2(-0.242, 0.997), float2(-0.814, 0.914), float2(0.200, 0.786), float2(0.144, -0.141)
};

/**
 * Soft shadows and the denoise of the ray traced light, on the probe grid.
 *
 * <p>Shadows: percentage closer soft shadows. A search around the probe
 * averages how far the blockers of its shadowed neighbours stand; the
 * penumbra grows with that distance times Softness, so a post's shadow is
 * sharp at its foot and soft far out. Then the shadow is averaged over that
 * penumbra, projected to probe pixels.
 *
 * <p>Ray tracing: occlusion and bounce light are averaged over a 5x5 grid,
 * two probes apart. Both filters only take neighbours that lie on the same
 * plane (depth extrapolated from the local slope) and face the same way.
 */
kernel void probeFilter(
    texture2d<float, access::read> inA [[texture(0)]],
    texture2d<float, access::read> inB [[texture(1)]],
    texture2d<float, access::write> outA [[texture(2)]],
    texture2d<float, access::write> outB [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint w = inA.get_width();
    uint h = inA.get_height();
    if (gid.x >= w || gid.y >= h) {
        return;
    }
    float4 a = inA.read(gid);
    float4 b = inB.read(gid);
    if (a.z > 1.0e5) {
        outA.write(a, gid);
        outB.write(b, gid);
        return;
    }
    int2 p = int2(gid);
    int2 maxc = int2(w, h) - 1;
    float z = a.z;
    float face = b.w;
    // Slope of the depth: the smaller step on each side, so an edge does not
    // bend the plane.
    float zx0 = inA.read(uint2(clamp(p + int2(1, 0), int2(0), maxc))).z;
    float zx1 = inA.read(uint2(clamp(p - int2(1, 0), int2(0), maxc))).z;
    float zy0 = inA.read(uint2(clamp(p + int2(0, 1), int2(0), maxc))).z;
    float zy1 = inA.read(uint2(clamp(p - int2(0, 1), int2(0), maxc))).z;
    float gx = abs(zx0 - z) < abs(z - zx1) ? zx0 - z : z - zx1;
    float gy = abs(zy0 - z) < abs(z - zy1) ? zy0 - z : z - zy1;
    float tol = 0.015 * z + 0.03;
    // World size of one probe at this depth.
    float pixelWorld = z * 2.0 * abs(u.invProj5) / max(float(h), 1.0);
    float angle = 6.2831853 * fract(52.9829189 * fract(dot(float2(gid), float2(0.06711056, 0.00583715))));
    float2x2 rot = float2x2(float2(cos(angle), sin(angle)), float2(-sin(angle), cos(angle)));

    float shadow = a.x;
    if (u.shadowSoft > 0.01) {
        float tanCone = 0.004 + 0.06 * u.shadowSoft;
        float search = clamp(10.0 * tanCone / max(pixelWorld, 1.0e-4), 1.0, 18.0);
        float blockSum = a.w > 0.0 ? a.w : 0.0;
        float blockN = a.w > 0.0 ? 1.0 : 0.0;
        for (int i = 0; i < 16; i++) {
            float2 o = rot * kDisk16[i] * search;
            int2 q = clamp(p + int2(round(o)), int2(0), maxc);
            float4 qa = inA.read(uint2(q));
            float expect = z + gx * float(q.x - p.x) + gy * float(q.y - p.y);
            if (qa.w > 0.0 && abs(qa.z - expect) < tol * (1.0 + length(o) * 0.1)
                && inB.read(uint2(q)).w == face) {
                blockSum += qa.w;
                blockN += 1.0;
            }
        }
        if (blockN > 0.0) {
            float radius = clamp((blockSum / blockN) * tanCone / max(pixelWorld, 1.0e-4), 0.0, 18.0);
            if (radius > 0.6) {
                float sum = a.x;
                float wsum = 1.0;
                for (int i = 0; i < 16; i++) {
                    float2 o = rot * kDisk16[i] * radius;
                    int2 q = clamp(p + int2(round(o)), int2(0), maxc);
                    float4 qa = inA.read(uint2(q));
                    float expect = z + gx * float(q.x - p.x) + gy * float(q.y - p.y);
                    if (abs(qa.z - expect) < tol * (1.0 + length(o) * 0.1) && inB.read(uint2(q)).w == face) {
                        sum += qa.x;
                        wsum += 1.0;
                    }
                }
                shadow = sum / wsum;
            }
        }
    }

    float ao = a.y;
    float3 bounce = b.rgb;
    if (rayTracing(u) && face < 5.5) {
        float aoSum = 0.0;
        float3 bSum = float3(0.0);
        float wsum = 0.0;
        for (int j = -2; j <= 2; j++) {
            for (int i = -2; i <= 2; i++) {
                int2 o = int2(i, j) * 2;
                int2 q = clamp(p + o, int2(0), maxc);
                float4 qa = inA.read(uint2(q));
                float4 qb = inB.read(uint2(q));
                float expect = z + gx * float(q.x - p.x) + gy * float(q.y - p.y);
                if (abs(qa.z - expect) < tol * 1.5 && qb.w == face) {
                    float wk = (i == 0 && j == 0) ? 2.0 : exp(-float(i * i + j * j) * 0.18);
                    aoSum += qa.y * wk;
                    bSum += qb.rgb * wk;
                    wsum += wk;
                }
            }
        }
        if (wsum > 0.0) {
            ao = aoSum / wsum;
            bounce = bSum / wsum;
        }
    }
    outA.write(float4(shadow, ao, a.z, a.w), gid);
    outB.write(float4(bounce, face), gid);
}

/**
 * Depth aware upsample of the probes. Bilinear weights, each tap further
 * weighted by how close its depth is to this pixel's, so lighting never bleeds
 * across a silhouette; if no tap agrees (a thin edge) the nearest one wins.
 */
static inline void sampleProbes(
    texture2d<float, access::read> probeA,
    texture2d<float, access::read> probeB,
    float2 uv,
    float viewDepth,
    float2 probeSize,
    thread float& shadow,
    thread float& ao,
    thread float3& bounce
) {
    float2 pc = uv * probeSize - 0.5;
    float2 f = fract(pc);
    int2 base = int2(floor(pc));
    int2 maxc = int2(probeSize) - 1;
    float wsum = 0.0;
    float2 acc = float2(0.0);
    float3 bacc = float3(0.0);
    float bestW = -1.0;
    float2 bestAB = float2(1.0);
    float3 bestBounce = float3(0.0);
    for (int j = 0; j < 2; j++) {
        for (int i = 0; i < 2; i++) {
            int2 c = clamp(base + int2(i, j), int2(0), maxc);
            float4 a = probeA.read(uint2(c));
            float3 bb = probeB.read(uint2(c)).rgb;
            float bw = (i == 0 ? 1.0 - f.x : f.x) * (j == 0 ? 1.0 - f.y : f.y);
            float dz = abs(a.z - viewDepth) / max(viewDepth, 0.5);
            float w = bw * exp(-dz * dz * 2000.0);
            acc += a.xy * w;
            bacc += bb * w;
            wsum += w;
            if (bw > bestW) {
                bestW = bw;
                bestAB = a.xy;
                bestBounce = bb;
            }
        }
    }
    if (wsum > 1.0e-4) {
        shadow = acc.x / wsum;
        ao = acc.y / wsum;
        bounce = bacc / wsum;
    } else {
        shadow = bestAB.x;
        ao = bestAB.y;
        bounce = bestBounce;
    }
}

/**
 * Mean Fresnel reflectance of water whose waves are too small for the pixel
 * (after Bruneton, Neyret and Holzschuch 2010). sigma is their rms slope: the
 * fronts of a rough sea still turn to the viewer at a low angle, so it mirrors
 * far less there than a smooth one.
 */
static inline float roughFresnel(float cosI, float sigma) {
    return 0.02 + 0.98 * pow(1.0 - saturate(cosI), 5.0 * exp(-2.69 * sigma)) / (1.0 + 22.7 * pow(sigma, 1.5));
}

/**
 * The normal a pixel can show. Ripples on a wave turn some normals away from
 * the viewer. Nobody sees such a slope, another one hides it; taken as they
 * are they mirror the horizon at full strength, and the sea fills with thin
 * white lines.
 */
static inline float3 facingNormal(float3 N, float3 V, float least) {
    float d = dot(N, V);
    return d < least ? normalize(N + V * (least - d)) : N;
}

/** Rms slope of the whole sea (Cox and Munk), for what one wave sees of the next. */
static inline float seaRoughness(constant Uniforms& u) {
    return sqrt(0.003 + 0.0045 * min(u.wind, 20.0) + 0.012 * saturate(u.oceanHeight));
}

/**
 * What a wave mirrors. Rays that leave at a low angle do not get to the
 * horizon, the next wave stands in the way: they meet water, which shows its
 * own body and some sky from higher up. body is that colour, sigma the slope
 * lost in the pixel, rough that of the sea around.
 */
static inline float3 seaMirror(
    texture2d<float, access::sample> dome, constant Uniforms& u, float3 N, float3 V, float3 toSun,
    float sigma, float rough, float3 body, thread float3& R, thread float& open
) {
    R = reflect(-V, N);
    float rise = R.y / max(length(R.xz), 1.0e-3);
    // Share of such rays that clear the crests around (Smith's shadowing term).
    float v = rise / max(rough * 1.414, 1.0e-3);
    open = v > 0.0 ? smoothstep(0.0, 1.15, v) : 0.0;
    float lift = 0.02 + 1.2 * sigma * (1.0 - saturate(R.y));
    R = normalize(float3(R.x, max(R.y, 0.0) + lift, R.z));
    float3 sky = skyAt(dome, u, R, toSun).rgb;
    float3 up = open > 0.99 ? sky : skyAt(dome, u, normalize(float3(R.x, 0.55, R.z)), toSun).rgb;
    return mix(body * 0.75 + up * 0.22, sky, open);
}

/**
 * Sunlight that comes through the top of a wave: green against the sun, a
 * faint lift of colour elsewhere. thin is how much of a crest the point is.
 */
static inline float3 crestGlow(float3 absorb, float3 scatter, float3 N, float3 V, float3 toSun, float3 sunIn, float3 skyIn, float thin) {
    float3 hue = exp(-(absorb + scatter * 0.3) * 2.2) * scatter / max(absorb * 0.6 + scatter, 1.0e-3);
    float against = pow(saturate(dot(-V, normalize(float3(toSun.x, toSun.y * 0.4, toSun.z)))), 3.0);
    float away = 0.5 - 0.5 * dot(toSun, N);
    return hue * thin * (sunIn * (0.10 + 1.7 * against * away) + skyIn * 0.16);
}

/** A point on the surf, for shading (see breakerLook). */
struct BreakerLook {
    float on;       // where a wave of the surf stands, fading in with its height, 0..1
    float3 N;       // its normal, lumps of white water included
    float2 dir;     // the way it runs, toward the shore
    float height;   // of the wave, blocks
    float phase;    // see breakerGen
    float ahead;    // how far ahead of the crest, wave heights
    float white;    // white water, 0..1
    float crease;   // 1 deep between the lumps of white water, 0 on them
    float streaks;  // threads of foam drawn up the face and over the lip, 0..1
    float through;  // blocks of water the sun has to pass to get here
    float open;     // share of the sky the lip leaves free, 0..1
    float2 mirror;  // how much of the mirror image is the wave itself, and how white it is there
};

/**
 * Works out the surf at a point of its surface from the breaker's
 * cross-section: which way it faces, and by a few steps toward the sun how
 * much water stands in the way. The same number lights the green of a thin
 * crest from behind and darkens the tube under a thick lip. y is the height
 * over the sea without the surf, V points to the eye.
 */
static inline BreakerLook breakerLook(
    texture2d<float, access::sample> surfTex, texture3d<float, access::sample> atlas, texture3d<float, access::sample> noiseTex, texture2d<float, access::sample> foamTex,
    constant Uniforms& u, float3 world, float y, float depth, float3 V, float3 toSun, float footprint
) {
    BreakerLook l;
    l.on = 0.0;
    l.N = float3(0.0, 1.0, 0.0);
    l.dir = float2(0.0);
    l.height = 0.0;
    l.phase = -1.0;
    l.ahead = 0.0;
    l.white = 0.0;
    l.crease = 0.0;
    l.streaks = 0.0;
    l.through = 0.0;
    l.open = 1.0;
    l.mirror = float2(0.0);
    if (!surfOn(u)) {
        return l;
    }
    float4 wave = surfStateAt(surfTex, world.xz);
    wave.z *= surfNear(u, length(world.xz - float3(u.camPos).xz));
    if (wave.z <= kSurfLeast) {
        return l;
    }
    float gx = surfStateAt(surfTex, world.xz + float2(1.0, 0.0)).y - surfStateAt(surfTex, world.xz - float2(1.0, 0.0)).y;
    float gz = surfStateAt(surfTex, world.xz + float2(0.0, 1.0)).y - surfStateAt(surfTex, world.xz - float2(0.0, 1.0)).y;
    float2 gradX = float2(gx, gz) * 0.5;
    float run = length(gradX);
    if (run < 1.0e-4) {
        return l;
    }
    l.on = smoothstep(kSurfLeast, 0.45, wave.z);
    // Ahead of the crest the distance grows toward the shore.
    l.dir = gradX / run;
    l.height = wave.z;
    l.phase = wave.w;
    l.ahead = wave.y;
    const float squeeze = breakerSqueeze(wave.z, depth);
    Breaker here = breakerAt(atlas, wave, y, squeeze);
    const float e = max(0.03 * wave.z, 0.05);
    float4 side = wave;
    side.y = wave.y + e * run;
    float dx = breakerAt(atlas, side, y, squeeze).d;
    side.y = wave.y - e * run;
    dx -= breakerAt(atlas, side, y, squeeze).d;
    float dy = breakerAt(atlas, wave, y + e, squeeze).d - breakerAt(atlas, wave, y - e, squeeze).d;
    float3 n = float3(l.dir.x * dx, dy, l.dir.y * dx);
    l.white = here.white;
    if (here.white > 0.03) {
        const float b = max(0.05, footprint);
        const bool near = footprint < 0.25;
        float mid = breakerLumps(noiseTex, u, world, here.white, wave, near);
        float3 bump = float3(breakerLumps(noiseTex, u, world + float3(b, 0.0, 0.0), here.white, wave, near),
                             breakerLumps(noiseTex, u, world + float3(0.0, b, 0.0), here.white, wave, near),
                             breakerLumps(noiseTex, u, world + float3(0.0, 0.0, b), here.white, wave, near)) - mid;
        n = normalize(n + float3(0.0, 1.0e-6, 0.0)) - clamp(bump / b, -1.0, 1.0) * 0.8;
        // The creases between the lumps get less light.
        l.crease = saturate(0.55 - mid / (max(here.white, 0.1) * min(wave.z, 5.0) * 0.20) * 0.9);
    }
    l.N = normalize(n + float3(0.0, 1.0e-6, 0.0));

    // Toward the sun through the cross-section.
    float2 way = float2(dot(toSun.xz, l.dir) * run, toSun.y);
    float before = 0.0;
    const float steps[7] = {0.03, 0.07, 0.14, 0.26, 0.46, 0.80, 1.35};
    for (int i = 0; i < 7; i++) {
        float far = steps[i] * wave.z;
        float mid = 0.5 * (before + far);
        side.y = wave.y + way.x * mid;
        float d = breakerAt(atlas, side, y + way.y * mid, squeeze).d;
        l.through += (far - before) * smoothstep(0.03 * wave.z, -0.03 * wave.z, d);
        before = far;
    }
    // And up: under the lip most of the sky is water.
    float lift = 0.32 * wave.z;
    side.y = wave.y + dot(l.N.xz, l.dir) * run * lift * 0.6;
    float clear = breakerAt(atlas, side, y + lift, squeeze).d / lift;
    l.open = saturate(0.25 + 0.95 * clear);

    // The trough mirrors the wave that stands over it, not the sky behind.
    if (here.white < 0.9) {
        float3 R = reflect(-V, l.N);
        float2 back = float2(dot(R.xz, l.dir) * run, R.y);
        const float ahead[5] = {0.12, 0.32, 0.65, 1.15, 1.9};
        for (int i = 0; i < 5; i++) {
            side.y = wave.y + back.x * ahead[i] * wave.z;
            Breaker b = breakerAt(atlas, side, y + back.y * ahead[i] * wave.z, squeeze);
            float hit = smoothstep(0.05, -0.14, b.d / wave.z) * (1.0 - l.mirror.x);
            l.mirror += hit * float2(1.0, b.white);
        }
    }

    // The wave draws the water in front of it up its face, and the foam that
    // lay on it into thin threads: level lines of a noise stretched upward.
    float steep = smoothstep(0.15, 0.6, 1.0 - abs(l.N.y)) * smoothstep(-0.7, -0.1, wave.w) * smoothstep(-1.2, -0.1, wave.y);
    if (steep > 0.01 && here.white < 0.9) {
        float up = (y * 0.9 - u.surfTime * 1.8) / kFoamTile;
        float size = float(foamTex.get_width());
        float lod = log2(max(footprint * 9.0 / kFoamTile * size, 1.0));
        float side0 = smoothstep(0.35, 0.65, l.dir.x * l.dir.x);
        float2 a = foamTex.sample(foamSampler, float2(world.z * 9.0 / kFoamTile, up), level(lod)).ra;
        float2 b = foamTex.sample(foamSampler, float2(world.x * 9.0 / kFoamTile + 0.37, up), level(lod)).ra;
        float2 n = mix(b, a, side0);
        float gathered = foamTex.sample(foamSampler, float2((world.x + world.z) * 1.3 / kFoamTile, up * 0.7), level(1.0)).a;
        float width = 0.009 + footprint * 0.12;
        l.streaks = steep * (1.0 - smoothstep(width, width * 3.0, abs(n.y - 0.5))) * smoothstep(0.45, 0.75, n.x) * smoothstep(0.42, 0.62, gathered)
                  * (1.0 - smoothstep(0.05, 0.4, footprint)) + steep * 0.12 * smoothstep(0.05, 0.4, footprint);
    }
    return l;
}

/**
 * White water on the surf: x how much of the pixel it hides, y how bright it
 * is. Thick where the wave has just torn itself up; behind the crest, where
 * it thins, it gives way in the same order as any foam (see foamGen).
 */
static inline float2 breakerFoam(texture2d<float, access::sample> foamTex, BreakerLook l, float2 xz, float footprint) {
    if (l.white < 0.02) {
        return float2(0.0, 1.0);
    }
    float lod = log2(max(footprint / kFoamTile * float(foamTex.get_width()), 1.0));
    float2 t = float2(xz.x * 0.766 + xz.y * 0.643, xz.y * 0.766 - xz.x * 0.643);
    float4 a = foamTex.sample(foamSampler, xz / (kFoamTile * 0.7), level(lod + 0.5));
    float4 b = foamTex.sample(foamSampler, t / (kFoamTile * 0.31) + 0.31, level(lod + 1.7));
    float4 c = foamTex.sample(foamSampler, xz / (kFoamTile * 0.11) + 0.17, level(lod + 3.2));
    float keep = a.r * 0.5 + b.r * 0.35 + c.r * 0.15;
    float cover = saturate(l.white + (a.a - 0.5) * 0.5 * (1.0 - l.white));
    // Even the thickest of it shows some of the water between its clots.
    float cut = 0.80 - 0.52 * cover;
    float far = saturate(lod * 0.22 - 0.25);
    float lace = mix(smoothstep(cut - 0.12, cut + 0.12, keep), cover * cover * (3.0 - 2.0 * cover) * 0.94, far);
    float relief = mix(0.06 + 0.22 * a.b + 0.42 * b.b + 0.52 * c.b, 0.80, far);
    // The hollows between the clots stay dark, or full sun bleaches the whole
    // face to one smooth white.
    relief *= mix(0.30 + 0.80 * relief, 0.92, far);
    if (footprint < 0.03) {
        // Close up single bubbles show.
        float fine = foamTex.sample(foamSampler, t / (kFoamTile * 0.043) + 0.6, level(max(lod + 4.5, 0.0))).b;
        relief *= mix(1.0, 0.55 + 0.75 * fine, 1.0 - smoothstep(0.008, 0.03, footprint));
    }
    return float2(lace * saturate(l.white * 6.0), 0.9 * relief * (0.7 + 0.3 * l.open) * (1.0 - 0.5 * l.crease));
}

/** Tilts a breaker's normal by ripples given as the slope of level water. */
static inline float3 breakerRipples(BreakerLook l, float2 slope) {
    float2 perp = float2(-l.dir.y, l.dir.x);
    // The direction the wave runs, bent along with its surface.
    float3 along = float3(l.dir.x * l.N.y, -dot(l.N.xz, l.dir), l.dir.y * l.N.y);
    return normalize(l.N - along * dot(slope, l.dir) - float3(perp.x, 0.0, perp.y) * dot(slope, perp));
}

/**
 * Open sea without a floor: waves, whitecaps, sky and sun. For water beyond
 * the water map and for the sea past the loaded world. sun is the sunlight
 * that arrives, viewDir points to the camera. Matches the full water surface
 * in lightScene where that ends; keep the two in step.
 */
__attribute__((noinline)) static float3 openSea(
    texture2d_array<float, access::sample> oceanWave,
    texture2d<float, access::sample> dome,
    texture2d<float, access::sample> foamTex,
    constant Uniforms& u,
    float2 xz,
    float dist,
    float3 viewDir,
    float3 toSun,
    float3 sun,
    float3 skyAmbient,
    float day
) {
    float rain = saturate(rainNow(u));
    float cosV = max(viewDir.y, 0.02);
    float pixel = dist * 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
    float footprint = pixel / sqrt(cosV);
    float2 along = normalize(viewDir.xz + float2(1.0e-5, 0.0));
    float3 weights = float3(1.0, 1.0, u.waves * (1.0 + rain * 0.35));
    float4 oc = sampleOceanSlant(oceanWave, xz, weights, pixel, pixel / max(cosV, 0.05), along, 0.4);
    // The largest waves repeat every 256 blocks, which shows as a grid from
    // high up. Further out a turned, stretched copy of them mixes in.
    float turned = 0.5 * smoothstep(120.0, 420.0, dist);
    if (turned > 0.01) {
        const float2x2 turn = float2x2(float2(0.7986, 0.6018), float2(-0.6018, 0.7986));
        float4 other = sampleOceanSlant(oceanWave, turn * xz * 0.618 + 37.0, weights, pixel * 0.618,
                                        pixel * 0.618 / max(cosV, 0.05), turn * along, 0.4);
        other.xy = other.xy * turn;
        oc = float4(oc.xy * sqrt(1.0 - turned) + other.xy * sqrt(turned), mix(oc.zw, other.zw, turned));
    }
    float3 N = facingNormal(normalize(float3(-oc.x, 1.0, -oc.y)), viewDir, 0.04);
    float cosI = max(saturate(dot(N, viewDir)), 0.04);
    float sigma = sqrt(max(oc.z, 0.0) * 0.5);
    float F = roughFresnel(cosI, sigma);
    float3 absorb;
    float3 backscatter;
    float3 scatter;
    waterOptics(u, int(u.rimType + 0.5), 3, absorb, backscatter, scatter);
    float dim = mix(1.0, 0.1, rain);
    float3 sunIn = sun * (max(toSun.y, 0.0) * (1.0 - fresnelWater(saturate(toSun.y)))) * dim;
    float3 skyIn = skyAmbient * (0.35 + 0.25 * day);
    float3 body = waterDeepReflectance(absorb, backscatter) * (sunIn + skyIn) * 4.0;
    FoamLook foam = foamLook(foamTex, xz - float2(u.windDir) * u.oceanTime * 0.12, saturate(oc.w * u.foamAmount), footprint);
    body = mix(body, scatter / (scatter + absorb * 0.35) * float3(0.55, 0.62, 0.6) * (sunIn + skyIn) * 0.34, foam.milk * 0.75);
    float3 R;
    float open;
    float3 mirror = seaMirror(dome, u, N, viewDir, toSun, sigma, seaRoughness(u), body, R, open) * 0.85 * saturate(u.reflections);
    float3 col = (1.0 - F) * body + F * mirror;
    float3 H = normalize(toSun + viewDir);
    if (dot(N, toSun) > 0.0 && toSun.y > 0.0) {
        float spec = fresnelWater(saturate(dot(viewDir, H)))
                   * beckmannD(saturate(dot(N, H)), 0.0012 + oc.z + rain * 0.012) / (4.0 * cosI);
        col += sun * (min(spec * M_PI_F * mix(1.0, 0.2, rain), 40.0) * (1.0 - foam.cover) * mix(1.0, open, 0.7));
    }
    float3 foamLit = 0.85 * foam.light * (sun * saturate(toSun.y * 0.8 + 0.3) + skyAmbient * (0.6 + 0.2 * N.y));
    return mix(col, foamLit, foam.cover * 0.95);
}

/** How far the loaded world ends in open sea in a direction, 0..1 (WaterMap.rim). */
static inline float rimSeaAt(constant Uniforms& u, float2 heading) {
    float a = atan2(heading.y, heading.x) * (32.0 / (2.0 * M_PI_F)) + 32.0;
    int i = int(floor(a));
    return mix(u.rimSea[i & 31], u.rimSea[(i + 1) & 31], a - floor(a));
}

/** Colour of the land in a direction (FarLand.java). */
static inline float3 farLandAt(constant Uniforms& u, float2 heading) {
    float a = atan2(heading.y, heading.x) * (8.0 / (2.0 * M_PI_F)) + 8.0;
    int i = (int(floor(a)) & 7) * 3;
    int j = ((int(floor(a)) + 1) & 7) * 3;
    return mix(float3(u.farLand[i], u.farLand[i + 1], u.farLand[i + 2]),
               float3(u.farLand[j], u.farLand[j + 1], u.farLand[j + 2]), a - floor(a));
}

/** Three numbers from two. */
static inline float3 hash32(float2 p) {
    float3 q = fract(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yxz + 33.33);
    return fract((q.xxy + q.yzz) * q.zyx);
}

/**
 * Lie of land nobody has loaded, seen from high up: x where woods stand, y how
 * bright the ground is, z hills, each around 0.5. Waves smaller than a pixel
 * are left out.
 */
static inline float3 farLandLie(float2 xz, float footprint) {
    float3 sum = float3(0.5);
    float size = 900.0;
    float share = 0.5;
    for (int i = 0; i < 6 && footprint < size * 0.5; i++) {
        float fade = share * (1.0 - smoothstep(size * 0.15, size * 0.5, footprint));
        float2 q = xz / size + float(i) * 7.3;
        float2 c = floor(q);
        float2 f = q - c;
        f = f * f * (3.0 - 2.0 * f);
        float3 near = mix(hash32(c), hash32(c + float2(1.0, 0.0)), f.x);
        float3 next = mix(hash32(c + float2(0.0, 1.0)), hash32(c + 1.0), f.x);
        sum += fade * (mix(near, next, f.y) - 0.5);
        size *= 0.43;
        share *= 0.62;
    }
    return sum;
}

/**
 * What shows past the edge of the loaded world: the sea goes on to the horizon
 * where the world ends in open sea, and sinks into the sky on the way. Toward
 * land there is only the haze, except from high up, where the loaded world is a
 * small disc: there land of the same colour goes on. sky is the sky in the
 * direction of the ray; drawn tells whether any sea was added.
 */
static inline float3 pastTheEdge(
    texture2d_array<float, access::sample> oceanWave,
    texture2d<float, access::sample> dome,
    texture2d<float, access::sample> shade,
    texture2d<float, access::sample> foamTex,
    constant Uniforms& u,
    float3 ray,
    float3 toSun,
    float3 sky,
    thread bool& drawn
) {
    drawn = false;
    float drop = float3(u.camPos).y - u.seaY;
    // Blindness and darkness pull vanilla's fog close: nothing shows past it.
    float above = smoothstep(90.0, 220.0, drop);
    bool sea = seaNear(u) && waterMapReady(u) && u.waterDistance > 0.5;
    if ((!sea && above <= 0.0) || u.worldKind > 0.5 || u.hazeEnd < 24.0 || drop < 0.5 || ray.y > -0.001) {
        return sky;
    }
    float t = drop / -ray.y;
    float edge = min(u.hazeEnd, 500.0) * 0.9;
    float open = smoothstep(0.80, 1.0, t * length(ray.xz) / edge);
    if (open <= 0.0) {
        return sky;
    }
    float rain = saturate(rainNow(u));
    // The haze lies low: looking down from high up only the way across counts.
    float clear = open * exp(-max(t * length(ray.xz) - edge, 0.0) / mix(max(1300.0, u.hazeEnd * 3.0), 260.0, rain));
    float wet = sea ? rimSeaAt(u, ray.xz) : 0.0;
    if (clear * max(wet, above) < 0.004) {
        return sky;
    }
    float day = saturate(toSun.y * 3.2);
    float3 skyRaw = pow(max(float3(u.fogColor), 0.0), 2.2);
    float3 skyAmbient = mix(float3(0.05, 0.065, 0.10), mix(float3(luma(skyRaw)), skyRaw, 0.45), day);
    float3 at = float3(u.camPos) + ray * t;
    float3 sun = sunColorFor(toSun.y) * (day * cloudShade(shade, u, at, toSun));
    float3 grey = float3(0.23, 0.25, 0.28) * (0.3 + 0.7 * day);
    float3 col = sky;
    if (above > 0.0) {
        float footprint = t * 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3) / sqrt(max(-ray.y, 0.05));
        float3 lie = farLandLie(at.xz, footprint);
        // From up here a coast runs in bays, not along a compass line.
        float coast = smoothstep(0.44, 0.56, wet + (lie.z - 0.5) * 6.0 * wet * (1.0 - wet));
        wet = mix(wet, coast, above);
        float3 land = farLandAt(u, ray.xz) * (0.45 + 1.1 * lie.y);
        land = mix(land, land * float3(0.42, 0.52, 0.45), smoothstep(0.50, 0.58, lie.x));
        land *= sun * (0.85 * saturate(toSun.y)) + skyAmbient;
        land = mix(land, grey, rain * 0.6);
        col = mix(col, land, clear * above * (1.0 - wet));
    }
    if (wet * clear < 0.004) {
        return col;
    }
    drawn = true;
    float3 water = openSea(oceanWave, dome, foamTex, u, at.xz, t, -ray, toSun, sun, skyAmbient, day);
    water = mix(water, grey, rain * 0.6);
    return mix(col, water, wet * clear);
}

kernel void lightScene(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    texture2d<float, access::sample> depthTex [[texture(2)]],
    texture3d<float, access::sample> voxels [[texture(3)]],
    texture2d<float, access::sample> skyTex [[texture(4)]],
    texture2d<float, access::sample> entityShadowTex [[texture(5)]],
    texture2d<float, access::read> probeA [[texture(6)]],
    texture2d<float, access::read> probeB [[texture(7)]],
    texture2d_array<float, access::sample> oceanWave [[texture(8)]],
    texture2d<uint, access::read> waterMap [[texture(9)]],
    texture2d<float, access::sample> opaqueTex [[texture(10)]],
    texture2d<float, access::sample> opaqueDepthTex [[texture(11)]],
    texture2d_array<float, access::sample> oceanHeightTex [[texture(12)]],
    texture2d<float, access::sample> swellTex [[texture(13)]],
    texture2d<uint, access::read> rainMap [[texture(14)]],
    // Main pass: the captured frame lit by the pass before (alpha 0 where
    // it was skipped, 1 where it drew water). That pass: the real depth.
    texture2d<float, access::sample> aux [[texture(15)]],
    texture2d<float, access::sample> shadeTex [[texture(16)]],
    // Main pass: where each ray meets the raised sea (seaTrace). Behind
    // falling water: how far each tile sees before it (seaBeam).
    texture2d<float, access::read> seaTex [[texture(17)]],
    texture2d<float, access::sample> foamTex [[texture(18)]],
    texture3d<float, access::sample> breakerTex [[texture(19)]],
    texture3d<float, access::sample> lumpTex [[texture(22)]],
    texture2d<float, access::sample> surfTex [[texture(20)]],
    texture2d<float, access::sample> surfLeftTex [[texture(21)]],
    // The sky without its clouds by direction, and the clouds in view
    // (cloudResolve). Without a cloud pass this frame: skyTex and nothing.
    texture2d<float, access::sample> clearSkyTex [[texture(23)]],
    texture2d<float, access::sample> cloudTex [[texture(24)]],
    const device PuddleCell* puddleCells [[buffer(2)]],
    constant Uniforms& u [[buffer(0)]],
    constant float& passKind [[buffer(3)]],
    // What this frame showed, read back before the next one: [0] a water
    // surface that samples the ocean, [1] the side of falling water, [2] land
    // behind a cloud (cloudView).
    device uint* seen [[buffer(4)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint w = dst.get_width();
    uint h = dst.get_height();
    if (gid.x >= w || gid.y >= h) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 uv = (float2(gid) + 0.5) / float2(w, h);
    bool behindPass = behindFall(passKind);
    if (behindPass && !behindFallNeeded(aux, depthTex, waterMap, u, uv)) {
        dst.write(float4(0.0), gid);
        return;
    }
    // Nearest, like the depth: on a scaled-down grid the colour and the depth
    // must come from the same pixel, and composite divides by this colour.
    float3 raw = src.sample(depthSampler, uv).rgb;
    float depth = unpackDepth(depthTex.sample(depthSampler, uv));
    bool sky = depth > kOpenSky;
    int perfSkip = labSkip(u);
    if (perfSkip & 512) {
        dst.write(float4(pow(raw, 2.2), 1.0), gid);
        return;
    }

    float4x4 invProj = invMatrix(u);
    float3 pos = viewPos(uv, depth, invProj);
    float3 n = reconstructNormal(depthTex, uv, depth, pos, invProj, float2(u.invSize));

    float4x4 toWorld = viewInv(u);
    float3 toSun = normalize(float3(u.sunWorld));
    float3 world = (toWorld * float4(pos, 1.0)).xyz;
    float3 worldNormal = normalize((toWorld * float4(n, 0.0)).xyz);

    // The sea's swell stands up to two blocks above and below the flat water
    // vanilla draws. Trace every ray through that slab: a crest can cover the
    // sky or the beach behind it, and a trough moves the surface further out.
    bool waveHit = false;
    bool rasterSea = false;
    // The side of a waterfall, found through the column behind the face.
    // Near the sea its lowest band sits at sea level and would otherwise be
    // taken for the sea surface.
    bool fallSide = false;
    if (!sky && abs(worldNormal.y) < 0.5 && waterMapReady(u)) {
        WaterColumn b = waterColumnAt(waterMap, u, world.xz - worldNormal.xz * 0.3);
        fallSide = b.valid && b.falling;
    }
    if (seaNear(u) && (u.oceanHeight > 0.01 || surfOn(u)) && !underwater(u) && waterMapReady(u) && u.waterDistance > 0.5
        && !(perfSkip & 1024)) {
        float3 ro = float3(u.camPos);
        float3 rd = normalize((toWorld * float4(normalize(pos), 0.0)).xyz);
        float rasterT = sky ? 1.0e6 : length(pos);
        rasterSea = !sky && !fallSide && isRasterSea(swellTex, opaqueDepthTex, u, uv, depth, world);
        float tHit;
        if (behindPass) {
            float reach = seaRayEnd(opaqueDepthTex, u, invProj, uv, rasterT, rasterSea);
            float pixAngleW = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
            tHit = marchSea(oceanHeightTex, swellTex, surfTex, breakerTex, lumpTex, u, ro, rd, reach, pixAngleW, seaTex.read(gid * 2u / kBeamTile).r);
            tHit = seaOrFloor(u, tHit, reach, rasterSea);
        } else {
            tHit = seaTex.read(gid).r;
        }
        if (tHit > 0.0 && (tHit < rasterT - 0.02 || rasterSea)) {
            waveHit = true;
            pos = normalize(pos) * tHit;
            world = ro + rd * tHit;
            worldNormal = float3(0.0, 1.0, 0.0);
            sky = false;
        }
    }
    // The captured frame has no water in it. Behind falling water, a floor
    // under a pool, a lake or a calm sea is moved up to that water's surface,
    // so it gets the full water model (depth, refraction, foam) further down.
    if (behindPass && !sky && !waveHit && waterMapReady(u)) {
        float3 ro = float3(u.camPos);
        float3 rd = normalize(world - ro);
        WaterColumn c = waterColumnAt(waterMap, u, world.xz);
        // A falling column, or a source up on a ledge with air under it,
        // is not the water over this floor; the pool around it is.
        if (c.valid && (c.falling || world.y < floor(c.top - 0.01) + 0.5 - c.depth)) {
            c.valid = false;
            for (int k = 0; k < 4; k++) {
                float2 o = k == 0 ? float2(1.0, 0.0) : k == 1 ? float2(-1.0, 0.0) : k == 2 ? float2(0.0, 1.0) : float2(0.0, -1.0);
                WaterColumn nb = waterColumnAt(waterMap, u, world.xz + o);
                if (nb.valid && !nb.falling) {
                    c = nb;
                    break;
                }
            }
        }
        if (c.valid && world.y < c.top - 0.05 && ro.y > c.top && rd.y < -1.0e-3) {
            float tS = (c.top - ro.y) / rd.y;
            float3 ps = ro + rd * tS;
            WaterColumn cs = waterColumnAt(waterMap, u, ps.xz);
            bool sameBody = cs.valid && abs(cs.top - c.top) < 0.3;
            if (!sameBody && cs.valid && cs.falling) {
                sameBody = true;
            }
            if (sameBody && tS < length(pos)) {
                pos = normalize(pos) * tS;
                world = ps;
                worldNormal = float3(0.0, 1.0, 0.0);
            }
        }
    }
    float3 dim = float3(u.voxelDim);
    bool haveVoxels = voxelsReady(u);
    float3 receiverCell = floor(worldToVoxel(u, world)) + 0.5;
    bool plantSurface = haveVoxels && !sky && voxelInside(receiverCell, dim)
        && voxelIsPlant(voxels, receiverCell, dim);
    if (plantSurface) {
        worldNormal = plantLightingNormal();
    }
    // Step clear of the surface voxel before sampling, or the trilinear blend
    // with the block underneath reads as self-occlusion.
    float3 voxelPos = worldToVoxel(u, world) + worldNormal * 0.75;
    bool haveCell = haveVoxels && !sky && voxelInside(voxelPos, dim);

    float skyVis = 1.0;
    float blockVis = 0.0;
    if (haveCell) {
        float4 cell = voxelFetch(voxels, voxelPos, dim);
        skyVis = cell.b;
        blockVis = cell.g;
        if (underwater(u)) {
            WaterColumn sc = waterColumnAt(waterMap, u, world.xz);
            float scTop = sc.valid && !sc.falling ? sc.top : float3(u.camPos).y + u.camDepth;
            if (world.y < scTop) {
                skyVis = underwaterSkyVis(voxels, u, world + worldNormal * 0.75, scTop, dim);
            }
        }
    }
    // The surface sample sits just outside the geometry, so the material has to
    // be read from the voxel the surface belongs to.
    bool isWater = false;
    float3 materialVoxel = worldToVoxel(u, world) - worldNormal * 0.25;
    if (haveVoxels && !sky) {
        if (voxelInside(materialVoxel, dim)) {
            isWater = voxelMaterial(voxels, materialVoxel, dim) > 0.75;
        }
    }
    // Something translucent drawn in front of the captured scene (water,
    // glass, ice). Without the capture every pixel counts as that.
    bool frontLayer = true;
    if (opaqueReady(u) && !sky) {
        float od = unpackDepth(opaqueDepthTex.sample(depthSampler, uv));
        float odLen = od > kOpenSky ? 1.0e6 : length(viewPos(uv, od, invProj));
        frontLayer = odLen > length(pos) * 1.002 + 0.03;
    }
    // The pixel is the water only where water was drawn in front of the
    // captured scene. A fish, a squid or a mob's legs inside a water block
    // are themselves, with their own texture.
    isWater = isWater && frontLayer;
    // Along the edges of a waterfall the depth buffer gives a normal between
    // two faces, and the lookup above misses the water: single pixels stayed
    // the way vanilla drew them, dark blue lines down the sheet. The side of a
    // block lies on the block grid, so the water map can say which face it is.
    if (frontLayer && !sky && !waveHit && waterMapReady(u) && opaqueReady(u) && !underwater(u)
        && !(isWater && worldNormal.y > 0.35) && raw.b > raw.r * 1.08) {
        WaterColumn side = waterColumnAt(waterMap, u, world.xz - worldNormal.xz * 0.3);
        if (!isWater || abs(worldNormal.y) >= 0.5 || !side.valid || !(side.falling || side.flowing)) {
            float slack = 0.02 + length(pos) * 0.001;
            float2 toCam = float3(u.camPos).xz - world.xz;
            for (int d = 0; d < 4; d++) {
                float2 o = float2(d & 1 ? 0.25 : -0.25, d & 2 ? 0.25 : -0.25);
                WaterColumn c = waterColumnAt(waterMap, u, world.xz + o);
                if (!c.valid || !(c.falling || c.flowing) || world.y > c.top - 0.05) {
                    continue;
                }
                bool onX = abs(world.x - round(world.x)) < slack && toCam.x * o.x < 0.0;
                bool onZ = abs(world.z - round(world.z)) < slack && toCam.y * o.y < 0.0;
                if (!onX && !onZ) {
                    continue;
                }
                isWater = true;
                bool useX = onX && (!onZ || abs(toCam.x) > abs(toCam.y));
                worldNormal = useX ? float3(-sign(o.x), 0.0, 0.0) : float3(0.0, 0.0, -sign(o.y));
                // Into the block, so the lookups below find its column too.
                world.xz += o * 0.04;
                break;
            }
        }
    }
    // Camera under water, looking at the surface from below. The material
    // voxel of that surface is the air above it, so it is found by height:
    // a translucent layer at the top of the water column.
    bool fromBelow = false;
    if (underwater(u) && frontLayer && !sky && world.y > float3(u.camPos).y + 0.05) {
        WaterColumn fc = waterColumnAt(waterMap, u, world.xz);
        bool atTop = (fc.valid && !fc.falling && abs(world.y - fc.top) < 0.35)
            || abs(world.y - float3(u.camPos).y - u.camDepth) < 0.35;
        fromBelow = atTop && (worldNormal.y < -0.35 || length(pos) > 12.0);
    }
    if (fromBelow) {
        worldNormal = float3(0.0, -1.0, 0.0);
    }
    float3 viewDir = normalize(float3(u.camPos) - world);
    // Water within the water distance, from the voxel volume nearby and from
    // the water map out to 32 chunks. An upward surface seen from above gets
    // the full water model further down; everything else (the sides of
    // falling water, the surface seen from below) keeps the older path.
    float waterDistXZ = length(world.xz - float3(u.camPos).xz);
    bool waterInReach = !sky && waterDistXZ < u.waterDistance;
    WaterColumn waterCol = noWaterColumn();
    bool mapWater = false;
    if (waterInReach && waterMapReady(u)) {
        // A side face lies exactly on the border of two columns; depth noise
        // alone decides which one it reads. Look into the block it belongs
        // to, or the sliver of a sand block over the water line flickers
        // between sand and sea in stripes.
        float2 lookXZ = world.xz;
        if (!waveHit && abs(worldNormal.y) < 0.3 && length(pos) < 96.0) {
            lookXZ -= worldNormal.xz * 0.3;
        }
        WaterColumn c = waterColumnAt(waterMap, u, lookXZ);
        // Depth precision drops with distance; so does the height tolerance.
        float tol = 0.18 + length(pos) * 0.0025;
        bool ledge = c.valid && world.y < floor(c.top - 0.01) + 0.5 - c.depth;
        if (c.valid && (c.falling || ledge) && (waveHit || worldNormal.y > 0.5)) {
            // Where a fall runs into a pool or the sea, the column's top is
            // the fall (or a source on a ledge over it); the surface around
            // it belongs to the body below.
            for (int k = 0; k < 4; k++) {
                float2 o = k == 0 ? float2(1.0, 0.0) : k == 1 ? float2(-1.0, 0.0) : k == 2 ? float2(0.0, 1.0) : float2(0.0, -1.0);
                WaterColumn nb = waterColumnAt(waterMap, u, world.xz + o);
                if (nb.valid && !nb.falling && abs(world.y - nb.top) < tol + 0.3) {
                    c = nb;
                    break;
                }
            }
        }
        if (waveHit && !c.valid) {
            // A wave run in over the shore is water of the sea next to it.
            for (int k = 0; k < 8 && !c.valid; k++) {
                float2 o = float2(k & 1 ? 0.0 : 1.0, k & 1 ? 1.0 : 0.0) * (k & 2 ? -1.0 : 1.0) * (k < 4 ? 1.5 : 3.5);
                c = waterColumnAt(waterMap, u, world.xz + o);
                c.valid = c.valid && !c.falling && c.cls == 3;
                c.depth = 1.0;
            }
        }
        if (fallSide && !waveHit) {
            c.valid = false;
        }
        if (c.valid && !c.falling && (abs(world.y - c.top) < tol || waveHit)) {
            waterCol = c;
            mapWater = true;
        }
    }
    if (!waterInReach) {
        isWater = false;
    }
    bool fullWater = (mapWater || (isWater && worldNormal.y > 0.35)) && !(perfSkip & 4096)
        && !underwater(u) && (viewDir.y > 0.0 || waveHit) && u.waterDistance > 0.5;
    if (fullWater) {
        isWater = false;
        // The reconstructed normal of a flat surface far away is mostly noise.
        worldNormal = float3(0.0, 1.0, 0.0);
    }
    bool waterSurface = isWater && worldNormal.y > 0.35;
    // How much of this pixel's light is the texture times its lighting. On a
    // scaled-down grid composite puts the texture detail back in that share;
    // water, sky and anything mirrored or fogged over keep their own.
    float detail = isWater || fullWater || waveHit || fromBelow ? 0.0 : 1.0;
    float waterVar = isWater ? waterVariation(world.xz) : 0.5;
    float waterFetch = isWater
        ? waterBodyFetch(voxels, u, world, dim, haveVoxels)
        : 0.0;
    float2 waterGrad = float2(0.0);
    // Wind creates much less energy in a short-fetch pond. Rain still roughens
    // the surface, while open water can build into a visibly rougher sea.
    float waveAmount = u.waves * mix(0.18, 1.0, waterFetch)
                     + saturate(rainNow(u)) * mix(0.16, 1.10, waterFetch);
    if (waterSurface && u.waterQuality > 0.01 && waveAmount > 0.002) {
        // Slider drives this directly: at zero the surface stays a flat mirror.
        float strength = 4.2 * waveAmount;
        float3 waveN = waterNormal(world.xz, u.time, strength, waterFetch);
        waterGrad = waveGradient(world.xz, u.time, waterVar, waterFetch)
                  * (0.18 * saturate(waveAmount));
        waveN = normalize(waveN + float3(-waterGrad.x, 0.0, -waterGrad.y));
        worldNormal = waveN;
        waterGrad += waveN.xz * -1.0;
    }

    // Carved blocks. The mesh is carved, so the normal already tilts on every
    // stone, brick and dune. On cobblestone the texture position follows from
    // the world position along the block face, and the height map adds the
    // stones' shadows.
    float3 shadeNormal = worldNormal;
    float stoneShadow = 1.0;
    float stoneCavity = 1.0;
    float stoneHeight = -1.0;
    float3 stoneAxis = worldNormal;
    int carved = haveVoxels && !sky && !waveHit && !isWater && !fullWater && !plantSurface && !(perfSkip & 16384)
        ? carvedSurface(voxels, u, world, worldNormal, dim, stoneAxis) : 0;
    bool stone = carved == 1;
    if (carved > 0) {
        // Past a texel and a half per pixel the depth normals only add noise.
        // Dunes span blocks, so their normals hold up much further out.
        float footprint = length(pos) * 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
        float fade = carved == 3 ? 1.0 - smoothstep(0.25, 0.6, footprint)
            : (1.0 - smoothstep(1.0 / 32.0, 1.0 / 10.0, footprint))
                * (1.0 - smoothstep(u.reliefDistance * 0.7, u.reliefDistance, length(pos)));
        shadeNormal = normalize(mix(stoneAxis, worldNormal, fade));
        if (stone) {
            cobbleRelief(world, stoneAxis, toSun, u.stoneRelief / 16.0, stoneHeight, stoneShadow, stoneCavity);
            // A face turned away from the sun stays dark, whatever its stones say.
            stoneShadow = mix(1.0, stoneShadow, fade) * smoothstep(0.0, 0.10, dot(stoneAxis, toSun));
            stoneCavity = mix(1.0, stoneCavity, fade);
        }
    }
    float ndl = saturate(dot(shadeNormal, toSun)) * stoneShadow;
    if (debugView(u) > 24.5 && debugView(u) < 25.5) {
        // Stone relief against the texture: R = texture, G = height map,
        // B = self shadow. Grout should land on the dark texels.
        float3 out = sky ? float3(0.0) : float3(luma(raw), max(stoneHeight, 0.0), stoneHeight < 0.0 ? 0.0 : stoneShadow);
        dst.write(float4(out, 1.0), gid);
        return;
    }
    // Shadow, occlusion and bounce light come from the half resolution probes.
    float shadow = 1.0;
    float ao = 1.0;
    float3 bounce = float3(0.0);
    if (waveHit && abs(world.y - u.seaY) > 0.3 && toSun.y > 0.12) {
        // The probes know the flat water only. What shades a point up on a
        // wave shades the flat water further down its sun ray as well.
        float3 foot = world - toSun * ((world.y - u.seaY) / toSun.y) - float3(u.camPos);
        float3 footView = float3(dot(foot, toWorld[0].xyz), dot(foot, toWorld[1].xyz), dot(foot, toWorld[2].xyz));
        float4 fc = projMatrix(u) * float4(footView, 1.0);
        float2 footUv = fc.w > 0.01 ? fc.xy / fc.w * 0.5 + 0.5 : float2(-1.0);
        if (all(footUv > float2(0.0)) && all(footUv < float2(1.0))) {
            // Only where the screen shows that water and nothing before it.
            float seen = -viewPos(footUv, unpackDepth(depthTex.sample(depthSampler, footUv)), invProj).z;
            if (abs(seen + footView.z) < 0.3 - footView.z * 0.01) {
                sampleProbes(probeA, probeB, footUv, -footView.z, float2(u.probeSize), shadow, ao, bounce);
                ao = 1.0;
                bounce = float3(0.0);
            }
        }
    } else if (!sky && !(waveHit && !rasterSea)) {
        sampleProbes(probeA, probeB, uv, -pos.z, float2(u.probeSize), shadow, ao, bounce);
    }
    if (!sky || waveHit) {
        shadow *= cloudShade(shadeTex, u, world, toSun) * smokeShade(u, world, toSun);
    }
    if (isWater) {
        ao = 1.0;
        bounce = float3(0.0);
    }
    ao *= stoneCavity;
    bounce *= stoneCavity;

    if (debugView(u) > 0.5 && debugView(u) < 21.5) {
        float3 out = float3(0.0);
        float m = debugView(u);
        if (m < 1.5) {
            out = float3(sky ? 0.0 : saturate(1.0 - length(pos) / 96.0));
        } else if (m < 2.5) {
            out = n * 0.5 + 0.5;
        } else if (m < 3.5) {
            out = float3(ao);
        } else if (m < 4.5) {
            out = raw;
        } else if (m < 5.5) {
            out = float3(shadow);
        } else if (m < 6.5) {
            out = float3(1.0, 0.0, 1.0);
        } else if (m < 7.5) {
            out = depthTex.sample(depthSampler, uv).rrr;
        } else if (m < 8.5) {
            if (sky) {
                out = float3(0.0);
            } else if (!haveVoxels) {
                out = float3(0.35, 0.35, 0.0);
            } else if (haveCell) {
                out = float3(1.0);
            } else {
                out = saturate(step(voxelPos, float3(0.0)) + step(dim, voxelPos));
            }
        } else if (m < 9.5) {
            out = sky ? float3(0.0) : fract(world);
        } else if (m < 10.5) {
            float3 inside = worldToVoxel(u, world) - worldNormal * 0.5;
            out = (sky || !haveVoxels) ? float3(0.0)
                : (voxelInside(inside, dim) ? float3(voxelFetch(voxels, inside, dim).r) : float3(0.0, 0.0, 0.5));
        } else if (m < 11.5) {
            out = sky ? float3(0.0) : float3(blockVis, skyVis, 0.0);
        } else if (m < 12.5) {
            out = sky ? float3(0.0) : (world - float3(u.camPos)) / 128.0 + 0.5;
        } else if (m < 15.5 && m > 14.5) {
            // Read back uniforms the shader actually sees, to tell a struct
            // layout mismatch apart from a logic bug.
            out = float3(float3(u.voxelDim).x / 256.0, float3(u.voxelDim).y / 256.0, u.voxelReady);
        } else if (m < 16.5 && m > 15.5) {
            out = float3(u.waterTint, u.entityCount / 16.0, u.waves * 0.5);
        } else if (m < 19.5 && m > 18.5) {
            // The shadow map itself, stretched across the frame. Flat white
            // means nothing was rendered into it.
            float d = unpackDepth(entityShadowTex.sample(depthSampler, uv));
            out = float3(saturate((1.0 - d) * 6.0), saturate(d), u.shadowReady);
        } else if (m < 20.5 && m > 19.5) {
            // Where the receiver lands in the shadow map, as uv.
            float4 lc = lightMatrix(u) * float4(world - float3(u.camPos), 1.0);
            float2 luv = lc.xy / max(lc.w, 1e-6) * 0.5 + 0.5;
            bool inRange = all(luv >= float2(0.0)) && all(luv <= float2(1.0));
            out = sky ? float3(0.0) : float3(saturate(luv), inRange ? 1.0 : 0.0);
        } else if (m < 18.5 && m > 17.5) {
            // Entity shadow term on its own, so it can be checked without a mob
            // needing to be centred in the test view.
            out = float3(sky ? 1.0 : applyEntityShadow(
                entityShadowTex, u, world + worldNormal * 0.05,
                world - float3(u.camPos) + worldNormal * 0.03, toSun, ndl));
        } else if (m < 17.5 && m > 16.5) {
            // Opacity sampled at the voxel the surface sits in, unfiltered path.
            float3 c = floor(worldToVoxel(u, world) - worldNormal * 0.5) + 0.5;
            out = voxelInside(c, float3(u.voxelDim)) ? float3(voxelFetch(voxels, c, float3(u.voxelDim)).r) : float3(0.0, 0.0, 0.4);
        } else if (m < 14.5) {
            float3 viewRay = normalize((toWorld * float4(normalize(pos), 0.0)).xyz);
            float mu = dot(viewRay, toSun);
            // R = disc term, G = sky flag, B = angular closeness to the sun
            out = float3(smoothstep(0.9994, 0.99975, mu), sky ? 1.0 : 0.0, saturate((mu - 0.998) * 500.0));
        } else {
            out = sky ? float3(0.0) : pos / 128.0 + 0.5;
        }
        dst.write(float4(out, 1.0), gid);
        return;
    }

    if (perfSkip & 2048) {
        dst.write(float4(pow(raw, 2.2) * (0.5 + 0.5 * ndl * shadow) * ao, 1.0), gid);
        return;
    }
    if (sky) {
        // Our own atmosphere replaces vanilla's sky quad entirely. Alpha 1
        // keeps it on the HDR tonemap path so the sun disc and cloud tops can
        // blow out into bloom the way a bright sky should.
        if (underwater(u) && u.underwater > 0.01) {
            float3 sunDirW = normalize(float3(u.sunWorld));
            float dayW = saturate(sunDirW.y * 3.2);
            float3 skyRawW = pow(max(float3(u.fogColor), 0.0), 2.2);
            float3 skyAmbW = mix(float3(0.05, 0.065, 0.10), mix(float3(luma(skyRawW)), skyRawW, 0.45), dayW);
            float3 sigmaAW;
            float3 sigmaSW;
            float3 tintW;
            underwaterMedium(u, 1.08, sigmaAW, sigmaSW, tintW);
            float3 viewRayW = normalize((viewInv(u) * float4(normalize(pos), 0.0)).xyz);
            float3 camWS = float3(u.camPos);
            float camSkyW = voxelsReady(u)
                ? underwaterSkyVis(voxels, u, camWS, camWS.y + u.camDepth, float3(u.voxelDim)) : saturate(u.camSky);
            float3 deep = underwaterRadiance(tintW, sigmaAW, viewRayW, sunDirW, sunColorFor(sunDirW.y) * dayW,
                                             skyAmbW, camSkyW, u.camDepth);
            dst.write(float4(deep, behindPass ? 1.0 : 0.0), gid);
            return;
        }
        float3 viewRay = normalize((viewInv(u) * float4(normalize(pos), 0.0)).xyz);
        float4 skySample = skyAt(clearSkyTex, u, viewRay, toSun);
        float4 clouds = cloudTex.sample(s, uv);
        // The disc is so bright that the last hundredth a cloud lets through
        // would show it, with the grain of the cloud picture.
        float3 col = skySample.rgb + sunDisc(viewRay, toSun, rainNow(u)) * (1.0 - saturate(skySample.a))
                       * smoothstep(0.015, 0.08, 1.0 - clouds.a)
                   + skyDetail(u, viewRay, toSun, rainNow(u), skySample.a);
        bool farSea;
        col = pastTheEdge(oceanWave, skyTex, shadeTex, foamTex, u, viewRay, toSun, col, farSea);
        if (farSea) {
            seen[0] = 1u;
        }
        col = col * (1.0 - clouds.a) + clouds.rgb;
        if (u.rainDrops > 0.001 && rainNow(u) > 0.002 && !behindPass) {
            float pixA = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
            float drops = rainDropCover(rainMap, u, float3(u.camPos), viewRay, 1.0e6, pixA);
            if (drops > 0.0) {
                float daySky = saturate(toSun.y * 3.2);
                float3 skyRawS = pow(max(float3(u.fogColor), 0.0), 2.2);
                float3 skyLight = mix(float3(0.05, 0.065, 0.10), mix(float3(luma(skyRawS)), skyRawS, 0.45), daySky) * (0.5 + 0.4 * daySky);
                float3 tint = waterBodyColor(u, 0.5);
                tint = tint / max(max(tint.r, max(tint.g, tint.b)), 1.0e-3);
                col = mix(col, rainDropColour(u, col, skyLight, tint), drops);
            }
        }
        dst.write(float4(col, behindPass ? 1.0 : 0.0), gid);
        return;
    }

    float3 albedo = raw;
    if (u.deshade > 0.5) {
        // Only trust the face tint where the normal really is axis aligned.
        // On edges the reconstructed normal sits between two faces and the
        // division overshoots, which shows up as a bright rim.
        float3 an = abs(worldNormal);
        float axisness = carved > 0 ? 1.0 : max(an.x, max(an.y, an.z));
        float faceShade = vanillaFaceShade(carved > 0 ? stoneAxis : worldNormal);
        albedo /= mix(1.0, faceShade, smoothstep(0.72, 0.94, axisness));
    }
    // Minecraft's textures are sRGB. Lighting has to happen in linear space or
    // the mid-tones go muddy and everything reads flat.
    float3 albedoLin = pow(saturate(albedo), 2.2);

    // Rain (RainPuddles.java). The top of a block the rain reaches takes the
    // water of its column: first the joints and grooves of carved blocks,
    // whose floors lie below the top, then the low spots of the top itself.
    // A wall with open sky in front catches some of the driving rain.
    float rainWet = 0.0;
    // How much of the wet film mirrors the sky: leaves and plants are rough
    // and only glisten; a full mirror turned a rainy forest grey-white.
    float filmGloss = 1.0;
    // Cut-outs have no usable normal from depth: every pixel next to a hole
    // faces somewhere else, and single pixels flashed white in the sun. Their
    // film takes the face of the block instead.
    float3 filmNormal = float3(0.0);
    float puddleCover = 0.0;
    float puddleDepth = 0.0;
    bool rainOnSurface = false;
    if (groundWet(u) && !isWater && !fullWater && !waveHit && !underwater(u)
        && length(pos) < 256.0 && !(perfSkip & 8192)) {
        float3 an = abs(worldNormal);
        // The walls of a joint slope; near the top of the block they still
        // belong to the top face. Lower down a tilted bump is a side face.
        bool nearTop = ceil(world.y) - world.y < 0.14;
        float3 axis = carved > 0 && worldNormal.y > 0.25 && nearTop ? float3(0.0, 1.0, 0.0)
            : carved > 0 ? stoneAxis
            : (an.y >= an.x && an.y >= an.z ? float3(0.0, sign(worldNormal.y), 0.0)
            : (an.x >= an.z ? float3(sign(worldNormal.x), 0.0, 0.0) : float3(0.0, 0.0, sign(worldNormal.z))));
        if (plantSurface) {
            axis = float3(0.0, 1.0, 0.0);
        }
        float3 blockCell = floor(world - axis * 0.25);
        float m = 0.0;
        bool knownMaterial = false;
        if (haveVoxels) {
            float3 mv = worldToVoxel(u, blockCell + 0.5);
            if (voxelInside(mv, dim)) {
                m = voxelMaterial(voxels, mv, dim) * 255.0;
                knownMaterial = true;
            }
        }
        if (plantSurface) {
            m = 96.0;
        }
        // How dark the material turns when soaked (porous things darken
        // most), whether water stands on it and how much more it takes.
        float darkWet = 0.62;
        bool holds = true;
        float soak = 0.0;
        float murky = 0.06;
        if (m > 108.0) {
            darkWet = 0.85;             // polished stone, quartz, metal: little soaks in
        } else if (m > 100.0) {
            darkWet = 1.0;              // snow, ice
        } else if (m > 92.0) {
            darkWet = 0.8;              // leaves, carpets, plants
            holds = false;
            filmGloss = 0.25;
            filmNormal = axis;
        } else if (m > 84.0) {
            darkWet = 0.6;              // gravel
            holds = false;
        } else if (m > 76.0) {
            darkWet = 0.5;              // soil drinks most of it
            soak = 0.022;
            murky = 0.45;
        } else if (m > 46.0 && m < 50.0) {
            darkWet = 0.55;             // sand drains
            holds = false;
        } else if (m > 43.0 && m < 45.0) {
            darkWet = 0.5;              // dirt path
            murky = 0.4;
        } else if (m > 41.0 && m < 43.0) {
            darkWet = 0.55;             // wood
            soak = 0.004;
        }
        if (!knownMaterial && !plantSurface) {
            // Past the voxel volume grass, leaves and stone look alike.
            // Keep them to a wet film; standing water would land on treetops.
            holds = false;
            filmGloss = 0.4;
            filmNormal = axis;
        }
        if (darkWet < 0.999) {
            if (axis.y > 0.5) {
                uint col = rainColumnAt(rainMap, u, int(blockCell.x), int(blockCell.z));
                // A column the scan has not reached yet counts as open only
                // under open sky, or a new roof would stand in the rain.
                bool reaches = col == 0u ? skyVis > 0.95 : rainReaches(col, int(blockCell.y));
                if (reaches) {
                    rainOnSurface = true;
                    float2 st = puddleState(puddleCells, u, world.xz);
                    float top = blockCell.y + (m > 43.0 && m < 45.0 ? 0.9375 : 1.0);
                    // Joints hold water early: a joint drains into its
                    // neighbours, so the floor's unevenness counts less there.
                    float below = carved == 1 || carved == 2 ? clamp(top - world.y, 0.0, 0.065) : 0.0;
                    float basin = puddleBasin(world.xz, u.puddleSize) * mix(1.0, 0.3, saturate(below / 0.03));
                    float water = st.x - basin - soak + below;
                    if (holds) {
                        float pixel = length(pos) * 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
                        puddleCover = smoothstep(0.0, 0.0015 + pixel * 0.01, water);
                        puddleDepth = max(water, 0.0);
                        // Water creeps a little way out from a puddle's edge.
                        rainWet = saturate((water + 0.012) / 0.012);
                    }
                    rainWet = max(rainWet, st.y);
                }
            } else if (axis.y > -0.5) {
                float3 front = blockCell + axis;
                uint col = rainColumnAt(rainMap, u, int(front.x), int(front.z));
                if (col == 0u ? skyVis > 0.95 : rainReaches(col, int(front.y))) {
                    rainWet = puddleState(puddleCells, u, front.xz + 0.5).y * 0.55;
                }
            }
            rainWet *= u.wetness;
            float soaked = saturate(max(rainWet, puddleCover));
            // Under standing water the ground loses a little more to the
            // light that the surface reflects away and the water absorbs.
            float3 dark = albedoLin * darkWet * mix(1.0, 0.85, puddleCover);
            dark = max(mix(float3(luma(dark)), dark, 1.2), 0.0);
            albedoLin = mix(albedoLin, dark, soaked);
            if (puddleCover > 0.0) {
                // Water standing on soil or a path carries mud.
                albedoLin = mix(albedoLin, float3(0.085, 0.07, 0.05) * darkWet,
                                murky * puddleCover * saturate(puddleDepth * 60.0));
            }
        }
    }
    // Swash: after a surf wave breaks on a beach, a sheet of water runs up
    // the sand and slides back, leaving it dark and wet. The sheet reuses the
    // standing-water mirror of the puddles; its foam goes on top below.
    Swash swash;
    swash.cover = 0.0;
    swash.wet = 0.0;
    swash.foam = 0.0;
    if (surfOn(u) && !isWater && !fullWater && !waveHit && !underwater(u) && worldNormal.y > 0.5
        && length(pos) < 160.0) {
        swash = swashAt(swellTex, u, world);
        float soaked = max(swash.wet, swash.cover);
        if (soaked > 0.001) {
            float3 dark = albedoLin * 0.55;
            dark = max(mix(float3(luma(dark)), dark, 1.2), 0.0);
            albedoLin = mix(albedoLin, dark, soaked);
            // The sheet carries stirred-up sand and a little sea colour.
            albedoLin = mix(albedoLin, albedoLin * float3(0.55, 0.78, 0.8), swash.cover * 0.7);
            rainWet = max(rainWet, swash.wet * 0.8);
            puddleCover = max(puddleCover, swash.cover);
        }
    }
    if (debugView(u) > 25.5 && debugView(u) < 26.5) {
        // Rain: R = standing water, G = wet film, B = rain reaches the surface.
        dst.write(float4(puddleCover, rainWet, rainOnSurface ? 1.0 : 0.0, 1.0), gid);
        return;
    }
    float waterDepth = 0.0;
    if (isWater) {
        waterDepth = waterColumnDepth(voxels, materialVoxel, dim, haveVoxels, u.waterQuality);

        // The source already contains the terrain visible through translucent
        // water. A tiny normal offset provides refraction without another pass.
        if (waterSurface && u.waterQuality > 0.35) {
            float2 refractUv = uv + waterGrad * float2(u.invSize) * 2.4;
            float3 refracted = src.sample(s, clamp(refractUv, float2(0.0), float2(1.0))).rgb;
            albedoLin = pow(saturate(refracted), 2.2);
        }

        // Both sides of the surface use the exact same selected hue. Depth and
        // regional variation change only its luminance.
        float3 waterBody = waterBodyColor(u, waterVar);
        float3 shallow = waterBody * 1.30;
        float3 deep = waterBody * 0.42;
        float deepMix = saturate(waterDepth / (waterDepth + 2.8));
        float3 bodyColor = mix(shallow, deep, deepMix);
        float absorption = 0.22 + 0.62 * deepMix;
        albedoLin = mix(albedoLin, bodyColor, absorption);
    }

    float sunElev = toSun.y;
    float day = saturate(sunElev * 3.2);
    // Budget: a fully sunlit white surface should land near 1.0 before
    // exposure. Direct plus ambient used to reach 2.3, which clipped every
    // lit surface and washed the frame out.
    float3 sunColor = sunColorFor(sunElev);
    float3 skyRaw = pow(max(float3(u.fogColor), 0.0), 2.2);
    // Raw sky is very saturated blue; at full strength it tints every shadow.
    float3 skyTint = mix(float3(luma(skyRaw)), skyRaw, 0.45);
    float3 skyAmbient = mix(float3(0.05, 0.065, 0.10), skyTint, day);

    // Under rain the sky is overcast: hardly any direct sun, so no hard
    // shadows and no warm sunlit faces. 30 % kept the scene looking sunny.
    float3 direct = sunColor * (ndl * shadow * day * 1.5) * mix(1.0, 0.10, saturate(rainNow(u)));
    // Open shade gets a fair share of the sky: at 0.22..0.38 a forest seen
    // against the sun was near black. An overcast sky lights everything
    // softly, so rain raises it while it takes the direct sun away.
    // Measured against Complementary on sand: shade sits near a quarter of
    // the sunlit value. The flat look before came from the bounce light and
    // the torches, not from the sky; with those fixed the sky can stay high.
    // With Ray Tracing the probes carry the real sky visibility over the
    // reach, which already holds what the sky light says.
    float skyOpen = rayTracing(u) && !isWater && !underwater(u) ? ao : skyVis * ao;
    float3 ambient = skyAmbient * skyOpen * (0.30 + 0.24 * day) * (1.0 + 1.5 * saturate(rainNow(u)));
    // A little bounce off the ground keeps downward faces from going flat black.
    ambient += skyAmbient * skyOpen * 0.07 * saturate(-worldNormal.y * 0.5 + 0.5);
    if (u.worldKind > 0.5) {
        // No sky light in the Nether and the End: the air itself glows, from
        // the lava below in the one and from the nebula above in the other.
        float shape = 0.35 + 0.65 * ao;
        if (u.worldKind < 1.5) {
            float3 air = pow(max(float3(u.hazeColor), 0.0), 2.2);
            air = mix(float3(1.0), air / max(luma(air), 1.0e-3), 0.22);
            skyAmbient = min(air, 2.0) * 0.20;
            shape *= 0.85 - 0.15 * worldNormal.y + 0.12 * abs(worldNormal.x);
        } else {
            skyAmbient = float3(0.37, 0.31, 0.47);
            shape *= 0.62 + 0.38 * dot(worldNormal, float3(0.40, 0.80, 0.45));
        }
        ambient = skyAmbient * shape;
    }
    // A torch is a candle next to the sun. At full strength by day, every
    // fence post with a torch and every roof above one glowed orange, brighter
    // than the sunlit ground. Outdoors by day it fades to a trace; indoors and
    // at night it keeps its strength.
    float torchDay = 1.0 - 0.88 * day * smoothstep(0.25, 0.85, skyVis) * (1.0 - 0.6 * saturate(rainNow(u)));
    float3 blockLight = float3(1.15, 0.60, 0.24) * pow(blockVis, 1.45) * 1.05 * torchDay;
    float3 floorLight = float3(0.009, 0.011, 0.016);
    // One bounce of indirect light from the probe rays. It is what keeps a
    // shadow next to a sunlit wall from going flat, and it is not occluded by
    // ao a second time: the rays that found it already were the open ones.
    // Ray traced bounce comes back in the units of the direct light.
    float3 indirect = rayTracing(u) ? bounce * u.rtGi * 0.6 : bounce * u.giStrength * 0.55;

    float3 lit = albedoLin * (direct + ambient + blockLight + floorLight + indirect);
    // Lamps and fires shine by themselves. Lit only by their own block light
    // they were as bright as the wall beside them, and neither glowed at night
    // nor caught the bloom.
    if (haveVoxels && !sky && !isWater) {
        lit += lampEmission(u, voxels, albedoLin, worldToVoxel(u, floor(world - worldNormal * 0.04) + 0.5), dim, day * skyVis);
    }
    // Leaves are thin: sunlight comes through them. A canopy seen against
    // the sun glows green instead of standing as a black silhouette, and a
    // leaf face turned away from the sun is not only lit by the sky.
    if (haveVoxels && !sky && !isWater && albedoLin.g > albedoLin.r && albedoLin.g > albedoLin.b) {
        float3 leafCell = worldToVoxel(u, floor(world - worldNormal * 0.25) + 0.5);
        if (voxelInside(leafCell, dim)) {
            float lm = voxelMaterial(voxels, leafCell, dim) * 255.0;
            if (lm > 92.0 && lm < 100.0) {
                float fwd = saturate(dot(-viewDir, toSun));
                float through = (0.22 + 0.80 * fwd * fwd) * (0.5 + 0.5 * shadow);
                lit += albedoLin * sunColor * day * through * mix(1.0, 0.1, saturate(rainNow(u)));
            }
        }
    }

    if (isWater) {
        float column = waterDepth;
        // Water goes opaque quickly with depth. The gentler falloff left even a
        // deep lake see-through, which is what made it read as glass.
        float clarity = exp(-column * 0.95);
        // Base colour comes from the picker, still lifted by the current sky so
        // it drifts warm at sunset instead of sitting there as one flat value.
        float3 picked = waterBodyColor(u, waterVar);
        float3 body = mix(picked, picked * skyAmbient * 3.4, 0.40) * (0.30 + 0.70 * day);
        body *= (0.55 + 0.45 * skyVis);
        float3 tinted = mix(body, lit, clarity * 0.55);
        lit = mix(lit, tinted, saturate(u.waterTint));
        lit += picked * (1.0 - clarity) * day * skyVis * 0.30;
    }
    // Water gets a specular lobe and a reflection here; wet ground and
    // puddles get theirs below.
    float wetness = isWater ? 1.0 : 0.0;
    if (wetness > 0.01 && u.reflections > 0.01) {
        float ndv = saturate(dot(worldNormal, viewDir));
        float f0 = isWater ? 0.02 : 0.035;
        float fresnel = f0 + (1.0 - f0) * pow(1.0 - ndv, 5.0);
        float3 refl = reflect(-viewDir, worldNormal);
        float3 reflColor = skyAt(skyTex, u, refl, toSun).rgb;
        // Terrain tracing is reserved for water. During rain the old path sent
        // an 18-28 step ray through almost every outdoor pixel.
        if (isWater) {
            reflColor = traceReflection(
                voxels,
                worldToVoxel(u, world) + worldNormal * 0.9,
                refl,
                dim,
                reflColor,
                haveVoxels);
        }
        // Sun glint on the wave slopes.
        float sunAlign = saturate(dot(refl, toSun));
        float spec = pow(sunAlign, isWater ? mix(650.0, 270.0, waterFetch) : 180.0);
        if (isWater) {
            // Break the analytic crest lines into small, irregular sun glitter.
            float crossWave = fast::cos(dot(world.xz, float2(-2.91, 5.83)) - u.time * 1.9);
            float glitter = 0.5 + 0.5 * fast::cos(
                dot(world.xz, float2(4.71, 3.17)) + crossWave * 2.4 + u.time * 2.7);
            spec *= smoothstep(0.32, 0.82, glitter);
        }
        reflColor += sunColor * spec * shadow * day * (isWater ? 5.0 : 4.0);
        // Physical Fresnel alone leaves water looking matte from above, so keep
        // a floor head on and let grazing angles go strongly reflective. The
        // reflection itself is dimmed: an undimmed HDR sky mirrored at full
        // strength reads as a light source rather than a surface.
        if (isWater) {
            reflColor *= 0.52;
        }
        float amount = isWater
            ? saturate(mix(0.14, 0.86, fresnel) * u.reflections)
            : saturate(fresnel * wetness * u.reflections * 0.72);
        lit = mix(lit, reflColor, amount);
        if (!isWater) {
            // Rain darkens what it soaks.
            lit *= mix(1.0, 0.72, wetness);
        }
    }

    // Where this surface mirrors a stroke of lightning, and how well.
    float3 boltNormal = worldNormal;
    float boltGloss = 0.0;
    if (!isWater && (rainWet > 0.01 || puddleCover > 0.01) && u.reflections > 0.01) {
        float dist = length(pos);
        float3 V = viewDir;
        float4x4 projM = projMatrix(u);
        float4x4 invProjM = invMatrix(u);
        // Standing water is a flat mirror, ringed by drops while it rains.
        // A soaked surface keeps its own bumps and stays rough.
        float2 slope = float2(0.0);
        if (swash.cover > 0.01) {
            // The running sheet is never still: small moving ripples.
            float ta = u.oceanTime * 1.7;
            float2 q = world.xz * 2.3;
            slope += (float2(noise3(float3(q, ta)), noise3(float3(q + 5.2, ta))) - 0.5) * 0.35 * swash.cover;
        }
        if (rainOnSurface && rainNow(u) > 0.02 && puddleCover > 0.01) {
            float pixel = dist * 2.0 * u.invSize.y / max(projM[1][1], 1.0e-3);
            slope += rainRipples(world.xz, u.oceanTime) * saturate(rainNow(u)) * saturate(1.0 - pixel * 4.0);
        }
        bool roughFilm = dot(filmNormal, filmNormal) > 0.5 && puddleCover < 0.01;
        float3 N = roughFilm ? filmNormal
            : normalize(mix(shadeNormal, normalize(float3(-slope.x, 1.0, -slope.y)), puddleCover));
        float cosI = saturate(dot(N, V));
        if (roughFilm) {
            // Leaves point every way; the block face seen edge-on is no mirror.
            cosI = max(cosI, 0.3);
        }
        float F = fresnelWater(max(cosI, 0.02));
        float3 R = reflect(-V, N);
        R.y = max(R.y, mix(-1.0, 0.01, puddleCover));
        R = normalize(R);
        float3 reflColor = skyAt(skyTex, u, R, toSun).rgb;
        float3 reflView = float3(dot(R, toWorld[0].xyz), dot(R, toWorld[1].xyz), dot(R, toWorld[2].xyz));
        if (puddleCover > 0.3 && u.waterQuality > 0.5 && F > 0.03 && dist < 96.0) {
            // Walls, trees and people standing in the puddle's mirror.
            float3 hit = screenReflection(depthTex, pos + reflView * 0.05, reflView, projM, invProjM, dist);
            float3 mirrorAt = world;
            if (hit.z > 0.001) {
                float3 hitView = viewPos(hit.xy, unpackDepth(depthTex.sample(depthSampler, hit.xy)), invProjM);
                mirrorAt = (toWorld * float4(hitView, 1.0)).xyz;
                hit.z *= smoothstep(world.y + 0.03, world.y + 0.25, mirrorAt.y);
            }
            if (hit.z > 0.001) {
                float3 hitAlb = pow(saturate(src.sample(s, hit.xy).rgb), 2.2);
                float3 hitLit = hitAlb * (sunColor * day * 0.55 + skyAmbient * 0.9 + 0.015);
                if (haveVoxels) {
                    hitLit += mirroredLamps(u, voxels, hitAlb, mirrorAt, R, dim, day);
                }
                reflColor = mix(reflColor, hitLit, hit.z);
            }
        }
        reflColor *= 0.85 * saturate(u.reflections);
        float film = saturate(rainWet) * (1.0 - puddleCover) * filmGloss;
        float mirrored = saturate(F * (puddleCover + film * 0.55 * skyVis));
        lit = mix(lit, reflColor, mirrored);
        detail *= 1.0 - mirrored;
        boltNormal = N;
        boltGloss = mirrored;
        // Sun glint: sharp on water, broad on the wet film.
        float3 H = normalize(toSun + V);
        if (dot(N, toSun) > 0.0 && toSun.y > 0.0) {
            float alpha2 = roughFilm ? 0.12 : mix(0.03, 0.0012 + (rainOnSurface ? saturate(rainNow(u)) * 0.012 : 0.0), puddleCover);
            float spec = fresnelWater(saturate(dot(V, H))) * beckmannD(saturate(dot(N, H)), alpha2)
                       / (4.0 * max(cosI, 0.05));
            lit += sunColor * min(spec * M_PI_F * day * shadow * mix(1.0, 0.2, saturate(rainNow(u))), 30.0)
                 * saturate(puddleCover + film * 0.7);
        }
    }

    // Ray Tracing > Reflections: quartz, polished stone, concrete, glazed
    // terracotta and metal blocks mirror what is around them. The ray tries
    // the screen first, then the voxel volume, then the sky; a slightly
    // rough finish tilts it by a hash fixed on the surface.
    if (rayTracing(u) && u.rtRefl > 0.01 && haveVoxels && !sky && !isWater && !fullWater && !waveHit
        && !underwater(u) && puddleCover < 0.5 && length(pos) < 160.0) {
        float3 an = abs(worldNormal);
        float3 faceN = an.y >= an.x && an.y >= an.z ? float3(0.0, sign(worldNormal.y), 0.0)
            : (an.x >= an.z ? float3(sign(worldNormal.x), 0.0, 0.0) : float3(0.0, 0.0, sign(worldNormal.z)));
        float3 gv = worldToVoxel(u, floor(world - faceN * 0.25) + 0.5);
        float gm = voxelInside(gv, dim) ? voxelMaterial(voxels, gv, dim) * 255.0 : 0.0;
        bool metal = gm > 118.0 && gm < 122.0;
        bool polished = gm > 110.0 && gm < 114.0;
        if ((metal || polished) && dot(worldNormal, faceN) > 0.9) {
            float dist = length(pos);
            float4x4 projM = projMatrix(u);
            float4x4 invProjM = invMatrix(u);
            float rough = metal ? 0.07 : 0.035;
            float3 tb;
            float3 bb;
            basisFromNormal(faceN, tb, bb);
            float3 q = floor(world * 16.0);
            float2 hr = float2(hash21(q.xz * 0.53 + q.y * 0.91), hash21(q.zy * 0.47 - q.x * 0.33)) - 0.5;
            float3 Nr = normalize(faceN + (tb * hr.x + bb * hr.y) * rough);
            float3 V = viewDir;
            float3 R = reflect(-V, Nr);
            R = normalize(R + faceN * max(0.02 - dot(R, faceN), 0.0));
            float cosI = saturate(dot(faceN, V));
            float3 F0 = metal ? saturate(albedoLin * 1.2) : float3(0.045);
            float3 F = F0 + (1.0 - F0) * pow(1.0 - cosI, 5.0);
            float3 reflColor = skyAt(skyTex, u, R, toSun).rgb;
            float3 reflView = float3(dot(R, toWorld[0].xyz), dot(R, toWorld[1].xyz), dot(R, toWorld[2].xyz));
            // Off screen: the volume knows where blocks stand, not their colour.
            reflColor = traceReflection(voxels, worldToVoxel(u, world) + faceN * 0.1, R, dim, reflColor * skyVis, true);
            float3 hit = screenReflection(depthTex, pos + reflView * 0.05, reflView, projM, invProjM, dist);
            if (hit.z > 0.001) {
                float3 hitAlb = pow(saturate(src.sample(s, hit.xy).rgb), 2.2);
                float3 hitLit = hitAlb * (sunColor * day * 0.55 + skyAmbient * 0.9 + 0.015);
                reflColor = mix(reflColor, hitLit, hit.z);
            }
            float amount = saturate(u.rtRefl);
            float3 mirrored = F * amount;
            // Metal has no diffuse light of its own; stone keeps its colour
            // and only takes the mirror on top, most at grazing angles.
            lit = metal ? mix(lit, reflColor * F, 0.75 * amount) : lit * (1.0 - mirrored) + reflColor * mirrored;
            detail *= 1.0 - (metal ? 0.75 * amount : luma(mirrored));
            // The sun's own glint.
            float3 H = normalize(toSun + V);
            if (dot(faceN, toSun) > 0.0 && toSun.y > 0.0) {
                float a2 = metal ? 0.012 : 0.004;
                float spec = beckmannD(saturate(dot(faceN, H)), a2) / (4.0 * max(cosI, 0.05));
                lit += sunColor * F * min(spec * M_PI_F * day * shadow * mix(1.0, 0.2, saturate(rainNow(u))), 20.0) * amount;
            }
        }
    }

    if (swash.foam > 0.01) {
        // The same foam as on the sea, finer, as the sheet is thin, and drawn
        // about by its eddies.
        const float finer = 2.3;
        float2 eddy = float2(noise3(float3(world.xz * 0.8, u.oceanTime * 0.25)), noise3(float3(world.xz * 0.8 + 7.3, u.oceanTime * 0.25))) - 0.5;
        float footS = length(pos) * 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3) / sqrt(max(viewDir.y, 0.05));
        FoamLook left = foamLook(foamTex, (world.xz + eddy * 0.9) * finer, saturate(swash.foam * (0.12 + 0.7 * swash.foam)), footS * finer);
        float cover = left.cover;
        float film = swash.foam * 0.10;
        float3 foamLitS = 0.85 * left.light * (sunColor * day * shadow * saturate(toSun.y * 0.8 + 0.3) + skyAmbient * skyVis * 0.8);
        lit = mix(lit, foamLitS, saturate(max(cover * 0.95, film)));
        detail *= 1.0 - saturate(max(cover * 0.95, film));
    }

    if (isWater && waterFetch > 0.35 && waveAmount > 0.20) {
        // A broken, moving foam band at shallow sea margins. Small enclosed
        // ponds stay clear; deeper water naturally loses the shore foam.
        float shore = 1.0 - smoothstep(0.75, 3.5, waterDepth);
        float foamNoise = noise3(float3(
            world.xz * 0.46 + float2(u.time * 0.06, -u.time * 0.043),
            u.time * 0.12));
        float foam = shore * smoothstep(0.52, 0.78, foamNoise)
                   * waterFetch * saturate(waveAmount) * 0.28
                   * (waterCol.valid && waterCol.cls == 3 ? waterCol.shelter * waterCol.shelter : 1.0);
        lit = mix(lit, float3(0.62, 0.72, 0.75), foam);
    }


    // A side face of water that is falling or spilling. The edge of a still
    // pool also reconstructs a sideways normal, so the map has to confirm it.
    bool fallFace = false;
    WaterColumn faceCol = noWaterColumn();
    if (!fullWater && isWater && abs(worldNormal.y) < 0.5 && !underwater(u) && opaqueReady(u)) {
        faceCol = waterColumnAt(waterMap, u, world.xz - worldNormal.xz * 0.3);
        fallFace = faceCol.valid && (faceCol.falling || faceCol.flowing);
    }
    if (!sky && !behindPass && !underwater(u) && opaqueReady(u) && viewDir.y > 0.0
        && waterDistXZ > u.waterDistance - 16.0 && u.waterDistance > 0.5 && !(perfSkip & 4096)
        && (waveHit ? rasterSea : frontLayer && raw.b > raw.r * 1.08
            && abs(fract(world.y) - 0.889) < 0.05 + length(pos) * 0.0025)) {
        // Open water past the water map, found by the height of its surface.
        // Left as vanilla drew it, it stood as a flat blue band under the
        // horizon. Waves, sky and sun as on the sea nearby, but no floor.
        float3 far = openSea(oceanWave, skyTex, foamTex, u, world.xz, length(pos), viewDir, toSun, sunColor * (day * shadow), skyAmbient, day);
        lit = mix(lit, far, saturate(u.waterTint + 0.15));
        detail = 0.0;
    }
    if (fullWater || fallFace) {
        seen[0] = 1u;
    }
    if (fallFace) {
        seen[1] = 1u;
    }
    if (fullWater) {
        // ------------------------------------------------ full water surface
        float dist = length(pos);
        float3 V = viewDir;
        float cosV = max(V.y, 0.02);
        int cls = waterCol.valid ? waterCol.cls
            : (waterBodyFetch(voxels, u, world, dim, haveVoxels) > 0.7 ? 2 : 1);
        int otype = waterCol.valid ? waterCol.type : (cls == 2 ? 3 : 5);
        WaterStyle style = waterStyle(u, cls);
        float3 absorb;
        float3 backscatter;
        float3 scatter;
        waterOptics(u, otype, cls, absorb, backscatter, scatter);
        float rainAmt = saturate(rainNow(u));
        // World size of one pixel on the water, stretched at grazing angles.
        float pixAngle = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
        float footprint = dist * pixAngle / sqrt(cosV);

        // Waves: the shared ocean simulation, filtered to what this body holds.
        // The sea's swell follows the swell map, the same one that raised
        // its surface, so slopes and height agree up to the beach.
        float swell = cls == 3 ? swellAt(swellTex, u, world.xz) : 0.0;
        // Sheltered sea (a channel through a village, a harbour) keeps only a
        // little chop; the swell map is already scaled down there.
        float shelter = cls == 3 && waterCol.valid ? waterCol.shelter : 1.0;
        float3 weights = style.cascade * u.waves * (1.0 + rainAmt * 0.35);
        weights.z *= mix(0.2, 1.0, shelter);
        if (cls == 3) {
            // The swell's slopes belong to its height; All Waves only scales
            // the ripples on top.
            weights.xy = float2(swell);
        }
        // The long waves' height first: the short ones break on their crests.
        float seaH = cls == 3 && u.oceanHeight > 0.05 && swell > 0.01
            ? seaSwellHeight(oceanHeightTex, world.xz, dist * pixAngle) * swell : 0.0;
        float crest = smoothstep(-0.1, 0.45, seaH / max(u.oceanHeight, 0.05));
        // Surf sets running onto the shore. The ripples follow the water up
        // their faces.
        // Measured from the swell the ray was marched over (seaGapAt), at the
        // same mip level and with the same fade, or the point would lie off
        // the breaker's outline.
        float swellLeft = 1.0 - smoothstep(u.waterDistance * 0.55, u.waterDistance * 0.92, length(world.xz - float3(u.camPos).xz));
        BreakerLook surf = breakerLook(surfTex, breakerTex, lumpTex, foamTex, u, world, world.y - u.seaY - seaH * swellLeft, seaMapAt(swellTex, u, world.xz).b, V, toSun, dist * pixAngle);
        surf.on = cls == 3 ? surf.on : 0.0;
        float2 waterXz = world.xz;
        float2 foamXz = world.xz;
        float facing = cosV;
        float2 stretched = V.xz;
        if (surf.on > 0.5) {
            waterXz += surf.dir * (world.y - u.seaY);
            // Foam lies on the breaker laid out flat, or it would smear down
            // the faces: ahead of the crest the way down leads on toward the
            // shore, behind it back out. It fades where the wave runs flat.
            // The ripples would alias where this squeezes them.
            float side = clamp(surf.ahead * 2.0, -1.0, 1.0) * (1.0 - smoothstep(1.5, 5.5, abs(surf.ahead)));
            foamXz += surf.dir * (side * max(surf.height * 0.93 - (world.y - u.seaY), 0.0));
            weights.y = max(weights.y, 0.6);
            facing = max(saturate(dot(surf.N, V)), 0.06);
            footprint = dist * pixAngle / sqrt(facing);
            // The way the pixel is stretched, over the face laid out flat.
            float3 lean = V - surf.N * dot(surf.N, V);
            stretched = lean.xz + surf.dir * lean.y;
        }
        float4 oc = sampleOceanSlant(oceanWave, waterXz, weights, dist * pixAngle, dist * pixAngle / max(facing, 0.05),
                                     normalize(stretched + float2(1.0e-5, 0.0)), cls == 3 ? crest : 0.5);
        float2 slope = oc.xy;
        float slopeVar = oc.z;
        // How much of the sea breaks is decided where the foam forms, by the wind.
        float whitecap = oc.w * style.whitecap;
        whitecap *= shelter * shelter;
        float flowFoam = 0.0;
        float splashFoam = 0.0;
        if (waterCol.valid && waterCol.flowing && length(waterCol.flow) > 0.05) {
            // Flowing water: ripples dragged along the current, two phases
            // cross-faded so the texture never stretches.
            float t = u.oceanTime * 0.6;
            float p0 = fract(t);
            float p1 = fract(t + 0.5);
            float blend = abs(p0 * 2.0 - 1.0);
            float2 f = waterCol.flow * 1.6;
            float4 s0 = sampleCascade(oceanWave, world.xz - f * p0, 2u, footprint);
            float4 s1 = sampleCascade(oceanWave, world.xz - f * p1 + 0.37, 2u, footprint);
            slope += mix(s0.xy, s1.xy, blend) * 0.9 * u.waves;
            float streak = noise3(float3((world.xz - waterCol.flow * u.oceanTime * 1.2) * float2(1.3, 1.3), u.oceanTime * 0.3));
            flowFoam = length(waterCol.flow) * 0.45 * smoothstep(0.55, 0.85, streak);
        }
        float inflowD = -1.0;
        if (waterCol.valid && waterCol.inflow) {
            // Rings running out from where water falls or flows in, across
            // the whole body, and churn right at the foot of a fall.
            float2 grad;
            inflowD = inflowField(waterMap, world.xz, grad);
            // How far the water drops into the body: the tallest falling
            // column around the entry. A fall of ten blocks and more hits
            // hard: a wider boil, white water pushed outwards, higher rings.
            float impact = 0.0;
            float2 outward = length(grad) > 1.0e-4 ? normalize(grad) : float2(0.0);
            if (inflowD >= 0.0 && inflowD < 9.0 && u.fallImpact > 0.001) {
                float2 entry = world.xz - outward * inflowD;
                float drop = 0.0;
                for (int k = 0; k < 9; k++) {
                    WaterColumn fc = waterColumnAt(waterMap, u, entry + float2(float(k % 3) - 1.0, float(k / 3) - 1.0));
                    if (fc.valid && fc.falling) {
                        drop = max(drop, fc.top - waterCol.top);
                    }
                }
                impact = smoothstep(3.0, 14.0, drop) * u.fallImpact;
            }
            int bo = clamp(cls, 0, 4) * 8;
            slope += inflowSlope(inflowD, grad, u.waterBodies[bo + 6], u.waterBodies[bo + 7], u.oceanTime)
                   * saturate(1.0 - footprint * 2.0) * (1.0 + 1.2 * impact);
            float boilR = 2.2 + 2.5 * impact;
            if (inflowD >= 0.0 && inflowD < boilR + 0.3) {
                float near = 1.0 - smoothstep(0.3, boilR, inflowD);
                float2 churn = float2(noise3(float3(world.xz * 3.1, u.oceanTime * (2.0 + impact))),
                                      noise3(float3(world.xz * 3.1 + 7.0, u.oceanTime * (2.0 + impact)))) - 0.5;
                slope += churn * 0.35 * near * (1.0 + 1.5 * impact);
                splashFoam = near * 0.85;
                if (impact > 0.0) {
                    // Boils welling up and white water running out from
                    // the foot, broken into patches.
                    float boil = noise3(float3(world.xz * 1.4 - outward * u.oceanTime * 1.6, u.oceanTime * 0.7));
                    float churnBig = noise3(float3(world.xz * 0.9, u.oceanTime * 1.1));
                    slope += (float2(boil, churnBig) - 0.5) * 0.5 * near * impact;
                    float white = near * near * smoothstep(0.4, 0.75, boil) * saturate(impact) * 0.8;
                    splashFoam = max(splashFoam * (1.0 + 0.3 * impact), white);
                }
            }
        }
        if (rainAmt > 0.02) {
            slope += rainRipples(world.xz, u.oceanTime) * rainAmt * saturate(1.0 - footprint * 4.0);
        }
        float3 N = surf.on > 0.5 ? breakerRipples(surf, slope) : normalize(float3(-slope.x, 1.0, -slope.y));
        boltNormal = N;
        boltGloss = 0.04 + 0.96 * pow(1.0 - saturate(dot(N, viewDir)), 5.0);
        N = facingNormal(N, V, 0.04);
        float alpha2 = 0.0012 + slopeVar + rainAmt * 0.012;
        float cosI = saturate(dot(N, V));
        float sigma = sqrt(max(slopeVar, 0.0) * 0.5);
        float F = roughFresnel(cosI, sigma);

        // Water column: from the frame captured before translucent terrain,
        // the true thickness along the ray and the floor without vanilla's
        // water texture over it.
        float3 T = refract(-V, N, 1.0 / 1.333);
        float tDown = max(-T.y, 0.15);
        float depthV;
        float3 floorAlb;
        float4x4 invProjM = invMatrix(u);
        float4x4 projM = projMatrix(u);
        if (opaqueReady(u)) {
            float od = unpackDepth(opaqueDepthTex.sample(depthSampler, uv));
            float thickness = od > kOpenSky ? 400.0 : max(length(viewPos(uv, od, invProjM)) - dist, 0.0);
            depthV = thickness * cosV;
            float2 useUv = uv;
            // The waves shift the floor; the constant bend of level water does
            // not. That bend lifts the floor by a quarter of its depth, and
            // what it would show next to a bank or a step in the floor is
            // hidden on the screen: the lookup tore the floor into polygons.
            float3 level = refract(-V, float3(0.0, 1.0, 0.0), 1.0 / 1.333);
            float path = min(depthV / tDown, 12.0);
            float3 fv = world - V * thickness + (T - level) * path - float3(u.camPos);
            float3 floorView = float3(dot(fv, toWorld[0].xyz), dot(fv, toWorld[1].xyz), dot(fv, toWorld[2].xyz));
            float4 fc = projM * float4(floorView, 1.0);
            float2 floorUv = fc.w > 0.01 ? fc.xy / fc.w * 0.5 + 0.5 : uv;
            if (all(floorUv >= float2(0.0)) && all(floorUv <= float2(1.0))) {
                float fd = unpackDepth(opaqueDepthTex.sample(depthSampler, floorUv));
                float3 there = viewPos(floorUv, fd, invProjM);
                float height = dot(there, float3(toWorld[0].y, toWorld[1].y, toWorld[2].y)) + u.camPos[1];
                // Only shift onto something that really lies under the water.
                if (fd > kOpenSky || (height < world.y + 0.05 && length(there) > dist + 0.05)) {
                    useUv = floorUv;
                }
            }
            floorAlb = pow(saturate(opaqueTex.sample(s, useUv).rgb), 2.2);
            if (surf.on > 0.5 && waterCol.valid) {
                // A wave seen from the front: the look goes into its body, and
                // what the screen shows behind it is not the floor under it.
                // Between the waves the floor stays as it is on level water.
                float raised = smoothstep(0.1, 0.8, world.y - u.seaY);
                depthV = mix(depthV, max(depthV, waterCol.depth + world.y - u.seaY), raised);
            }
        } else {
            depthV = waterCol.valid ? max(waterCol.depth - 0.11, 0.2)
                : waterColumnDepth(voxels, materialVoxel, dim, haveVoxels, u.waterQuality);
            floorAlb = albedoLin;
        }
        float pathDown = depthV / tDown;

        float fsun = fresnelWater(saturate(toSun.y));
        float cosSunT = sqrt(max(1.0 - (1.0 - toSun.y * toSun.y) / 1.777, 0.04));
        float3 kd = (absorb + backscatter) * 1.25;
        float3 extinction = absorb + scatter;
        // A breaker's own water stands between its tube and the sun.
        float3 shaft = surf.on > 0.5 ? exp(-(absorb + scatter * 0.25) * surf.through * 1.4) : float3(1.0);
        float3 sunIn = sunColor * (day * shadow * max(toSun.y, 0.0) * (1.0 - fsun)) * mix(1.0, 0.1, rainAmt) * shaft;
        float3 skyIn = skyAmbient * skyVis * (0.35 + 0.25 * day) * surf.open;
        float3 tSun = exp(-kd * depthV / cosSunT);
        float3 tSky = exp(-kd * depthV * 1.2);
        float3 tView = exp(-extinction * pathDown);
        float3 floorPos = world + T * pathDown;
        float caus = caustics(floorPos.xz + floorPos.y * 0.35, u.oceanTime);
        // The caustic web averages about 0.08; scaled so the floor keeps its
        // mean brightness and only the pattern is added.
        float causAmt = mix(1.0, 0.6 + caus * 5.0, saturate(u.waves) * saturate(depthV * 0.8));
        float3 floorLit = floorAlb * (sunIn * tSun * causAmt + skyIn * tSky);
        float3 deep = waterDeepReflectance(absorb, backscatter);
        float3 column = deep * (sunIn + skyIn) * 4.0 * (1.0 - tView * tSky);
        float3 underSurface = floorLit * tView + column;
        float3 seaBody = deep * (sunIn + skyIn) * 4.0;
        // Surf: over the shallows the swell stands up and its crests spill,
        // a line of white at a time, not a carpet.
        float spilling = 0.0;
        if (cls == 3 && u.oceanHeight > 0.05 && swell > 0.01 && swell < 0.97) {
            float shallows = smoothstep(0.0, 0.2, swell) * (1.0 - smoothstep(0.5, 0.9, swell));
            float ragged = noise3(float3(world.xz * 0.21, u.oceanTime * 0.11));
            spilling = shallows * smoothstep(0.16, 0.42, seaH / max(u.oceanHeight * swell, 0.05) * 0.4 + ragged * 0.3 - 0.06)
                     * saturate(u.oceanHeight * 1.5) * (0.35 + 0.35 * u.breaking) * shelter * shelter;
        }
        float4 surfLeft = cls == 3 && surfOn(u) ? surfLeftTex.sample(swellSampler, world.xz / 1024.0) : float4(0.0);
        float stirred = surf.on * 0.45 * smoothstep(-0.4, 0.5, surf.phase) * smoothstep(0.3, 1.5, surf.height) * (1.0 - smoothstep(0.6, 2.4, surf.ahead));
        FoamLook seaFoam = foamLook(foamTex, foamXz - float2(u.windDir) * u.oceanTime * 0.12,
                                    cls == 3 || whitecap > 0.004 ? saturate(max(max(whitecap, spilling), surfLeft.x * 0.5) * u.foamAmount) : 0.0, footprint);
        // Surf stirs air and sand into the shallows.
        seaFoam.milk = max(seaFoam.milk, max(stirred, surf.on * surf.white));
        if (seaFoam.milk > 0.004) {
            // Bubbles under a breaker turn the water pale and hide the floor.
            float3 milk = scatter / (scatter + absorb * 0.35) * float3(0.55, 0.62, 0.6) * (sunIn + skyIn) * 0.34;
            seaBody = mix(seaBody, milk, seaFoam.milk * 0.75);
            underSurface = mix(underSurface, seaBody, seaFoam.milk * 0.8);
        }
        // Reflection: sky, then the on-screen sky with clouds, then screen
        // space reflection of terrain, then the voxel trace near the camera.
        float3 R;
        float openSky;
        float3 reflColor = seaMirror(skyTex, u, N, V, toSun, sigma, cls == 3 ? seaRoughness(u) : 0.02, seaBody, R, openSky);
        float3 reflView = float3(dot(R, toWorld[0].xyz), dot(R, toWorld[1].xyz), dot(R, toWorld[2].xyz));
        // Looking down, Fresnel keeps reflections to a few percent; the
        // screen space march only runs where it can be seen.
        bool ssrHit = false;
        if (u.waterQuality > 0.5 && u.reflections > 0.01 && F > 0.05) {
            float3 hit = screenReflection(depthTex, pos + reflView * 0.05, reflView, projM, invProjM, dist);
            float3 mirrorAt = world;
            if (hit.z > 0.001) {
                // Nothing at or below the water line can show up in its
                // reflection; such a hit is the water surface itself, reached
                // through depth precision at a grazing angle.
                float3 hitView = viewPos(hit.xy, unpackDepth(depthTex.sample(depthSampler, hit.xy)), invProjM);
                mirrorAt = (toWorld * float4(hitView, 1.0)).xyz;
                hit.z *= smoothstep(world.y + 0.15, world.y + 0.6, mirrorAt.y);
            }
            if (hit.z > 0.001) {
                float3 hitAlb = pow(saturate(src.sample(s, hit.xy).rgb), 2.2);
                float3 hitLit = hitAlb * (sunColor * day * 0.55 + skyAmbient * 0.9 + 0.015);
                if (haveVoxels) {
                    hitLit += mirroredLamps(u, voxels, hitAlb, mirrorAt, R, dim, day);
                }
                reflColor = mix(reflColor, hitLit, hit.z);
                ssrHit = hit.z > 0.5;
            }
        }
        if (!ssrHit && haveVoxels && dist < 90.0) {
            reflColor = traceReflection(voxels, worldToVoxel(u, world) + float3(0.0, 0.9, 0.0), R, dim, reflColor, true);
        }
        if (surf.on > 0.5) {
            float3 itself = mix(seaBody, (sunColor * day * 0.5 + skyIn) * 0.8, surf.mirror.y / max(surf.mirror.x, 1.0e-3));
            reflColor = mix(reflColor, itself, surf.mirror.x);
        }
        reflColor *= 0.85 * saturate(u.reflections) * mix(0.35, 1.0, surf.open);

        // Sun glint: Beckmann lobe, widened by the slopes the mips averaged away.
        float3 sunSpec = float3(0.0);
        float3 H = normalize(toSun + V);
        float nl = dot(N, toSun);
        if (nl > 0.0 && toSun.y > 0.0) {
            float spec = fresnelWater(saturate(dot(V, H))) * beckmannD(saturate(dot(N, H)), alpha2)
                       / (4.0 * max(cosI, 0.05));
            sunSpec = sunColor * min(spec * M_PI_F * day * shadow * mix(1.0, 0.2, rainAmt), 40.0) * mix(1.0, openSky, 0.7) * shaft.g;
        }

        // Foam: whitecaps from the simulation, breaking waves at the shore,
        // churn under falling water and streaks on fast currents.
        float shore = 0.0;
        if (style.shore > 0.0 && depthV < 1.2) {
            // Block edges under the surface are hard steps in depth; noise in
            // the threshold breaks them up so the foam line wanders.
            float wobble = (noise3(float3(world.xz * 0.9, u.oceanTime * 0.2)) - 0.5) * 0.6;
            float band = 1.0 - smoothstep(0.05, 1.0, depthV + wobble);
            float surge = 0.5 + 0.5 * sin(u.oceanTime * 1.3 - depthV * 6.0 + noise3(float3(world.xz * 0.25, 0.0)) * 9.0);
            // No surge line in a channel or harbour: nothing runs up there.
            shore = band * mix(0.25, 0.8, surge) * style.shore * saturate(u.wind / 5.0 + u.oceanHeight)
                  * shelter * shelter;
        }
        float cover = saturate(max(max(surfLeft.y, shore), max(splashFoam, flowFoam)) * u.foamAmount);
        float foamAmt = 0.0;
        if (cover > 0.002) {
            float pattern = foamPattern(world.xz + slope * 0.4, u.oceanTime);
            // Even dense foam keeps holes: sea foam is a lace over the water,
            // never a solid sheet.
            float dense = min(cover, 0.72);
            float near = smoothstep(1.0 - dense, 1.0 - dense + 0.25, pattern) * 0.9;
            foamAmt = mix(near, cover * 0.55, saturate(footprint * 3.0)) * saturate(cover * 3.0);
        }
        foamAmt = max(foamAmt, seaFoam.cover * 0.95);
        float foamLight = seaFoam.light;
        if (surf.on > 0.5) {
            // White water is thick where the wave has torn itself up and frays
            // into lace at its edge; threads of foam run up the face.
            float2 torn = breakerFoam(foamTex, surf, foamXz, footprint);
            float solid = torn.x * saturate(u.foamAmount + 0.3);
            foamAmt = max(max(foamAmt * (1.0 - 0.2 * surf.white), solid * 0.97), surf.streaks * 0.28 * saturate(u.foamAmount));
            foamLight = mix(foamLight, torn.y, solid);
        }
        // Foam takes the shape of the water under it: a rolling bore is lit
        // on its face and darker behind.
        float foamSun = surf.on > 0.5 ? saturate(dot(N, toSun) * 0.78 + 0.22) : saturate(toSun.y * 0.8 + 0.3);
        float3 foamLit = 0.85 * foamLight * (sunColor * (day * shadow * foamSun) * mix(shaft, float3(1.0), 0.15)
                                           + skyAmbient * (skyVis * (0.6 + 0.2 * N.y) * surf.open));

        float3 waterLit = (1.0 - F) * underSurface + F * reflColor + sunSpec * (1.0 - foamAmt);
        if (surf.on > 0.5) {
            // Light that has come through the wave: green where it is thin,
            // brightest looking against the sun.
            float3 hue = scatter / max(absorb * 0.6 + scatter, 1.0e-3);
            // Only what faces further away from the sun than level water
            // does, or the whole sea between the waves of a set turns pale.
            float from = saturate((toSun.y - dot(N, toSun)) / (1.0 + max(toSun.y, 0.0)));
            float along = 0.35 + 1.4 * pow(saturate(dot(-V, toSun) * 0.5 + 0.5), 4.0);
            waterLit += (1.0 - F) * hue * shaft * sunColor * (day * shadow * from * along * 0.5 * smoothstep(0.15, 1.2, surf.height));
        }
        if (seaH > 0.0) {
            float thin = saturate(seaH / max(u.oceanHeight, 0.05) * 1.6) * saturate(u.oceanHeight * 1.5);
            waterLit += (1.0 - F) * crestGlow(absorb, scatter, N, V, toSun, sunIn, skyIn, thin);
        }
        waterLit = mix(waterLit, foamLit, foamAmt);
        float fade = 1.0 - smoothstep(u.waterDistance - 16.0, u.waterDistance, waterDistXZ);
        // A crest standing in front of sky or beach has nothing under it to
        // tint: it replaces the pixel.
        float blend = waveHit && (!rasterSea || surf.on > 0.5) ? 1.0 : fade * saturate(u.waterTint + 0.15);
        lit = mix(lit, waterLit, blend);

        if (debugView(u) > 21.5) {
            float3 out;
            float m = debugView(u);
            if (m < 22.5) {
                // Body class: fountain magenta, pond green, lake cyan, ocean
                // blue, pool yellow; brightness = map (bright) or voxel
                // fallback (dim).
                float3 c = cls == 0 ? float3(1.0, 0.2, 0.9) : cls == 1 ? float3(0.2, 0.9, 0.2)
                         : cls == 2 ? float3(0.1, 0.9, 0.9) : cls == 4 ? float3(1.0, 0.85, 0.1)
                         : float3(0.1, 0.25, 1.0);
                out = c * (waterCol.valid ? 1.0 : 0.45);
                if (inflowD >= 0.0) {
                    // Inflow rings: white bands every two blocks from the entry.
                    out = mix(out, float3(1.0), 0.5 * step(0.5, fract(inflowD * 0.5)));
                }
            } else if (m < 23.5) {
                out = float3(saturate(depthV / 8.0), saturate(depthV / 32.0), u.opaqueReady);
            } else {
                out = float3(saturate(slope * 1.5 + 0.5), saturate(foamAmt + cover * 0.5));
            }
            dst.write(float4(out, 1.0), gid);
            return;
        }
    } else if (fallFace) {
        // The side of flowing or falling water, seen as clear water: the
        // scene behind bent by the moving sheet, tinted by the short path
        // through it, and the sky reflected at grazing angles. Where the ray
        // goes on into more water, a fall into the sea, that water keeps its
        // own surface and depth; the capture behind the sheet has no water
        // in it and showed the sea floor as through air.
        float dist = length(pos);
        float3 V = viewDir;
        float3 rd = -V;
        float4x4 invProjF = invMatrix(u);
        float4x4 projF = projMatrix(u);
        // Vanilla draws the sides as axis planes. Everything keyed to the
        // face uses the snapped normal: the reconstructed one wobbles from
        // pixel to pixel and from frame to frame, and a pattern keyed to it
        // shimmered in bands while walking past.
        float3 an = abs(worldNormal);
        bool faceX = an.x > an.z;
        float3 Nax = faceX ? float3(sign(worldNormal.x), 0.0, 0.0) : float3(0.0, 0.0, sign(worldNormal.z));
        float3 across = faceX ? float3(0.0, 0.0, 1.0) : float3(1.0, 0.0, 0.0);
        float along = faceX ? world.z : world.x;
        float fallSpeed = faceCol.falling ? 2.6 : 0.9;
        float flowT = u.oceanTime * fallSpeed;
        // Smooth, slow lens shapes running down the sheet, two sizes.
        float2 w1 = float2(noise3(float3(along * 1.7, world.y * 0.9 + flowT, 1.7)),
                           noise3(float3(along * 1.7 + 5.3, world.y * 0.9 + flowT, 6.1))) - 0.5;
        float2 w2 = float2(noise3(float3(along * 4.1, world.y * 2.3 + flowT * 1.6, 3.9)),
                           noise3(float3(along * 4.1 + 2.7, world.y * 2.3 + flowT * 1.6, 8.3))) - 0.5;
        float2 wob = w1 + w2 * 0.45;
        float3 Nf = normalize(Nax + across * wob.x * 0.30 + float3(0.0, wob.y * 0.22, 0.0));
        float cosI = saturate(abs(dot(Nf, V)));
        float F = fresnelWater(max(cosI, 0.05));

        // A thin sheet turns rays by a small angle; on screen that is the
        // same shift however far the background lies. Only take the shifted
        // sample if it still lies behind the sheet.
        // Falling water draws its lenses out along the fall: they bend the
        // view sideways far more than up and down.
        float2 bend = float2(wob.x, wob.y * 0.35) * (0.045 * u.fallWobble) * float2(projF[0][0], projF[1][1]) * 0.5;
        float2 behindUv = clamp(uv + bend, float2(0.0), float2(1.0));
        float od = unpackDepth(opaqueDepthTex.sample(depthSampler, behindUv));
        if (od <= kOpenSky && length(viewPos(behindUv, od, invProjF)) < dist + 0.05) {
            behindUv = uv;
            od = unpackDepth(opaqueDepthTex.sample(depthSampler, behindUv));
        }
        // What lies behind was lit on its own by the pass before, with its
        // own shadows, entities and sea; alpha 0 marks a pixel it skipped.
        uint2 bSize = uint2(aux.get_width(), aux.get_height());
        float4 behindPx = aux.read(min(uint2(behindUv * float2(bSize)), bSize - 1));
        if (behindPx.a < 0.25) {
            behindUv = uv;
            od = unpackDepth(opaqueDepthTex.sample(depthSampler, behindUv));
            behindPx = aux.read(min(uint2(behindUv * float2(bSize)), bSize - 1));
        }
        bool behindSky = od > kOpenSky;
        bool behindWater = behindPx.a > 0.75;
        float tBehind = behindSky ? 1.0e4 : length(viewPos(behindUv, od, invProjF));
        float3 behindLit;
        if (behindSky) {
            float3 bv = normalize(viewPos(behindUv, 1.0, invProjF));
            float3 bw = normalize((toWorld * float4(bv, 0.0)).xyz);
            float4 skyB = skyAt(skyTex, u, bw, toSun);
            behindLit = skyB.rgb + sunDisc(bw, toSun, rainNow(u)) * (1.0 - saturate(skyB.a))
                      + skyDetail(u, bw, toSun, rainNow(u), skyB.a);
        } else if (behindPx.a > 0.25) {
            behindLit = behindPx.rgb;
        } else {
            float3 behind = pow(saturate(opaqueTex.sample(s, behindUv).rgb), 2.2);
            behindLit = behind * (sunColor * day * shadow * 0.55 + skyAmbient * skyVis * 0.6 + blockLight + floorLight);
        }

        // More water further along the ray: step through the water map from
        // the sheet to what lies behind it. Not where the pass before already
        // drew that water's surface (the sea's waves).
        float rainAmtF = saturate(rainNow(u));
        // In the shade of a gorge that water gets no sun either; lit as in the
        // open it glowed pale blue between dark rocks.
        float3 sunInF = sunColor * (day * shadow * max(toSun.y, 0.0)) * mix(1.0, 0.3, rainAmtF);
        float3 skyInF = skyAmbient * skyVis * (0.35 + 0.25 * day);
        if (!behindWater) {
            float3 ro = float3(u.camPos);
            float t = dist + 0.1;
            float tEnter = -1.0;
            bool fromSide = false;
            WaterColumn wc = noWaterColumn();
            for (int k = 0; k < 40 && t < tBehind && t < dist + 80.0; k++) {
                float3 p = ro + rd * t;
                WaterColumn c = waterColumnAt(waterMap, u, p.xz);
                // The map knows a column's surface and how many blocks of
                // water lie under it; below those, a source on a ledge has
                // air under it.
                float bottom = floor(c.top - 0.01) + 1.0 - c.depth;
                if (c.valid && !c.falling && p.y < c.top && p.y > bottom) {
                    wc = c;
                    tEnter = rd.y < -1.0e-3 ? t - (c.top - p.y) / -rd.y : -1.0e4;
                    // Water that stands right behind the sheet, as at the lip
                    // of a weir, is entered through its side: no surface lies
                    // in between that could mirror the sky.
                    fromSide = tEnter < dist;
                    tEnter = max(tEnter, dist);
                    break;
                }
                t += max(0.4, (t - dist) * 0.08);
            }
            if (tEnter > 0.0) {
                float3 absorbB;
                float3 backB;
                float3 scatterB;
                waterOptics(u, wc.type, wc.cls, absorbB, backB, scatterB);
                // The ray bends down at the surface; the path below is longer
                // than the straight line suggests.
                // The surface there carries the same waves as the rest of
                // that body; a flat mirror read as a smooth bright band.
                float3 pE = ro + rd * tEnter;
                WaterStyle styleB = waterStyle(u, wc.cls);
                float3 weightsB = styleB.cascade * u.waves;
                if (wc.cls == 3) {
                    weightsB.xy = float2(swellAt(swellTex, u, pE.xz));
                }
                float pixAngleB = 2.0 * u.invSize.y / max(projF[1][1], 1.0e-3);
                float2 slopeB = sampleOcean(oceanWave, pE.xz, weightsB, tEnter * pixAngleB / sqrt(max(-rd.y, 0.05))).xy;
                float3 NB = normalize(float3(-slopeB.x, 1.0, -slopeB.y));
                float cosE = clamp(dot(-rd, NB), 0.02, 1.0);
                float cosT = sqrt(max(1.0 - (1.0 - cosE * cosE) / 1.777, 0.0));
                float pathB = behindSky ? 80.0 : tBehind - tEnter;
                float stretch = cosE / max(cosT, 0.05);
                bool hidden = behindSky;
                if (fromSide) {
                    stretch = 1.0;
                    float up = (wc.top - pE.y) / max(rd.y, 1.0e-3);
                    if (rd.y > 0.0 && up < pathB) {
                        // A flat ray reaches the surface from below and is
                        // thrown back down into the body of water.
                        pathB = up * 2.0 + 2.0;
                        hidden = true;
                    }
                }
                float L = min(pathB * stretch, 80.0);
                float3 tB = exp(-(absorbB + scatterB) * L);
                float3 colB = waterDeepReflectance(absorbB, backB) * (sunInF + skyInF) * 4.0 * (1.0 - tB);
                float3 floorB = hidden ? float3(0.0) : behindLit * exp(-(absorbB + backB) * 1.25 * L * 0.5);
                float Fe = fromSide ? 0.0 : fresnelWater(cosE);
                float3 Re = reflect(rd, NB);
                Re.y = max(Re.y, 0.015);
                Re = normalize(Re);
                float3 reflB = skyRadiance(Re, toSun, rainNow(u)) * 0.85 * saturate(u.reflections);
                behindLit = (1.0 - Fe) * (floorB * tB + colB) + Fe * reflB;
            }
        }

        // The sheet itself: a block of water, crossed at an angle.
        float3 absorbF;
        float3 backF;
        float3 scatterF;
        waterOptics(u, faceCol.type, faceCol.cls, absorbF, backF, scatterF);
        float sheet = clamp(1.0 / max(abs(dot(Nax, V)), 0.3), 1.0, 3.0);
        sheet = min(sheet, max(tBehind - dist, 0.2));
        float3 tView = exp(-(absorbF + scatterF) * sheet);
        float3 lightIn = sunColor * day * shadow * 0.5 + skyAmbient * skyVis * 0.5 + blockLight;
        float3 column = waterDeepReflectance(absorbF, backF) * lightIn * 1.5 * (1.0 - tView);
        float3 through = behindLit * tView + column;

        float3 R = reflect(-V, Nf);
        float mirrorY = R.y;
        R.y = max(R.y, 0.02);
        float3 reflColor = skyRadiance(normalize(R), toSun, rainNow(u)) * skyVis * 0.85 * saturate(u.reflections);
        // Looking down at the sheet it mirrors the water or the ground below,
        // which shows far less of the sky than the sky itself.
        reflColor *= mix(1.0, fresnelWater(max(-mirrorY, 0.05)) + 0.06, smoothstep(0.0, 0.12, -mirrorY));
        // Between rock walls it mirrors rock: edges seen at a flat angle
        // shone like cut glass there.
        if (haveVoxels && dist < 90.0) {
            reflColor = traceReflection(voxels, worldToVoxel(u, world) + Nax * 0.6, normalize(R), dim, reflColor, true);
        }

        // The water a fall ends in, and how far it falls to get there.
        float poolTop = -1.0e4;
        float drop = 0.0;
        if (faceCol.falling && max(u.fallStreaks, u.fallImpact) > 0.001) {
            float2 cellC = floor(world.xz - Nax.xz * 0.3) + 0.5;
            for (int k = 0; k < 4; k++) {
                float2 o = k == 0 ? float2(1.0, 0.0) : k == 1 ? float2(-1.0, 0.0) : k == 2 ? float2(0.0, 1.0) : float2(0.0, -1.0);
                WaterColumn pc = waterColumnAt(waterMap, u, cellC + o);
                // Below this point: the source on the ledge above is no pool.
                if (pc.valid && !pc.falling && pc.top < world.y + 0.1) {
                    poolTop = max(poolTop, pc.top);
                }
            }
            drop = faceCol.top - poolTop;
        }

        // Air in falling water, only as much as the setting asks for. The
        // pattern is fixed to the water as it leaves the lip and seen after
        // the time it took to fall to here: it stretches into long strands as
        // the fall gathers speed. Glassy at the lip, whiter further down.
        float white = 0.0;
        float strand = 1.0;
        if (faceCol.falling && u.fallStreaks > 0.001) {
            float fallen = max(faceCol.top - world.y, 0.0);
            float left = u.oceanTime - sqrt((fallen + 0.35) * 0.32);
            float sway = (noise3(float3(along * 0.9, left * 1.3, 11.0)) - 0.5) * 0.35 * saturate(fallen * 0.3);
            float a = along + sway;
            float curtain = noise3(float3(a * 1.6, left * 1.9, 0.0));
            float cord = noise3(float3(a * 6.5, left * 3.1, 3.0));
            float fine = noise3(float3(a * 19.0, left * 6.0, 7.0));
            float texel = dist * 2.0 * u.invSize.y / max(projF[1][1], 1.0e-3);
            fine = mix(fine, 0.5, saturate(texel * 19.0));
            float body = curtain * 0.45 + cord * 0.35 + fine * 0.20;
            // A step in a stream is no glass wall either: it tumbles over the
            // stones and is white from the start.
            float tumble = 0.8 * smoothstep(0.02, 0.35, fallen) * (1.0 - smoothstep(2.0, 5.0, drop));
            float cover = saturate(u.fallStreaks) * mix(0.30, 1.0, max(1.0 - exp(-fallen * 0.22), tumble));
            float edge = mix(0.80, 0.24, cover);
            white = smoothstep(edge, edge + 0.22, body) * mix(0.55, 0.90, cover) * saturate(u.foamAmount + 0.2);
            strand = 0.48 + 0.52 * smoothstep(0.22, 0.78, cord * 0.55 + fine * 0.45);
        }
        // Where a tall fall meets the water below, it breaks up: the last
        // block or two of the sheet turns to white water and spray.
        float3 dbgFall = float3(1.0, 0.6, 0.1);
        if (faceCol.falling && u.fallImpact > 0.001) {
            dbgFall = float3(saturate(drop / 16.0), poolTop > -1.0e3 ? 1.0 : 0.0, saturate((world.y - poolTop) / 4.0));
            if (poolTop > -1.0e3 && drop > 3.0) {
                float impactF = smoothstep(3.0, 14.0, drop) * u.fallImpact;
                float above = world.y - poolTop;
                float zone = 1.0 - smoothstep(0.0, 0.6 + 1.4 * saturate(impactF), above);
                float spray = noise3(float3(along * 3.0, world.y * 2.0 + u.oceanTime * 3.5, 5.0)) * 0.6
                            + noise3(float3(along * 7.0, world.y * 4.0 + u.oceanTime * 5.0, 9.0)) * 0.4;
                float breakup = zone * saturate(impactF) * mix(0.55, 1.0, smoothstep(0.35, 0.7, spray));
                white = max(white, breakup * 0.85);
            }
        }
        float3 foamSheet = 0.8 * strand * (sunColor * day * shadow * 0.7 + skyAmbient * skyVis * 0.9 + blockLight);
        lit = mix((1.0 - F) * through + F * reflColor, foamSheet, white);
        if (debugView(u) > 21.5) {
            dst.write(float4(dbgFall, 1.0), gid);
            return;
        }
    } else if (debugView(u) > 21.5) {
        dst.write(float4(float3(luma(saturate(raw)) * 0.25), 1.0), gid);
        return;
    }

    if (fromBelow) {
        // The surface seen from below. Inside Snell's window (about 49 degrees
        // around straight up) the sky and whatever stands above the water
        // shows through, squeezed and wobbling with the waves. Outside it the
        // surface is a mirror of the water below: total internal reflection.
        float3 sigA;
        float3 sigS;
        float3 tintU;
        underwaterMedium(u, 1.08, sigA, sigS, tintU);
        float3 rdU = normalize(world - float3(u.camPos));
        // A pool or a pond lies much calmer than the sea.
        int camCls = int(u.camWaterClass + 0.5);
        float chop = camCls == 3 ? 1.0 : (camCls == 2 ? 0.55 : 0.2);
        float3 waveN = waterNormal(world.xz, u.time, (0.35 + 0.7 * saturate(u.waves)) * chop, 0.6);
        // Small ripples on the swell break the window's rim into fine glints.
        float3 ripple = waterNormal(world.xz * 2.7 + 17.0, u.time * 1.6, (0.2 + 0.35 * saturate(u.waves)) * chop, 0.6);
        waveN = normalize(waveN + float3(ripple.x, 0.0, ripple.z));
        float3 nIn = -waveN;
        float3 tr = refract(rdU, nIn, 1.333);
        float3 rr = reflect(rdU, nIn);
        float cosI = saturate(dot(rdU, waveN));
        float F = 1.0;
        float3 window = float3(0.0);
        if (dot(tr, tr) > 1.0e-6) {
            tr = normalize(tr);
            float cosT = saturate(dot(tr, waveN));
            float rs = (1.333 * cosI - cosT) / (1.333 * cosI + cosT);
            float rp = (1.333 * cosT - cosI) / (1.333 * cosT + cosI);
            F = saturate(0.5 * (rs * rs + rp * rp));
            float4 skyS = skyAt(skyTex, u, tr, toSun);
            window = skyS.rgb + sunDisc(tr, toSun, rainNow(u)) * 0.6 * (1.0 - saturate(skyS.a));
            float3 trView = float3(dot(tr, toWorld[0].xyz), dot(tr, toWorld[1].xyz), dot(tr, toWorld[2].xyz));
            float4 trClip = projMatrix(u) * float4(trView, 0.0);
            if (trClip.w > 0.001) {
                float2 tuv = trClip.xy / trClip.w * 0.5 + 0.5;
                if (all(tuv >= float2(0.0)) && all(tuv <= float2(1.0))) {
                    float edge = saturate(min(min(tuv.x, tuv.y), min(1.0 - tuv.x, 1.0 - tuv.y)) * 12.0);
                    float od = unpackDepth(opaqueDepthTex.sample(depthSampler, tuv));
                    if (od < kOpenSky) {
                        // Trees, banks and blocks above the water in that direction.
                        float3 pw = (toWorld * float4(viewPos(tuv, od, invProj), 1.0)).xyz;
                        if (pw.y > world.y - 0.2) {
                            float3 above = pow(saturate(opaqueTex.sample(s, tuv).rgb), 2.2);
                            above *= sunColor * day * 0.9 + skyAmbient * 1.4 + 0.02;
                            window = mix(window, above, edge);
                        }
                    }
                }
            }
            // Radiance is squeezed into the window: n^2 brighter under water.
            window *= (1.0 - F) * 1.78;
        }
        float3 camWU = float3(u.camPos);
        float camSkyU = haveVoxels ? underwaterSkyVis(voxels, u, camWU, camWU.y + u.camDepth, dim) : saturate(u.camSky);
        float3 mirror = underwaterRadiance(tintU, sigA, rr, toSun, sunColor * day, skyAmbient, camSkyU, u.camDepth);
        // What the mirror shows: the floor and walls under the water, found
        // by marching the reflected ray through the captured depth.
        float3 camT = toWorld[3].xyz;
        float tS = 0.4;
        float2 lastUv = float2(-1.0);
        bool mirrorHit = false;
        for (int i = 0; i < 20; i++) {
            float3 p = world + rr * tS;
            float3 rel = p - camT;
            float3 pv = float3(dot(rel, toWorld[0].xyz), dot(rel, toWorld[1].xyz), dot(rel, toWorld[2].xyz));
            float4 clip = projMatrix(u) * float4(pv, 1.0);
            if (clip.w <= 0.01) {
                break;
            }
            float2 suv = clip.xy / clip.w * 0.5 + 0.5;
            if (any(suv < float2(0.0)) || any(suv > float2(1.0))) {
                break;
            }
            float od = unpackDepth(opaqueDepthTex.sample(depthSampler, suv));
            float odLen = od > kOpenSky ? 1.0e6 : length(viewPos(suv, od, invProj));
            float pLen = length(pv);
            lastUv = od > kOpenSky ? lastUv : suv;
            if (pLen > odLen + 0.05) {
                if (pLen - odLen < tS * 0.25 + 0.6) {
                    mirrorHit = true;
                    float edge = saturate(min(min(suv.x, suv.y), min(1.0 - suv.x, 1.0 - suv.y)) * 10.0);
                    float3 alb = pow(saturate(opaqueTex.sample(s, suv).rgb), 2.2);
                    float3 hitLit = alb * (sunColor * day * 0.5 + skyAmbient * 1.4 + tintU * 0.3) * (0.3 + 0.7 * camSkyU)
                                  * exp(-sigA * u.camDepth * 0.7);
                    float3 tr2 = exp(-tS * (sigA + sigS));
                    mirror = mix(mirror, hitLit * tr2 + mirror * (1.0 - tr2), edge);
                }
                break;
            }
            tS *= 1.3;
        }
        if (!mirrorHit && lastUv.x >= 0.0) {
            // The ray left the screen or slipped behind a wall: the last
            // point it passed over is still the right kind of colour.
            float3 alb = pow(saturate(opaqueTex.sample(s, lastUv).rgb), 2.2);
            float3 hitLit = alb * (sunColor * day * 0.5 + skyAmbient * 1.4 + tintU * 0.3) * (0.3 + 0.7 * camSkyU)
                          * exp(-sigA * u.camDepth * 0.7);
            float3 tr2 = exp(-tS * (sigA + sigS));
            mirror = mix(mirror, hitLit * tr2 + mirror * (1.0 - tr2), 0.7);
        }
        lit = window + mirror * F;
    }

    // Haze takes the real sky colour, not the desaturated ambient tint, or
    // the distance turns grey. Under water the water itself is the haze.
    if (!underwater(u)) {
        // The haze lies low: from high up only the way across counts.
        float across = length(world.xz - float3(u.camPos).xz);
        float fogAmt = saturate(min(-pos.z, across) / max(u.farPlane, 32.0));
        fogAmt = pow(fogAmt, 3.0) * 0.16 * (1.0 - smoothstep(90.0, 220.0, float3(u.camPos).y - u.seaY));
        lit = mix(lit, skyRaw * (0.30 + 0.45 * day), fogAmt);
        detail *= 1.0 - fogAmt;
        // Rain hangs in the air as grey haze that swallows the distance.
        float rainFog = saturate(rainNow(u)) * (1.0 - exp(-length(pos) * u.rainHaze / 70.0)) * 0.6 * saturate(0.4 + 0.6 * u.rainHaze);
        lit = mix(lit, float3(0.23, 0.25, 0.28) * (0.3 + 0.7 * day), rainFog);
        detail *= 1.0 - rainFog;
        // The haze takes the colour of what lies behind it, the sky or the sea
        // that goes on, so the edge of the loaded world melts into it.
        float reach = length(pos) / max(u.hazeEnd, 16.0);
        float haze = u.worldKind < 0.5 ? smoothstep(0.82, 0.99, across / max(u.hazeEnd, 16.0))
            : u.worldKind < 1.5 ? 1.0 - exp(-pow(reach * 1.65, 1.5)) : smoothstep(0.55, 0.98, reach);
        if (haze > 0.0) {
            float3 ray = normalize((viewInv(u) * float4(normalize(pos), 0.0)).xyz);
            bool farSea;
            float3 behind = pastTheEdge(oceanWave, skyTex, shadeTex, foamTex, u, ray, toSun, skyAt(skyTex, u, ray, toSun).rgb, farSea);
            lit = mix(lit, behind, haze);
            detail *= 1.0 - haze;
        }
    }

    if (underwater(u) && u.underwater > 0.01) {
        // Submerged. Vanilla's water fog is switched off for this pass (it was
        // baked into the colour buffer and flattened everything to one blue),
        // so this block is the whole underwater look: daylight that fades with
        // depth (red first), caustics, absorption and in-scattering along the
        // view ray, brighter looking up than looking down.
        float submerged = saturate(u.underwater);
        float dist = length(pos);
        // A small spatial density variation gives natural patches of clear and
        // turbid water without flattening every material to one fog colour.
        float density = 1.08 + (noise3(world * 0.055 + float3(0.0, u.time * 0.012, 0.0)) - 0.5) * 0.28;
        float3 sigmaA;
        float3 sigmaS;
        float3 picked;
        underwaterMedium(u, density, sigmaA, sigmaS, picked);
        float3 camW0 = float3(u.camPos);
        float camSky = haveVoxels ? underwaterSkyVis(voxels, u, camW0, camW0.y + u.camDepth, dim) : saturate(u.camSky);
        float3 sunL = sunColor * day;
        float3 rdW = normalize(world - camW0);
        if (!fromBelow && !sky) {
            // How deep this point lies under the surface above it.
            float camTop = float3(u.camPos).y + u.camDepth;
            WaterColumn pc = waterColumnAt(waterMap, u, world.xz);
            float top = pc.valid && !pc.falling ? pc.top : camTop;
            float dP = max(top - world.y, 0.0);
            // Caustics: the surface focuses the sun into a moving web. It is
            // cast along the refracted sun ray, so the web on a deep floor is
            // the surface pattern shifted away from the sun, and it blurs out
            // with depth.
            float3 sunIn = refract(-toSun, float3(0.0, 1.0, 0.0), 1.0 / 1.333);
            float2 cp = world.xz + sunIn.xz * (dP / min(sunIn.y, -0.2));
            float caus = caustics(cp, u.time);
            caus = mix(0.35, caus * 1.4, exp(-dP * 0.05));
            float facing = 0.35 + 0.65 * saturate(worldNormal.y);
            lit += albedoLin * sunL * caus * facing * skyVis * shadow * 0.7 * submerged;
            // Light scattered around in the water column lights every side.
            lit += albedoLin * picked * (0.06 + 0.30 * camSky * day) * (0.5 + 0.5 * skyVis);
            // Daylight loses red, then green on its way down.
            lit *= mix(float3(1.0), exp(-(sigmaA * 0.7 + 0.004) * dP), submerged);
        }
        float3 inscatter = underwaterRadiance(picked, sigmaA, rdW, toSun, sunL, skyAmbient, camSky, u.camDepth);
        float3 trans = exp(-dist * (sigmaA + sigmaS));
        trans = mix(float3(1.0), trans, submerged);
        lit = lit * trans + inscatter * (1.0 - trans);
        detail *= luma(trans);
        // Suspended particles: tiny specks drifting in the light, a few per
        // block, tested at six distances along the ray at full resolution.
        float pixA = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
        float3 drift = float3(u.time * 0.018, -u.time * 0.030, u.time * 0.011);
        float3 maxP = max(picked.r, max(picked.g, picked.b)) > 0.0 ? picked / max(picked.r, max(picked.g, picked.b)) : float3(1.0);
        float3 moteLight = (sunL * 0.9 + skyAmbient * 1.6) * camSky * mix(float3(0.95, 0.9, 0.8), maxP, 0.45)
                         * exp(-sigmaA * u.camDepth * 0.7);
        float moteSum = 0.0;
        for (int k = 0; k < 6; k++) {
            float tk = 0.7 + float(k) * 0.9 + float(k * k) * 0.45;
            if (tk > dist) {
                break;
            }
            float3 q = (camW0 + rdW * tk) * 1.5 + drift;
            float3 cellM = floor(q);
            if (hash13(cellM + 23.17) < 0.6) {
                continue;
            }
            float3 centre = (cellM + float3(hash13(cellM + 1.31), hash13(cellM + 7.73), hash13(cellM + 14.19)) - drift) / 1.5;
            float along = dot(centre - camW0, rdW);
            if (along < 0.3 || along > dist) {
                continue;
            }
            float perp = length(centre - camW0 - rdW * along);
            float px = along * pixA;
            float r = max(0.008, px * 0.9);
            float speck = smoothstep(r, r * 0.25, perp) * saturate(0.008 / px);
            moteSum += speck * exp(-along * (sigmaA.g + sigmaS.g));
        }
        lit += moteLight * saturate(moteSum) * 0.5 * submerged;
    }
    lit += explodeLight(u, voxels, world, worldNormal, viewDir, albedoLin);
    if (boltsNow(u) && !underwater(u)) {
        bool wetFace = fullWater || waveHit;
        lit += boltLight(u, voxels, world, wetFace ? boltNormal : worldNormal, boltNormal, viewDir,
                         wetFace ? float3(0.02, 0.035, 0.04) : albedoLin, boltGloss, skyVis);
    }
    float3 camW = float3(u.camPos);
    float tmax = max(length(world - camW), 0.05);
    if (u.rainDrops > 0.001 && rainNow(u) > 0.002 && !behindPass) {
        float pixA = 2.0 * u.invSize.y / max(projMatrix(u)[1][1], 1.0e-3);
        float drops = rainDropCover(rainMap, u, camW, (world - camW) / tmax, tmax, pixA);
        if (drops > 0.0) {
            float3 skyLight = skyAmbient * (0.5 + 0.4 * day) + sunColor * day * 0.08;
            float3 tint = waterBodyColor(u, 0.5);
            tint = tint / max(max(tint.r, max(tint.g, tint.b)), 1.0e-3);
            lit = mix(lit, rainDropColour(u, lit, skyLight, tint), drops);
            detail *= 1.0 - drops;
        }
    }
    dst.write(float4(lit, behindPass ? ((fullWater || waveHit) ? 1.0 : 0.5) : detail), gid);
}

/**
 * The lighting of a scaled-down grid, brought back to full resolution. Of the
 * four nearest grid cells, those at this pixel's depth count; the others lie
 * across an edge. Each cell lit one pixel of the frame, so the texture
 * detail between the cells comes back as this pixel's colour over theirs, in
 * the share of the light that is texture times lighting (lit alpha).
 */
static inline float3 upsampleLit(
    texture2d<float, access::sample> lit,
    texture2d<float, access::sample> src,
    texture2d<float, access::sample> depthTex,
    constant Uniforms& u,
    float2 uv
) {
    float2 lowSize = float2(lit.get_width(), lit.get_height());
    float4x4 invProj = invMatrix(u);
    float d0 = unpackDepth(depthTex.sample(depthSampler, uv));
    float z0 = d0 > kOpenSky ? 1.0e6 : -viewPos(uv, d0, invProj).z;
    float2 lc = uv * lowSize - 0.5;
    float2 base = floor(lc);
    float2 f = lc - base;
    float3 litSum = float3(0.0);
    float3 rawSum = float3(0.0);
    float detailSum = 0.0;
    float wSum = 0.0;
    for (int j = 0; j < 2; j++) {
        for (int i = 0; i < 2; i++) {
            float2 cell = clamp(base + float2(i, j), float2(0.0), lowSize - 1.0);
            float2 cellUv = (cell + 0.5) / lowSize;
            float4 l = lit.read(uint2(cell));
            float dc = unpackDepth(depthTex.sample(depthSampler, cellUv));
            float zc = dc > kOpenSky ? 1.0e6 : -viewPos(cellUv, dc, invProj).z;
            float bw = (i == 0 ? 1.0 - f.x : f.x) * (j == 0 ? 1.0 - f.y : f.y);
            float dz = abs(zc - z0) / max(min(zc, z0), 0.05) * 25.0;
            float wgt = (bw + 1.0e-3) / (1.0 + dz * dz);
            litSum += l.rgb * wgt;
            rawSum += pow(saturate(src.sample(depthSampler, cellUv).rgb), 2.2) * wgt;
            detailSum += l.a * wgt;
            wSum += wgt;
        }
    }
    float3 litUp = litSum / wSum;
    float3 rawUp = rawSum / wSum;
    float detail = saturate(detailSum / wSum);
    float3 rawHere = pow(saturate(src.sample(depthSampler, uv).rgb), 2.2);
    float3 ratio = min((rawHere + 0.003) / (rawUp + 0.003), float3(4.0));
    return litUp * mix(float3(1.0), ratio, detail);
}

/** Exposure, bloom, tonemap and grade on the linear HDR image. */
/**
 * The look (Grade tab, ColorGrade.java), on the display referred frame.
 * Order as in a grading suite: white balance, then tone on the luminance so
 * hues hold (blacks, mid tones, contrast, highlights), then saturation and
 * vibrance, then split toning. The tints carry no luminance of their own, so a
 * look recolours shade and light without making the frame darker. Grade
 * Strength blends the result with the ungraded frame.
 */
static inline float3 gradeColour(float3 c, constant Uniforms& u) {
    float3 base = c;
    // White balance: warm lifts red and lowers blue, tint trades green for
    // magenta. Brightness is kept.
    float t = u.gradeTemp;
    float ti = u.gradeTint;
    float l0 = luma(c);
    c *= float3(1.0 + 0.10 * t + 0.04 * ti, 1.0 + 0.012 * t - 0.08 * ti, 1.0 - 0.15 * t + 0.04 * ti);
    c *= l0 / max(luma(c), 1.0e-4);

    float l = luma(c);
    float lt = saturate(l);
    lt = u.gradeBlack >= 0.0 ? u.gradeBlack + lt * (1.0 - u.gradeBlack)
                             : max(lt + u.gradeBlack, 0.0) / (1.0 + u.gradeBlack);
    lt = pow(max(lt, 0.0), exp2(-0.75 * u.gradeMid));
    // Contrast: a power curve on each side of mid grey, same slope where they
    // meet, black and white stay where they are.
    const float pivot = 0.42;
    float k = max(u.gradeContrast, 0.2);
    lt = lt < pivot ? pivot * pow(lt / pivot, k)
                    : 1.0 - (1.0 - pivot) * pow(max(1.0 - lt, 0.0) / (1.0 - pivot), k);
    lt = saturate(lt + u.gradeHigh * 0.45 * smoothstep(0.40, 1.0, lt) * (1.0 - lt));
    c *= lt / max(l, 1.0e-4);
    // A channel pushed past white pulls the colour toward white instead of
    // clipping into another hue.
    float peak = max(c.r, max(c.g, c.b));
    if (peak > 1.0) {
        c = mix(c, float3(lt), saturate((peak - 1.0) / max(peak - lt, 1.0e-4)));
    }

    l = luma(c);
    float3 ch = c - l;
    float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    float vib = 1.0 + u.gradeVibrance * (1.0 - smoothstep(0.0, 0.55, sat));
    c = l + ch * max(u.gradeSat * vib, 0.0);

    float wShade = (1.0 - l) * (1.0 - l);
    float wLight = smoothstep(0.30, 1.0, l);
    c += float3(u.gradeShadowTint) * wShade + float3(u.gradeLightTint) * wLight;
    return mix(base, saturate(c), saturate(u.gradeAmount));
}


/**
 * Radius of the disc a point spreads to, as a share of the picture's height;
 * negative in front of the focus. A thin lens before a full-frame sensor, 24 mm
 * high: the focal length follows from the field of view, a block is a metre.
 */
static inline float lensBlur(constant Uniforms& u, float away, float focus) {
    float f = 0.012 * projMatrix(u)[1][1];
    float s = max(focus, f * 3.0 + 0.15);
    float opening = f / max(u.dofStop, 0.7);
    float disc = opening * f * (away - s) / (max(away, 0.05) * (s - f));
    return disc / 0.024 * 0.5 * u.dof;
}

/** Distance in front of the camera, with the raised sea where seaTrace found it. */
static inline float lensDistance(texture2d<float, access::sample> depthTex, texture2d<float, access::sample> seaTex,
                                 float4x4 invProj, float2 uv) {
    float d = unpackDepth(depthTex.sample(depthSampler, uv));
    float3 pos = viewPos(uv, d, invProj);
    float away = d > kOpenSky ? 1.0e6 : max(-pos.z, 0.05);
    float sea = seaTex.sample(depthSampler, uv).r;
    return sea > 0.0 ? min(away, max(sea * -normalize(pos).z, 0.05)) : away;
}

/** The widest disc the samples can fill without gaps, in pixels of the half size picture. */
static inline float lensWidest(constant Uniforms& u) {
    return 4.0 * sqrt(max(u.dofSamples, 16.0) / M_PI_F);
}

/** Sharpness follows the middle of the picture, a moment late, like an eye. lens: distance in focus. */
kernel void lensFocus(
    texture2d<float, access::sample> depthTex [[texture(0)]],
    texture2d<float, access::sample> seaTex [[texture(1)]],
    constant Uniforms& u [[buffer(0)]],
    constant float& dt [[buffer(5)]],
    device float* lens [[buffer(6)]]
) {
    float want = u.dofFocus;
    if (want < 0.05) {
        // The median: a blade of grass in front of the subject has no say.
        float4x4 invProj = invMatrix(u);
        float aspect = u.invSize.x / max(u.invSize.y, 1.0e-6);
        float near[25];
        for (int i = 0; i < 25; i++) {
            float r = 0.022 * sqrt((float(i) + 0.5) / 25.0);
            float a = float(i) * 2.3999632;
            float z = lensDistance(depthTex, seaTex, invProj, 0.5 + r * float2(cos(a) * aspect, sin(a)));
            int k = i;
            while (k > 0 && near[k - 1] > z) {
                near[k] = near[k - 1];
                k--;
            }
            near[k] = z;
        }
        want = near[12];
        if (lens[0] > 0.0) {
            want = 1.0 / mix(1.0 / lens[0], 1.0 / want, 1.0 - exp(-dt / 0.14));
        }
    }
    lens[0] = want;
}

/** Half size picture for the blur: colour, and the radius of its disc in these pixels. */
kernel void lensPrep(
    texture2d<float, access::sample> lit [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    texture2d<float, access::sample> depthTex [[texture(2)]],
    texture2d<float, access::sample> seaTex [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    device const float* lens [[buffer(6)]],
    uint2 gid [[thread_position_in_grid]]
) {
    float2 size = float2(dst.get_width(), dst.get_height());
    if (any(float2(gid) >= size)) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float4x4 invProj = invMatrix(u);
    float widest = lensWidest(u);
    float3 c[4];
    float r[4];
    float pick = 1.0e6;
    for (int i = 0; i < 4; i++) {
        float2 uv = (float2(gid) + float2(0.25 + 0.5 * float(i & 1), 0.25 + 0.5 * float(i >> 1))) / size;
        c[i] = lit.sample(s, uv).rgb;
        r[i] = clamp(lensBlur(u, lensDistance(depthTex, seaTex, invProj, uv), lens[0]) * size.y, -widest, widest);
        pick = min(pick, r[i]);
    }
    // Only what lies as far away as the nearest of the four: colours from both
    // sides of an edge would bleed into each other.
    float3 sum = float3(0.0);
    float weight = 0.0;
    for (int i = 0; i < 4; i++) {
        float w = saturate(1.0 - 0.5 * (r[i] - pick)) + 1.0e-3;
        sum += min(c[i], 40.0) * w;
        weight += w;
    }
    float3 color = sum / weight;
    // Flames and glints are far brighter in the world than in this picture, and
    // spread over a disc they would be gone. What stands out from its
    // surroundings gets that light back: a bright sky does not stand out, and a
    // wall in torchlight never comes near the brightness of the flame. By day a
    // white petal does, so there it takes the glitter of the sun.
    float lamp = mix(0.7, 1.35, saturate(u.sunWorld[1] * 5.0));
    float bright = max3(color.r, color.g, color.b);
    if (abs(pick) > 1.5 && bright > lamp) {
        float2 at = (float2(gid) + 0.5) / size;
        float2 step = float2(size.y / size.x, 1.0) * 0.022;
        float3 about = lit.sample(s, at + step * float2(1.0, 0.4)).rgb + lit.sample(s, at + step * float2(-1.0, -0.4)).rgb
            + lit.sample(s, at + step * float2(-0.4, 1.0)).rgb + lit.sample(s, at + step * float2(0.4, -1.0)).rgb;
        float level = max3(about.r, about.g, about.b) * 0.25;
        color *= 1.0 + 9.0 * smoothstep(2.0, 6.0, bright / max(level, 0.02)) * smoothstep(lamp, lamp * 1.6, bright)
            * smoothstep(1.5, 5.0, abs(pick));
        color = min(color, 40.0);
    }
    dst.write(float4(color, pick), gid);
}

/** Tiles of 16 pixels: R widest disc in front of the focus, G widest behind it. */
kernel void lensTiles(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    uint2 last = uint2(src.get_width(), src.get_height()) - 1;
    float2 most = float2(0.0);
    for (uint y = 0; y < 16; y++) {
        for (uint x = 0; x < 16; x++) {
            float r = src.read(min(gid * 16 + uint2(x, y), last)).a;
            most = max(most, float2(-r, r));
        }
    }
    dst.write(float4(most, 0.0, 0.0), gid);
}

/** The discs that reach into a tile from the tiles around it. */
kernel void lensReach(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= dst.get_width() || gid.y >= dst.get_height()) {
        return;
    }
    int2 last = int2(src.get_width(), src.get_height()) - 1;
    float2 most = float2(0.0);
    for (int y = -3; y <= 3; y++) {
        for (int x = -3; x <= 3; x++) {
            float2 t = src.read(uint2(clamp(int2(gid) + int2(x, y), int2(0), last))).rg;
            float gap = length(max(abs(float2(x, y)) - 1.0, 0.0)) * 16.0;
            most = max(most, select(float2(0.0), t, t > gap));
        }
    }
    dst.write(float4(most, 0.0, 0.0), gid);
}

/** Where sample i of n falls on the opening, -1..1: a disc, or a polygon with that many blades. */
static inline float2 lensPoint(constant Uniforms& u, int i, float n, float spin) {
    float r = sqrt((float(i) + 0.5) / n);
    float a = float(i) * 2.3999632 + spin;
    if (u.dofBlades > 2.5) {
        // Blades bow outward a little when the lens is wide open.
        float wedge = 2.0 * M_PI_F / floor(u.dofBlades);
        float in = a - wedge * floor(a / wedge) - wedge * 0.5;
        r *= mix(1.0, cos(wedge * 0.5) / cos(in), 0.85);
    }
    return r * float2(cos(a), sin(a));
}

/**
 * Collects the discs that cover a pixel. What lies behind the focus only
 * spreads over things farther away than itself; what lies in front spreads over
 * everything, and the picture behind shows through where it is thin.
 */
kernel void lensGather(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::sample> reach [[texture(1)]],
    texture2d<float, access::write> farDst [[texture(2)]],
    texture2d<float, access::write> nearDst [[texture(3)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    float2 size = float2(src.get_width(), src.get_height());
    if (any(float2(gid) >= size)) {
        return;
    }
    float4 here = src.read(gid);
    float2 around = reach.read(gid / 16).rg;
    float4 farOut = here.a > 0.0 ? float4(here.rgb, 1.0) * saturate(here.a * 2.0) : float4(0.0);
    float4 nearOut = float4(0.0);
    if (max(around.x, around.y) < 0.3) {
        farDst.write(farOut, gid);
        nearDst.write(nearOut, gid);
        return;
    }
    constexpr sampler s(coord::pixel, address::clamp_to_edge, filter::linear);
    constexpr sampler sharp(coord::pixel, address::clamp_to_edge, filter::nearest);
    float2 at = float2(gid) + 0.5;
    float spin = 6.2831853 * fract(52.9829189 * fract(dot(float2(gid), float2(0.06711056, 0.00583715))));
    if (u.dofBlades > 2.5) {
        // The polygon must not turn with the grain; shift the spiral instead.
        spin = 0.0;
    }
    // Toward the corners the barrel cuts into a wide opening: cat's eyes.
    float2 off = (at / size - 0.5) * float2(size.x / size.y, 1.0);
    float2 cut = off * 0.55 * saturate(2.2 / max(u.dofStop, 0.7) - 0.35);
    if (here.a > 0.5) {
        float n = clamp(M_PI_F * here.a * here.a, 8.0, u.dofSamples);
        float3 sum = here.rgb * 0.5;
        float weight = 0.5;
        for (int i = 0; i < int(n); i++) {
            float2 o = lensPoint(u, i, n, spin);
            if (length(o + cut) > 1.0) {
                continue;
            }
            float2 q = at + o * here.a;
            float r = src.sample(sharp, q).a;
            float w = saturate(min(r, here.a) - length(o) * here.a + 1.0) * step(0.3, r);
            sum += src.sample(s, q).rgb * w;
            weight += w;
        }
        farOut = float4(sum / weight, 1.0);
    }
    if (around.x > 0.5) {
        float wide = around.x;
        float n = clamp(M_PI_F * wide * wide, 8.0, u.dofSamples);
        float3 sum = float3(0.0);
        float weight = 0.0;
        float cover = 0.0;
        for (int i = 0; i < int(n); i++) {
            float2 o = lensPoint(u, i, n, spin) * wide;
            float4 c = src.sample(sharp, at + o);
            float r = -c.a;
            float w = saturate(r - length(o) + 1.0) * saturate(r * 2.0) / max(r * r, 1.0);
            sum += c.rgb * w;
            weight += w;
        }
        cover = saturate(weight * wide * wide / n);
        if (weight > 0.0) {
            nearOut = float4(sum / weight, 1.0) * cover;
        }
    }
    farDst.write(farOut, gid);
    nearDst.write(nearOut, gid);
}

/** Closes the gaps between the samples: a small disc, as wide as they lie apart. */
kernel void lensFill(
    texture2d<float, access::sample> farSrc [[texture(0)]],
    texture2d<float, access::sample> nearSrc [[texture(1)]],
    texture2d<float, access::write> farDst [[texture(2)]],
    texture2d<float, access::write> nearDst [[texture(3)]],
    texture2d<float, access::sample> src [[texture(4)]],
    texture2d<float, access::sample> reach [[texture(5)]],
    constant Uniforms& u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    float2 size = float2(farSrc.get_width(), farSrc.get_height());
    if (any(float2(gid) >= size)) {
        return;
    }
    float4 far = farSrc.read(gid);
    float4 near = nearSrc.read(gid);
    float2 around = reach.read(gid / 16).rg;
    float r = src.read(gid).a;
    constexpr sampler s(coord::pixel, address::clamp_to_edge, filter::linear);
    float2 at = float2(gid) + 0.5;
    float apart = 1.5 * sqrt(M_PI_F / max(u.dofSamples, 16.0));
    if (r > 1.0) {
        float g = clamp(r * apart, 0.7, r * 0.5);
        float4 sum = far;
        float weight = 1.0;
        for (int i = 0; i < 8; i++) {
            float2 q = at + g * (i & 1 ? 1.0 : 0.6) * float2(cos(float(i) * 0.7853982), sin(float(i) * 0.7853982));
            float w = saturate(src.sample(s, q).a / r * 2.0 - 0.8);
            sum += farSrc.sample(s, q) * w;
            weight += w;
        }
        far = sum / weight;
    }
    if (around.x > 1.0) {
        float g = max(around.x * apart, 0.7);
        float4 sum = near;
        for (int i = 0; i < 8; i++) {
            float2 q = at + g * (i & 1 ? 1.0 : 0.6) * float2(cos(float(i) * 0.7853982), sin(float(i) * 0.7853982));
            sum += nearSrc.sample(s, q);
        }
        near = sum / 9.0;
    }
    farDst.write(far, gid);
    nearDst.write(near, gid);
}

/** The sharp picture with the blurred layers behind and in front of the focus. */
static inline float3 throughLens(
    float3 c,
    texture2d<float, access::sample> farTex,
    texture2d<float, access::sample> nearTex,
    texture2d<float, access::sample> depthTex,
    texture2d<float, access::sample> seaTex,
    constant Uniforms& u,
    float focus,
    float2 uv
) {
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float r = lensBlur(u, lensDistance(depthTex, seaTex, invMatrix(u), uv), focus) * float(farTex.get_height());
    float4 far = farTex.sample(s, uv);
    float4 near = nearTex.sample(s, uv);
    if (r > 0.0 && far.a > 1.0e-3) {
        c = mix(c, far.rgb / far.a, smoothstep(0.25, 0.9, r));
    }
    if (near.a > 1.0e-3) {
        float cover = max(near.a, r < 0.0 ? smoothstep(0.25, 0.9, -r) : 0.0);
        c = mix(c, near.rgb / near.a, saturate(cover));
    }
    return c;
}

kernel void composite(
    texture2d<float, access::sample> lit [[texture(0)]],
    texture2d<float, access::sample> bloomTex [[texture(1)]],
    texture2d<float, access::write> dst [[texture(2)]],
    texture2d<float, access::sample> rayTex [[texture(3)]],
    texture2d<float, access::sample> src [[texture(4)]],
    texture2d<float, access::sample> depthTex [[texture(5)]],
    texture2d<float, access::sample> farBlur [[texture(6)]],
    texture2d<float, access::sample> nearBlur [[texture(7)]],
    texture2d<float, access::sample> seaTex [[texture(8)]],
    constant Uniforms& u [[buffer(0)]],
    device const float* lens [[buffer(6)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint w = dst.get_width();
    uint h = dst.get_height();
    if (gid.x >= w || gid.y >= h) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 uv = (float2(gid) + 0.5) / float2(w, h);
    if (debugView(u) > 20.5 && debugView(u) < 21.5) {
        // R = shaft strength toward the sun, G = sun disc actually visible
        // (occlusion test), independent of glare/godrays sliders.
        float4 rt = rayTex.sample(s, uv);
        dst.write(float4(rt.r, rt.a, 0.0, 1.0), gid);
        return;
    }
    float2 sampleUv = explodeWarp(u, uv);
    float4 sample4 = lit.sample(s, sampleUv);
    float3 c = sample4.rgb;
    if (debugView(u) > 0.5) {
        dst.write(float4(saturate(c), 1.0), gid);
        return;
    }
    if (u.lightScale < 0.999) {
        c = upsampleLit(lit, src, depthTex, u, sampleUv);
    }
    if (u.dof > 0.01) {
        c = throughLens(c, farBlur, nearBlur, depthTex, seaTex, u, lens[0], sampleUv);
    }
    float4 rayTap = rayTex.sample(s, uv);
    // Only read the bloom target when the bloom pass ran this frame. With
    // bloom off it is never written, and fresh GPU memory can hold NaN, which
    // survives the multiply by zero and blacked out the whole frame on LOW.
    float3 bloom = u.bloom > 0.01 && !(labSkip(u) & 32)
        ? bloomTex.sample(s, sampleUv).rgb * u.bloom * 0.30 : float3(0.0);
    if (surfOn(u) && !underwater(u) && rayTap.b < 0.9995) {
        // Spray from rayPass: white clumps lit by the sun (brightest looking
        // toward it) and the sky.
        float3 sunW = normalize(float3(u.sunWorld));
        float3 rdC = normalize((viewInv(u) * float4(normalize(viewPos(uv, 0.5, invMatrix(u))), 0.0)).xyz);
        float fwd = pow(saturate(dot(rdC, sunW)), 4.0);
        float3 light = sunColorFor(sunW.y) * saturate(sunW.y * 3.2) * (0.45 + 1.8 * fwd)
                     + skyRadiance(float3(0.0, 1.0, 0.0), sunW, rainNow(u)) * 0.8;
        c = c * rayTap.b + rayTap.g * light;
    }

    float3 sunDirW = normalize(float3(u.sunWorld));
    float dayW = saturate(sunDirW.y * 3.2);
    float3 sunHue = mix(float3(1.35, 0.62, 0.26), float3(1.05, 1.00, 0.94), saturate(sunDirW.y * 2.4));
    float shaftStrength = underwater(u) ? u.underwaterRays : u.godRays;
    if (shaftStrength > 0.01) {
        float3 shaftHue = sunHue;
        if (underwater(u)) {
            float3 picked = waterBodyColor(u, waterVariation(float3(u.camPos).xz));
            float maxc = max(picked.r, max(picked.g, picked.b));
            shaftHue = mix(sunHue, sunHue * picked / max(maxc, 1.0e-3), 0.6);
        }
        // The submerged ray pass already scales its volume by
        // underwaterRays.  Land shafts are scaled here instead.
        float compositeStrength = underwater(u) ? 1.0 : shaftStrength;
        // Squared so the shafts keep their contrast; the raw sky fraction
        // alone washed a milky veil over everything around the sun.
        float clear = underwater(u) ? 1.0 : 1.0 - 0.9 * saturate(rainNow(u));
        float shaftAmt = underwater(u) ? rayTap.r : rayTap.r * rayTap.r * 0.6;
        c += shaftHue * shaftAmt * compositeStrength * 0.55 * dayW * clear;
    }
    // Glare only exists where the sun disc itself is unobstructed: looking
    // toward the sun with a block or a mountain in front of it must not throw
    // a halo, a glint or lens ghosts across the screen. rayTap.a is exactly
    // that - the fraction of a small tap around the sun's own screen position
    // that sees open sky, computed once in rayPass and sampled here for free.
    float sunVisible = rayTap.a;
    if (u.glare > 0.01 && sunVisible > 0.001) {
        float3 sun = sunScreenPos(u);
        if (sun.z > 0.5 && sunDirW.y > 0.0) {
            // Aspect corrected, or the halo and ghosts come out as ellipses.
            float aspect = u.invSize.y / max(u.invSize.x, 1e-6);
            float2 d = (uv - sun.xy) * float2(aspect, 1.0);
            float r = length(d);
            // Broad halo plus a tight core.
            float halo = exp(-r * 7.0) * 0.20 + exp(-r * 26.0) * 1.1;
            float clearSky = 1.0 - 0.9 * saturate(rainNow(u));
            c += sunHue * halo * u.glare * dayW * 0.55 * sunVisible * clearSky;
            // Two ghosts mirrored through the frame centre, as a lens gives.
            float2 toCentre = float2(0.5) - sun.xy;
            for (int g = 1; g <= 2; g++) {
                float2 ghostUv = sun.xy + toCentre * (0.75 * float(g));
                float gr = length((uv - ghostUv) * float2(aspect, 1.0));
                float ghost = exp(-gr * 22.0) * (g == 1 ? 0.30 : 0.18);
                float3 tint = g == 1 ? float3(0.75, 0.90, 1.05) : float3(1.05, 0.80, 0.65);
                c += tint * ghost * u.glare * dayW * 0.5 * sunVisible * clearSky;
            }
        }
    }
    // A lens vignette darkens light before it is captured, so it belongs in
    // linear space. Applied after the tonemap it eats clipped highlights: the
    // centre of the sun clips to neutral white, gets no headroom from the
    // saturation step, and the vignette then pulls it below the slightly
    // coloured rim, leaving the disc looking like a ring.
    float2 vig = uv * 2.0 - 1.0;
    float vignette = 1.0 - dot(vig, vig) * u.vignette;
    c += bloom;
    c *= u.exposure * max(vignette, 0.0);
    if (u.aces > 0.5) {
        // ACES per channel bends hues: a warm orange mid tone comes out neon,
        // oak turns orange. Mapping the luminance keeps the hue; the colour
        // then has to be pulled toward white where a channel would clip.
        // A share of the per-channel curve stays for its highlight rolloff.
        float3 perChannel = acesMap(c);
        float lin = luma(c);
        float lout = acesMap(float3(lin)).x;
        float3 hue = c * (lout / max(lin, 1.0e-5));
        float peak = max(hue.r, max(hue.g, hue.b));
        hue = mix(hue, float3(lout), saturate((peak - 1.0) / max(peak - lout, 1.0e-4)));
        // Per channel the curve is steep in the mid tones and pulls the
        // channels apart: that was most of the oversaturation.
        c = mix(perChannel, hue, 0.85);
        // Film fades colour out toward white; bright saturated faces (sunlit
        // acacia, orange sand) read neon otherwise.
        c = mix(c, float3(luma(c)), smoothstep(0.45, 1.0, luma(c)) * 0.3);
    } else {
        c = saturate(c);
    }
    c = pow(max(c, 0.0), 1.0 / 2.2);
    // Base colour, before the look. Deep shade holds a little less colour and
    // the strongest colours are eased a touch, as a camera does; foliage
    // leans a little toward olive. Kept light: the earlier heavy version (half
    // the saturation in shade, strong colours halved) left the frame grey
    // next to Complementary. The look below does the rest.
    float g = luma(c);
    float3 chromaVec = c - g;
    float chroma = max(chromaVec.r, max(chromaVec.g, chromaVec.b))
                 - min(chromaVec.r, min(chromaVec.g, chromaVec.b));
    float shadeSat = mix(0.82, 1.0, smoothstep(0.03, 0.30, g));
    float strongSat = 1.0 / (1.0 + 0.25 * chroma);
    c = g + chromaVec * (u.saturation * shadeSat * strongSat);
    float greenness = saturate((c.g - max(c.r, c.b)) * 5.0);
    c.r = mix(c.r, c.g, 0.10 * greenness);
    c = gradeColour(saturate(c), u);
    dst.write(float4(saturate(c), 1.0), gid);
}


// ---------------------------------------------------------------- ocean FFT

struct OceanStep {
    float time;
    float choppy;
    float dt;
    float foamDecay;
    /** How far out a crest must fold to break, in standard deviations. */
    float foamRare;
    float foamGain;
    float reset;
    float pad;
    /** One over the standard deviation of the folding, per cascade; 0 for none. */
    float4 fold;
};

static inline float2 cmul(float2 a, float2 b) {
    return float2(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x);
}

static inline float2 ctimesI(float2 a) {
    return float2(-a.y, a.x);
}

/**
 * The spectrum at the current time, with the deep water dispersion
 * w = sqrt(g k), and the fields the surface needs. Two real fields share one
 * complex FFT (X + iY transforms to x + iy), so six fields take three complex
 * slots: the horizontal displacement and its Jacobian terms in a, the height
 * with the cross term in b.
 */
static inline void oceanWaveAt(
    texture2d_array<float, access::read> h0, constant OceanStep& s, uint2 at, uint slice,
    thread float4& a, thread float2& b
) {
    float4 amp = h0.read(at, slice);
    float2 k = (float2(at) - 128.0) * (2.0 * M_PI_F / oceanPatch(slice));
    float kl = length(k);
    if (kl < 1.0e-5) {
        a = float4(0.0);
        b = float2(0.0);
        return;
    }
    // Quantised to the 200 s loop, so the phase stays small and exact.
    const float w0 = 2.0 * M_PI_F / 200.0;
    float w = floor(sqrt(9.81 * kl) / w0) * w0;
    float ph = w * s.time;
    float2 e = float2(cos(ph), sin(ph));
    float2 h = cmul(amp.xy, e) + cmul(amp.zw, float2(e.x, -e.y));
    float2 ih = ctimesI(h);
    float2 dxx = -h * (k.x * k.x / kl);
    float2 dzz = -h * (k.y * k.y / kl);
    float2 dxz = -h * (k.x * k.y / kl);
    a = float4((ih * k.x + ctimesI(ih * k.y)) / kl, dxx + ctimesI(dzz));
    b = h + ctimesI(dxz);
}

/*
 * 256 point inverse FFT, one line per threadgroup of 64 threads: four radix-4
 * stages, each thread one butterfly per stage. The first stage works on what
 * the thread just loaded and the last one goes straight to the output, so the
 * line passes through threadgroup memory three times, not nine.
 */

static inline uint reverseDigits4(uint i) {
    return ((i & 3u) << 6) | ((i & 12u) << 2) | ((i >> 2) & 12u) | ((i >> 6) & 3u);
}

/** The radix-4 butterfly of the inverse transform. */
static inline void fftButterfly(thread float4* a, thread float2* b) {
    float4 a02 = a[0] + a[2];
    float4 a13 = a[1] + a[3];
    float4 d02 = a[0] - a[2];
    float4 d13 = a[1] - a[3];
    float4 i13 = float4(-d13.y, d13.x, -d13.w, d13.z);
    a[0] = a02 + a13;
    a[1] = d02 + i13;
    a[2] = a02 - a13;
    a[3] = d02 - i13;
    float2 b02 = b[0] + b[2];
    float2 b13 = b[1] + b[3];
    float2 e02 = b[0] - b[2];
    float2 e13 = b[1] - b[3];
    float2 j13 = float2(-e13.y, e13.x);
    b[0] = b02 + b13;
    b[1] = e02 + j13;
    b[2] = b02 - b13;
    b[3] = e02 - j13;
}

/** Stages two to four. a and b hold the thread's first stage on entry and its last on return. */
static inline void fftStages(
    threadgroup float4* lineA, threadgroup float2* lineB, thread float4* a, thread float2* b, uint tid
) {
    uint first = tid * 4u;
    uint step = 1u;
    for (uint stage = 1u; stage < 4u; stage++) {
        for (uint q = 0u; q < 4u; q++) {
            lineA[first + q * step] = a[q];
            lineB[first + q * step] = b[q];
        }
        threadgroup_barrier(mem_flags::mem_threadgroup);
        step <<= 2;
        uint j = tid & (step - 1u);
        first = (tid - j) * 4u + j;
        float ang = 2.0 * M_PI_F * float(j) / float(step * 4u);
        float2 w = float2(cos(ang), sin(ang));
        float2 wq = w;
        a[0] = lineA[first];
        b[0] = lineB[first];
        for (uint q = 1u; q < 4u; q++) {
            float4 v = lineA[first + q * step];
            a[q] = float4(cmul(wq, v.xy), cmul(wq, v.zw));
            b[q] = cmul(wq, lineB[first + q * step]);
            wq = cmul(wq, w);
        }
        fftButterfly(a, b);
        if (stage < 3u) {
            threadgroup_barrier(mem_flags::mem_threadgroup);
        }
    }
}

/** The spectrum at the current time and its FFT along the rows. */
kernel void oceanRows(
    texture2d_array<float, access::read> h0 [[texture(0)]],
    texture2d_array<float, access::write> outA [[texture(1)]],
    texture2d_array<float, access::write> outB [[texture(2)]],
    constant OceanStep& s [[buffer(0)]],
    uint2 group [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]]
) {
    threadgroup float4 lineA[256];
    threadgroup float2 lineB[256];
    float4 a[4];
    float2 b[4];
    uint from = reverseDigits4(tid * 4u);
    for (uint q = 0u; q < 4u; q++) {
        oceanWaveAt(h0, s, uint2(from + q * 64u, group.x), group.y, a[q], b[q]);
    }
    fftButterfly(a, b);
    fftStages(lineA, lineB, a, b, tid);
    for (uint q = 0u; q < 4u; q++) {
        uint2 at = uint2(tid + q * 64u, group.x);
        outA.write(a[q], at, group.y);
        outB.write(float4(b[q], 0.0, 0.0), at, group.y);
    }
}

/**
 * The FFT along the columns: per grid point how far the choppy waves shift
 * the water sideways, its height, and the foam. Where the Jacobian of the
 * shift drops far below one the crest folds over and breaks; how far is set
 * against the spread of the whole sea, so the wind decides how much of it is
 * white and not how the waves happen to be scaled. That foam rides
 * with the water it formed on and fades over a couple of seconds, so it trails
 * behind the crest the way a whitecap does.
 */
kernel void oceanColumns(
    texture2d_array<float, access::read> inA [[texture(0)]],
    texture2d_array<float, access::read> inB [[texture(1)]],
    texture2d_array<float, access::read_write> field [[texture(2)]],
    constant OceanStep& s [[buffer(0)]],
    uint2 group [[threadgroup_position_in_grid]],
    uint tid [[thread_index_in_threadgroup]]
) {
    threadgroup float4 lineA[256];
    threadgroup float2 lineB[256];
    float4 a[4];
    float2 b[4];
    uint from = reverseDigits4(tid * 4u);
    for (uint q = 0u; q < 4u; q++) {
        uint2 at = uint2(group.x, from + q * 64u);
        a[q] = inA.read(at, group.y);
        b[q] = inB.read(at, group.y).xy;
    }
    fftButterfly(a, b);
    fftStages(lineA, lineB, a, b, tid);
    for (uint q = 0u; q < 4u; q++) {
        uint2 at = uint2(group.x, tid + q * 64u);
        // The spectrum is centred on k = 0, which shifts the result by (-1)^(x+z).
        float sgn = ((at.x + at.y) & 1u) != 0u ? -1.0 : 1.0;
        float4 va = a[q] * sgn;
        float2 vb = b[q] * sgn;
        float jxx = 1.0 + s.choppy * va.z;
        float jzz = 1.0 + s.choppy * va.w;
        float jxz = s.choppy * vb.y;
        float jacobian = jxx * jzz - jxz * jxz;
        float prev = s.reset > 0.5 ? 0.0 : field.read(at, group.y).w;
        if (!isfinite(prev)) {
            prev = 0.0;
        }
        float fresh = saturate(((1.0 - jacobian) * s.fold[group.y] - s.foamRare) * s.foamGain);
        float foam = max(prev * exp(-s.dt * s.foamDecay), fresh);
        field.write(float4(s.choppy * va.xy, vb.x, foam), at, group.y);
    }
}

/**
 * Where the water standing over world point x came from: x = p + shift(p),
 * solved for p by a few damped steps from a first guess.
 */
static inline float2 oceanSource(texture2d_array<float, access::sample> field, uint c, float2 x, float2 p, int steps) {
    constexpr sampler s(coord::normalized, address::repeat, filter::linear);
    float inv = 1.0 / oceanPatch(c);
    for (int i = 0; i < steps; i++) {
        p = mix(p, x - field.sample(s, p * inv, c, level(0.0)).xy, i == 0 ? 1.0 : 0.75);
    }
    return p;
}

/**
 * The shifted water as a height field over the world: every texel looks up
 * the water that has moved there. Crests come out narrow and steep, troughs
 * wide and flat, and height, slope and foam all belong to the same surface.
 * Slopes taken from the unshifted water, as before, put hard bright lines on
 * waves that were still round.
 */
kernel void oceanResolve(
    texture2d_array<float, access::sample> field [[texture(0)]],
    texture2d_array<float, access::write> wave [[texture(1)]],
    texture2d_array<float, access::write> heightOut [[texture(2)]],
    uint3 gid [[thread_position_in_grid]]
) {
    constexpr sampler s(coord::normalized, address::repeat, filter::linear);
    uint c = gid.z;
    float patch = oceanPatch(c);
    float texel = patch / kOceanN;
    float inv = 1.0 / patch;
    float2 x = (float2(gid.xy) + 0.5) * texel;
    float2 p = oceanSource(field, c, x, x, 6);
    float2 here = field.sample(s, p * inv, c, level(0.0)).zw;
    float2 shift = p - x;
    float h[4];
    for (int k = 0; k < 4; k++) {
        float2 o = (k == 0 ? float2(1.0, 0.0) : k == 1 ? float2(-1.0, 0.0) : k == 2 ? float2(0.0, 1.0) : float2(0.0, -1.0)) * texel;
        float2 q = oceanSource(field, c, x + o, x + o + shift, 4);
        h[k] = field.sample(s, q * inv, c, level(0.0)).z;
    }
    float2 slope = clamp(float2(h[0] - h[1], h[2] - h[3]) / (2.0 * texel), float2(-3.0), float2(3.0));
    wave.write(float4(slope, dot(slope, slope), here.y), gid.xy, c);
    heightOut.write(float4(here.x), gid.xy, c);
}

/**
 * Four mip levels of the wave and height maps in one go, each texel the mean
 * of four. Run on level 0 and again on level 4 it fills the chain down to one
 * texel; the blit encoder's own mip generation took a pass per level, slice
 * and map.
 */
kernel void oceanMips(
    texture2d_array<float, access::read> wave0 [[texture(0)]],
    texture2d_array<float, access::write> wave1 [[texture(1)]],
    texture2d_array<float, access::write> wave2 [[texture(2)]],
    texture2d_array<float, access::write> wave3 [[texture(3)]],
    texture2d_array<float, access::write> wave4 [[texture(4)]],
    texture2d_array<float, access::read> height0 [[texture(5)]],
    texture2d_array<float, access::write> height1 [[texture(6)]],
    texture2d_array<float, access::write> height2 [[texture(7)]],
    texture2d_array<float, access::write> height3 [[texture(8)]],
    texture2d_array<float, access::write> height4 [[texture(9)]],
    uint3 gid [[thread_position_in_grid]],
    uint3 local [[thread_position_in_threadgroup]]
) {
    threadgroup float4 waves[64];
    threadgroup float heights[64];
    uint z = gid.z;
    uint2 at = gid.xy;
    uint2 tid = local.xy;
    float4 w = float4(0.0);
    float h = 0.0;
    for (uint q = 0u; q < 4u; q++) {
        uint2 from = at * 2u + uint2(q & 1u, q >> 1);
        w += wave0.read(from, z) * 0.25;
        h += height0.read(from, z).r * 0.25;
    }
    wave1.write(w, at, z);
    height1.write(float4(h), at, z);
    uint cell = tid.y * 8u + tid.x;
    waves[cell] = w;
    heights[cell] = h;
    for (uint level = 1u; level < 4u; level++) {
        threadgroup_barrier(mem_flags::mem_threadgroup);
        uint size = 1u << level;
        if (any((tid & (size - 1u)) != 0u)) {
            continue;
        }
        uint half_ = size >> 1;
        w = (waves[cell] + waves[cell + half_] + waves[cell + half_ * 8u] + waves[cell + half_ * 9u]) * 0.25;
        h = (heights[cell] + heights[cell + half_] + heights[cell + half_ * 8u] + heights[cell + half_ * 9u]) * 0.25;
        waves[cell] = w;
        heights[cell] = h;
        uint2 to = at >> level;
        if (level == 1u) {
            wave2.write(w, to, z);
            height2.write(float4(h), to, z);
        } else if (level == 2u) {
            wave3.write(w, to, z);
            height3.write(float4(h), to, z);
        } else {
            wave4.write(w, to, z);
            height4.write(float4(h), to, z);
        }
    }
}

/**
 * Edge smoothing on the finished picture, after FXAA: follows the edge through
 * a pixel to both of its ends and mixes in the pixel across it by how close
 * the nearer end is, so a stair step turns into a slope as long as the step.
 * Has to run after composite: that one brings the light back to full size.
 */
kernel void smoothEdges(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint wide = dst.get_width();
    uint high = dst.get_height();
    if (gid.x >= wide || gid.y >= high) {
        return;
    }
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float2 px = 1.0 / float2(wide, high);
    float2 uv = (float2(gid) + 0.5) * px;
    float4 centre = src.read(gid);
    // Green stands in for the brightness: two gathers fetch most of the ring.
    float4 a = src.gather(s, uv - 0.5 * px, int2(0), component::y);
    float4 b = src.gather(s, uv + 0.5 * px, int2(0), component::y);
    float m = centre.g;
    float nw = a.w, n = a.z, w = a.x, e = b.z, so = b.x, se = b.y;
    float top = max(max(max(n, so), max(w, e)), m);
    float bottom = min(min(min(n, so), min(w, e)), m);
    float range = top - bottom;
    if (range < max(0.05, top * 0.125)) {
        dst.write(centre, gid);
        return;
    }
    float ne = src.sample(s, uv + px * float2(1.0, -1.0)).g;
    float sw = src.sample(s, uv + px * float2(-1.0, 1.0)).g;
    float across = abs(nw + sw - 2.0 * w) + 2.0 * abs(n + so - 2.0 * m) + abs(ne + se - 2.0 * e);
    float along = abs(nw + ne - 2.0 * n) + 2.0 * abs(w + e - 2.0 * m) + abs(sw + se - 2.0 * so);
    bool level = across >= along;
    float before = level ? n : w;
    float after = level ? so : e;
    float gb = abs(before - m);
    float ga = abs(after - m);
    bool first = gb >= ga;
    float2 normal = (level ? float2(0.0, px.y) : float2(px.x, 0.0)) * (first ? -1.0 : 1.0);
    float2 step = level ? float2(px.x, 0.0) : float2(0.0, px.y);
    float mean = 0.5 * ((first ? before : after) + m);
    float limit = max(gb, ga) * 0.25;
    // Along the line between the two rows, until the brightness leaves it.
    const float strides[8] = {1.0, 1.0, 1.0, 1.5, 2.0, 2.0, 4.0, 8.0};
    float2 line = uv + normal * 0.5;
    float tb = 0.0, ta = 0.0, db = 0.0, da = 0.0;
    bool endB = false, endA = false;
    for (int i = 0; i < 8 && !(endB && endA); i++) {
        if (!endB) {
            tb += strides[i];
            db = src.sample(s, line - step * tb).g - mean;
            endB = abs(db) >= limit;
        }
        if (!endA) {
            ta += strides[i];
            da = src.sample(s, line + step * ta).g - mean;
            endA = abs(da) >= limit;
        }
    }
    float amount = ((tb < ta ? db : da) < 0.0) != (m < mean) ? 0.5 - min(tb, ta) / (tb + ta) : 0.0;
    // Single pixels that stick out of their ring.
    float ring = (2.0 * (n + so + w + e) + nw + ne + sw + se) / 12.0;
    float lone = smoothstep(0.0, 1.0, saturate(abs(ring - m) / range));
    amount = max(amount, lone * lone * 0.5);
    dst.write(src.sample(s, uv + normal * amount), gid);
}
