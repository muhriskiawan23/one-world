# Checkpoint v0.1.1 — runtime validation gate

Parent: Genesis Lab v0.1.0 (6d933d9). Development only.

Changes:
- Idempotent touch direction state and cleanup on application focus loss/pause.
- Reject invalid saved coordinates; avoid duplicate input-map registration; reset vertical velocity on ground.
- Named first-entry controls and enforce acknowledgement even if pressed signal is emitted directly.
- Actual scene integration test checks entry, terrain collision, movement, camera, streaming and persistence.
- Bounded headless validation script isolates local save directory and fails on engine/script errors or missing success markers.

Verification: v0.1.0 static suite rerun locally: 6/6 passed. v0.1.1 runtime not run; Godot unavailable and network download blocked in authoring environment. No claim of rendering/device validation. Local test world only; no Google login, server or multiplayer. No paid services activated.

Next gate: execute tests/run_validation.sh with Godot 4.3 on Linux, fix any runtime failure, then test graphics and Android input on actual device. Do not advance to official Genesis or claim G1 passed until validated. See README.
