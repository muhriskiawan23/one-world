#!/usr/bin/env bash
# Linux: Godot 4.3, Python 3, GNU timeout, Xvfb, xauth, Mesa OpenGL.
# No automatic downloads. User data is isolated for every run.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT_BIN:-godot}"
for cmd in "$GODOT_BIN" timeout xvfb-run xauth python3; do
  command -v "$cmd" >/dev/null || { echo "Missing prerequisite: $cmd"; exit 127; }
done
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
export XDG_DATA_HOME="$scratch/data"
export XDG_CONFIG_HOME="$scratch/config"
export XDG_CACHE_HOME="$scratch/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
run() {
  local name="$1"
  shift
  timeout 120 "$@" 2>&1 | tee "$scratch/$name.log"
  if grep -Eq 'SCRIPT ERROR|Parse Error|^ERROR:|^FAIL:' "$scratch/$name.log"; then
    echo "FAIL: $name reported engine errors"
    exit 1
  fi
}
python3 tests/check_source.py
run import "$GODOT_BIN" --headless --path . --editor --import
run unit "$GODOT_BIN" --headless --path . --script res://tests/smoke.gd
grep -q 'PASS: Chunk boundary' "$scratch/unit.log"
# Godot 4.3 dummy rendering reports null-mesh errors during scene teardown
# (upstream godotengine/godot#86806). Exercise the full scene with a real
# OpenGL renderer on a virtual display instead. Never suppress engine errors.
run scene xvfb-run -a -s '-screen 0 1280x720x24 +extension GLX +render -noreset' env LIBGL_ALWAYS_SOFTWARE=1 "$GODOT_BIN" --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility --path . --script res://tests/scene_smoke.gd
grep -q 'SCENE_SMOKE_COMPLETE failures=0' "$scratch/scene.log"
grep -q 'OpenGL API' "$scratch/scene.log" || { echo "FAIL: real OpenGL renderer not confirmed"; exit 1; }
echo "GENESIS_VALIDATION_PASSED"
