# E2-09 supplemental evidence: North neighbor selector Escape

**Date:** 2026-12-07  
**Status:** Supplemental route passed; E2-09-AC001, AC002, and AC005 remain partial. No acceptance case, integrated fixture, or blocker is closed by this record.

**Tested source snapshot:** local commit `fd9b71b5311807f8eeed8418abe37d4844f4c856`, tree `6999faf8b21cce5b44a9df4b95d8180d08f40b84`. The full runner executed against the same source and test file contents immediately before this commit was created.

## Behavior under examination

`EditorEditBoardInfo` opens the North board selector with the current neighbor selected. In the direct route, North already points to board 2. Pressing Escape in the selector does not restore a default value: `TextWindowSelect` sets `TextWindowRejected := true` and consumes Escape by assigning `InputKeyPressed := #0` (`TXTWIND.PAS:283-365`). `EditorSelectBoard` then tests only `InputKeyPressed = KEY_ESCAPE`; because the key was consumed, it returns `textWindow.LinePos - 1`, which is still board 2 (`EDITOR.PAS:1087-1112`). The caller stores that value and leaves the board-information dialog marked modified after row 4 was entered.

This is an observable source quirk. The production test supplies the resulting selected board to the shared `zoo_editor_update_board_info` API; it does not claim that the frontend selector itself is shared engine logic.

## Direct compiled-Pascal evidence (D)

- Probe: `tools/pascal-compat/EDBINFO.PAS`, staged mode 18, invoked through original `EditorEditBoardInfo` and the original `EditorSelectBoard` / `TextWindowSelect` routines.
- Initial state: `BoardCount=3`, `CurrentBoard=0`, neighbor values North/South/West/East=`2/1/3/0`.
- Controlled input enters board-information row 4, opens the North selector, then presses Escape. The staging hook also asserts the board-information and North-selector titles and records that each route step ran once.
- Two fresh DOSBox-X sessions repeated the direct capture. The second raw output SHA-256 was `85F224FCAA69F7727F331452622B10260E2D2B2491D51EC5AFC0CFEAD6F979F3`.
- The line-ending-normalized pinned output is `tools/pascal-compat/oracle-outputs/EDBNCAN.OUT`, containing `2 1 3 0 3 0 1 1 1 0 0` and SHA-256 `A7C0C6486BDBBC25340E8FD1BA8EA494D382ADD9C8779577646DF3CB1E4D24C8`.
- Source hashes from `tools/compatibility/reference_source_hashes.sha256`: `EDITOR.PAS` `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`; `TXTWIND.PAS` `f389f2e73cc764933ac16f7a247841b955af4b7519025d96586fb0a04a9c509a`.

The probe modifies a fresh verification staging copy only. Its explicit interventions are deterministic key injection at the existing input boundary, route/title/step capture, and omission of text-window open/close animation delays. It does not change the Pascal selection, board-info, dirty-flag, or file semantics. The reference-source hashes remain pinned above.

## Shared production comparison (DP/P)

- `tools/pascal-compat/compare-editor-board-info.js` compares the 11 captured board, world, dirty-state, and route-assertion fields with the platform-neutral LibZoo `zoo_editor_update_board_info` regression. Result: 11/11 fields match.
- `tools/runtime-compat/editor-flood-fill.c::run_editor_board_info_neighbor_cancel_probe` independently asserts the same shared API state; `tools/runtime-compat/editor-flood-fill-smoke.js` checks the 11 expected values. The runtime compatibility suite exits 0.
- The local production comparator uses a defined final selected-board value. It does not emulate DOS text-window presentation, input hardware, or allocator identity.

## Full reused-stage verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Exit code: **0**. The 2026-12-07 run reports 182 direct Turbo Pascal 5.5 sessions (72 standard probes and 110 standalone/fixture sessions), 89/89 configured Pascal/production comparisons, runtime compatibility exit 0, all ten existing integrated gameplay fixtures (238 checkpoints, 824,821 state fields, 169 logical cycles), and zero unexplained comparable mismatches. EDBNCAN is included in the run. This reused-stage pass is not the E2-11 fresh-staging release gate and does not add a fixture to E2-10.

The pinned reconstructed Pascal source was not edited for this probe. The controlled DOSBox-X/Turbo Pascal environment is evidence for these deterministic inputs only; it does not establish compatibility across every allocator history or every selector route. Remaining board-info mutations, other editor operations, and the full E2-09 integrated/editor matrix remain open.
