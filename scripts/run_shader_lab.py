#!/usr/bin/env python3
"""Start the local Metal shader lab and wait for its scene captures."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import subprocess
import sys
import time
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_INSTANCE = ROOT / "run/lab"
LAUNCHER = ROOT / "scripts" / "launch_client.py"
PRESETS = ("OFF", "LOW", "MEDIUM", "HIGH", "ULTRA")
STAGES = (
    "blocks",
    "flowers",
    "rose_closeup",
    "long_shadow",
    "water_surface",
    "water_fountain",
    "water_steps",
    "water_lake",
    "water_ocean",
    "ocean_glitter",
    "underwater",
    "cobble",
    "relief",
    "puddles",
    "rain_0s",
    "rain_1min",
    "rain_5min",
    "sun_3min",
    "waterfall_a",
    "waterfall_b",
    "waterfall_c",
    "waterfall_d",
    "tallfall_a",
    "tallfall_b",
    "tallfall_c",
    "reef_a",
    "reef_b",
    "reef_c",
    "reef_d",
    "surf_a",
    "surf_b",
    "surf_c",
    "surf_d",
    "surf_e",
    "surf_f",
    "surf_g",
    "surf_h",
    "surf_i",
    "surf_j",
    "surf_k",
    "surf_l",
    "house_out",
    "house_in",
    "edges_a",
    "edges_b",
    "edges_c",
    "mobs",
    "night",
    "rain",
)
WATER_STAGES = (
    "water_surface",
    "water_fountain",
    "water_steps",
    "water_lake",
    "water_ocean",
    "ocean_glitter",
    "underwater",
)
# Short names for --stages. The quartz basin at water_surface classifies as a
# pool; it is the lab's small closed water, so "pond" points there too.
ALIASES = {
    "ocean": ("water_ocean", "ocean_glitter"),
    "ozean": ("water_ocean", "ocean_glitter"),
    "meer": ("water_ocean", "ocean_glitter"),
    "pond": ("water_surface",),
    "teich": ("water_surface",),
    "pool": ("water_surface",),
    "fountain": ("water_fountain",),
    "brunnen": ("water_fountain",),
    "steps": ("water_steps",),
    "stream": ("water_steps",),
    "bach": ("water_steps",),
    "lake": ("water_lake",),
    "see": ("water_lake",),
    "water": WATER_STAGES,
    "wasser": WATER_STAGES,
    "plants": ("flowers", "rose_closeup", "long_shadow"),
    "cobblestone": ("cobble",),
    "stein": ("cobble",),
    "sand": ("relief",),
    "blocks_relief": ("cobble", "relief"),
    "pfuetzen": ("puddles",),
    "wasserfall": ("waterfall_a", "waterfall_b", "waterfall_c", "waterfall_d"),
    "waterfall": ("waterfall_a", "waterfall_b", "waterfall_c", "waterfall_d"),
    "fall": ("tallfall_a", "tallfall_b", "tallfall_c"),
    "reef": ("reef_a", "reef_b", "reef_c", "reef_d"),
    "surf": ("surf_a", "surf_b", "surf_c", "surf_d", "surf_e", "surf_f", "surf_g", "surf_h", "surf_i", "surf_j", "surf_k", "surf_l"),
    "haus": ("house_out", "house_in"),
    "house": ("house_out", "house_in"),
    "kanten": ("edges_a", "edges_b", "edges_c"),
    "edges": ("edges_a", "edges_b", "edges_c"),
    "regen": ("rain_0s", "rain_1min", "rain_5min", "sun_3min"),
    "shadow": ("blocks", "flowers", "rose_closeup", "long_shadow", "mobs"),
}
IMAGE_SETS = ("auto", "all", "final", "water", "shadow", "rain")


def resolve_stages(spec: str) -> list[str]:
    """Stage names for a comma separated list of stages and aliases, in lab order."""
    wanted: set[str] = set()
    for raw in spec.split(","):
        name = raw.strip().lower()
        if not name:
            continue
        if name in ALIASES:
            wanted.update(ALIASES[name])
        elif name in STAGES:
            wanted.add(name)
        else:
            raise SystemExit(
                f"Unknown stage '{name}'. Stages: {', '.join(STAGES)}. "
                f"Aliases: {', '.join(sorted(ALIASES))}."
            )
    return [stage for stage in STAGES if stage in wanted]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--instance", type=Path, default=DEFAULT_INSTANCE)
    parser.add_argument("--version", default="26.4.1", help="Minecraft version, default %(default)s")
    parser.add_argument("--world", default="capture_ground")
    parser.add_argument("--width", default="1280")
    parser.add_argument("--height", default="720")
    parser.add_argument("--timeout", type=int, default=900, help="maximum wait in seconds")
    parser.add_argument(
        "--stages",
        default="",
        help="comma separated stations or aliases, e.g. 'ocean,pond' (default: all)",
    )
    parser.add_argument(
        "--images",
        choices=IMAGE_SETS,
        default="auto",
        help="diagnostic images per station: auto picks water or shadow views by station, "
        "final writes only the final frame, all writes every debug view",
    )
    parser.add_argument(
        "--keep-scene",
        action="store_true",
        help="reuse the plot from the last run instead of rebuilding it (faster)",
    )
    parser.add_argument(
        "--set",
        action="append",
        default=[],
        metavar="KEY=VALUE",
        help="override a shader setting for this run only, e.g. --set oceanHeight=2 (repeatable)",
    )
    parser.add_argument(
        "--scenes",
        type=Path,
        help="file with free stations, one 'name|command;command;...' per line, for tours "
        "through a normal world (replaces --stages; the lab plot is not built)",
    )
    parser.add_argument(
        "--hidden",
        action="store_true",
        help="run the client without a window on screen and without taking the focus",
    )
    parser.add_argument("--list", action="store_true", help="print stations and aliases, then exit")
    parser.add_argument(
        "--attach",
        action="store_true",
        help="use an already open test client instead of launching another one",
    )
    args = parser.parse_args()
    if args.list:
        print("Stations: " + ", ".join(STAGES))
        for alias in sorted(ALIASES):
            print(f"  {alias}: {', '.join(ALIASES[alias])}")
        return 0
    scene_lines = []
    if args.scenes:
        for raw in args.scenes.read_text(encoding="utf-8").splitlines():
            line = raw.strip()
            if line and not line.startswith("#"):
                scene_lines.append(line)
        stages = [line.split("|", 1)[0].strip() for line in scene_lines]
    else:
        stages = resolve_stages(args.stages) if args.stages else list(STAGES)

    run_id = dt.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    debug_dir = args.instance / "m3render-debug"
    output_dir = debug_dir / "shader-lab" / run_id
    debug_dir.mkdir(parents=True, exist_ok=True)
    request = debug_dir / "shader-lab.request"

    running = running_clients(args.instance)
    if not args.attach and running:
        # An already open client polls the same request file. It would take
        # the request with whatever mod build it was started with, and the new
        # client would then wait for a request that no longer exists.
        print(
            "A test client for this instance is already running (PID "
            + ", ".join(running)
            + "). Close it first, or use --attach to test inside it.",
            file=sys.stderr,
        )
        return 3
    if args.attach and not running:
        print("No running test client found for --attach.", file=sys.stderr)
        return 3

    lines = [run_id, "images=" + args.images, "rebuild=" + ("false" if args.keep_scene else "true")]
    if args.stages and not scene_lines:
        lines.append("stages=" + ",".join(stages))
    lines.extend("scene=" + line for line in scene_lines)
    if args.set:
        overrides = {}
        for item in args.set:
            key, sep, value = item.partition("=")
            if not sep:
                raise SystemExit(f"--set needs KEY=VALUE, got '{item}'")
            try:
                overrides[key.strip()] = json.loads(value)
            except json.JSONDecodeError:
                overrides[key.strip()] = value
        # The client falls back to MEDIUM for a name it does not know; a
        # benchmark must not measure that by accident.
        if "preset" in overrides:
            overrides["preset"] = str(overrides["preset"]).upper()
            if overrides["preset"] not in PRESETS:
                raise SystemExit(f"unknown preset '{overrides['preset']}', use one of {', '.join(PRESETS)}")
        lines.append("settings=" + json.dumps(overrides, separators=(",", ":")))
    # Written aside and moved into place: an open client polls for this file
    # every tick and must never see it half written.
    partial = request.with_name("shader-lab.partial")
    partial.write_text("\n".join(lines) + "\n", encoding="utf-8")
    partial.replace(request)

    print(f"Shader Lab run: {run_id}")
    print(f"Output: {output_dir}")
    print(f"Stations: {', '.join(stages)} (images: {args.images})")
    if not args.attach:
        command = [
            sys.executable,
            str(LAUNCHER),
            "--instance",
            str(args.instance),
            "--version",
            args.version,
            "--world",
            args.world,
            "--width",
            args.width,
            "--height",
            args.height,
        ]
        if args.hidden:
            command.append("--hidden")
        subprocess.run(command, check=True)
    else:
        print("Waiting for the open Minecraft test client to consume the request.")

    deadline = time.monotonic() + max(1, args.timeout)
    reported: set[str] = set()
    while time.monotonic() < deadline:
        complete = output_dir / "complete.txt"
        if complete.is_file():
            summary = complete.read_text(encoding="utf-8", errors="replace")
            print(summary, end="" if summary.endswith("\n") else "\n")
            return 0 if "status=complete\n" in summary else 1

        for stage in stages:
            marker = output_dir / f"{stage}_done"
            if marker.is_file() and stage not in reported:
                reported.add(stage)
                print(f"Captured: {stage}")
        if not running_clients(args.instance):
            print(f"The client is gone. Log: {args.instance / 'm3render-live-test.log'}", file=sys.stderr)
            return 4
        time.sleep(1)

    print(f"Timed out after {args.timeout}s. Partial captures, if any, are in {output_dir}", file=sys.stderr)
    print(f"Minecraft log: {args.instance / 'm3render-live-test.log'}", file=sys.stderr)
    return 2


def running_clients(instance: Path) -> list[str]:
    """PIDs of Minecraft clients whose game directory is this instance."""
    try:
        listing = subprocess.run(
            ["ps", "-axo", "pid=,command="], capture_output=True, text=True, check=True
        ).stdout
    except (OSError, subprocess.CalledProcessError):
        return []
    marker = f"--gameDir {instance.resolve()}"
    pids = []
    for line in listing.splitlines():
        pid, _, command = line.strip().partition(" ")
        if marker in command and "net.fabricmc" in command:
            pids.append(pid)
    return pids


if __name__ == "__main__":
    raise SystemExit(main())
