<div align="center">

# M3 Render

**Native Metal lighting for Minecraft on Apple Silicon.**
Volumetric clouds, real water, traced shadows and rain, computed directly on the Mac's GPU.
You do not need Iris or a GLSL shader pack.

![Minecraft 26.4.1, 26.4, 26.3 and 1.21.4](https://img.shields.io/badge/Minecraft-26.4.1%20%7C%2026.4%20%7C%2026.3%20%7C%201.21.4-62b47a?style=flat-square)
![Fabric](https://img.shields.io/badge/loader-Fabric-dbd0b4?style=flat-square)
![macOS Apple Silicon](https://img.shields.io/badge/macOS-Apple%20Silicon-lightgrey?style=flat-square&logo=apple)
![License MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)

![Thunderstorm over a stone bridge, M3 Render ULTRA](docs/images/photos/storm_bridge.jpg)

</div>

M3 Render is a client-side Fabric mod. Minecraft still draws the world as usual, with vanilla or Sodium. Then M3 Render replaces the lighting with its own **Metal compute pipeline**:

- **volumetric clouds** you can fly up to, through and above
- an **FFT ocean** with breaking waves, plus lakes, pools and waterfalls
- **sun shadows traced** through a voxel copy of the world, ambient occlusion and bounce light
- **storms** with branched lightning, rain, wet ground, puddles and rainbows
- **volumetric explosions** that light up what stands around them
- a **camera** with depth of field, bloom, god rays and colour grading

On an M3 Pro at 2560×1440 on Minecraft 26.4.1, the LOW preset averages **169 fps**, HIGH **74 fps** and ULTRA **69 fps** (including depth of field). On average that is faster than BSL, Complementary, Photon, Bliss and Solas at comparable settings on the same Vulkan renderer. See [Performance](#performance).

The pictures rest on **physics and published measurements**: a JONSWAP wave spectrum, Fresnel's equations, absorption spectra of real water, black-body fire and a thin lens. [The science behind it](#the-science-behind-it) shows the formulas and plots.

Everything runs as native `.metal` kernels. Nothing goes through Apple's OpenGL-to-Metal translation of GLSL. On Minecraft 26.3 and newer the mod works on the game's own **Vulkan** renderer and shares its textures with Metal without copying them through the CPU.

---

## Contents

- [Gallery](#gallery)
- [Features](#features)
- [The science behind it](#the-science-behind-it)
- [Comparison with Complementary Reimagined](#comparison-with-complementary-reimagined)
- [Performance](#performance)
- [Requirements](#requirements)
- [Installation](#installation)
- [Controls and settings](#controls-and-settings)
- [Known limitations](#known-limitations)
- [Building from source](#building-from-source)
- [Project layout](#project-layout)
- [Credits and license](#credits-and-license)

---

## Gallery

Unedited in-game screenshots with the ULTRA preset, framed like photos from a full-frame camera (3:2, 35 to 85 mm). The blur is the mod's own depth of field. Some sliders were changed for the scene, for example exposure, cloud cover, puddles or the white water in the falls.

![Rainbow over the lighthouse after the storm](docs/images/photos/rainbow_lighthouse.jpg)

| | |
|---|---|
| ![Harbour in the morning](docs/images/photos/harbour_morning.jpg)<br>Harbour in the morning | ![The harbour at dusk](docs/images/photos/harbour_dusk.jpg)<br>The harbour at dusk |
| ![Waterfall in the gorge](docs/images/photos/waterfall.jpg)<br>Waterfall in the gorge | ![Sunrise through the bridge arch](docs/images/photos/sunrise_arch.jpg)<br>Sunrise through the bridge arch |
| ![Mountain lake](docs/images/photos/lake_morning.jpg)<br>Mountain lake | ![Fox, 85 mm f/1.4](docs/images/photos/fox.jpg)<br>Fox, 85 mm f/1.4 |

**[All 20 photos with their camera settings](docs/gallery.md)**

---

## Features

### ☁️ Sky and clouds
![Above the clouds at sunset](docs/images/photos/above_clouds.jpg)

- **Volumetric cumulus clouds.** Tops are bright, bases are grey, and edges catch a silver lining. The clouds are ray marched through 3D noise, with light volumes for their own shadows and multiple scattering (Nubis/Frostbite style).
- **Clouds you can reach.** The deck starts at Y 300 by default. Fly up to it, through it and above it, and the land goes on below you to the horizon.
- **Cirrus veils** high above the cumulus deck.
- **Sunsets** light the clouds pink and orange from below.
- **Storms** pull the deck down and make it thicker and darker.
- **Cloud shadows** drift over the ground, and the clouds show up in water reflections, including those outside the picture.
- **Night sky:** stars, the Milky Way, all moon phases, and northern lights over cold biomes.
- **Rainbows** opposite the sun after rain.
- **Nether and End** have their own haze and sky instead of overworld light.
- **Atmosphere.** The sun and moon have discs, and the sky's colour follows the sun's height.
- **Cloud settings:** coverage, cloud type (flat stratocumulus to towering cumulus), base height, thickness, detail, drift speed and cirrus amount.

### 🌊 Water
![Breaking wave with the sun behind it](docs/images/photos/wave.jpg)

- **Five water body classes:** ocean, lake, pond, pool and fountain. The mod detects the class from the shape of the water.
- **Ocean:** an FFT ocean (JONSWAP spectrum) with wind waves, swell, whitecaps and **surf sets that break on beaches**. Sheltered channels and harbours stay calm. Where the loaded world ends in open sea, the water goes on to the horizon.
- **Pools and ponds** stay clear and still. Water flowing in makes small waves.
- **Reflections** of the sky, the clouds and the terrain around the water.
- **Water colour and clarity:** eight optical water types, and each water class can have its own colour and clarity.
- **Waterfalls** are clear water that bends the rock behind them. Foam and spray grow with the height of the fall, and a slider adds white strands.
- **Underwater:** Snell's window, caustics, light shafts, floating particles and absorption with depth.

### ☀️ Light and shadows
![Lantern in the rain, 85 mm f/1.8](docs/images/photos/rain_lantern.jpg)

- **Sun shadows traced through the world.** Grass, flowers and leaves cast shadows shaped like their models. Mobs, players and items cast mesh-shaped shadows.
- **Soft shadows:** the shadow edge gets softer the further it falls from its caster. You can set the softness, the shadow distance and the resolution of the lighting.
- **Ambient occlusion and one-bounce global illumination.**
- **Ray tracing (optional, off by default):** rays traced through the block world give sky occlusion and bounce light. Polished and metal blocks (quartz, concrete, iron, gold, copper and others) get ray-traced reflections. You can set the number of rays, their reach and their strength.
- **Leaf translucency:** trees glow when you look toward the sun.
- **Lamp light:** lanterns and lamps glow in haze and rain, and they show up in puddles and water.
- **God rays, glare and bloom** and an ACES tonemap.
- **Depth of field** that works like a real lens: aperture, focus distance and aperture blades. It follows the crosshair by default. It is on in HIGH and ULTRA and off in LOW and MEDIUM.
- **Colour grading looks:** Natural, Golden Hour, Cinematic, Nordic, Resident Evil, Cyberpunk, or Custom with your own white balance, tone, saturation and split toning.

### 🌧️ Weather
![Lightning behind the lighthouse](docs/images/photos/storm_lighthouse.jpg)

- **Rain** darkens the sky, softens the light and adds rain haze.
- **Lightning** with branched channels and several return strokes. Each flash lights the land, the clouds and the rain, and there is distant lightning inside the clouds.
- **Wet surfaces and puddles** form where rain falls and dry again afterwards.
- **Rain streaks, ripples on water and splashes.**

### 🧱 Blocks and effects
![Explosion on the bridge at dusk](docs/images/photos/explosion_bridge.jpg)

- **Carved block relief:** cobblestone, stone bricks, bricks, wood and dirt paths get real depth. Sand gets dunes and ripples.
- **Explosions** with a volumetric fireball that turns into smoke, a ring of dust, flying debris, sparks and camera shake. The blast lights its surroundings, and under water it becomes a cloud of steam.
- **Presets:** LOW, MEDIUM, HIGH and ULTRA. You can also save your own looks.
- **Target FPS:** set a frame rate, and the mod lowers the render scale when the GPU cannot hold it.

---

## The science behind it

Where nature has a formula, M3 Render uses it. The sea comes out of a measured wave spectrum, the water's colour out of its absorption spectrum, and a fireball's colour out of its temperature. One block counts as one metre.

The plots below are not illustrations. [`scripts/science/make_plots.py`](scripts/science/make_plots.py) draws them from the mod's own Java classes and from the constants in [`native/Shaders.metal`](native/Shaders.metal). The numbers in brackets point to the [references](#references).

| Phenomenon | Model | Where |
|---|---|---|
| Ocean waves | JONSWAP spectrum, Hasselmann spreading, FFT synthesis [1–3] | `OceanSpectrum.java`, `oceanRows`, `oceanColumns` |
| Whitecaps | Folding of the surface, share of the sea by wind speed [4] | `oceanColumns`, `whitecapRarity` |
| Surf | Green's law, breaking at a fixed ratio of height to depth | `surfShoal` |
| Reflection and refraction | Exact Fresnel equations, Snell's law | `fresnelWater` |
| Sun glitter | Beckmann microfacets [5] | `beckmannD` |
| Water colour | Absorption and scattering spectra, Beer–Lambert law [6–8] | `WaterOptics.java`, `waterOptics` |
| Clouds | Henyey–Greenstein phase functions, three orders of scattering [9–12] | `cloudMarch` |
| Explosions | Black-body radiation | `blastGlow` |
| Depth of field | Thin lens in front of a full-frame sensor | `lensBlur` |
| Shadows | Voxel traversal, percentage closer soft shadows [13, 14] | `traceSun`, `probeFilter` |

### The sea is a sum of waves

The wind sets how much energy each wave frequency carries. This is the JONSWAP spectrum, measured in the North Sea in 1973:

```math
S(\omega) = \frac{\alpha g^2}{\omega^5}\,\exp\!\left[-\frac{5}{4}\left(\frac{\omega_p}{\omega}\right)^4\right]\gamma^{\,r},
\qquad
r = \exp\!\left[-\frac{(\omega-\omega_p)^2}{2\sigma^2\omega_p^2}\right],
\qquad
\gamma = 3.3
```

An older swell runs under it, longer and turned a little off the wind. It holds 30 % of the variance. Long waves keep in line, short ones run in every direction:

```math
D(\omega,\theta) \propto \cos^{2s}\!\frac{\theta}{2},
\qquad
s = \begin{cases} 6.97\,(\omega/\omega_p)^{4.06} & \omega \le \omega_p \\ 9.77\,(\omega/\omega_p)^{-2.2} & \omega > \omega_p \end{cases}
```

![Wave spectrum and the resulting sea surface](docs/images/science/ocean_spectrum.png)

Each frame, the GPU moves every wave on with the dispersion of deep water and adds them all up:

```math
\eta(\mathbf{x},t) = \sum_{\mathbf{k}} \left[ h_0(\mathbf{k})\,e^{i\omega t} + h_0^{*}(-\mathbf{k})\,e^{-i\omega t} \right] e^{i\mathbf{k}\cdot\mathbf{x}},
\qquad
\omega = \sqrt{g\,|\mathbf{k}|}
```

Three grids of 256 × 256 waves, 256, 48 and 9 blocks wide, cover everything from the swell down to ripples. Nine complex 2D FFTs per frame deliver height, displacement and its derivatives. The *Wave Height* setting is the significant wave height of oceanography, four standard deviations of the surface, $H_s = 4\sigma_\eta$.

### Crests that break

Water also moves sideways toward the crests, by $\mathbf{D}$. Where the surface squeezes together until it folds, the Jacobian of that motion drops, and foam appears:

```math
J = \left(1 + \lambda\,\partial_x D_x\right)\left(1 + \lambda\,\partial_z D_z\right) - \left(\lambda\,\partial_x D_z\right)^2
```

How much of the sea may break follows ship and platform observations of whitecaps, $W = 3.84 \cdot 10^{-6} \cdot U^{3.41}$ for a wind speed $U$ in m/s. About a third of that is breaking at any moment. The rest is foam that is left behind.

Near a beach, waves grow with Green's law and break where they reach 0.78 of the water depth:

```math
H(h) \propto h^{-1/4},
\qquad
H_b = 0.78\,h_b
```

![Shoaling waves and whitecap coverage](docs/images/science/surf_whitecaps.png)

### Mirror and window

Water reflects 2 % of the light when you look straight down and all of it at a grazing angle. M3 Render solves the full Fresnel equations with $n = 1.333$ instead of the usual Schlick approximation:

```math
R = \frac{1}{2}\left[\left(\frac{\cos\theta_i - n\cos\theta_t}{\cos\theta_i + n\cos\theta_t}\right)^2 + \left(\frac{\cos\theta_t - n\cos\theta_i}{\cos\theta_t + n\cos\theta_i}\right)^2\right],
\qquad
\sin\theta_i = n\sin\theta_t
```

![Fresnel reflectance from above and below](docs/images/science/fresnel.png)

From under water the same equations give **Snell's window**. Past the critical angle $\theta_c = \arcsin(1/n) \approx 48.6^\circ$ no light comes in from above, and the surface turns into a mirror. Dive and look up to see it.

### Why every lake has its own colour

Pure water swallows red light. Algae, dissolved plant dye and silt take their own share of the spectrum:

```math
a(\lambda) = a_w(\lambda) + A\left[0.24\,G_{440,28} + 0.15\,G_{675,22} + 0.018\right] + B\,e^{-0.014(\lambda-440)} + 0.195\,S\,e^{-0.011(\lambda-440)}
```

$a_w$ is the measured absorption of pure water, $G_{\mu,s}$ a Gaussian peak of chlorophyll, and $A$, $B$ and $S$ stand for algae, dye and silt. Eight mixtures run from clear tropical sea to mangrove mud. The biome and the size of the water pick one, or you do.

![Absorption spectra and colours of the eight water types](docs/images/science/water_types.png)

The light that reaches your eye falls off with the Beer–Lambert law. The colour of deep water is the ratio of what comes back to what gets lost, with $b$ for scattering and $b_b$ for its backward part:

```math
T(d) = e^{-(a+b)\,d},
\qquad
R_\infty = 0.33\,\frac{b_b}{a+b_b}
```

The strips on the right show absorption alone. The squares show $R_\infty$, brightened to screen level.

### Light inside a cloud

Droplets throw light mostly forward, which gives clouds a bright rim in front of the sun. The Henyey–Greenstein function describes it:

```math
p(\theta, g) = \frac{1}{4\pi}\,\frac{1-g^2}{\left(1+g^2-2g\cos\theta\right)^{3/2}}
```

With single scattering alone, a thick cloud would be black inside. Real light bounces from droplet to droplet, loses its direction and gets further. M3 Render sums three orders, each one reaching deeper and scattering more evenly than the last:

```math
L = L_\odot \sum_{i=0}^{2} c_i\,p_i(\theta)\,e^{-\beta_i\tau},
\qquad
\beta = (1,\ 0.32,\ 0.09),
\qquad
c = (11,\ 6.5,\ 2.6)
```

![Phase functions and light against optical depth](docs/images/science/clouds.png)

### Fire glows by its temperature

An explosion starts at up to 3400 K and cools down. Its colour is not picked from a palette. It is thermal radiation at three wavelengths, in Wien's form of Planck's law:

```math
L_\lambda(T) = \exp\!\left(C_\lambda - \frac{hc}{\lambda k_B T}\right),
\qquad
\frac{hc}{k_B} = 14388\ \mathrm{\mu m\,K}
```

At these temperatures Wien's form is within 0.1 % of Planck's. The constants $C_\lambda$ set exposure and white balance.

![Radiance of the fireball by temperature](docs/images/science/fire.png)

### A camera with a real lens

The field of view fixes the focal length $f$ on a 24 mm high sensor, and the f-number $N$ fixes the opening. With the focus at distance $s$, a point at distance $z$ becomes a disc of diameter

```math
c(z) = \frac{f}{N}\cdot\frac{f}{s-f}\cdot\frac{|z-s|}{z},
\qquad
f = \frac{12\ \mathrm{mm}}{\tan(\mathrm{FOV}/2)}
```

![Blur disc by distance for four lenses](docs/images/science/lens.png)

At strength 1 this is the physical lens. The default strength is 2, because Minecraft's wide field of view would show almost no blur otherwise.

### Where art takes over

Not everything is a simulation, and a game does not need it to be:

- The **sky's colours** are chosen by hand for day, dusk and night. Only the glow around the sun follows a phase function.
- **Rainbows** are painted at about the angles where nature puts them, around 41° and 52° from the point opposite the sun.
- **Caustics, foam patterns, cloud shapes and lightning channels** are procedural.
- The final picture goes through an **ACES-like film curve** [15] and a colour grade.

### References

1. J. Tessendorf, *Simulating Ocean Water*, SIGGRAPH course notes, 2001.
2. K. Hasselmann et al., *Measurements of wind-wave growth and swell decay during the Joint North Sea Wave Project (JONSWAP)*, 1973.
3. D. E. Hasselmann, M. Dunckel, J. A. Ewing, *Directional wave spectra observed during JONSWAP 1973*, 1980.
4. E. C. Monahan, I. Ó Muircheartaigh, *Optimal power-law description of oceanic whitecap coverage dependence on wind speed*, 1980.
5. P. Beckmann, A. Spizzichino, *The Scattering of Electromagnetic Waves from Rough Surfaces*, 1963.
6. R. M. Pope, E. S. Fry, *Absorption spectrum (380–700 nm) of pure water*, 1997.
7. A. Morel, L. Prieur, *Analysis of variations in ocean color*, 1977.
8. N. G. Jerlov, *Marine Optics*, 1976. The mixture of algae, dye and silt follows the Three.js *Water Pro* demo.
9. L. G. Henyey, J. L. Greenstein, *Diffuse radiation in the galaxy*, 1941.
10. A. Schneider, N. Vos, *The Real-time Volumetric Cloudscapes of Horizon Zero Dawn*, SIGGRAPH 2015.
11. S. Hillaire, *Physically Based Sky, Atmosphere and Cloud Rendering in Frostbite*, SIGGRAPH 2016.
12. M. Wrenninge, C. Kulla, V. Lundqvist, *Oz: The Great and Volumetric*, SIGGRAPH 2013.
13. J. Amanatides, A. Woo, *A Fast Voxel Traversal Algorithm for Ray Tracing*, 1987.
14. R. Fernando, *Percentage-Closer Soft Shadows*, 2005.
15. K. Narkowicz, *ACES Filmic Tone Mapping Curve*, 2016.

---

## Comparison with Complementary Reimagined

The screenshots come from Minecraft 1.21.4 and a normal survival world, taken at eye level with FOV 70. There is no test plot.

Each image shows the same frame four times:

| | |
|---|---|
| **Complementary Reimagined r5.8.1** (Iris, default profile) | **M3 Render LOW** |
| **M3 Render HIGH** | **M3 Render ULTRA** |

The number in each label is the fps in that scene on a MacBook Pro with M3 Pro, rendering at 2560×1440. Both the images and the numbers come from the same run on 26 December 2026 (`Natural` look, default presets including depth of field on HIGH and ULTRA).

### Pool villa on the hill
![Villa with pool](docs/images/compare_villa_pool.jpg)
![View across the pool](docs/images/compare_villa_view.jpg)

### Village
![Village street](docs/images/compare_village_street.jpg)
![Village pond](docs/images/compare_village_pond.jpg)
![Well, against the sun](docs/images/compare_village_well.jpg)

### Nature
![Forest](docs/images/compare_forest.jpg)
![Savanna village](docs/images/compare_savanna_village.jpg)

### Sky and sunset
![Cumulus clouds](docs/images/compare_sky_clouds.jpg)
![Sunset](docs/images/compare_sky_sunset.jpg)
![Sunset over the sea](docs/images/compare_sky_sunset_sea.jpg)

### Rain and storm
![Village in the rain](docs/images/compare_village_rain.jpg)
![Pool in the rain](docs/images/compare_villa_rain.jpg)
![Thunderstorm](docs/images/compare_sky_storm.jpg)

The benchmark has 17 scenes in total. All of them, including vanilla and MEDIUM, are in **[docs/benchmark.md](docs/benchmark.md)**.

---

## Performance

### Minecraft 26.4.1 on Vulkan

![Average fps on Vulkan](docs/images/fps_chart_vulkan.png)

M3 Render 1.1.1 against six shader packs that aim for a similar look. The packs run through Iris on the same Vulkan renderer. Test system: MacBook Pro with M3 Pro, 2560×1440, render distance 12 chunks, VSync off, measured on 26 December 2026. The numbers are averages over 17 scenes.

| Renderer | High settings | Ultra settings |
|---|---:|---:|
| **M3 Render** | **74 fps** | **69 fps** |
| BSL 10.1.10 | 68 fps | 62 fps |
| Complementary Reimagined r5.10.1 | 51 fps | not measured |
| Complementary Unbound r5.10.1 | 50 fps | 21 fps |
| Photon 1.4 | 41 fps | 36 fps |
| Bliss 2.1.2 (default / with global illumination) | 37 fps | 33 fps |
| Solas 3.10 | 33 fps | 27 fps |

M3 Render also has two faster presets: **LOW** averages **169 fps** and **MEDIUM** **110 fps**.

- On average M3 Render is the fastest renderer at both levels. BSL comes closest and is faster in the four rain scenes.
- Photon and Bliss draw the most similar things, with volumetric clouds and detailed water. M3 Render HIGH runs 80 % faster than Photon HIGH and twice as fast as Bliss.
- "High" and "ultra" are what each author calls them. The settings of different shaders never match exactly.
- The surf was off, and the test client ran hidden, without showing its frames on the display. All conditions, every scene and frame times are in **[docs/benchmark-vulkan.md](docs/benchmark-vulkan.md)**.

![Village street with M3 Render and five shader packs at their ultra settings](docs/images/compare_vulkan_village_street.jpg)

### Minecraft 1.21.4 on OpenGL

![Average fps](docs/images/fps_chart_2026-12.png)

Test system: MacBook Pro with M3 Pro, rendered at 2560×1440, render distance 12 chunks, VSync off. Measured on 26 December 2026 on Minecraft 1.21.4 with the `Natural` look and default presets (including volumetric clouds, rebuilt ocean/surf and depth of field on HIGH and ULTRA). The table shows averages over 17 scenes.

| Renderer | Avg fps | 99th percentile frame time |
|---|---:|---:|
| Vanilla + Sodium | 315 | 5–13 ms |
| Complementary Reimagined r5.8.1 | 53 | 26–35 ms |
| **M3 Render LOW** | **117** | 9–19 ms |
| **M3 Render MEDIUM** | **91** | 11–14 ms |
| **M3 Render HIGH** | **62** | 14–21 ms |
| **M3 Render ULTRA** | **60** | 15–21 ms |

- Every preset is faster than Complementary's default profile in every scene, and its frame times are more even. **LOW** reaches over twice the frame rate, **ULTRA** about 14 % more — even with depth of field enabled.
- **LOW** lights the scene at half resolution and **MEDIUM** at three quarters. Both upscale the light and keep the texture detail.
- **HIGH and ULTRA** light every pixel at full resolution with more rays and depth of field on by default (turning depth of field off in the *Grade* tab saves about 1.7 ms of GPU time per frame).
- During this run, macOS's `CacheDelete` (`deleted`) daemon used 1.6–3.9 CPU cores in the background, which lowered the CPU-bound numbers (for comparison, on an idle machine on 25 December Vanilla averaged 504 fps and M3 LOW 154 fps; see [docs/benchmark.md](docs/benchmark.md)).
- Surf breaking close to the camera and ray tracing cost extra. **Target FPS** in the *Looks* tab lowers the render scale for you when the GPU cannot keep up.
- The Java garbage collector causes short stutters while you explore. All runs above used `-XX:+UseZGC -XX:+ZGenerational`. If you notice stutters, add `-XX:+UseZGC` to the JVM arguments of your launcher profile; on Minecraft 1.21.4 also add `-XX:+ZGenerational`.

---

## Requirements

| | |
|---|---|
| **Computer** | Mac with Apple Silicon (M1 or newer). Tested on an M3 Pro. |
| **macOS** | 13 Ventura or newer |
| **Minecraft** | Java Edition **26.4.1**, **26.4**, **26.3** or **1.21.4** |
| **Mod loader** | [Fabric Loader](https://fabricmc.net/use/installer/) 0.20.0 or newer (0.16.0 for 1.21.4) |
| **Required mod** | [Fabric API](https://modrinth.com/mod/fabric-api) for your Minecraft version |
| **Recommended** | [Sodium](https://modrinth.com/mod/sodium) for your Minecraft version |
| **Java** | 25, or 21 for Minecraft 1.21.4 (the Minecraft Launcher includes both) |

Pick the file for your Minecraft version:

| Minecraft | File | Renderer it works with | Source |
|---|---|---|---|
| 26.4.1, 26.4 | `m3render-1.1.1+mc26.4.jar` | Vulkan | branch [`mc26`](https://github.com/sayedmahmod/m3render/tree/mc26) |
| 26.3 | `m3render-1.1.1+mc26.3.jar` | Vulkan | branch [`mc26`](https://github.com/sayedmahmod/m3render/tree/mc26) |
| 1.21.4 | `m3render-1.0.0.jar` | OpenGL | branch [`main`](https://github.com/sayedmahmod/m3render/tree/main) |

Windows, Linux and Intel Macs are **not supported**, because the whole renderer is written for Metal.

---

## Installation

1. **Install Fabric.** Run the [Fabric installer](https://fabricmc.net/use/installer/), choose your Minecraft version and click *Install*. The Minecraft Launcher now has a `fabric-loader-…` profile for it.
2. **Download the mods:**
   - The M3 Render jar for your Minecraft version (see the table above) from the [Releases](../../releases) page. You can also [build it yourself](#building-from-source).
   - [Fabric API](https://modrinth.com/mod/fabric-api/versions) for the same version.
   - Optional: [Sodium](https://modrinth.com/mod/sodium/versions) for the same version.
3. **Copy the jars** into your mods folder:
   ```
   ~/Library/Application Support/minecraft/mods/
   ```
   In Finder, press <kbd>⌘</kbd><kbd>⇧</kbd><kbd>G</kbd> and paste the path. If there is no `mods` folder, create it.
4. **Start Minecraft** with the Fabric profile and open a world. The log shows `M3 Render ready` when the mod has loaded.
5. **Choose a preset.** Press <kbd>O</kbd> and pick LOW, MEDIUM, HIGH or ULTRA.

Make sure these video settings are correct:
- **Minecraft 26.3 and newer, Graphics API:** *Default* or *Prefer Vulkan*. M3 Render needs the Vulkan renderer and makes *Default* pick it. If the game runs on OpenGL, for example after a crash, M3 Render stays off and tells you so when you join a world.
- **Minecraft 26.3 and newer, Improved Transparency:** off.
- **Minecraft 1.21.4, Graphics: Fancy**, not *Fabulous!* M3 Render switches itself off with Fabulous graphics, because it does its own transparency.
- **Iris:** you can keep it installed, but turn its shader pack **off**. M3 Render steps aside while an Iris shader pack is active.

---

## Controls and settings

| Key | Action |
|---|---|
| <kbd>O</kbd> | Open the M3 Render menu |
| <kbd>G</kbd> | Turn M3 Render on or off (useful to compare with vanilla) |
| <kbd>K</kbd> | Send a set of surf waves to the nearest beach now |
| <kbd>F8</kbd> | Write a debug dump (final image plus diagnostic views) |

You can change all keys under *Options → Controls → Key Binds → Miscellaneous*.

The menu is split into tabs:

| Tab | What you adjust |
|---|---|
| **Grade** | Colour look and its strength, custom grade (white balance, contrast, mid tones, blacks, highlights, saturation, vibrance, split toning), exposure, ACES tonemap, bloom, lamp glow, depth of field, vignette, sun glare, FXAA |
| **Light** | Shadow strength, softness, rays and distance, light resolution, ambient occlusion, bounce light, ray tracing, sun rays, detailed mob shadows |
| **Sky** | **Clouds:** coverage, type, base height, thickness, detail, drift speed, cirrus, cloud shadows, quality. **Night and weather:** stars, northern lights, rainbow, lightning, distant lightning |
| **Water** | Quality, reflections, waves, wind, foam, and colour and clarity for each water class |
| **Surf** | Height, spacing and shape of breaking waves |
| **Blast** | Explosion fireball, smoke, debris, dust, sparks and shake |
| **Blocks** | Relief for each block type, sand dunes and ripples, puddles, wetness, rain haze, raindrops |
| **Looks** | Presets, saved looks, render scale and target FPS |

Settings are saved in `.minecraft/config/m3render.json`. Your own looks are saved in `.minecraft/config/m3render-presets/`.

---

## Known limitations

- Runs on **macOS with Apple Silicon only**.
- Ambient occlusion and shadows are not accumulated over time, so you may see some noise in motion.
- Iris shader packs switch M3 Render off. On 1.21.4, *Fabulous!* graphics do too.
- On Minecraft 26.3 and newer, M3 Render needs the Vulkan renderer. It does not work with OpenGL there.
- With *Hide Lightning Flashes* turned on in Minecraft's accessibility settings, lightning is drawn in a soft version without bright flashes.

---

## Building from source

You need Xcode Command Line Tools (`xcode-select --install`) and a JDK: 25 for the branch `mc26` (Minecraft 26.3 and newer), 21 for the branch `main` (Minecraft 1.21.4).

```sh
git clone https://github.com/sayedmahmod/m3render.git
cd m3render

# Minecraft 26.4 and 26.4.1, then 26.3
git switch mc26
./gradlew build
./gradlew build -Pmc=26.3

# Minecraft 1.21.4
git switch main
./gradlew build
```

The mod jars are written to `build/26.4/libs/`, `build/26.3/libs/` and, for 1.21.4, `build/libs/`. During the build, Gradle compiles `native/m3metal.mm` into `libm3metal.dylib` and packs it into the jar together with `native/Shaders.metal`. The Metal shaders compile when the game starts. If a shader has an error, the error shows up in the F8 debug dump (`metalError` in `info.txt`).

> On exFAT drives, macOS writes `._*` files that confuse Gradle. If a build fails for no clear reason, run `find . -name "._*" -delete` first.

### Shader lab and benchmark

For development there is an automated shader lab. It starts a test client, moves the camera through fixed stations and saves screenshots and timings for each one:

```sh
python3 -m venv .venv && ./.venv/bin/pip install -r scripts/requirements.txt
./.venv/bin/python scripts/run_shader_lab.py --list
./.venv/bin/python scripts/run_shader_lab.py --stages ocean,pool --set preset=HIGH
```

Add `--hidden` to run the test client without a window on the screen.

To repeat the comparison on Minecraft 1.21.4, run `scripts/benchmark/run_benchmark.sh` and then `scripts/benchmark/make_images.py`. Details are in [docs/benchmark.md](docs/benchmark.md). For the Vulkan benchmark, use `run_versions.py` and `report_versions.py` in the same folder, see [docs/benchmark-vulkan.md](docs/benchmark-vulkan.md).

---

## Project layout

```
├── src/main/java/m3render/   Java side: Fabric entry point, mixins, menu, voxel/water/shadow data
├── src/main/resources/       fabric.mod.json, mixin config, relief maps, language files
├── native/
│   ├── Shaders.metal          all Metal compute kernels (lighting, sky, clouds, water, post)
│   ├── m3metal.mm             JNI bridge, textures, pipelines, GL/Metal hand-off
│   └── build.sh               builds libm3metal.dylib (Gradle calls it)
├── scripts/                  shader lab, test launcher, relief map generators
│   ├── benchmark/             benchmark tour, runner, comparison image builder
│   └── science/               plots of the science section, drawn from the mod's own code
└── docs/                     gallery, benchmark results, images, developer notes (KNOWLEDGE.md)
```

---

## Credits and license

- The clouds follow the ideas from Guerrilla Games' *Nubis* (Horizon Zero Dawn) and Sébastien Hillaire's *Physically Based Sky, Atmosphere and Cloud Rendering in Frostbite*.
- The ocean follows Jerry Tessendorf's *Simulating Ocean Water* and uses the JONSWAP spectrum.
- The tonemap is based on the ACES filmic curve.
- [Complementary Reimagined](https://modrinth.com/shader/complementary-reimagined) by EminGT and the other shader packs in the benchmarks are used only for comparison. They are not part of this project.

M3 Render is released under the [MIT License](LICENSE).
