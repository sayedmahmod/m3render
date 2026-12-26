# Benchmark: M3 Render vs. Complementary Reimagined

Measured on 25 December 2026. The images are from 25 September 2026. [Back to the README](../README.md)

## Setup

- MacBook Pro with M3 Pro, macOS, Minecraft 1.21.4 with Fabric Loader 0.16.14, Fabric API and Sodium.
- Rendered at 2560×1440. The test client runs without a window on the screen (`--hidden`). In September it was a 1280×720 Retina window; Complementary reached the same 55 fps in both setups. FOV 70, render distance 12 chunks, VSync off, no fps limit.
- A normal generated world (seed `hyperreal-2026`), not a test plot. Every shot is taken at eye level.
- For the pool and shadow scenes, the tour builds a modern villa with a pool on a hillside above a lake. The build uses plain `/fill` commands (see [`scripts/benchmark/tour.txt`](../scripts/benchmark/tour.txt)).
- The time is set with `time set day`, except for the sunset scenes. Rain runs for 60 seconds before the first rain shot, so the puddles have time to fill.
- All runs use the generational ZGC (`-XX:+UseZGC -XX:+ZGenerational`).
- In each scene the game settles first. The fps value is then the average over the last 2 seconds, and the frame time is the 99th percentile over the same 2 seconds.
- Complementary Reimagined r5.8.1 runs through Iris 1.8.8 with its default profile. M3 Render uses its built-in presets, and Iris shaders are off for those runs.

## Results

![Average fps](images/fps_chart_2026-12.png)

Each cell shows the average fps and the 99th percentile frame time in that scene.

| Scene | Vanilla (Sodium) | Complementary r5.8.1 | M3 LOW | M3 MEDIUM | M3 HIGH | M3 ULTRA |
|---|---:|---:|---:|---:|---:|---:|
| villa_pool | 531 · 5 ms | 50 · 32 ms | 159 · 9 ms | 103 · 12 ms | 71 · 17 ms | 66 · 17 ms |
| villa_view | 483 · 5 ms | 49 · 33 ms | 156 · 9 ms | 110 · 12 ms | 75 · 19 ms | 71 · 17 ms |
| villa_shade | 506 · 6 ms | 49 · 34 ms | 149 · 9 ms | 104 · 12 ms | 69 · 19 ms | 66 · 18 ms |
| village_fields | 470 · 5 ms | 54 · 32 ms | 142 · 10 ms | 98 · 12 ms | 69 · 17 ms | 66 · 18 ms |
| village_pond | 537 · 5 ms | 57 · 29 ms | 156 · 9 ms | 103 · 12 ms | 76 · 15 ms | 69 · 17 ms |
| village_street | 537 · 5 ms | 59 · 29 ms | 153 · 9 ms | 107 · 11 ms | 83 · 15 ms | 74 · 16 ms |
| village_well | 555 · 5 ms | 61 · 29 ms | 173 · 8 ms | 113 · 11 ms | 86 · 14 ms | 79 · 15 ms |
| savanna_village | 489 · 5 ms | 56 · 30 ms | 146 · 9 ms | 96 · 13 ms | 71 · 17 ms | 65 · 18 ms |
| savanna_hills | 539 · 4 ms | 56 · 30 ms | 156 · 9 ms | 106 · 12 ms | 78 · 15 ms | 73 · 16 ms |
| forest | 487 · 5 ms | 57 · 30 ms | 165 · 8 ms | 104 · 12 ms | 78 · 15 ms | 71 · 17 ms |
| sky_clouds | 531 · 5 ms | 60 · 26 ms | 159 · 9 ms | 108 · 11 ms | 89 · 13 ms | 84 · 14 ms |
| sky_sunset | 535 · 5 ms | 59 · 27 ms | 182 · 8 ms | 116 · 11 ms | 94 · 13 ms | 86 · 14 ms |
| sky_sunset_sea | 551 · 5 ms | 55 · 30 ms | 170 · 9 ms | 106 · 12 ms | 90 · 14 ms | 83 · 14 ms |
| village_rain | 458 · 5 ms | 56 · 30 ms | 131 · 10 ms | 92 · 13 ms | 69 · 17 ms | 66 · 18 ms |
| villa_rain | 493 · 5 ms | 49 · 34 ms | 132 · 10 ms | 88 · 14 ms | 63 · 18 ms | 59 · 20 ms |
| forest_rain | 436 · 5 ms | 55 · 32 ms | 141 · 9 ms | 93 · 13 ms | 68 · 18 ms | 63 · 19 ms |
| sky_storm | 436 · 6 ms | 59 · 28 ms | 141 · 10 ms | 101 · 12 ms | 79 · 16 ms | 75 · 15 ms |
| **Average** | **504** | **55** | **154** | **103** | **77** | **72** |

- Every M3 preset is faster than Complementary in every scene.
- The slowest M3 HIGH frames (99th percentile) take 13–19 ms, against 26–34 ms with Complementary.
- The table was measured before the sea and the surf were rebuilt later the same day. Afterwards `sky_sunset_sea` runs at 163 / 110 / 85 / 78 fps (LOW / MEDIUM / HIGH / ULTRA, no surf set on its way in). The scenes on land measured again on HIGH stay within a few percent of the table. While a surf set runs in, the same view drops to 78 fps on HIGH.

### Change since September

| | Vanilla (Sodium) | Complementary r5.8.1 | M3 LOW | M3 MEDIUM | M3 HIGH | M3 ULTRA |
|---|---:|---:|---:|---:|---:|---:|
| Average fps, 25 September | 424 | 55 | 83 | 56 | 42 | 37 |
| Average fps, 25 December | 504 | 55 | 154 | 103 | 77 | 72 |
| 99th percentile, 25 September | 4–6 ms | 24–38 ms | 16–25 ms | 21–78 ms | 78–109 ms | 84–119 ms |
| 99th percentile, 25 December | 4–6 ms | 26–34 ms | 8–10 ms | 11–14 ms | 13–19 ms | 14–20 ms |

The frame-time spikes from MEDIUM up are gone.

## All scenes

The images and the fps in their labels are from September 2026. Each image shows Complementary Reimagined (top left), M3 LOW (top right), M3 HIGH (bottom left) and M3 ULTRA (bottom right).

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
./.venv/bin/python scripts/benchmark/make_images.py  # writes docs/images/ and prints the table
```
