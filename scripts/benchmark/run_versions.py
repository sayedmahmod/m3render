#!/usr/bin/env python3
"""Run the benchmark tour in several Minecraft versions, one client at a time.

Reads a plan with one client start per line:

    <version> | <checkout> | <instance> | <preset>,<preset>,...
    <version> | <checkout> | <instance> | pack=<file in shaderpacks/> [| <label> | <profile> | KEY=VALUE KEY=VALUE ...]

`checkout` is the source tree whose scripts/run_shader_lab.py starts the client
(branch mc26 for 26.x, main for 1.21.4), `instance` its game folder with the
world `tour`. After a throwaway warm-up, every preset flies the whole tour once.
A `pack=` line runs that shader pack through Iris with M3 Render switched off,
with the settings it ships with or with the given options. `profile` is the name
Iris must then report in its log. The instance needs Iris for it.
Repeat a line to measure again: that shows how much the numbers drift.

The surf is off in all runs. Its sets come and go at random and would hit some
runs more than others. Appends one JSON object per finished run to --out.
"""

from __future__ import annotations

import argparse
import json
import re
import signal
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
SIZE = ("2560", "1440")


def ps(*args: str) -> str:
    return subprocess.run(["ps", *args], capture_output=True, text=True).stdout


def client_pids(instance: Path) -> list[int]:
    marker = f"--gameDir {instance.resolve()} "
    return [int(line.split(None, 1)[0]) for line in ps("-axo", "pid=,command=").splitlines()
            if marker in line + " " and "net.fabricmc" in line]


def close(instance: Path) -> None:
    """SIGTERM only, so the world is saved and its lock released."""
    for pid in client_pids(instance):
        subprocess.run(["kill", f"-{signal.SIGTERM.value}", str(pid)])
    for _ in range(120):
        if not client_pids(instance):
            return
        time.sleep(0.5)
    raise SystemExit(f"client in {instance} does not close")


def cpu_seconds(pid: int | None) -> float:
    text = ps("-o", "time=", "-p", str(pid)).strip() if pid else ""
    total = 0.0
    for part in text.split(":"):
        total = total * 60 + float(part or 0)
    return total


def cleaner_pid() -> int | None:
    """macOS's cache cleaner: when it is busy it takes CPU time from the game."""
    for line in ps("-axo", "pid=,comm=").splitlines():
        if line.endswith("/CacheDelete.framework/deleted"):
            return int(line.split()[0])
    return None


def set_size(instance: Path, width: str, height: str) -> tuple[str, str]:
    path = instance / "options.txt"
    text = path.read_text(encoding="utf-8")
    old = tuple(re.search(rf"^{key}:(.*)$", text, re.M).group(1) for key in ("overrideWidth", "overrideHeight"))
    text = re.sub(r"^overrideWidth:.*$", f"overrideWidth:{width}", text, flags=re.M)
    text = re.sub(r"^overrideHeight:.*$", f"overrideHeight:{height}", text, flags=re.M)
    path.write_text(text, encoding="utf-8")
    return old


def choose_pack(instance: Path, pack: str, options: str) -> None:
    if not (instance / "shaderpacks" / pack).is_file():
        raise SystemExit(f"no such shader pack: {pack}")
    # Iris keeps the changed options of a pack next to it.
    (instance / "shaderpacks" / f"{pack}.txt").write_text("\n".join(options.split()) + "\n", encoding="utf-8")
    (instance / "config" / "iris.properties").write_text(
        f"enableShaders=true\nshaderPack={pack}\ndisableUpdateMessage=true\n", encoding="utf-8")


def check_pack(instance: Path, pack: str, profile: str) -> None:
    """Iris drops back to the plain game when a pack does not compile, and still says it is on."""
    log = (instance / "logs" / "latest.log").read_text(encoding="utf-8", errors="replace")
    if "disabling shaders" in log or f"Using shaderpack: {pack}" not in log:
        raise SystemExit(f"{pack} does not run, see {instance / 'logs' / 'latest.log'}")
    if profile and f"Profile:{profile} " not in log:
        raise SystemExit(f"{pack} did not run with the profile {profile}")


def lab(checkout: Path, instance: Path, version: str, scenes: str, extra: list[str], attach: bool) -> str:
    command = [sys.executable, "scripts/run_shader_lab.py", "--instance", str(instance), "--hidden",
               "--width", SIZE[0], "--height", SIZE[1], "--scenes", str(HERE / scenes),
               "--images", "final", "--timeout", "600"]
    command += ["--attach"] if attach else ["--world", "tour"]
    if not version.startswith("1."):
        command += ["--version", version]
    for item in extra:
        command += ["--set", item]
    result = subprocess.run(command, cwd=checkout, capture_output=True, text=True)
    run = re.search(r"^Shader Lab run: (\S+)", result.stdout, re.M)
    if result.returncode or not run:
        raise SystemExit(f"{version} {extra}: exit {result.returncode}\n{(result.stdout + result.stderr)[-1500:]}")
    return run.group(1)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("plan", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--scenes", default="tour.txt", help="warmup.txt makes a quick check")
    args = parser.parse_args()
    for raw in args.plan.read_text(encoding="utf-8").splitlines():
        if not raw.strip() or raw.startswith("#"):
            continue
        version, checkout, instance, presets, *more = (part.strip() for part in raw.split("|"))
        label, profile, options = more or ("", "", "")
        checkout, instance = Path(checkout), Path(instance)
        close(instance)
        pack = presets.removeprefix("pack=") if presets.startswith("pack=") else None
        if pack:
            choose_pack(instance, pack, options)
            presets = "OFF"
        size = set_size(instance, *SIZE)
        try:
            lab(checkout, instance, version, "warmup.txt", [], attach=False)
            if pack:
                check_pack(instance, pack, profile)
            for preset in presets.split(","):
                game, cleaner = client_pids(instance)[0], cleaner_pid()
                begin, cpu, other = time.monotonic(), cpu_seconds(game), cpu_seconds(cleaner)
                run = lab(checkout, instance, version, args.scenes,
                          [f"preset={preset}", "gradeLook=Natural", "surf=false"], attach=True)
                wall = time.monotonic() - begin
                if pack:
                    check_pack(instance, pack, profile)
                row = {
                    "version": version, "preset": preset, "pack": label or pack, "run": run,
                    "folder": str(instance / "m3render-debug/shader-lab" / run),
                    "seconds": round(wall),
                    "gameCores": round((cpu_seconds(game) - cpu) / wall, 2),
                    "cleanerCores": round((cpu_seconds(cleaner) - other) / wall, 2),
                    "memoryMb": int(ps("-o", "rss=", "-p", str(game)).strip() or 0) // 1024,
                }
                with args.out.open("a", encoding="utf-8") as out:
                    out.write(json.dumps(row) + "\n")
                print(json.dumps(row), flush=True)
        except SystemExit as error:
            print(f"skipped: {error}", flush=True)
        finally:
            close(instance)
            set_size(instance, *size)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
