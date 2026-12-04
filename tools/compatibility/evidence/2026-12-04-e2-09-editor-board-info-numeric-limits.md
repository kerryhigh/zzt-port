# E2-09: EditorEditBoardInfo legal numeric limits

**Result:** the original compiled Pascal route accepts the legal endpoints tested for both board properties: `MaxShots=255`, and signed `TimeLimitSec=-32768` and `32767`. Two independent fresh DOSBox-X sessions produced identical output. The shared LibZoo comparison matched all nine board-info state fields across the three routes. This is supplemental **D+DP+P+S** evidence for **E2-09-AC002**; AC002 remains partial, the frozen inventory remains 54 cases, and no acceptance case or blocker closes.

## Captured routes

The probe enters the original nested `EditorEditBoardInfo` routine through `EditorLoop`, selects row 2 for the shot limit and row 9 for both time-limit endpoints, and supplies each value at the existing `SidebarPromptString` prompt boundary. Each route then exits through the original text-window input path. The raw `EDBLIM.OUT` values are:

```text
255 0 1 2 0 255 -32768 0 2 0 255 32767 0 2 0
```

Each five-value group contains `MaxShots`, `TimeLimitSec`, `wasModified`, input-step count, and wrong-title flag. The row-2 update marks the board modified; both row-9 updates preserve the original false dirty flag. All three routes assert two input steps and the expected “Board Information” title. The production comparator checks the first three values in each group: 3/3 routes and 9/9 state fields. The six title/input assertions are checked directly against the staged Pascal run.

## Direct compiled-Pascal evidence

- Untouched reference files: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1`; `GAMEVARS.PAS`, SHA-256 `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`. `TBoardInfo.MaxShots` is a Pascal `byte`; `TimeLimitSec` is an `integer`.
- Probe program: `tools/pascal-compat/EDBINFO.PAS`, SHA-256 `FEB07747A8D037A39B2461A28DF0A72F9B07F25B16547B1F0318FC6FC6134E57`. The verifier stages deterministic input at the original menu and numeric-prompt boundaries; the Pascal mutation statements and operation order are not changed.
- Two fresh Turbo Pascal 5.5 / DOSBox-X 2022.09.0 sessions repeated the 46-byte raw DOS capture. SHA-256: `81A3F953017A1E470E08EB1303593D229606EBCB74716429E2C75E4D2D51F7E0`.
- Pinned output: `tools/pascal-compat/oracle-outputs/EDBLIM.OUT`. The file retains DOS CRLF bytes and is pinned without Git text conversion.

## Production and regression checks

Production implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_board_info`; the real shared probe is `tools/runtime-compat/editor_flood_fill.c::run_editor_board_info_limits_probe`; `tools/pascal-compat/compare-editor-board-info.js` performs the direct comparison. The focused runtime compatibility suite passed after the pin (exit 0). The full Pascal/DOSBox-X runner also exited 0: 178 direct Pascal sessions, 89/89 configured comparisons, and all ten existing E2-10 fixtures (238 checkpoints, 824,821 state fields, 169 logical cycles), with zero unexplained comparable mismatches. It reused existing build/staging directories and is not the E2-11 clean fresh-staging gate.

The test establishes these legal endpoint routes only. Invalid `Val` inputs, values beyond these storage ranges, other board-info mutations, save/reload effects, and the broader editor/gameplay integration remain open. No new acceptance ID, integrated fixture, clean-suite credit, or blocker closure is claimed.
