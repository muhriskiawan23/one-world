#!/usr/bin/env bash
# Linux/macOS with GNU timeout (coreutils). No automatic downloads or paid services.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT_BIN:-godot}"
command -v "$GODOT_BIN" >/dev/null || { echo "Godot not found; set GODOT_BIN to Godot 4.3"; exit 127; }
command -v timeout >/dev/null || { echo "GNU timeout required"; exit 127; }
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
export XDG_DATA_HOME="$scratch/data"
export XDG_CONFIG_HOME="$scratch/config"
export XDG_CACHE_HOME="$scratch/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
run() {
  local name="$1"
  shift
  timeout 120 "$GODOT_BIN" --headless --path . "$@" 2>&1 | tee "$scratch/$name.log"
  if grep -Eq 'SCRIPT ERROR|Parse Error|^ERROR:|^FAIL:' "$scratch/$name.log"; then
    echo "FAIL: $name reported engine errors"
    exit 1
  fi
}
python3 tests/check_source.py
run import --editor --import
run unit --script res://tests/smoke.gd
grep -q 'PASS: Chunk boundary' "$scratch/unit.log"
run scene --script res://tests/scene_smoke.gd
grep -q 'SCENE_SMOKE_COMPLETE failures=0' "$scratch/scene.log"
echo "GENESIS_VALIDATION_PASSED"
