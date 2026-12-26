#!/bin/bash
set -euo pipefail
OUT="${1:?}"
ROOT="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$OUT"
# After an Xcode update xcrun refuses to run until the licence is accepted; the
# Command Line Tools build this just as well.
if [ -z "${DEVELOPER_DIR:-}" ] && ! xcrun --sdk macosx --show-sdk-path >/dev/null 2>&1 \
  && [ -d /Library/Developer/CommandLineTools ]; then
  export DEVELOPER_DIR=/Library/Developer/CommandLineTools
fi
SDK="$(xcrun --sdk macosx --show-sdk-path)"
JAVA_HOME="${JAVA_HOME:-/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home}"
cp "$ROOT/Shaders.metal" "$OUT/Shaders.metal"
# The install name keeps the path of this checkout out of the published library.
xcrun clang++ -shared -install_name @rpath/libm3metal.dylib -fobjc-arc -fPIC -std=c++17 -arch arm64 \
  -mmacosx-version-min=13.0 \
  -DGL_SILENCE_DEPRECATION \
  -I"$JAVA_HOME/include" \
  -I"$JAVA_HOME/include/darwin" \
  -isysroot "$SDK" \
  -framework Metal \
  -framework Foundation \
  -framework IOSurface \
  -framework OpenGL \
  -framework CoreVideo \
  -framework AppKit \
  "$ROOT/m3metal.mm" \
  -o "$OUT/libm3metal.dylib"
