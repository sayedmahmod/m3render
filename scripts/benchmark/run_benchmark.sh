#!/bin/bash
# Run the benchmark tour with every M3 preset, vanilla and Complementary,
# then write the run ids to runs.txt. Takes about 25 minutes.
#
# Needs lab-instance/ with the world `tour`, and
# lab-instance/shaderpacks/ComplementaryReimagined_r5.8.1.zip for the Iris run.
# Afterwards: ./.venv/bin/python scripts/benchmark/make_images.py
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LAB="$ROOT/lab-instance"
PY="$ROOT/.venv/bin/python"
IRIS="$LAB/config/iris.properties"
OPTS="$LAB/options.txt"
PACK="ComplementaryReimagined_r5.8.1.zip"
cd "$ROOT"

ORIG_W=$(sed -n 's/^overrideWidth://p' "$OPTS")
ORIG_H=$(sed -n 's/^overrideHeight://p' "$OPTS")

client_pid() {
  ps -axo pid=,command= | grep "[n]et.fabricmc" | grep -- "--gameDir $LAB" | awk '{print $1}'
}

close_client() {
  local pid; pid=$(client_pid)
  [ -z "$pid" ] && return
  kill -TERM $pid
  for _ in $(seq 1 60); do kill -0 $pid 2>/dev/null || return; sleep 1; done
}

set_res() {
  sed -i '' -e "s/^overrideWidth:.*/overrideWidth:$1/" -e "s/^overrideHeight:.*/overrideHeight:$2/" "$OPTS"
}

restore_iris() {
  sed -i '' -e 's/^enableShaders=.*/enableShaders=false/' "$IRIS"
}

cleanup() {
  close_client
  restore_iris
  if [ -n "$ORIG_W" ] && [ -n "$ORIG_H" ]; then
    set_res "$ORIG_W" "$ORIG_H"
  fi
}
trap cleanup EXIT

# run <label> <preset> [extra --set args...]: one pass through the tour, prints "label|run-id"
run() {
  local label="$1" preset="$2"; shift 2
  local attach="--world tour" out id rc
  [ -n "$(client_pid)" ] && attach="--attach"
  echo "[bench] starting $label (preset=$preset)" >&2
  for _ in 1 2 3 4 5 6; do
    out=$("$PY" scripts/run_shader_lab.py --instance "$LAB" --hidden --width 2560 --height 1440 \
      $attach --scenes scripts/benchmark/tour.txt \
      --images final --set preset="$preset" --set gradeLook=Natural "$@" --timeout 1200 2>&1)
    rc=$?
    id=$(echo "$out" | sed -n 's/^Shader Lab run: //p')
    if [ "$rc" -eq 0 ] && [ -n "$id" ]; then
      break
    fi
    id=""
    echo "[bench] retry $label (rc=$rc): $(echo "$out" | tail -n 3 | tr '\n' ' ')" >&2
    attach="--attach"; sleep 5
  done
  if [ -z "$id" ]; then
    echo "[bench] FAILED $label" >&2
    exit 1
  fi
  echo "[bench] done $label -> $id" >&2
  echo "$label|$id"
}

# warmup: a throwaway run in the fresh client, see warmup.txt
warmup() {
  local attach="--world tour" out rc
  [ -n "$(client_pid)" ] && attach="--attach"
  echo "[bench] warmup..." >&2
  for _ in 1 2 3; do
    out=$("$PY" scripts/run_shader_lab.py --instance "$LAB" --hidden --width 2560 --height 1440 \
      $attach --scenes scripts/benchmark/warmup.txt \
      --images final --timeout 600 2>&1)
    rc=$?
    if [ "$rc" -eq 0 ] && echo "$out" | grep -q "^Shader Lab run: "; then
      echo "[bench] warmup done" >&2
      return
    fi
    echo "[bench] retry warmup (rc=$rc): $(echo "$out" | tail -n 3 | tr '\n' ' ')" >&2
    attach="--attach"; sleep 5
  done
  echo "[bench] warmup FAILED" >&2
  exit 1
}

close_client
restore_iris
set_res 2560 1440
warmup
{
  echo "# Label|shader-lab run id (lab-instance/m3render-debug/shader-lab/<id>)"
  echo "# Benchmark of $(date '+%Y-%m-%d'), 2560x1440 hidden client, gradeLook=Natural."
  run "M3 LOW" LOW
  run "M3 MEDIUM" MEDIUM
  run "M3 HIGH" HIGH
  run "M3 ULTRA" ULTRA
  run "Vanilla (Sodium)" OFF
  close_client
  sed -i '' -e 's/^enableShaders=.*/enableShaders=true/' -e "s/^shaderPack=.*/shaderPack=$PACK/" "$IRIS"
  warmup
  run "Complementary r5.8.1" OFF
  close_client
  restore_iris
} > scripts/benchmark/runs.txt.new
mv scripts/benchmark/runs.txt.new scripts/benchmark/runs.txt
cat scripts/benchmark/runs.txt
