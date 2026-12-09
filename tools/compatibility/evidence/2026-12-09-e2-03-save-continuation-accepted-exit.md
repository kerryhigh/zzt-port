# E2-03 save continuation accepted end-play result

## Scope

This supplemental comparison follows the typed-key save routes through their existing trailing `Q`. It verifies the accepted `GamePromptEndPlay` result after the save continuation checkpoints. It does not add an acceptance ID, E2-10 fixture, E2-11 clean-suite credit, or blocker-closure credit; E2-03-AC001 and AC004 remain partial.

The direct compiled-Pascal fixture [`EDSTKEY.OUT`](../../pascal-compat/oracle-outputs/EDSTKEY.OUT) runs the actual `GamePlayLoop(false)`, `ElementPlayerTick`, and `GamePromptEndPlay` path. The accepted filename, empty-name, and Escape save routes all continue with `Q`; the staged `SidebarPromptYesNo` responds Yes for each. The resulting direct `GamePlayExitRequested` value is `1` in all three rows.

The production replay first compares the full state through the second zero-speed cycle. After that snapshot it invokes the shared `zoo_game_resolve_end_play` with the accepted answer and the current pause state. That is the shared engine boundary the Windows and Android frontends call after handling their confirmation prompt. The differential then compares the selected final Pascal/production state, including the exit flag, across all three routes.

## Result

- **D:** two fresh Turbo Pascal 5.5 sessions repeated and matched the pinned `EDSTKEY.OUT` fixture. It is 314 bytes with SHA-256 `52DA187DF229E0B1761B63BDB902255E03618B41B8A7879CFDA3204EB85CA74D`.
- **DP:** one production replay matched 3/3 routes and 51/51 selected fields (17 per route), including `GamePlayExitRequested=1` after the accepted end-play result. The same run also passed the separate full-state comparison: 9/9 snapshots and 30,672/30,672 comparable state fields, with 18 process-seeded RNG words excluded and nine `CurrentTick` values compared relative to the route's initial phase.
- **P:** the runtime and serializer compatibility suites each passed once.
- **S:** Pascal sets `GamePlayExitRequested` from the Yes/No result in `GamePromptEndPlay`; the production resolver clears the prompt key, applies that result, and preserves the prior pause state.
- **Unexplained mismatches:** 0.

The production test supplies the accepted result at the shared resolver boundary. It does not test how a physical `Q` reaches a platform confirmation dialog, UI drawing, key polling counts, or the title-return state after this specific save route. The direct Pascal poll counts (8, 11, and 3) are captured but not compared with host-frame counts. This remains a focused state differential, not closure of the complete E2-03 lifecycle matrix.

## Reproduction

With the documented Turbo Pascal 5.5 and DOSBox-X dependencies configured:

```powershell
$dosbox = 'C:\path\to\dosbox-x.exe'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -EditorSaveChangedOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable $dosbox
```

This focused command exited 0. It compiled and ran two fresh Pascal sessions, repeated the pinned outputs, ran one production comparison, and passed the runtime and serializer suites. The toolchain versions and reference source hashes are recorded in the machine-readable [evidence record](2026-12-09-e2-03-save-continuation-accepted-exit.json).

The test-harness checkpoint is local commit `49d4a26fca0a735861d042209641d1f4aa84ff34`, tree `0d0f75a5c5e571c33c2880993476f92094cbee3c`; its published equivalent is [`9cb2d5ab4bf7dcef91821e144a1bd7d98b9c6eb0`](https://github.com/kerryhigh/zzt-port/commit/9cb2d5ab4bf7dcef91821e144a1bd7d98b9c6eb0). Only the runtime test harness and comparator changed; no production engine semantics or reference Pascal files changed.
