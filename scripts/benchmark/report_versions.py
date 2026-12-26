#!/usr/bin/env python3
"""Turn the results of run_versions.py into Markdown tables and a chart.

    ./.venv/bin/python scripts/benchmark/report_versions.py runs.jsonl --chart docs/images/fps_chart_vulkan.png
"""

from __future__ import annotations

import argparse
import json
import re
from collections import defaultdict
from pathlib import Path
from statistics import mean

HERE = Path(__file__).resolve().parent
PRESETS = ("LOW", "MEDIUM", "HIGH", "ULTRA", "OFF")
MAIN = "26.4.1"
TIERS = (
    ("High settings", {
        "HIGH": "M3 Render HIGH", "BSL": "BSL HIGH", "ComplementaryReimagined": "Complementary Reimagined HIGH",
        "ComplementaryUnbound": "Complementary Unbound HIGH", "Photon": "Photon HIGH", "Bliss": "Bliss (default)",
        "Solas": "Solas HIGH"}),
    ("Ultra settings", {
        "ULTRA": "M3 Render ULTRA", "BSL ULTRA": "BSL ULTRA", "Photon ultra": "Photon ULTRA",
        "Bliss GI": "Bliss with GI", "Solas ULTRA": "Solas ULTRA",
        "ComplementaryUnbound ULTRA": "Complementary Unbound ULTRA"}),
)
KEYS = ("fpsAvg", "frameP50Ms", "frameP99Ms", "fpsLow1", "gpuAvgMs")


def scene_values(folder: Path, scene: str, preset: str, pack: str | None) -> dict[str, float]:
    text = (folder / f"{scene}_info.txt").read_text(encoding="utf-8")
    if preset != "OFF":
        assert f"profile={preset}\n" in text, f"{folder.name}/{scene} did not run as {preset}"
        assert "metalError=\n" in text, f"{folder.name}/{scene} has a Metal error"
    if pack:
        assert "renderer=iris\n" in text, f"{folder.name}/{scene} ran without the shader pack"
    found = {key: re.search(rf"\b{key}=([\d.]+)", text) for key in KEYS}
    return {key: float(match.group(1)) for key, match in found.items() if match}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("runs", type=Path)
    parser.add_argument("--chart", type=Path)
    parser.add_argument("--grids", type=Path, help="folder for the comparison images")
    parser.add_argument("--grid-scenes", default="village_street,sky_sunset_sea,villa_rain")
    args = parser.parse_args()
    scenes = [line.split("|", 1)[0] for line in (HERE / "tour.txt").read_text(encoding="utf-8").splitlines()
              if line.strip() and not line.startswith("#")]
    rows = [json.loads(line) for line in args.runs.read_text(encoding="utf-8").splitlines() if line.strip()]
    groups: dict[tuple[str, str], list[dict]] = defaultdict(list)
    for row in rows:
        row["scenes"] = {s: scene_values(Path(row["folder"]), s, row["preset"], row.get("pack")) for s in scenes}
        row["fps"] = mean(v["fpsAvg"] for v in row["scenes"].values())
        groups[row["version"], (row.get("pack") or row["preset"]).removesuffix(".zip")].append(row)
    names = list(PRESETS) + sorted({name for _, name in groups} - set(PRESETS))
    versions = list(dict.fromkeys(row["version"] for row in rows))

    def scene_mean(key: tuple[str, str], scene: str, value: str) -> float:
        return mean(row["scenes"][scene][value] for row in groups[key])

    print("| Version | Renderer | Avg fps | per run | slowest scene | P99 ms (range) | 1% low | GPU ms | CPU cores | cleaner |")
    print("|---|---|---:|---|---:|---:|---:|---:|---:|---:|")
    summary = {}
    for version in versions:
        for preset in names:
            key = (version, preset)
            if key not in groups:
                continue
            fps = {s: scene_mean(key, s, "fpsAvg") for s in scenes}
            p99 = [scene_mean(key, s, "frameP99Ms") for s in scenes]
            low = mean(scene_mean(key, s, "fpsLow1") for s in scenes)
            gpu = mean(scene_mean(key, s, "gpuAvgMs") for s in scenes) if preset in PRESETS[:4] else float("nan")
            summary[key] = (mean(fps.values()), min(fps.values()))
            print(f"| {version} | {preset} | {mean(fps.values()):.1f} | "
                  f"{' / '.join(format(r['fps'], '.1f') for r in groups[key])} | {min(fps.values()):.0f} | "
                  f"{mean(p99):.1f} ({min(p99):.0f}–{max(p99):.0f}) | {low:.0f} | {gpu:.1f} | "
                  f"{mean(r['gameCores'] for r in groups[key]):.2f} | "
                  f"{mean(r['cleanerCores'] for r in groups[key]):.1f} |")

    keys = [(v, p) for v in versions for p in names if (v, p) in groups]
    print("\n| Scene | " + " | ".join(f"{v} {p}" for v, p in keys) + " |\n|---|" + "---:|" * len(keys))
    for scene in scenes:
        print(f"| {scene} | " + " | ".join(
            f"{scene_mean(k, scene, 'fpsAvg'):.0f} · {scene_mean(k, scene, 'frameP99Ms'):.0f} ms" for k in keys) + " |")
    print("| **Average** | " + " | ".join(f"**{summary[k][0]:.0f}**" for k in keys) + " |")
    if args.chart:
        draw_chart(args.chart, summary, len(scenes))
    if args.grids:
        for scene in args.grid_scenes.split(","):
            draw_grid(args.grids / f"compare_vulkan_{scene}.jpg", groups, scene)
    return 0


def draw_chart(path: Path, summary: dict, count: int) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    tiers = [(title, sorted(((label, key in PRESETS, *summary[MAIN, key]) for key, label in tier.items()
                             if (MAIN, key) in summary), key=lambda bar: -bar[2])) for title, tier in TIERS]
    plt.rcParams["font.family"] = ["Helvetica Neue", "Arial", "sans-serif"]
    figure, panels = plt.subplots(len(tiers), 1, figsize=(10, 7.6), dpi=160, sharex=True,
                                  gridspec_kw={"height_ratios": [len(bars) for _, bars in tiers]})
    top = max(bar[2] for _, bars in tiers for bar in bars)
    for axes, (title, bars) in zip(panels, tiers):
        for place, (name, ours, avg, slowest) in enumerate(bars):
            axes.barh(place, avg, 0.62, color="#257de0" if ours else "#9c9c9c", zorder=2)
            axes.text(avg + top * 0.012, place, f"{avg:.0f}", va="center", fontsize=12, weight="bold", color="#191919")
            axes.text(avg + top * 0.055, place, f"slowest scene {slowest:.0f}", va="center", fontsize=9.5, color="#5c5c5c")
        axes.set_yticks(range(len(bars)), [bar[0] for bar in bars], fontsize=11.5, color="#191919")
        for tick, bar in zip(axes.get_yticklabels(), bars):
            tick.set_fontweight("bold" if bar[1] else "normal")
        axes.invert_yaxis()
        axes.set_xlim(0, top * 1.2)
        axes.xaxis.grid(True, color="#e8e8e8", linewidth=0.8, zorder=0)
        axes.tick_params(length=0)
        axes.tick_params(axis="x", colors="#5c5c5c")
        for side in axes.spines.values():
            side.set_visible(False)
        axes.set_title(title, loc="left", fontsize=12, weight="bold", color="#191919")
    panels[-1].set_xlabel(f"Average fps over {count} scenes, higher is better", fontsize=10.5, color="#5c5c5c")
    figure.suptitle("M3 Render against shader packs on Vulkan", x=0.02, ha="left", fontsize=16, weight="bold", color="#191919")
    figure.text(0.02, 0.925, f"Minecraft {MAIN}, MacBook Pro M3 Pro, 2560×1440, render distance 12",
                fontsize=10.5, color="#5c5c5c")
    figure.tight_layout(rect=(0, 0, 1, 0.93))
    figure.savefig(path, facecolor="white")


def draw_grid(path: Path, groups: dict, scene: str) -> None:
    """All renderers of the last tier in one scene, two per row, each with its fps there."""
    from PIL import Image, ImageDraw, ImageFont

    tier = {key: label for key, label in TIERS[-1][1].items() if (MAIN, key) in groups}
    width, height = 800, 450
    sheet = Image.new("RGB", (width * 2, height * ((len(tier) + 1) // 2)), "black")
    draw = ImageDraw.Draw(sheet, "RGBA")
    font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 26)
    for index, (key, label) in enumerate(tier.items()):
        rows = groups[MAIN, key]
        fps = mean(row["scenes"][scene]["fpsAvg"] for row in rows)
        x, y = index % 2 * width, index // 2 * height
        frame = Image.open(Path(rows[-1]["folder"]) / f"{scene}_20_final.png").convert("RGB")
        sheet.paste(frame.resize((width, height), Image.LANCZOS), (x, y))
        text = f"{label}  ·  {fps:.0f} fps"
        draw.rounded_rectangle((x + 10, y + 10, x + 30 + draw.textlength(text, font=font), y + 48), 6, fill=(0, 0, 0, 170))
        draw.text((x + 20, y + 15), text, font=font, fill="white")
    sheet.save(path, quality=86, optimize=True, progressive=True)


if __name__ == "__main__":
    raise SystemExit(main())
