# E2-01-AC003: Direct Editor Board-Selection Probe

**Status:** supplemental direct Pascal evidence (**D only**). The frozen E2-01-AC003 case remains **partial**; this probe adds no acceptance-case, integrated-fixture, or blocker-closure credit.

## Scope exercised

The probe calls the reconstructed `EditorLoop` and supplies `B`, `KEY_DOWN`, and `KEY_ENTER` through the existing `InputUpdate` boundary. This moves the selection from board 0 to board 1 through the original `EditorSelectBoard` / `TextWindowSelect` route, then executes the original `BoardChange`, `BoardClose`, `BoardOpen`, and editor refresh routines. The captured fields include current board, board count, score, player/stat state, selected board tiles and metadata, neighbor indices, and remaining input state.

The captured one-line output is:

```text
1 1 4321 1 0 30 12 1 4 31 36 46 19 23 17 1 1 99 0 2 3 4 6 11 7 101 202 203 0 0 0 0
```

The direct DOS capture SHA-256 is `699F9377D9126F744391B13D887C56ACA1CD354379AC1251EEA99B51D6BA5FC0`. The pinned oracle is `tools/pascal-compat/oracle-outputs/EDBSEL.OUT`; the complete runner checks its exact output line.

## Oracle interventions

- Turbo Pascal 5.5 compiled a fresh copy of the reconstructed source; the reference source files remain untouched.
- Staged `INPUT.PAS` adds a deterministic key tape after the original input update. This supplies only `B`, Down, and Enter and then reports no further input.
- Staged `EDITOR.PAS` sets a probe-only exit flag after the actual `BoardChange(i)` call so the otherwise interactive editor loop returns after this one route. The flag does not alter board selection or board-change semantics.
- `VideoWriteText` is a no-op display stub. `RandSeed` is fixed at zero. Both boards and their stat data are initialized by the probe before the menu route.
- The actual `EditorSelectBoard`, `TextWindowSelect`, `BoardChange`, `BoardClose`, and `BoardOpen` implementations are compiled from the reconstructed source without semantic edits.

## Result and limits

- Focused command: `tools/pascal-compat/verify.ps1 -EditorBoardSelectOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- Focused result: exit code **0**, one direct Turbo Pascal session, and the displayed output reproduced.
- Evidence class: **D** only. No production state capture or D/DP comparison is claimed. Existing shared `zoo_board_change` D/DP evidence is reused without recounting.
- The first clean-run attempt after publication stopped before compatibility tests because a generated inventory rewrite left a literal `\n` suffix in `acceptance_inventory.json`. That inventory was restored from the prior committed JSON and revalidated; the clean runner must pass after the correction before it receives clean-suite credit.
- The result covers one successful selection and does not cover Escape, Add new board, malformed board data, remaining editor mutations, or `.HI` semantics. E2-01-AC003 and E2-01 remain open.

The tested probe and runner changes are in local checkpoint `f83c0a725ff377f49af051b310b9d42acc91218e`, published as `4deb31e961856ed529189f6007d17db3ec775491` in `kerryhigh/zzt-port`. The complete clean-suite result will be recorded separately after rerun.
