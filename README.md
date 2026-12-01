# ONE WORLD — Genesis Lab v0.1.2
One World. Infinite Lives.

Independent private-project source checkpoint. Development only; never import this save or seed into the official world.

## Run
1. Install Godot 4.3 or compatible Godot 4.x version with Compatibility renderer.
2. Import `project.godot` and press F6/F5 (use F5 for main scene).
3. Read the lab notice and enter. WASD, Shift, Space, right mouse drag; directional touch buttons, jump, right-side drag are initial mobile controls.

No dependencies, external calls, credentials, or paid assets. Graphics are primitive placeholders, not target quality. No APK included.

## Verification
`python3 tests/check_source.py` checks package consistency only.
CI run #2 passed 27/27 checks with a real software OpenGL renderer; see docs/CHECKPOINT.md. Android device validation remains pending.

## Implemented source (runtime validated on Linux)
Deterministic local terrain, 25-chunk streaming window, collision mesh, stylized vegetation/rocks/water placeholders, player proxy, third-person camera, walking/running/jumping/basic swimming, local wall-clock calendar 24x, day/night lighting, local save, first-entry notice. World time advances on reopening based on elapsed wall-clock time. This is not a continuously running server or authoritative multiplayer persistence.

## Full runtime validation (Linux)
Install Godot 4.3, Python 3, GNU coreutils, Xvfb, xauth and Mesa software OpenGL. Run `GODOT_BIN=/path/to/godot bash tests/run_validation.sh`.
This runs static checks, headless editor import and unit checks, then scene integration on a virtual X11 display using software OpenGL. It isolates user data and rejects logged errors. It does not measure physical GPU performance or Android input. The manual GitHub Actions workflow uses the same runner. Do not publish until runtime and device gates pass.

## Android device gate
Run the manual Genesis Android Lab APK workflow only within the free Actions and artifact storage quota. Download its private debug APK artifact, extract the APK and install on a compatible ARM64 Android device. The workflow has not yet been run. Debug signing is ephemeral; uninstall prior lab APK before installing a new one if signatures differ (this erases local lab data). Never treat this package as production.

## Next gate
Validate graphics, touch controls, stability and performance on Android, then build authoritative regional server and durable state. Do not publish as official Genesis. See docs/FOUNDATION.md and docs/CHECKPOINT.md.
