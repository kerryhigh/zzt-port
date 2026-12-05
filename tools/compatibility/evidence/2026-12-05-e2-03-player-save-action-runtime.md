# E2-03 — Production player S-key save action

**Result:** focused production regressions passed. E2-03-AC001 and E2-03-AC004 remain **partial**; no acceptance case, integrated fixture, clean-suite gate, or blocker was closed.

## Compatibility gap and implementation

The reconstructed `ElementPlayerTick` handles `S` by calling `GameWorldSave` inside the player tick. Production `zoo_e_player_tick` had no `S` branch, so a key press could not reach the existing shared save prompt. The shared engine now raises a `ZOO_GAME_ACTION_SAVE_WORLD` request and stores a TICK_FUNC continuation at the exact post-prompt point. `zoo_tick` yields for the next frame while the action is pending; shared `zoo_ui_tick` consumes it and opens the existing save prompt. Resolving the prompt resumes the player tick once, after the save branch and before the remaining timers.

The save-name state starts as Pascal's `SAVED` value. Accepted nonempty names replace it; accepted empty input and Escape preserve the previous name. The current world name remains unchanged for `.SAV` saves.

## Production-only assertions (P)

The actual production `zoo_tick` and player callback verify that:

- `S` creates a save request and a state-2 player continuation, then yields `RETURN_NEXT_FRAME`.
- Further ticks remain suspended while the request is pending: the stat cursor and torch timer do not advance.
- Resolving the request resumes after the save branch exactly once: the stat cursor advances once and the torch timer decrements once.

In a separate harness, the shared UI route verifies that:

- The shared UI consumes the request and opens the actual string prompt callback.
- `SAVED` writes once; empty acceptance and Escape perform no file operation and retain the prior filename; a separately asserted accepted `PLYSAVE` becomes the next save name and opens `PLYSAVE.SAV`.

The UI harness stubs video and file boundaries. Its injected action request tests the shared UI consumer; the actual player-loop test separately exercises the production `zoo_tick`. These are production regressions, not one combined engine/UI replay or a direct differential of the production player loop.

## Direct Pascal evidence and remaining comparison

The already-published direct Pascal probe in [`2026-12-05-e2-03-player-loop-sav-route.md`](2026-12-05-e2-03-player-loop-sav-route.md) ran two fresh DOSBox-X sessions. Its three `GamePlayLoop(false) -> ElementPlayerTick S -> GameWorldSave` outcomes repeated identically, and the accepted `.SAV` matched production serialization at 835/835 bytes. That is D for the prompt outcomes and DP for the accepted serialized bytes. The new player-loop assertions above are P only: production key dispatch, per-tick state, and the whole player-to-UI sequence have not yet been compared field by field with Pascal. AC001 and AC004 therefore remain partial.

## Verification

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1`: exit 0 on two final runs after the last code and harness changes. The suite includes the player action timing assertions and the shared prompt callback comparisons.
- Three earlier suite attempts stopped before completion due to harness setup errors: one compile attempt hit the freestanding test header's missing `strcpy` declaration, then two runs hit unresolved unused UI imports. Those were corrected; no production compatibility assertion failed. They are not counted as mismatches.
- `:app:assembleDebug`: succeeded for Android `arm64-v8a` and `x86_64` after the shared API change. This is a platform build check only; it earns no Engine 2.0 acceptance credit, and no device smoke was run.
- Toolchain: Android NDK `27.2.12479018`, bundled Clang `18.0.3`, Node.js `v22.19.0`, Gradle `8.11.1`, and JVM `17.0.20.1`.

## Windows adapter integration check

The Win32 frontend no longer intercepts in-game `S` to open a frontend-owned prompt. For that key, `WM_KEYDOWN` falls through `send_key` to `zoo_ui_input_key`, which calls `zoo_input_key_press`; the frontend's `zoo_ui_tick`/`zoo_tick` loop then uses the shared player action and shared save prompt. `zoo_ui_input_key` also records a UI key event, but the ordinary in-game `S` event is not a UI command and is not consumed as one. The title-screen speed shortcut remains in the title route.

- `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1`: Release x64 build succeeded and existing CTest checks passed 3/3 after the adapter change.
- The source path was inspected and the frontend was compiled; there was no live Windows key injection, GUI smoke, or interactive save test. This is platform integration evidence only, with zero Engine 2.0 acceptance credit.
- Adapter checkpoint: local `da4367b5267336eb35a95f9e7be27d2de4db990a` (tree `59a8eefe79851921541bcf743a93efa97dcfc270`), published through @GitHub as [`3172f2f932fc1fdf8252fe78e2d19d9de6b43e5f`](https://github.com/kerryhigh/zzt-port/commit/3172f2f932fc1fdf8252fe78e2d19d9de6b43e5f) with the mapped preceding remote checkpoint as parent.

## Source checkpoint

- Local implementation commit: `2d5e98d279810a6211ebed80418367299c43719a`, tree `3f13cbdfe965aaaaf62146dafe5f512c3fca97fa`, parent `165eff97146e145e5fca242996de257bb8fb4511`.
- Published through the connected GitHub integration as [`13211adfa18c32bf93b77675a6ed526ad5e24759`](https://github.com/kerryhigh/zzt-port/commit/13211adfa18c32bf93b77675a6ed526ad5e24759), with the same tree and the mapped prior remote commit as parent. The `main` ref and commit tree were read back through the integration.

No acceptance IDs were added and the frozen inventory denominator is unchanged.
