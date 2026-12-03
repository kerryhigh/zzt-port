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
- The first clean-run attempt after publication stopped before compatibility tests because an inventory rewrite left a literal `\n` suffix in `acceptance_inventory.json`. That attempt earned no compatibility credit. The inventory was restored from the prior committed JSON, parsed and audited, and then the complete clean runner passed.
- The successful clean run used source commit `92c0b3c415a58c3044d309afa315c600bd228b6b` (tree `1f3325abd6d33f6e00ef563c660988f1750da40f`), published with the same tree as GitHub integration commit `2ed145895cc18eceace1e9933f72c2af34a40a9a`. It exited **0** after **175** direct Turbo Pascal 5.5 sessions (68 standard and 107 standalone/fixture), **84/84** pinned outputs, **89/89** configured Pascal-to-production comparisons, and all **10/10** integrated fixtures. The fixture run compared 238 checkpoints and 824,821 state fields; 169 logical-cycle checkpoints compared 587,560 fields. The high-score truncation sweep covered all 1,590 input lengths, with zero byte mismatches. No unexplained comparable mismatch was reported.
- The complete run used the documented external Turbo Pascal 5.5 executable (TPC SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`) and DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`) from a fresh `build/pascal-compat-verification` staging directory. The prior failed inventory audit and this passing rerun are recorded in `tools/compatibility/evidence/2026-12-03-e2-clean-suite-after-editor-board-select.md`.
- This run includes the missing-current-board title W/P route. Its defined world/game fields matched; the stale 12-byte `Title screen` board-name tail observed before the later title redraw remains excluded as allocator-dependent under the existing nondeterminism contract. It is already documented and is not counted as an unexplained mismatch.
- The result covers one successful selection and does not cover Escape, Add new board, malformed board data, remaining editor mutations, or `.HI` semantics. E2-01-AC003 and E2-01 remain open.

The probe and runner changes are in local checkpoint `f83c0a725ff377f49af051b310b9d42acc91218e`, published as `4deb31e961856ed529189f6007d17db3ec775491` in `kerryhigh/zzt-port`. The passing full-run record adds no acceptance completion, integrated-fixture credit, or blocker closure.
