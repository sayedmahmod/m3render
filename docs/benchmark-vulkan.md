# Benchmark on Vulkan: M3 Render vs. shader packs

Measured on 26 December 2026 on Minecraft 26.4.1. Everything here runs on Minecraft's Vulkan renderer, the shader packs too (Iris supports it since 1.12). The older numbers for Minecraft 1.21.4 with OpenGL are in [benchmark.md](benchmark.md). [Back to the README](../README.md)

![Average fps](images/fps_chart_vulkan.png)

## Results

| Renderer | Avg fps | Slowest scene | 99th percentile frame time |
|---|---:|---:|---:|
| **M3 Render LOW** | **169** | 145 | 7–9 ms |
| **M3 Render MEDIUM** | **110** | 93 | 9–13 ms |
| **M3 Render HIGH** | **74** | 60 | 14–19 ms |
| **M3 Render ULTRA** | **69** | 56 | 15–21 ms |
| BSL 10.1.10, HIGH | 68 | 48 | 14–23 ms |
| BSL 10.1.10, ULTRA | 62 | 44 | 15–25 ms |
| Complementary Reimagined r5.10.1, HIGH | 51 | 38 | 19–29 ms |
| Complementary Unbound r5.10.1, HIGH | 50 | 37 | 19–29 ms |
| Complementary Unbound r5.10.1, ULTRA | 21 | 16 | 41–68 ms |
| Photon 1.4, HIGH | 41 | 32 | 23–44 ms |
| Photon 1.4, ULTRA | 36 | 28 | 26–44 ms |
| Bliss 2.1.2, default | 37 | 32 | 28–33 ms |
| Bliss 2.1.2, with global illumination | 33 | 30 | 31–38 ms |
| Solas 3.10, HIGH | 33 | 23 | 27–47 ms |
| Solas 3.10, ULTRA | 27 | 18 | 31–59 ms |

- On average M3 Render is the fastest renderer at both quality levels.
- Photon and Bliss come closest to it in what they draw, with volumetric clouds and detailed water. M3 Render HIGH runs 80 % faster than Photon HIGH and twice as fast as Bliss.
- BSL is the closest rival. In the four rain scenes it is faster than M3 Render, at HIGH and at ULTRA.
- The settings of different shaders never match exactly. "HIGH" and "ULTRA" are what each author calls them.

## Setup

- MacBook Pro with M3 Pro, 2560×1440, FOV 70, render distance 12 chunks, VSync off, no fps limit. Fabric Loader 0.20.1, Sodium 0.9.4, Iris 1.12.5 for the packs, M3 Render 1.1.1, `Natural` look.
- The same 17 scenes as in [benchmark.md](benchmark.md). The fps value is the average over the last 2 seconds in a scene.
- HIGH is the profile every pack starts with, checked in the Iris log. Bliss has no profiles: it runs as shipped, and once with "Indirect Lighting" set to ambient occlusion and global illumination.
- Depth of field is on in M3 Render HIGH and ULTRA, as in its presets, and off in the packs, as in theirs.
- Every renderer flew the tour once per profile. As a check, each M3 preset also flew it twice with version 1.1.0, before and after the HIGH packs. All three averages lie within about 1 % of each other.
- M3 Render's surf was off, because its wave sets come at random and would hit some runs more than others. While a set breaks near the camera, fps are lower.
- **The window gets no picture.** The test client is hidden. On Vulkan, macOS held even plain Minecraft at the display's 120 Hz there, VSync off or not. A small [helper mod](../scripts/benchmark/uncapped) therefore skips handing the finished frame to the window. M3 Render HIGH measures the same with and without it (71 and 69 fps). Whether the 120 fps limit also applies to a visible window was not tested.
- macOS's `deleted` service used 3.7 CPU cores in the background during all runs.

Two more packs were tried and left out. Rethinking Voxels r0.1-beta9 needs geometry shaders, which Vulkan on a Mac does not have. Kappa 5.3 lists support only up to Minecraft 1.21.4 and showed errors in the water.

## Images

All at their ultra settings, with the fps in that scene.

![Village street](images/compare_vulkan_village_street.jpg)

![Sunset over the sea](images/compare_vulkan_sky_sunset_sea.jpg)

![Villa in the rain](images/compare_vulkan_villa_rain.jpg)

## All scenes

Average fps and 99th percentile frame time.

### High settings

| Scene | M3 HIGH | BSL | Compl. Reimagined | Compl. Unbound | Photon | Bliss | Solas |
|---| ---: |---:|---:|---:|---:|---:|---:|
| villa_pool | 71 · 16 ms | 69 · 16 ms | 47 · 24 ms | 46 · 24 ms | 41 · 28 ms | 36 · 31 ms | 33 · 33 ms |
| villa_view | 77 · 16 ms | 48 · 23 ms | 38 · 29 ms | 37 · 29 ms | 37 · 29 ms | 32 · 33 ms | 23 · 47 ms |
| villa_shade | 71 · 16 ms | 66 · 17 ms | 47 · 24 ms | 45 · 24 ms | 39 · 28 ms | 34 · 32 ms | 30 · 36 ms |
| village_fields | 73 · 16 ms | 54 · 21 ms | 42 · 26 ms | 41 · 26 ms | 39 · 28 ms | 33 · 33 ms | 26 · 41 ms |
| village_pond | 75 · 15 ms | 74 · 15 ms | 53 · 21 ms | 53 · 21 ms | 45 · 24 ms | 37 · 30 ms | 41 · 27 ms |
| village_street | 78 · 15 ms | 75 · 15 ms | 56 · 20 ms | 55 · 20 ms | 46 · 24 ms | 38 · 33 ms | 33 · 38 ms |
| village_well | 83 · 14 ms | 82 · 14 ms | 59 · 19 ms | 59 · 19 ms | 49 · 23 ms | 39 · 29 ms | 42 · 27 ms |
| savanna_village | 68 · 17 ms | 67 · 17 ms | 54 · 20 ms | 53 · 21 ms | 44 · 25 ms | 38 · 29 ms | 37 · 29 ms |
| savanna_hills | 74 · 16 ms | 69 · 20 ms | 54 · 20 ms | 54 · 20 ms | 44 · 25 ms | 39 · 28 ms | 37 · 28 ms |
| forest | 73 · 16 ms | 72 · 16 ms | 52 · 21 ms | 53 · 21 ms | 46 · 24 ms | 40 · 28 ms | 37 · 29 ms |
| sky_clouds | 85 · 14 ms | 59 · 19 ms | 55 · 21 ms | 45 · 24 ms | 44 · 25 ms | 36 · 30 ms | 28 · 45 ms |
| sky_sunset | 85 · 14 ms | 75 · 15 ms | 59 · 19 ms | 55 · 20 ms | 43 · 26 ms | 38 · 30 ms | 35 · 30 ms |
| sky_sunset_sea | 82 · 15 ms | 68 · 16 ms | 52 · 22 ms | 51 · 22 ms | 41 · 27 ms | 36 · 31 ms | 31 · 35 ms |
| village_rain | 65 · 18 ms | 70 · 17 ms | 52 · 21 ms | 52 · 21 ms | 32 · 34 ms | 37 · 31 ms | 31 · 37 ms |
| villa_rain | 60 · 19 ms | 66 · 17 ms | 45 · 24 ms | 44 · 25 ms | 34 · 33 ms | 35 · 32 ms | 31 · 35 ms |
| forest_rain | 64 · 18 ms | 70 · 16 ms | 49 · 24 ms | 50 · 23 ms | 33 · 33 ms | 37 · 31 ms | 32 · 43 ms |
| sky_storm | 69 · 18 ms | 75 · 16 ms | 56 · 20 ms | 56 · 20 ms | 32 · 44 ms | 39 · 29 ms | 35 · 33 ms |
| **Average** | **74** | **68** | **51** | **50** | **41** | **37** | **33** |

### Ultra settings

| Scene | M3 ULTRA | BSL | Photon | Bliss with GI | Solas | Compl. Unbound |
|---| ---: |---:|---:|---:|---:|---:|
| villa_pool | 66 · 17 ms | 60 · 19 ms | 38 · 29 ms | 31 · 38 ms | 27 · 39 ms | 20 · 53 ms |
| villa_view | 70 · 16 ms | 44 · 25 ms | 33 · 33 ms | 30 · 35 ms | 18 · 59 ms | 16 · 63 ms |
| villa_shade | 67 · 18 ms | 59 · 19 ms | 36 · 31 ms | 30 · 36 ms | 25 · 42 ms | 19 · 56 ms |
| village_fields | 69 · 17 ms | 49 · 25 ms | 34 · 31 ms | 30 · 36 ms | 21 · 48 ms | 17 · 65 ms |
| village_pond | 72 · 16 ms | 67 · 17 ms | 40 · 27 ms | 32 · 35 ms | 33 · 32 ms | 19 · 57 ms |
| village_street | 73 · 16 ms | 68 · 17 ms | 40 · 27 ms | 34 · 33 ms | 28 · 38 ms | 21 · 50 ms |
| village_well | 78 · 15 ms | 75 · 15 ms | 43 · 26 ms | 34 · 32 ms | 35 · 31 ms | 22 · 50 ms |
| savanna_village | 64 · 18 ms | 61 · 19 ms | 39 · 27 ms | 34 · 33 ms | 31 · 35 ms | 19 · 57 ms |
| savanna_hills | 70 · 17 ms | 65 · 22 ms | 39 · 28 ms | 34 · 32 ms | 31 · 34 ms | 18 · 60 ms |
| forest | 67 · 18 ms | 65 · 17 ms | 41 · 27 ms | 35 · 31 ms | 30 · 35 ms | 25 · 43 ms |
| sky_clouds | 79 · 15 ms | 52 · 21 ms | 38 · 29 ms | 33 · 32 ms | 22 · 48 ms | 19 · 68 ms |
| sky_sunset | 78 · 15 ms | 69 · 16 ms | 37 · 30 ms | 35 · 32 ms | 29 · 37 ms | 26 · 41 ms |
| sky_sunset_sea | 75 · 16 ms | 63 · 18 ms | 35 · 36 ms | 34 · 33 ms | 26 · 40 ms | 25 · 42 ms |
| village_rain | 62 · 18 ms | 64 · 18 ms | 28 · 40 ms | 33 · 33 ms | 27 · 40 ms | 20 · 65 ms |
| villa_rain | 56 · 21 ms | 59 · 19 ms | 30 · 38 ms | 31 · 36 ms | 27 · 40 ms | 19 · 53 ms |
| forest_rain | 60 · 19 ms | 63 · 18 ms | 30 · 44 ms | 33 · 34 ms | 28 · 39 ms | 23 · 47 ms |
| sky_storm | 65 · 20 ms | 68 · 17 ms | 29 · 39 ms | 35 · 31 ms | 28 · 39 ms | 22 · 48 ms |
| **Average** | **69** | **62** | **36** | **33** | **27** | **21** |

### M3 Render LOW and MEDIUM

| Scene | M3 LOW | M3 MEDIUM |
|---| ---: | ---: |
| villa_pool | 171 · 7 ms | 108 · 11 ms |
| villa_view | 168 · 8 ms | 114 · 11 ms |
| villa_shade | 161 · 8 ms | 108 · 11 ms |
| village_fields | 162 · 8 ms | 108 · 11 ms |
| village_pond | 175 · 8 ms | 113 · 11 ms |
| village_street | 168 · 8 ms | 114 · 11 ms |
| village_well | 191 · 7 ms | 121 · 10 ms |
| savanna_village | 152 · 8 ms | 100 · 12 ms |
| savanna_hills | 171 · 8 ms | 113 · 11 ms |
| forest | 180 · 7 ms | 110 · 11 ms |
| sky_clouds | 180 · 7 ms | 122 · 10 ms |
| sky_sunset | 193 · 7 ms | 128 · 9 ms |
| sky_sunset_sea | 180 · 7 ms | 119 · 10 ms |
| village_rain | 154 · 7 ms | 97 · 12 ms |
| villa_rain | 145 · 8 ms | 93 · 13 ms |
| forest_rain | 163 · 8 ms | 98 · 12 ms |
| sky_storm | 153 · 9 ms | 104 · 13 ms |
| **Average** | **169** | **110** |

## Running it yourself

[`run_versions.py`](../scripts/benchmark/run_versions.py) flies the tour in one client after the other, [`report_versions.py`](../scripts/benchmark/report_versions.py) makes the tables, the chart and the images. Both explain their input at the top of the file. The game folder needs the world `tour`, Fabric API, Sodium, M3 Render, the helper mod and, for shader packs, Iris.
