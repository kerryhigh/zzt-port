# E2-09 TextWindowEdit 42-character line limit

Date: 2026-12-03  
Blocker: E2-09  
Related frozen cases: E2-09-AC002 and E2-09-AC004  
Evidence class: D + S + DP + P  
Result: passed focused direct-Pascal/shared-engine differential; no acceptance case or blocker closed.

## Scope

This supplemental probe verifies the original `TextWindowEdit` line-cap branches at the existing 50-column text-window width. `TXTWIND.PAS::TextWindowEdit` allows printable input while `charPos < TextWindowWidth - 7`, and insert mode adds a byte only while the current line is shorter than `TextWindowWidth - 8`. At width 50, the line limit is 42 bytes. The probe covers three routes:

1. Start with 41 `A` bytes; move to the end and insert `B`. The result is 41 `A` bytes followed by `B` (length 42).
2. Start with 42 `A` bytes; move to the end and insert `B` in insert mode. The insertion is refused and the line remains unchanged (length 42).
3. Start with 42 `A` bytes; toggle insert mode off, move to the final byte, and type `B`. The last byte is overwritten and the length remains 42.

The key tapes use only the staged `InputUpdate` deterministic-input hook. Screen writes are suppressed with `QuietWrite`; the compiled Pascal `TextWindowEdit` implementation and its operation order are unchanged. The oracle source remains the untouched reconstructed file at `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS`, SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.

## Results

- The captured oracle `tools/pascal-compat/oracle-outputs/EDTLEN.OUT` is 402 bytes with SHA-256 `1384D1E9ECD1E915AEDF77AE15EF0C87EEAEE135CBAEF3EAA2FA700D59BF2B39`. Its raw DOS CRLF bytes are retained by the `.gitattributes` rule.
- Two successful focused verifier invocations each ran two fresh Turbo Pascal 5.5/DOSBox-X sessions. All four sessions produced the same three-case output; both invocations also passed the pinned-oracle check.
- The production comparator exercised shared `zoo_window_edit_begin` and `zoo_window_edit_key`; **135/135 fields** matched for the three cases on each run, with zero unexplained differences.
- The production-only smoke assertions separately checked the expected 42-byte append, refused insert, and overwrite results. The complete runtime compatibility suite passed in both verifier invocations (exit code 0).
- The existing 1,023/1,024-line boundary still matched 14/14 fields, and the existing per-key trace still matched 23/23 key checkpoints and 4,807/4,807 state fields.

An initial harness draft used `TextWindowAppend` once per `A`, which correctly created multiple lines and made the comparator report a 41-line fixture. The harness was corrected to append one assembled 41- or 42-byte string before the successful runs. This was a fixture-construction error, not an engine mismatch, and caused no production engine change.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused runner compiles `tools/pascal-compat/EDTBRCH.PAS` against the staged reconstructed Pascal units, captures `EDTLEN.OUT` twice in fresh DOSBox-X sessions, compares it to the pin, builds the shared runtime harness, runs the runtime suite, and runs the Pascal/production comparators.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WASM harness; Node v22.19.0; Python 3.13.7.

Code checkpoint: local `ab0ebc809475b7ec39efea1365f31217afbcefb2`, tree `7add296cb6c89ff406bb25012c0edaf01edea398`; published integration commit `ecb24b5ddc2adf4908b72ea58676269fd48ea7b6` has the same tree and is a fast-forward child of the prior published checkpoint.

## Limits

This is selected line-cap evidence only. It does not cover all TextWindowEdit keys, cursor positions, CP437 edge bytes, malformed states, allocation failures, all text-window file operations, or complete editor/gameplay integration. E2-09 remains open; E2-09-AC002 and E2-09-AC004 remain partial. The frozen 54-case inventory is unchanged. No integrated replay fixture, clean-suite, Windows/Android frontend build, or blocker-closure credit is claimed.
