# E2-09 Passage board-selection route

## Result

The selected Passage stat update matches the shared LibZoo implementation on **10/10 fields** in each of **2/2 direct differential runs**. The pinned Pascal capture repeated identically in **4/4 fresh DOSBox-X sessions**. The focused production regression passed in **4/4 runtime-suite executions**. No unexplained mismatch remains after correcting two test-harness issues described below.

This is one selected existing-board route. It does not complete E2-09-AC002 or E2-09-AC004, add an acceptance ID, earn integrated-replay or clean-suite credit, or close a release blocker.

## Direct compiled-Pascal probe (D)

- Untouched reference routine source: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- Source-derived Passage parameter metadata: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:1691`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Probe: `tools/pascal-compat/EDBOARD.PAS`, SHA-256 `5b46b9b351bcca39c9f606beb546c66f6407b88798c59868133c2a6864b847ab`, 428 bytes.
- Pinned capture: `tools/pascal-compat/oracle-outputs/EDBOARD.OUT`, SHA-256 `86f556d72f4a4e656d0eed7cc2b763602eb9d46e72c31db49875d182a2fb0cdd`, 30 bytes.
- Captured fields, in order: stat `P1/P2/P3/StepX/StepY`, Passage defaults `P1/P2/P3/StepX/StepY`, board count, current board.

```text
31 42 2 0 1 11 22 2 -1 0 2 1
```

The staged verification copy runs `EditorLoop` through the original `EditorEditStat`, `EditorEditStatSettings`, and `EditorSelectBoard` path. Its deterministic text-window key tape is Enter, Down, Enter. The controlled setup contains two boards, starts on board 1, and selects existing board 2 for the Passage P3 field. The capture confirms board count/current board remain 2/1. The staging hook supplies only the key tape and captures the fields after the original routine returns; it does not change Pascal gameplay or editor mutation code. The same 30-byte output was observed in two fresh DOSBox-X sessions for each of two focused runner invocations.

Reproducible focused command (configure paths for the local TP 5.5 and DOSBox-X installations):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatBoardOnly -PascalToolchain '<Turbo Pascal 5.5 toolchain>' -DosboxExecutable '<DOSBox-X executable>'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; proprietary and not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3.

## Source-derived mapping (S)

`EditorSelectBoard` in `EDITOR.PAS` builds a text-window list and returns the chosen board ID. E2-09 excludes the selector's menu drawing and physical input adapter. The selected ID's state effect is in scope: the surrounding `EditorEditStatSettings` route applies it to the Passage stat through the shared editor semantic API. `ELEMENTS.PAS:1691` supplies the Passage parameter-name metadata used by the focused production fixture. This source mapping covers only the selected existing-board path and does not claim all selector branches, append/new-board behavior, or cancellation.

## Production differential (DP)

- Shared implementation exercised: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_stat`.
- Comparator: `tools/pascal-compat/compare-editor-stat-board.js`, SHA-256 `bc339532907cfe8cc306bd29a9886b1c37dbbfd21a9bfcea72117570a5e5d9ce`.
- Each of two comparator invocations matched the ten stat/default fields (20/20 field observations total) and checked board count/current board stayed 2/1.
- Both comparison invocations exited 0.

## Production-only regression (P)

`tools/runtime-compat/editor_flood_fill.c::run_editor_update_stat_board_checks` exercises the shared `zoo_editor_update_stat` implementation and its production capture. The focused runtime compatibility suite passed four recorded executions. The focused WebAssembly artifact was 38,103 bytes (SHA-256 `4fd2345cc838f8e308cba750bab6072482f655b0b655d821842a4f3f75b4586b`). This P evidence confirms the production regression runs; it is not an additional Pascal comparison or an integrated gameplay fixture.

## Harness corrections and limits

The first production check omitted the source-derived Passage parameter-name metadata from its hand-authored C fixture; the metadata was added from `ELEMENTS.PAS:1691`. An early Pascal capture also concatenated two adjacent values (`0 21`); the staging capture delimiter was corrected. Both were test-harness defects. No Pascal semantics or production gameplay code was changed to make the outputs agree.

The selected route does not cover every editor operation, selection result, append/cancel path, malformed or limit case, editor serialization effect, or full integrated editor/gameplay scenario. E2-09-AC002 and E2-09-AC004 remain partial. This result does not change the frozen acceptance denominator or any full-suite totals.
