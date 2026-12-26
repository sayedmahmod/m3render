<div align="center">

# M3 Render

**Native Metal lighting for Minecraft on Apple Silicon.**
Volumetric clouds, real water, traced shadows and rain, computed directly on the Mac's GPU.
You do not need Iris or a GLSL shader pack.

![Minecraft 1.21.4](https://img.shields.io/badge/Minecraft-1.21.4-62b47a?style=flat-square)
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

On an M3 Pro at 2560×1440, the LOW preset averages **154 fps** and HIGH without depth of field **77 fps**. Complementary Reimagined averages 55 fps in the same scenes. See [Performance](#performance).

Everything runs as native `.metal` kernels. Nothing goes through Apple's OpenGL-to-Metal translation of GLSL.

---

## Contents

- [Gallery](#gallery)
- [Features](#features)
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
- **Physical atmosphere.** The sun and moon have discs, and the sky's colour follows the sun's height.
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

## Comparison with Complementary Reimagined

The screenshots come from a normal survival world, taken at eye level with FOV 70. There is no test plot.

Each image shows the same frame four times:

| | |
|---|---|
| **Complementary Reimagined r5.8.1** (Iris, default profile) | **M3 Render LOW** |
| **M3 Render HIGH** | **M3 Render ULTRA** |

The number in each label is the fps in that scene on a MacBook Pro with M3 Pro, rendering at 2560×1440. The images and the numbers in them are from September 2026. M3 Render has become about twice as fast since then, see [Performance](#performance).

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

![Average fps](docs/images/fps_chart_2026-12.png)

Test system: MacBook Pro with M3 Pro, rendered at 2560×1440, render distance 12 chunks, VSync off. Measured on 25 December 2026. The table shows averages over 17 scenes.

| Renderer | Avg fps | 99th percentile frame time |
|---|---:|---:|
| Vanilla + Sodium | 504 | 4–6 ms |
| Complementary Reimagined r5.8.1 | 55 | 26–34 ms |
| **M3 Render LOW** | **154** | 8–10 ms |
| **M3 Render MEDIUM** | **103** | 11–14 ms |
| **M3 Render HIGH** | **77** | 13–19 ms |
| **M3 Render ULTRA** | **72** | 14–20 ms |

- Every preset is faster than Complementary's default profile here, and its frame times are more even. **LOW** reaches nearly three times the frame rate, **ULTRA** about 30 % more.
- **LOW** lights the scene at half resolution and **MEDIUM** at three quarters. Both upscale the light and keep the texture detail.
- **HIGH and ULTRA** light every pixel at full resolution with more rays.
- Depth of field was added after these runs. It is on in HIGH and ULTRA and costs about 1.7 ms of GPU time per frame on HIGH, so expect slightly lower numbers there, or turn it off in the *Grade* tab.
- Surf breaking close to the camera and ray tracing cost extra. **Target FPS** in the *Looks* tab lowers the render scale for you when the GPU cannot keep up.
- The Java garbage collector causes short stutters while you explore. All runs above used `-XX:+UseZGC -XX:+ZGenerational`. Add these flags to the JVM arguments of your launcher profile if you notice stutters.

---

## Requirements

| | |
|---|---|
| **Computer** | Mac with Apple Silicon (M1 or newer). Tested on an M3 Pro. |
| **macOS** | 13 Ventura or newer |
| **Minecraft** | Java Edition **1.21.4** |
| **Mod loader** | [Fabric Loader](https://fabricmc.net/use/installer/) 0.16.0 or newer |
| **Required mod** | [Fabric API](https://modrinth.com/mod/fabric-api) for 1.21.4 |
| **Recommended** | [Sodium](https://modrinth.com/mod/sodium) for 1.21.4 |
| **Java** | 21 (the Minecraft Launcher includes it) |

Windows, Linux and Intel Macs are **not supported**, because the whole renderer is written for Metal.

---

## Installation

1. **Install Fabric for 1.21.4.** Run the [Fabric installer](https://fabricmc.net/use/installer/), choose Minecraft **1.21.4** and click *Install*. The Minecraft Launcher now has a `fabric-loader-…-1.21.4` profile.
2. **Download the mods:**
   - `m3render-1.0.0.jar` from the [Releases](../../releases) page. You can also [build it yourself](#building-from-source).
   - [Fabric API](https://modrinth.com/mod/fabric-api/versions?g=1.21.4) for 1.21.4.
   - Optional: [Sodium](https://modrinth.com/mod/sodium/versions?g=1.21.4) for 1.21.4.
3. **Copy the jars** into your mods folder:
   ```
   ~/Library/Application Support/minecraft/mods/
   ```
   In Finder, press <kbd>⌘</kbd><kbd>⇧</kbd><kbd>G</kbd> and paste the path. If there is no `mods` folder, create it.
4. **Start Minecraft** with the Fabric profile and open a world. The log shows `M3 Render ready` when the mod has loaded.
5. **Choose a preset.** Press <kbd>O</kbd> and pick LOW, MEDIUM, HIGH or ULTRA.

Make sure these video settings are correct:
- **Graphics: Fancy**, not *Fabulous!* M3 Render switches itself off with Fabulous graphics, because it does its own transparency.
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
- Iris shader packs and *Fabulous!* graphics switch M3 Render off.
- With *Hide Lightning Flashes* turned on in Minecraft's accessibility settings, lightning is drawn in a soft version without bright flashes.

---

## Building from source

You need Xcode Command Line Tools (`xcode-select --install`) and JDK 21.

```sh
git clone https://github.com/sayedmahmod/m3render.git
cd m3render
./gradlew build
```

The mod jar is written to `build/libs/m3render-1.0.0.jar`. During the build, Gradle compiles `native/m3metal.mm` into `libm3metal.dylib` and packs it into the jar together with `native/Shaders.metal`. The Metal shaders compile when the game starts. If a shader has an error, the error shows up in the F8 debug dump (`metalError` in `info.txt`).

> On exFAT drives, macOS writes `._*` files that confuse Gradle. If a build fails for no clear reason, run `find . -name "._*" -delete` first.

### Shader lab and benchmark

For development there is an automated shader lab. It starts a test client, moves the camera through fixed stations and saves screenshots and timings for each one:

```sh
python3 -m venv .venv && ./.venv/bin/pip install -r scripts/requirements.txt
./.venv/bin/python scripts/run_shader_lab.py --list
./.venv/bin/python scripts/run_shader_lab.py --stages ocean,pool --set preset=HIGH
```

Add `--hidden` to run the test client without a window on the screen.

To repeat the comparison above, run `scripts/benchmark/run_benchmark.sh` and then `scripts/benchmark/make_images.py`. Details are in [docs/benchmark.md](docs/benchmark.md).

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
│   └── benchmark/             benchmark tour, runner, comparison image builder
└── docs/                     gallery, benchmark results, images, developer notes (KNOWLEDGE.md)
```

---

## Credits and license

- The clouds follow the ideas from Guerrilla Games' *Nubis* (Horizon Zero Dawn) and Sébastien Hillaire's *Physically Based Sky, Atmosphere and Cloud Rendering in Frostbite*.
- The ocean follows Jerry Tessendorf's *Simulating Ocean Water* and uses the JONSWAP spectrum.
- The tonemap is based on the ACES filmic curve.
- [Complementary Reimagined](https://modrinth.com/shader/complementary-reimagined) by EminGT is used only as the comparison baseline. It is not part of this project.

M3 Render is released under the [MIT License](LICENSE).
