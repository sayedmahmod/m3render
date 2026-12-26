# Benchmark: M3 Render vs. Complementary Reimagined

Measured on 26 December 2026. Both the numbers and the comparison images come from the same run. [Back to the README](../README.md)

## Setup

- MacBook Pro with M3 Pro, macOS, Minecraft 1.21.4 with Fabric Loader 0.16.14, Fabric API and Sodium.
- Rendered at 2560×1440. The test client runs without a window on the screen (`--hidden`). In September it was a 1280×720 Retina window; Complementary reached the same 55 fps in both setups. FOV 70, render distance 12 chunks, VSync off, no fps limit.
- A normal generated world (seed `hyperreal-2026`), not a test plot. Every shot is taken at eye level.
- For the pool and shadow scenes, the tour builds a modern villa with a pool on a hillside above a lake. The build uses plain `/fill` commands (see [`scripts/benchmark/tour.txt`](../scripts/benchmark/tour.txt)).
- The time is set with `time set day`, except for the sunset scenes. Rain runs for 60 seconds before the first rain shot, so the puddles have time to fill.
- All runs use the generational ZGC (`-XX:+UseZGC -XX:+ZGenerational`).
- In each scene the game settles first. The fps value is then the average over the last 2 seconds, and the frame time is the 99th percentile over the same 2 seconds.
- Complementary Reimagined r5.8.1 runs through Iris 1.8.8 with its default profile. M3 Render uses its built-in presets with the `Natural` look (including the new volumetric clouds, rebuilt ocean/surf, and depth of field on HIGH and ULTRA), and Iris shaders are off for those runs.
- Note on system load: during the 26 December run, macOS's `CacheDelete` (`deleted`) daemon was continuously using 1.6–3.9 CPU cores in the background. That lowered the CPU-bound presets most (Vanilla+Sodium and M3 LOW). All six renderers ran back-to-back under the same conditions.

## Results

![Average fps](images/fps_chart_2026-12.png)

Each cell shows the average fps and the 99th percentile frame time in that scene.

| Scene | Vanilla (Sodium) | Complementary r5.8.1 | M3 LOW | M3 MEDIUM | M3 HIGH | M3 ULTRA |
|---|---:|---:|---:|---:|---:|---:|
| villa_pool | 285 · 11 ms | 48 · 32 ms | 123 · 9 ms | 87 · 12 ms | 59 · 18 ms | 56 · 19 ms |
| villa_view | 256 · 13 ms | 46 · 35 ms | 121 · 9 ms | 89 · 12 ms | 62 · 17 ms | 58 · 20 ms |
| villa_shade | 272 · 13 ms | 47 · 33 ms | 117 · 10 ms | 84 · 13 ms | 57 · 18 ms | 58 · 18 ms |
| village_fields | 310 · 6 ms | 50 · 33 ms | 113 · 10 ms | 87 · 12 ms | 57 · 18 ms | 57 · 19 ms |
| village_pond | 357 · 5 ms | 54 · 29 ms | 123 · 9 ms | 91 · 12 ms | 59 · 18 ms | 61 · 17 ms |
| village_street | 348 · 5 ms | 54 · 30 ms | 122 · 9 ms | 94 · 11 ms | 64 · 16 ms | 64 · 16 ms |
| village_well | 359 · 5 ms | 58 · 27 ms | 131 · 9 ms | 100 · 11 ms | 68 · 15 ms | 69 · 15 ms |
| savanna_village | 308 · 7 ms | 53 · 32 ms | 96 · 19 ms | 86 · 12 ms | 60 · 17 ms | 57 · 18 ms |
| savanna_hills | 314 · 6 ms | 54 · 29 ms | 111 · 15 ms | 94 · 11 ms | 65 · 16 ms | 62 · 17 ms |
| forest | 307 · 6 ms | 54 · 29 ms | 123 · 10 ms | 94 · 11 ms | 66 · 16 ms | 60 · 18 ms |
| sky_clouds | 324 · 5 ms | 57 · 28 ms | 117 · 11 ms | 98 · 11 ms | 72 · 14 ms | 67 · 16 ms |
| sky_sunset | 349 · 5 ms | 57 · 26 ms | 116 · 13 ms | 104 · 14 ms | 75 · 14 ms | 68 · 16 ms |
| sky_sunset_sea | 356 · 5 ms | 53 · 28 ms | 117 · 12 ms | 99 · 11 ms | 72 · 15 ms | 65 · 16 ms |
| village_rain | 318 · 6 ms | 54 · 29 ms | 118 · 9 ms | 82 · 13 ms | 56 · 19 ms | 55 · 19 ms |
| villa_rain | 316 · 6 ms | 45 · 34 ms | 116 · 9 ms | 80 · 13 ms | 51 · 21 ms | 52 · 20 ms |
| forest_rain | 266 · 8 ms | 53 · 30 ms | 123 · 9 ms | 85 · 13 ms | 58 · 18 ms | 55 · 19 ms |
| sky_storm | 306 · 6 ms | 56 · 27 ms | 109 · 11 ms | 91 · 11 ms | 60 · 18 ms | 57 · 21 ms |
| **Average** | **315** | **53** | **117** | **91** | **62** | **60** |

- Every M3 preset is faster than Complementary in every scene.
- The slowest M3 HIGH frames (99th percentile) take 14–21 ms, against 26–35 ms with Complementary.
- In the 26 December run, the natural surf cycle happened to be active during part of the tour (`LOW` 11/17 scenes, `MEDIUM` 3/17, `HIGH` 11/17, `ULTRA` 1/17). That is why `ULTRA` matched or slightly beat `HIGH` on `village_street` and `village_well`.

### Change over time

| | Vanilla (Sodium) | Complementary r5.8.1 | M3 LOW | M3 MEDIUM | M3 HIGH | M3 ULTRA |
|---|---:|---:|---:|---:|---:|---:|
| Average fps, 25 September | 424 | 55 | 83 | 56 | 42 | 37 |
| Average fps, 25 December (no DoF, idle CPU) | 504 | 55 | 154 | 103 | 77 | 72 |
| Average fps, 26 December (DoF on, `deleted` busy) | 315 | 53 | 117 | 91 | 62 | 60 |
| 99th percentile, 25 September | 4–6 ms | 24–38 ms | 16–25 ms | 21–78 ms | 78–109 ms | 84–119 ms |
| 99th percentile, 25 December | 4–6 ms | 26–34 ms | 8–10 ms | 11–14 ms | 13–19 ms | 14–20 ms |
| 99th percentile, 26 December | 5–13 ms | 26–35 ms | 9–19 ms | 11–14 ms | 14–21 ms | 15–21 ms |

The frame-time spikes from MEDIUM up are gone. Compared to 25 December, 26 December adds the new volumetric clouds, rebuilt ocean/surf, depth of field on HIGH and ULTRA (about 1.7 ms GPU), branched lightning, volumetric explosions and lamp glow, while running alongside macOS's busy `CacheDelete` daemon.

## All scenes

The images and the fps in their labels are from the 26 December 2026 run. Each image shows Complementary Reimagined (top left), M3 LOW (top right), M3 HIGH (bottom left) and M3 ULTRA (bottom right).

### `villa_pool`
![villa_pool](images/compare_villa_pool.jpg)

### `villa_view`
![villa_view](images/compare_villa_view.jpg)

### `villa_shade`
![villa_shade](images/compare_villa_shade.jpg)

### `village_fields`
![village_fields](images/compare_village_fields.jpg)

### `village_pond`
![village_pond](images/compare_village_pond.jpg)

### `village_street`
![village_street](images/compare_village_street.jpg)

### `village_well`
![village_well](images/compare_village_well.jpg)

### `savanna_village`
![savanna_village](images/compare_savanna_village.jpg)

### `savanna_hills`
![savanna_hills](images/compare_savanna_hills.jpg)

### `forest`
![forest](images/compare_forest.jpg)

### `sky_clouds`
![sky_clouds](images/compare_sky_clouds.jpg)

### `sky_sunset`
![sky_sunset](images/compare_sky_sunset.jpg)

### `sky_sunset_sea`
![sky_sunset_sea](images/compare_sky_sunset_sea.jpg)

### `village_rain`
![village_rain](images/compare_village_rain.jpg)

### `villa_rain`
![villa_rain](images/compare_villa_rain.jpg)

### `forest_rain`
![forest_rain](images/compare_forest_rain.jpg)

### `sky_storm`
![sky_storm](images/compare_sky_storm.jpg)

## Running the benchmark yourself

You need `lab-instance/` with the world `tour` and the mods (Fabric API, Sodium, Iris, M3 Render). For the Iris run, you also need `ComplementaryReimagined_r5.8.1.zip` in `lab-instance/shaderpacks/`. The runner closes only the client it started, and it closes it with SIGTERM.

```sh
./gradlew build
cp build/libs/m3render-1.0.0.jar lab-instance/mods/m3render.jar
scripts/benchmark/run_benchmark.sh                 # about 25 minutes, writes scripts/benchmark/runs.txt
./.venv/bin/python scripts/benchmark/make_images.py --no-hero --chart fps_chart_2026-12.png  # writes docs/images/ and prints the table
```
