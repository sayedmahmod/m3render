# M3 Render

**Native Metal lighting for Minecraft Java Edition 26.4.1, 26.4, 26.3 and 1.21.4 on Apple Silicon.**

Volumetric clouds, FFT ocean waves, real water optics, traced sun shadows, rain, puddles, rainbows, branched lightning, volumetric explosions, and depth of field — computed directly on your Mac's GPU in native `.metal` kernels. **No Iris and no GLSL shader pack required.**

![Thunderstorm over a stone bridge, M3 Render ULTRA](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/storm_bridge.jpg)

---

## Highlights

- **Volumetric clouds** — ray-marched cumulus clouds (Nubis/Frostbite style) starting at Y 300 that you can fly up to, through, and above. Includes cirrus veils, sunset lighting from below, storm decks, drifting ground shadows, and reflections.
- **Ocean & real water optics** — JONSWAP FFT ocean with swell, whitecaps, and breaking surf sets on beaches. Five detected water classes (ocean, lake, pond, pool, fountain), eight optical water types based on real absorption/scattering spectra, exact Fresnel reflections, Snell's window underwater, and clear refracting waterfalls.
- **Traced sun shadows & lighting** — voxel-traced sun shadows (including model-shaped plant shadows and mesh shadows for mobs/items), percentage-closer soft shadows (PCSS), ambient occlusion, one-bounce global illumination, and optional voxel ray tracing.
- **Weather & storms** — rain haze, wet surfaces and puddles that fill and dry over time, rain ripples, rainbows opposite the sun after rain, and branched lightning that lights land, clouds, and rain.
- **Volumetric explosions** — black-body fireballs that turn into smoke, dust rings, flying debris, sparks, camera shake, and underwater steam plumes.
- **Camera & looks** — thin-lens depth of field (auto-focus on crosshair, aperture & blades), bloom, god rays, glare, ACES-like tonemapping, and built-in colour looks (*Natural*, *Golden Hour*, *Cinematic*, *Nordic*, *Resident Evil*, *Cyberpunk*, *Custom*).
- **Carved block relief** — depth for cobblestone, stone bricks, bricks, wood, dirt paths, and sand dunes/ripples.
- **Nether & End support** — dedicated haze and sky handling for both dimensions.

---

## Performance (M3 Pro, 2560×1440)

Measured on Minecraft 1.21.4, on a MacBook Pro with M3 Pro at 2560×1440, render distance 12 chunks, VSync off, averaged over 17 survival-world scenes (26 December 2026, `Natural` look, default presets including depth of field on HIGH and ULTRA):

| Renderer | Avg fps | P99 frame time |
|---|---:|---:|
| Vanilla + Sodium | 315 | 5–13 ms |
| Complementary Reimagined r5.8.1 (default) | 53 | 26–35 ms |
| **M3 Render LOW** | **117** | 9–19 ms |
| **M3 Render MEDIUM** | **91** | 11–14 ms |
| **M3 Render HIGH** | **62** | 14–21 ms |
| **M3 Render ULTRA** | **60** | 15–21 ms |

*Every preset runs faster than Complementary's default profile in every tested scene — with steadier frame times. Turning off depth of field in the Grade tab saves ~1.7 ms GPU time per frame on HIGH/ULTRA. On an idle system (without macOS background `CacheDelete` CPU load), frame rates are higher — see the [full benchmark](https://github.com/sayedmahmod/m3render/blob/main/docs/benchmark.md).*

![Average fps chart](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/fps_chart_2026-12.png)

---

## Screenshots

![Rainbow over the lighthouse after the storm](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/rainbow_lighthouse.jpg)

![Above the clouds at sunset](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/above_clouds.jpg)

![Breaking wave with the sun behind it](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/wave.jpg)

![Waterfall in the gorge](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/waterfall.jpg)

![Lantern in the rain, 85 mm f/1.8](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/rain_lantern.jpg)

![Explosion on the bridge at dusk](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/explosion_bridge.jpg)

![Fox, 85 mm f/1.4](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/photos/fox.jpg)

### Comparison vs. Complementary Reimagined

![Cumulus clouds comparison](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/compare_sky_clouds.jpg)

![Sunset over the sea comparison](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/compare_sky_sunset_sea.jpg)

![Villa pool comparison](https://raw.githubusercontent.com/sayedmahmod/m3render/main/docs/images/compare_villa_pool.jpg)

**[All 20 full-frame screenshots & camera settings](https://github.com/sayedmahmod/m3render/blob/main/docs/gallery.md)** · **[Full benchmark (17 scenes)](https://github.com/sayedmahmod/m3render/blob/main/docs/benchmark.md)** · **[The science behind it (formulas & plots)](https://github.com/sayedmahmod/m3render#the-science-behind-it)**

---

## Requirements

- **OS:** macOS 13 Ventura or newer on **Apple Silicon (M1 or newer)** — tested on M3 Pro
- **Minecraft:** Java Edition **26.4.1**, **26.4**, **26.3** or **1.21.4** (one file for 26.4 and 26.4.1, one for 26.3, one for 1.21.4)
- **Mod loader:** Fabric Loader `>= 0.20.0` (`>= 0.16.0` for 1.21.4)
- **Required:** Fabric API for your Minecraft version
- **Recommended:** Sodium for your Minecraft version
- **Java:** 25 (21 for 1.21.4)
- **Side:** Client-side only

*Windows, Linux, and Intel Macs are not supported because the entire lighting pipeline runs in native Apple Metal.*

---

## Installation

1. Install **Fabric Loader** for your Minecraft version and **Fabric API** (plus **Sodium** if you want the best frame rates).
2. Drop the M3 Render file for your Minecraft version into your `mods` folder (`~/Library/Application Support/minecraft/mods/`).
3. On Minecraft 26.3 and newer, leave **Graphics API** on *Default* or *Prefer Vulkan* and **Improved Transparency** off. On 1.21.4, set Graphics to **Fancy** (not *Fabulous!*). Turn off any active Iris shader pack (M3 Render automatically steps aside if an Iris pack is active).
4. Launch the game, press **`O`** to open the M3 Render menu, and pick **LOW**, **MEDIUM**, **HIGH**, or **ULTRA**.

**Tip:** Add `-XX:+UseZGC` to your launcher's JVM arguments to reduce chunk-loading stutters (on 1.21.4 also `-XX:+ZGenerational`).

---

## Controls

- **`O`** — Open the M3 Render menu (tabs: *Grade*, *Light*, *Sky*, *Water*, *Surf*, *Blast*, *Blocks*, *Looks*)
- **`G`** — Toggle M3 Render on/off
- **`K`** — Send a surf wave set to the nearest beach
- **`F8`** — Write a debug dump

All keys can be rebound in *Options → Controls → Key Binds*. Settings are stored in `.minecraft/config/m3render.json`.

---

## Known Limitations

- macOS with Apple Silicon only.
- Ambient occlusion and shadows are not temporally accumulated, so slight noise can be visible in motion.
- Active Iris shader packs disable M3 Render automatically. On 1.21.4, *Fabulous!* graphics do too.
- On Minecraft 26.3 and newer the mod needs the Vulkan renderer and does not work with OpenGL.
- Minecraft's *Hide Lightning Flashes* accessibility option switches lightning to a softer version without bright flashes.

---

## Links & License

- **Source code & issues:** [github.com/sayedmahmod/m3render](https://github.com/sayedmahmod/m3render)
- **Releases:** [github.com/sayedmahmod/m3render/releases](https://github.com/sayedmahmod/m3render/releases)
- **License:** [MIT License](https://github.com/sayedmahmod/m3render/blob/main/LICENSE)

No third-party shader pack is included or required.
