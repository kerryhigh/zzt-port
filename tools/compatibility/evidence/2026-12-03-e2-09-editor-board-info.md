# E2-09 `EditorEditBoardInfo` row-2 numeric and row-3/row-8 toggle differential

## Result

The original nested Pascal `EditorEditBoardInfo` routine and shared LibZoo board-info API agree on four captured values: maximum shots, dark-board state, editor dirty state, and re-enter-when-zapped state (**4/4**). The original routine is entered through `EditorLoop`; a deterministic tape selects row 2 and submits `31`, selects row 3, selects row 8, then escapes. The final output is `31 1 1 4 0 1`: MaxShots=31, dark=1, modified=1, four input events, correct dialog title, and re-enter=1. E2-09-AC002 remains partial; this does not close an acceptance case or add E2-10 fixture credit.

## Direct compiled-Pascal probe

- Reference: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- Probe: `tools/pascal-compat/EDBINFO.PAS`, SHA-256 `319C30B31B45661BF11D11C67F031420E5A52564537DDBC2C859AB6FE7148A6C`.
- Pinned direct output: `tools/pascal-compat/oracle-outputs/EDBINFO.OUT`, 14 bytes, SHA-256 `9EEBF4AEB2A054B4489D35E34CD42C47C52A4F2AEA80611B223160A707763FFD`; raw bytes are `31 1 1 4 0 1\r\n`.
- The staging copy injects four `TextWindowSelect` inputs, supplies `31` only to the `Maximum shots?` prompt, and captures `wasModified` after the original routine returns. `EditorEditBoardInfo` and its state updates remain compiled from the reconstructed Pascal source. Only this probe's DOSBox-X run uses `cycles=max`.
- The clean verifier completed one direct Pascal EDBINFO session and pinned the resulting output. A separate runtime-only repeat attempt did not exit within the 30-second DOSBox-X watchdog and receives no additional pass or session-count credit; no differential was run in that attempt.
- The complete verifier command was `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`. It exited 0 using Turbo Pascal 5.5, DOSBox-X 2022.09.0, Node v22.19.0, and Python 3.13.7.

## Production differential

- Shared implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_board_info`, used by both Android and Windows frontends through the shared engine API.
- Comparator: `tools/pascal-compat/compare-editor-board-info.js`; three selected routes and four final-state fields match. The dialog title and four-event tape assertions pass. The production runtime compatibility suite and full Pascal/production runner both exited 0.
- The full run recorded 175 direct Turbo Pascal sessions, 84/84 direct-output pins, 89/89 configured Pascal-to-production comparisons, all ten integrated fixtures (238 checkpoints, 824,821 state fields, 169 logical-cycle checkpoints and 587,560 per-cycle fields), the 1,590-length high-score truncation sweep, and zero unexplained comparable mismatches. This successful run is not the final E2-11 gate; other release blockers remain open.

## Verification limits

- Evidence class: **D+DP+P**.
- This adds selected row-2, row-3, and row-8 evidence to E2-09-AC002 only. It does not cover board title editing, neighbor selection, time-limit inputs, numeric range/error edges, or the broader editor mutation and file-effect inventory. The frozen acceptance inventory is unchanged.
- The board-info route is not one of the ten E2-10 fixtures and does not satisfy E2-11's final clean-verification gate.
