# Checkpoint v0.1.2 — renderer validation fix

Parent: v0.1.1 (51b3b96). Development only.

## First actual CI result
Run 46585420432 / job 142430033984 (2026-12-01):
- Official Godot 4.3 download and SHA512 verification passed.
- Python static suite: 6/6 passed.
- Godot clock and deterministic terrain unit checks: 8/8 passed.
- Main-scene assertions: 13/13 passed, including collision, movement, camera, streaming, acknowledgement and save.
- Overall gate FAILED: repeated null mesh errors in Godot's headless dummy renderer, mesh_get_surface_count, during streaming and teardown. Scene reported failures=0, but strict error detection correctly rejected the run.
- Node.js checkout deprecation warning was not the failure.

## Changes
Keep import and unit checks headless. Run main-scene validation using Xvfb and Mesa software OpenGL with X11, not the dummy rendering backend. Require evidence of OpenGL initialization and preserve strict engine error checks. This addresses the suspected upstream headless-renderer issue (https://github.com/godotengine/godot/issues/86806); it is not yet confirmed by a new run.
No game code, world seed, save schema or monetization changed. Workflow remains manual-only, ten-minute maximum; no new run started by assistant.

## Next gate
Start a NEW workflow dispatch from main (not re-run old commit). Check the full logs. Only mark the runtime gate passed after GENESIS_VALIDATION_PASSED. Then validate actual graphics, touch and performance on an Android device. No official world or multiplayer yet.
