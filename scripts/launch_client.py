#!/usr/bin/env python3
"""Launch the local Fabric test world directly, without the Minecraft Launcher."""

from __future__ import annotations

import argparse
import os
import subprocess
import tempfile
from pathlib import Path

from minecraft_launcher_lib.command import get_minecraft_command


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MINECRAFT_DIR = Path.home() / "Library/Application Support/minecraft"
DEFAULT_INSTANCE = ROOT / "run/lab"
DEFAULT_VERSION = "26.4.1"
LOADER = "0.20.1"
JAVA_HOME = Path("/Library/Java/JavaVirtualMachines/jdk-25.jdk/Contents/Home")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--minecraft-dir",
        type=Path,
        default=Path(os.environ.get("M3RENDER_MINECRAFT_DIR", DEFAULT_MINECRAFT_DIR)),
        help="game files with fabric-loader-%s installed (or set M3RENDER_MINECRAFT_DIR)" % LOADER,
    )
    parser.add_argument("--version", default=DEFAULT_VERSION, help="Minecraft version, default %(default)s")
    parser.add_argument("--instance", type=Path, default=DEFAULT_INSTANCE)
    parser.add_argument("--world", default="capture_ground")
    parser.add_argument("--width", default="1280")
    parser.add_argument("--height", default="720")
    parser.add_argument(
        "--hidden",
        action="store_true",
        help="run without a window on screen and without a Dock icon (tests)",
    )
    args = parser.parse_args()

    mod_jar = args.instance / "mods" / "m3render.jar"
    if not mod_jar.is_file():
        parser.error(f"test mod not found: {mod_jar}")

    jna_tmp = Path(tempfile.gettempdir()) / "m3render-jna"
    jna_tmp.mkdir(parents=True, exist_ok=True)
    options = {
        "username": "m3render",
        "uuid": "a3050b2d-af17-502e-8521-f19831c93d96",
        "token": "0",
        "clientId": "${clientid}",
        "xuid": "${auth_xuid}",
        "versionType": "release",
        "gameDirectory": str(args.instance),
        "launcherName": "m3render-safe-test",
        "launcherVersion": "1.0",
        "quickPlaySingleplayer": args.world,
        "customResolution": True,
        "resolutionWidth": args.width,
        "resolutionHeight": args.height,
        "jvmArguments": [
            "-Xmx6G",
            "-Xms2G",
            # Chunk loading fills the heap fast. G1 stops the game for 90 to
            # 130 ms at a time to clean up; ZGC does it alongside the game.
            "-XX:+UseZGC",
            "-XstartOnFirstThread",
            f"-Djna.tmpdir={jna_tmp}",
        ],
    }
    if args.hidden:
        options["jvmArguments"].append("-Dm3render.hidden=true")
        # No error dialogs from the loader either.
        options["jvmArguments"].append("-Djava.awt.headless=true")
    options["executablePath"] = str(JAVA_HOME / "bin" / "java")
    command = get_minecraft_command(f"fabric-loader-{LOADER}-{args.version}", args.minecraft_dir, options)
    # minecraft_launcher_lib appends its own defaults after custom JVM args.
    # Those point into the shared .minecraft version directory, which may be
    # read-only when this client is launched directly from a sandboxed workspace.
    native_overrides = {"-Djna.tmpdir=": str(jna_tmp)}
    for index, argument in enumerate(command):
        for prefix, directory in native_overrides.items():
            if argument.startswith(prefix):
                command[index] = prefix + directory
                break

    env = os.environ.copy()
    env["JAVA_HOME"] = str(JAVA_HOME)
    if args.hidden:
        # SDL reads its hints from the environment too, before any mod runs.
        env["SDL_MAC_BACKGROUND_APP"] = "1"

    log_path = args.instance / "m3render-live-test.log"
    log = log_path.open("ab", buffering=0)
    process = subprocess.Popen(
        command,
        cwd=args.instance,
        env=env,
        stdout=log,
        stderr=subprocess.STDOUT,
    )
    print(f"Started direct Fabric client (PID {process.pid}); log: {log_path}")
    print("Close this specific client normally before launching it again; do not delete session.lock.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
