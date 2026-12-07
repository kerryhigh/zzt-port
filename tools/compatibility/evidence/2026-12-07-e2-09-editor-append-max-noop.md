# E2-09 supplemental `EditorAppendBoard` maximum-board no-op

**Result:** The maximum-board operation matched across direct compiled Pascal and the shared production engine for the captured state. E2-09-AC002 and the `EditorAppendBoard` routine inventory row remain partial; no acceptance ID, integrated fixture, clean-suite credit, or blocker closure is added.

## Behavior under examination

`EDITOR.PAS:51-67` appends only when `World.BoardCount < MAX_BOARD`. At the limit, `EditorAppendBoard` returns without creating or closing a board. This probe enters that original routine through the `EditorLoop` dispatch with `World.BoardCount = MAX_BOARD`, then compares a before/after snapshot.

## Direct compiled-Pascal evidence (D)

- Probe: `tools/pascal-compat/EDAPPEND.PAS`, run in the focused `-EditorAppendOnly` verification.
- The verification staging copy changes only the `EditorLoop` entry dispatch so the real Pascal `EditorAppendBoard` routine runs at `World.BoardCount = MAX_BOARD`, then exits the loop. The pinned reconstructed Pascal source is unchanged.
- Two fresh DOSBox-X sessions produced byte-identical 142-byte `EDAPPMX.OUT` captures, SHA-256 `38A84D9168A9BD64D5CAB20B930011B899D210C74A099C79D35FF37FB96A26CA`.
- The capture records 29 fields before and after the call, including board count/current board, board descriptor lengths/presence, title bytes, player stat, selected tiles, board settings, neighbors, and message length. All 28 state fields remained unchanged; the row ordinal differs as intended.
- The probe resets `World.BoardCount` and `World.Info.CurrentBoard` after the max-limit capture so the existing real `WorldSave` route continues with its original one-board setup.

## Shared production comparison (DP/P)

- `tools/pascal-compat/compare-editor-append.js` compares both Pascal snapshots to the pinned raw oracle and to the 58-field production capture: **58/58 fields matched**.
- `tools/runtime-compat/editor_flood_fill.c` separately asserts the production state remains unchanged and that the close routine is not called.
- The production API returns `ZOO_ERROR_INVAL` for this rejected append, while the original Pascal procedure is `void` and silently returns. The captured board state and close-call behavior match; API return-value equivalence is not claimed because Pascal has no corresponding return value.
- The same focused run retained the existing successful append route (28/28 fields) and real save/close/reopen serializer comparisons. Runtime and serializer compatibility suites passed; the complete focused command exited 0.

## Reproduction and scope

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorAppendOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This is direct D/DP evidence for one limit route plus a production-only guard check. It does not test UI prompt drawing, physical keyboard input, allocation failure, other allocator histories, or the full editor loop. The focused reused-stage run is not E2-11 fresh-staging evidence and adds no E2-10 integrated fixture.
