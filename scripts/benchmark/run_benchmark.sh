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
PACK="ComplementaryReimagined_r5.8.1.zip"
cd "$ROOT"

client_pid() {
  ps -axo pid=,command= | grep "[n]et.fabricmc" | grep -- "--gameDir $LAB" | awk '{print $1}'
}

close_client() {
  local pid; pid=$(client_pid)
  [ -z "$pid" ] && return
  kill -TERM $pid
  for _ in $(seq 1 60); do kill -0 $pid 2>/dev/null || return; sleep 1; done
}

# run <label> <preset>: one pass through the tour, prints "label|run-id"
run() {
  local attach="--world tour" out id
  [ -n "$(client_pid)" ] && attach="--attach"
  for _ in 1 2 3 4 5 6; do
    out=$("$PY" scripts/run_shader_lab.py --instance "$LAB" $attach --scenes scripts/benchmark/tour.txt \
      --images final --set preset="$2" --timeout 1200 2>&1)
    id=$(echo "$out" | sed -n 's/^Shader Lab run: //p')
    [ -n "$id" ] && break
    attach="--attach"; sleep 5
  done
  echo "$1|$id"
}

# warmup: a throwaway run in the fresh client, see warmup.txt
warmup() {
  local attach="--world tour" out
  [ -n "$(client_pid)" ] && attach="--attach"
  for _ in 1 2 3; do
    out=$("$PY" scripts/run_shader_lab.py --instance "$LAB" $attach --scenes scripts/benchmark/warmup.txt \
      --images final --timeout 600 2>&1)
    echo "$out" | grep -q "^Shader Lab run: " && return
    attach="--attach"; sleep 5
  done
}

close_client
warmup
{
  echo "# Label|shader-lab run id (lab-instance/m3render-debug/shader-lab/<id>)"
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
  sed -i '' -e 's/^enableShaders=.*/enableShaders=false/' "$IRIS"
} > scripts/benchmark/runs.txt.new
mv scripts/benchmark/runs.txt.new scripts/benchmark/runs.txt
cat scripts/benchmark/runs.txt
