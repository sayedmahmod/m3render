#!/usr/bin/env python3
"""Build the README comparison images and the fps chart from benchmark runs.

Reads the shader-lab run folders listed in runs.txt (one 'Label|run-id' per
line) and writes to docs/images/:

* compare_<scene>.jpg: 2x2 grid of Complementary, M3 LOW, M3 HIGH, M3 ULTRA,
  each labelled with its fps in that scene.
* hero.jpg: one M3 ULTRA frame, full width.
* fps_chart.png: average fps over all scenes per renderer.

It also prints the per-scene result table as Markdown.

    ./.venv/bin/python scripts/benchmark/make_images.py
"""

from __future__ import annotations

import argparse
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
GRID = ["Complementary r5.8.1", "M3 LOW", "M3 HIGH", "M3 ULTRA"]
PANEL = (800, 450)


def load_font(size: int) -> ImageFont.ImageFont:
    for path in ("/System/Library/Fonts/SFNS.ttf", "/System/Library/Fonts/Helvetica.ttc"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default()


def read_runs(path: Path) -> list[tuple[str, str]]:
    runs = []
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if line and not line.startswith("#"):
            label, run_id = line.split("|", 1)
            runs.append((label.strip(), run_id.strip()))
    return runs


def read_scenes(path: Path) -> list[str]:
    return [line.split("|", 1)[0].strip()
            for line in path.read_text(encoding="utf-8").splitlines()
            if line.strip() and not line.startswith("#")]


def stats(run_dir: Path, scene: str) -> tuple[float, float]:
    text = (run_dir / f"{scene}_info.txt").read_text(encoding="utf-8")
    fps = float(re.search(r"fpsAvg=([\d.]+)", text).group(1))
    p99 = float(re.search(r"frameP99Ms=([\d.]+)", text).group(1))
    return fps, p99


def label(draw: ImageDraw.ImageDraw, x: int, y: int, text: str, font) -> None:
    box = draw.textbbox((0, 0), text, font=font)
    draw.rounded_rectangle((x + 10, y + 10, x + 30 + box[2], y + 22 + box[3]), 6, fill=(0, 0, 0, 170))
    draw.text((x + 20, y + 13), text, font=font, fill="white")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--lab", type=Path, default=ROOT / "lab-instance/m3render-debug/shader-lab")
    parser.add_argument("--runs", type=Path, default=HERE / "runs.txt")
    parser.add_argument("--scenes", type=Path, default=HERE / "tour.txt")
    parser.add_argument("--out", type=Path, default=ROOT / "docs/images")
    parser.add_argument("--chart", default="fps_chart.png", help="chart filename written inside --out")
    parser.add_argument("--no-hero", action="store_true", help="keep the existing hero.jpg")
    parser.add_argument("--hero", default="village_street", help="scene used for hero.jpg (M3 ULTRA)")
    args = parser.parse_args()

    runs = dict(read_runs(args.runs))
    scenes = read_scenes(args.scenes)
    data = {name: {s: stats(args.lab / run, s) for s in scenes} for name, run in runs.items()}
    args.out.mkdir(parents=True, exist_ok=True)
    font = load_font(26)

    for scene in scenes:
        sheet = Image.new("RGB", (PANEL[0] * 2, PANEL[1] * 2), "black")
        draw = ImageDraw.Draw(sheet, "RGBA")
        for i, name in enumerate(GRID):
            img = Image.open(args.lab / runs[name] / f"{scene}_20_final.png").convert("RGB")
            x, y = (i % 2) * PANEL[0], (i // 2) * PANEL[1]
            sheet.paste(img.resize(PANEL, Image.LANCZOS), (x, y))
            label(draw, x, y, f"{name.replace(' r5.8.1', '')}  ·  {data[name][scene][0]:.0f} fps", font)
        sheet.save(args.out / f"compare_{scene}.jpg", quality=86, optimize=True, progressive=True)

    if not args.no_hero:
        hero = Image.open(args.lab / runs["M3 ULTRA"] / f"{args.hero}_20_final.png").convert("RGB")
        hero.resize((1600, 900), Image.LANCZOS).save(args.out / "hero.jpg", quality=88, optimize=True, progressive=True)

    # Horizontal bars: average fps, whisker at the slowest scene.
    rows = [(n, sum(v[0] for v in d.values()) / len(d), min(v[0] for v in d.values())) for n, d in data.items()]
    width, row_h, left = 1500, 64, 320
    chart = Image.new("RGB", (width, 120 + row_h * len(rows)), "white")
    draw = ImageDraw.Draw(chart)
    draw.text((30, 24), f"Average fps over {len(scenes)} scenes  (M3 Pro, 2560x1440, higher is better)",
              font=load_font(30), fill="black")
    small = load_font(24)
    top = max(r[1] for r in rows)
    scale = (width - left - 320) / top
    for i, (name, avg, low) in enumerate(rows):
        y = 90 + i * row_h
        color = (120, 120, 120) if name.startswith("Vanilla") else (214, 128, 40) if name.startswith("Compl") else (46, 112, 204)
        draw.text((30, y + 12), name, font=small, fill="black")
        draw.rectangle((left, y + 8, left + avg * scale, y + row_h - 14), fill=color)
        draw.line((left + low * scale, y + 4, left + low * scale, y + row_h - 10), fill="black", width=3)
        draw.text((left + avg * scale + 14, y + 12), f"{avg:.0f}   (slowest scene {low:.0f})", font=small, fill="black")
    chart.save(args.out / args.chart, optimize=True)

    print("| Scene | " + " | ".join(runs) + " |")
    print("|---|" + "---:|" * len(runs))
    for scene in scenes:
        print(f"| {scene} | " + " | ".join(f"{data[n][scene][0]:.0f} fps / {data[n][scene][1]:.0f} ms" for n in runs) + " |")
    print("| **Average** | " + " | ".join(f"**{sum(v[0] for v in data[n].values()) / len(scenes):.0f} fps**" for n in runs) + " |")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
