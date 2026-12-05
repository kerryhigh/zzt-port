# E2-03 — Production player S-key save action

**Result:** focused production regressions and the integrated production save-input replay passed. E2-03-AC001 and E2-03-AC004 remain **partial**; no acceptance case, E2-10 fixture, clean-suite gate, or blocker was closed.

## Compatibility gap and implementation

The reconstructed `ElementPlayerTick` handles `S` by calling `GameWorldSave` inside the player tick. Production `zoo_e_player_tick` had no `S` branch, so a key press could not reach the existing shared save prompt. The shared engine now raises a `ZOO_GAME_ACTION_SAVE_WORLD` request and stores a TICK_FUNC continuation at the exact post-prompt point. `zoo_tick` yields for the next frame while the action is pending; shared `zoo_ui_tick` consumes it and opens the existing save prompt. Resolving the prompt resumes the player tick once, after the save branch and before the remaining timers.

The save-name state starts as Pascal's `SAVED` value. Accepted nonempty names replace it; accepted empty input and Escape preserve the previous name. The current world name remains unchanged for `.SAV` saves.

## Production-only assertions (P)

The actual production `zoo_tick` and player callback verify that:

- `S` creates a save request and a state-2 player continuation, then yields `RETURN_NEXT_FRAME`.
- Further ticks remain suspended while the request is pending: the stat cursor and torch timer do not advance.
- Resolving the request resumes after the save branch exactly once: the stat cursor advances once and the torch timer decrements once.

The shared UI route and the integrated replay verify that:

- The shared UI consumes the request and opens the actual string prompt callback.
- `SAVED` writes once; empty acceptance and Escape perform no file operation and retain the prior filename; a separately asserted accepted `PLYSAVE` becomes the next save name and opens `PLYSAVE.SAV`.
- The integrated production loop begins with the real player `S` key path, enters the shared prompt, processes typed `PLY`, Left, `S`, and Enter through `zoo_ui_input_key` and shared `zoo_input_update`, then writes `PLS.SAV` through `zoo_world_save`.
- Separate integrated cases accept an empty name after Backspace input and cancel with Escape; neither opens a file, and both preserve the previous filename.
- After prompt completion, the shared input buffer has no queued key and `key_pressed` is zero; the player continuation resumes once and normal tick timing continues.

The integrated replay uses actual production `zoo_tick`, player callback, UI tick, prompt callback, input update, and serializer code. It stubs video and captures file output in an in-memory IO driver. The accepted `PLY` route writes one 839-byte file; the edited `PLS` route verifies the saved filename and shared prompt editing. These are P regressions: no serialized byte match or Pascal differential is claimed for the 839-byte fixture.

## Direct Pascal evidence and remaining comparison

The already-published direct Pascal probe in [`2026-12-05-e2-03-player-loop-sav-route.md`](2026-12-05-e2-03-player-loop-sav-route.md) ran two fresh DOSBox-X sessions. Its three `GamePlayLoop(false) -> ElementPlayerTick S -> GameWorldSave` outcomes repeated identically, and its accepted `.SAV` matched the separate production serializer fixture at 835/835 bytes. That is D for those instrumented route outcomes and DP for that 835-byte fixture. The compiled probe supplied the prompt result at its existing boundary; it did not run the same `PLY`, Left, `S`, Enter byte tape as the new replay.

The expected typed-key behavior is source-derived from `GAME.PAS::PromptString` calling `InputReadWaitKey` on each iteration and `INPUT.PAS::InputReadWaitKey` calling `InputUpdate`. The new replay verifies that production consumes its shared Pascal-quirk input buffer while the prompt is active and does not replay the name into gameplay. This is not direct compiled-Pascal evidence for the same input tape. The production-only 839-byte file is not compared against the separate 835-byte DP fixture. AC001 and AC004 therefore remain partial.

## Verification

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1`: exit 0 on three final full runs after the implementation and harness changes. The latest run includes the integrated typed-key player-to-UI save replay.
- Three earlier suite attempts stopped before completion due to harness setup errors: one compile attempt hit the freestanding test header's missing `strcpy` declaration, then two runs hit unresolved unused UI imports. Those were corrected; no production compatibility assertion failed. They are not counted as mismatches.
- `:app:assembleDebug`: succeeded for Android `arm64-v8a` and `x86_64` after the prompt-input change. This is a platform build check only; it earns no Engine 2.0 acceptance credit, and no device smoke was run. Clang reported the existing unsupported optimize pragma and the prompt callback's unused callback-result variable.
- `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1`: native x64 executable built and CTest passed 3/3 after the prompt-input change. MSVC emitted four `size_t`-to-`int` conversion warnings in the prompt source. No live window or keyboard smoke was run.
- Toolchain: Android NDK `27.2.12479018`, bundled Clang `18.0.3`, Node.js `v22.19.0`, Gradle `8.11.1`, and JVM `17.0.20.1`.

## Windows adapter integration check

The Win32 frontend no longer intercepts in-game `S` to open a frontend-owned prompt. For that key, `WM_KEYDOWN` falls through `send_key` to `zoo_ui_input_key`, which calls `zoo_input_key_press`; the frontend's `zoo_ui_tick`/`zoo_tick` loop then uses the shared player action and shared save prompt. `zoo_ui_input_key` also records a UI key event, but the ordinary in-game `S` event is not a UI command and is not consumed as one. The title-screen speed shortcut remains in the title route.

- `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1`: Release x64 build succeeded and existing CTest checks passed 3/3 after the adapter change.
- The source path was inspected and the frontend was compiled; there was no live Windows key injection, GUI smoke, or interactive save test. This is platform integration evidence only, with zero Engine 2.0 acceptance credit.
- Adapter checkpoint: local `da4367b5267336eb35a95f9e7be27d2de4db990a` (tree `59a8eefe79851921541bcf743a93efa97dcfc270`), published through @GitHub as [`3172f2f932fc1fdf8252fe78e2d19d9de6b43e5f`](https://github.com/kerryhigh/zzt-port/commit/3172f2f932fc1fdf8252fe78e2d19d9de6b43e5f) with the mapped preceding remote checkpoint as parent.

## Source checkpoint

- Local implementation commit: `3036195382c54ab3d45c83df8253c17dfcde4754`, tree `e855480c857379b0155808aa5130075264bde3dc`, parent `0f78e5fde8f6a7a28a64fef26c6c8ca6a998abbd`.
- Published through the connected GitHub integration as [`0b05293763ca927d01e49fda1b34a7d9f020f980`](https://github.com/kerryhigh/zzt-port/commit/0b05293763ca927d01e49fda1b34a7d9f020f980), with the same tree and mapped parent `c2dd3d228c0138131eec26b1a8992904cc11d54e`. All five changed source/test blobs matched their local Git object IDs; `main`, the commit tree, and the prompt source file were read back through the integration.

No acceptance IDs were added and the frozen inventory denominator is unchanged.
