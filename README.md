# ONE WORLD — Genesis Lab v0.1.1
One World. Infinite Lives.

Independent private-project source checkpoint. Development only; never import this save or seed into the official world.

## Run
1. Install Godot 4.3 or compatible Godot 4.x version with Compatibility renderer.
2. Import `project.godot` and press F6/F5 (use F5 for main scene).
3. Read the lab notice and enter. WASD, Shift, Space, right mouse drag; directional touch buttons, jump, right-side drag are initial mobile controls.

No dependencies, external calls, credentials, or paid assets. Graphics are primitive placeholders, not target quality. No APK included.

## Verification
`python3 tests/check_source.py` checks package consistency only.
With Godot installed: `godot --headless --path . --script res://tests/smoke.gd` and `godot --headless --path . --quit-after 120`. Then visually test desktop and Android. Godot runtime unavailable in authoring environment, so these checks remain unexecuted. Export Android only after runtime and device validation.

## Implemented source (runtime unverified)
Deterministic local terrain, 25-chunk streaming window, collision mesh, stylized vegetation/rocks/water placeholders, player proxy, third-person camera, walking/running/jumping/basic swimming, local wall-clock calendar 24x, day/night lighting, local save, first-entry notice. World time advances on reopening based on elapsed wall-clock time. This is not a continuously running server or authoritative multiplayer persistence.

## Full runtime validation (Linux)
Install Godot 4.3 and GNU coreutils. Run `GODOT_BIN=/path/to/godot bash tests/run_validation.sh`.
This runs static checks, editor import, clock/terrain unit checks and the real main scene integration test. It isolates user data and rejects logged errors. It does not test GPU rendering or Android input. Do not publish until runtime and device gates pass.

## Next gate
Compile/run Godot, fix failures, inspect graphics and collision, test touch on Android, then build authoritative regional server + durable state. Do not publish as official Genesis. See docs/FOUNDATION.md and docs/CHECKPOINT.md.
