# E2-09 TextWindowEdit Escape from an empty window

Date: 2026-12-03  
Blocker: E2-09  
Related frozen cases: E2-09-AC002 and E2-09-AC004  
Evidence class: D + S + DP + P  
Result: passed focused direct-Pascal/shared-engine comparison; no acceptance case or blocker closed.

## Scope and source behavior

This supplemental check follows the original `TXTWIND.PAS::TextWindowEdit` route with an initially empty `TTextWindowState` and one Escape key. The Pascal routine first appends an empty editing line, enters its normal key loop, then disposes the last blank line after Escape. The final `LineCount` is zero.

The original source is the untouched reconstructed file `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS`, SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`. The direct probe calls that compiled Pascal routine. A clean staging copy supplies one deterministic Escape through the `InputUpdate` test hook and suppresses screen writes with `QuietWrite`; the inline trace records state after the original key dispatch, before Pascal's final blank-line cleanup. No reference gameplay/editor semantics were patched.

## Results

- `tools/pascal-compat/oracle-outputs/EDTEMPT.OUT` is an 18-byte raw DOS CRLF capture with SHA-256 `8EBF4C7A023F5BBC812114526B3C1DB5CE594EFF45240C15D76E66CC22418387`. It records `[1, 27, 1, 1, 1, 1, 0, 0]`: one Escape checkpoint, line/cursor position 1, insert mode enabled, one empty line before routine cleanup, and zero lines after cleanup.
- Two successful focused runs each repeated the capture in two fresh Turbo Pascal 5.5/DOSBox-X sessions. All four sessions matched the pin.
- The focused Pascal/shared-engine comparator matched the final line-count field **1/1** on each run. Shared `zoo_window_edit_begin` starts with one empty line; `zoo_window_edit_key(Escape)` returns with zero lines and an inactive edit state.
- The production-only smoke check passed all three lifecycle fields `[1, 0, 0]` (line count after begin, line count after Escape, active flag). The complete runtime compatibility suite passed in both focused runs (exit 0).
- Existing line-count, 42-byte, Scroll branch, and 23-key trace comparisons also passed in both runs.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WASM harness; Node v22.19.0; Python 3.13.7.

Code checkpoint: local `1c4e4cba8abae3849738059982f7bfd5f06bdf6a`, tree `c10866adcc4a0d9047d4f2afaf2386cb429c049f`; published integration commit `9884bb041540e1dca4726f4ba300f61417d1b305` has the same tree and is a fast-forward child of the previous published checkpoint.

## Limits

This verifies only immediate Escape on an initially empty editor document and the final line count. It does not verify cancel semantics, other keys on empty text, empty-file handling, failure allocation paths, remaining editor operations, or integrated gameplay. E2-09 remains open; AC002 and AC004 remain partial. The frozen 54-case inventory is unchanged. No clean-suite, integrated-fixture, platform frontend build, or blocker-closure credit is claimed.
