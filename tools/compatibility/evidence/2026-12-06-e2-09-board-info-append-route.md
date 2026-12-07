# E2-09 `EditorEditBoardInfo` neighbor append route

**Date:** 2026-12-06  
**Status:** supplemental focused evidence; `E2-09-AC002` remains partial  
**Evidence classes:** D, S, DP, P  
**Local code source:** `fbf661281a14d7627fa0f68a6e6a48fa9686d21b` (tree `edd3de0e7d2c1b0d729983aa291c9d955a393054`)  
**Published code checkpoint:** [GitHub commit `94566240e6cf4ca8b4aeeadd1ea19f5edde02ef8`](https://github.com/kerryhigh/zzt-port/commit/94566240e6cf4ca8b4aeeadd1ea19f5edde02ef8), same tree, mapped parent `82c385fc7e1dc0b3c9fa29329fe08950dea4391e`

## Result

The direct compiled-Pascal route selects North in the original `EditorEditBoardInfo`, chooses the add-board entry through `EditorSelectBoard`, and enters the original nested `EditorAppendBoard`. Two fresh DOSBox-X sessions produced the same 64-byte raw DOS capture. Its SHA-256 is `2C05AC0E329960D0F18BF93475F608CE26017E8995EC7E43D9E30D0270A1ECB7`.

The focused Pascal-to-production comparator matched the append route on **22/22 shared state fields**. The pinned record also passed its four staged input/title assertions: expected board-info title, North selector title, one board-info step, and one selector step. The shared runtime suite passed with exit code 0, including its production-only append smoke. Unexplained differences for this route: **0**.

The captured row is:

```text
4 4 4 4 0 0 8 65 80 80 69 78 68 69 68 255 0 0 0 1 4 31 1 1 0 0
```

It records the selected North destination and appended board ID as 4; world board count and current board as 4; zero serialized length and zero stats for the new board; the eight-byte `APPENDED` name; Pascal defaults (`MaxShots=255`, dark/re-enter/time-limit false or zero); dirty state; the player tile; and the staged selector/title assertions. The entire raw DOS output, including CRLF, is pinned at [`EDBAPP.OUT`](../../pascal-compat/oracle-outputs/EDBAPP.OUT). `.gitattributes` keeps this oracle in DOS CRLF form.

## Source and production mapping

- Untouched reconstructed Pascal source: [`EDITOR.PAS`](../../../third_party/reconstruction-of-zzt/SRC/EDITOR.PAS), with `EditorAppendBoard` at lines 51–67 and the neighbor branch at lines 319–335. `GAME.PAS::BoardCreate` supplies the new board defaults.
- Direct probe entry: [`EDBINFO.PAS`](../../pascal-compat/EDBINFO.PAS) enters original `EditorLoop`; the staged `EditorEditBoardInfo` route remains compiled from reconstructed Pascal.
- The verification staging hooks in [`verify.ps1`](../../pascal-compat/verify.ps1) inject the North selector choice, set up three existing boards, and return the deterministic title `APPENDED` at the original prompt boundary. It captures the direct route to `EDBAPP.OUT`, compiles the probe once, then runs the compiled executable in two fresh DOSBox-X sessions. The staging also suppresses only the TextWindow animation delays and captures title/input assertions. No reference gameplay routine, expected output, or Pascal control flow is changed.
- Shared implementation: [`zoo_editor.c`](../../../third_party/libzoo/src/libzoo/zoo_editor.c), `zoo_editor_update_board_info` followed by `zoo_editor_append_board`.
- Production harness: [`editor_flood_fill.c`](../../runtime-compat/editor_flood_fill.c), `run_editor_board_info_append_probe`; smoke assertions: [`editor-flood-fill-smoke.js`](../../runtime-compat/editor-flood-fill-smoke.js). The production harness supplies equivalent state to the shared APIs directly. It does not emulate the Pascal editor dialog loop.
- Comparator: [`compare-editor-board-info.js`](../../pascal-compat/compare-editor-board-info.js), with the captured `EDBAPP.OUT` as its final optional argument.
- The Pascal source file hashes are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256); the source tree was not modified by this probe.

## Verification commands and scope limits

The successful focused comparison used the staged direct-Pascal `EDBINFO.OUT`, `EDBTIME.OUT`, `EDBNEI.OUT`, `EDBTITL.OUT`, `EDBCAN.OUT`, `EDBLIM.OUT`, `EDBOOR.OUT`, and `EDBAPP.OUT` files plus the built shared editor harness:

```powershell
node tools/pascal-compat/compare-editor-board-info.js `
  build/pascal-compat-verification/EDBINFO.OUT `
  build/runtime-compatibility/editor_flood_fill.wasm `
  build/pascal-compat-verification/EDBTIME.OUT `
  build/pascal-compat-verification/EDBNEI.OUT `
  build/pascal-compat-verification/EDBTITL.OUT `
  build/pascal-compat-verification/EDBCAN.OUT `
  build/pascal-compat-verification/EDBLIM.OUT `
  build/pascal-compat-verification/EDBOOR.OUT `
  build/pascal-compat-verification/EDBAPP.OUT
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

Toolchain: Borland Turbo Pascal 5.5 (local proprietary dependency, not redistributed); DOSBox-X 2022.09.0; Node.js v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WASM harness.

The first full `tools/pascal-compat/verify.ps1` rerun exited 1 at the 30-second DOSBox-X watchdog while compiling and running EDBINFO in one session. After splitting compile and run, a later full attempt passed EDBINFO in two fresh sessions and repeated the EDBAPP raw hash, then stopped at SCROLLTH's pin-hash guard. The direct capture was 1,849 raw DOS bytes with SHA-256 `452CA9BBF44FA961CD12868CFD05CB102AF0CE176283F15735891C882CA7E24B`; the checked-in oracle is intentionally stored as 1,847 LF-normalized bytes with SHA-256 `20F51D7EDA2528242CC8B24609AEE4EBEC681CCC449606CEBED9975076773B16`. All 1,849 capture bytes become exactly the pinned bytes after CRLF-to-LF normalization, so this was a verifier line-ending bug, not a Pascal/production discrepancy. The verifier now hashes the LF-normalized pin while retaining the raw direct output and the existing line-level comparison. After the hash guard was corrected to normalize only the checked-in pin, the focused `-ScrollTouchOnly` runner completed with exit code 0. It compiled and ran the direct Turbo Pascal probe, passed the runtime suite, and matched 2/2 title/line cases, 522/522 logical sound-queue fields (40/40 active bytes), 9,782/9,782 ordered cell events (39,128/39,128 event fields), and 8,000/8,000 final screen bytes. The full runner has not been rerun after this correction; this record earns no full-runner, clean-suite, integrated-fixture, acceptance-closure, or blocker-closure credit.

This is one additional selected editor route only. It does not verify every board-info or editor mutation, full serialized `.ZZT`/`.SAV` bytes for this route, allocator failure, or the integrated ten-fixture gameplay corpus. No acceptance case or fixture was added; `E2-09-AC002` remains partial and the frozen inventory denominator is unchanged.
