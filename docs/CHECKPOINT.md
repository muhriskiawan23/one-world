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


## Runtime validation passed — 2026-12-01
Run 46586160832, job 142432468420, tested commit bfc304ae36841400d2488d3744f0393deba4b664.
https://github.com/muhriskiawan23/one-world/actions/runs/46586160832
- Static: 6/6; Godot unit: 8/8; rendered scene: 13/13. Total: 27/27.
- Mesa OpenGL 4.5 (llvmpipe), Compatibility renderer initialized. No engine errors; SCENE_SMOKE_COMPLETE failures=0 and GENESIS_VALIDATION_PASSED present.
- Node.js checkout deprecation warning remains non-blocking.
- Runtime gate passed for tested source; not evidence of physical GPU performance or Android touch behavior.

## Next device gate
Manual workflow .github/workflows/genesis-android.yml and isolated arm64 debug export preset added; no game scripts changed. Build/export/signature checks not yet executed. APK uses a disposable debug key generated per run; do not use for production. Subsequent APKs may require uninstalling the previous lab APK (local lab save will be lost). APK artifact private, retained 3 days. Owner must check free Actions/storage quota before dispatching. No paid service enabled or build started by assistant.
After installation, test launch, notice, movement, camera, terrain, day/night, suspend/resume and performance. Do not declare G1 complete until device test passes. Persistent server, Google login and multiplayer remain unimplemented.
