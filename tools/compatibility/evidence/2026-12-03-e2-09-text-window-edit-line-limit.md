# E2-09 supplemental: TextWindowEdit line-count cap

## Result

The original compiled Pascal `TextWindowEdit` accepts Enter when the document has 1,023 lines, creating line 1,024, and ignores Enter when the document already has 1,024 lines. The two final snapshots repeated in two fresh DOSBox-X sessions and matched the shared LibZoo implementation on **14/14 selected line-count/content fields** across both cases. The shared runtime compatibility suite passed.

This is one verified line-count limit branch, not complete editor compatibility. No frozen acceptance case or status changed; E2-09-AC002, AC004, and AC005 remain partial. This adds no clean-suite, integrated-fixture, or blocker-closure credit.

| Initial lines | Final lines | Line 1 length/byte | Line 2 length/byte | Last line length/byte |
| ---: | ---: | ---: | ---: | ---: |
| 1,023 | 1,024 | 0 / 0 | 1 / 65 (`A`) | 1 / 65 (`A`) |
| 1,024 | 1,024 | 1 / 65 (`A`) | 1 / 65 (`A`) | 1 / 65 (`A`) |

## Direct compiled-Pascal evidence (D)

- `tools/pascal-compat/EDTBRCH.PAS::CaptureTextWindowEditLimits` initializes a real `TTextWindowState`, appends 1,023 or 1,024 one-byte `A` lines with the original `TextWindowAppend`, installs the deterministic Enter/Escape input tape, and calls the original `TextWindowEdit` routine. The probe then captures line count and selected line contents before freeing the state.
- The existing branch probe still enters the real Scroll editor route through `EditorLoop`; the additional limit cases directly call `TextWindowEdit` so the test can begin at both capacity boundaries without 1,024 keyboard events.
- A clean staging copy adds only the deterministic `InputUpdate` tape hook. `QuietWrite` suppresses DOS screen writes for the probe. No Pascal gameplay or editor mutation code is changed.
- Two fresh DOSBox-X sessions produced the same 51-byte CRLF capture, pinned at `tools/pascal-compat/oracle-outputs/EDTLMAX.OUT` (SHA-256 `A248B9604F48DA73286F4D0296A09F7DD05EAFCA6AEF7B6180CBF1E9D4E1B603`).
- The reference `TXTWIND.PAS` remains untouched; its recorded source SHA-256 is `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.

## Source-derived mapping (S)

`TXTWIND.PAS` defines `MAX_TEXT_WINDOW_LINES = 1024`; the Enter branch splits the current line only when `LineCount < MAX_TEXT_WINDOW_LINES`. The capture confirms the observable result at both sides of that comparison. These cases do not verify every intermediate cursor position or every line pointer independently.

## Production differential (DP) and regression (P)

- `tools/pascal-compat/compare-text-window-edit-limits.js` compares the direct output with `zoo_window_edit_begin` and `zoo_window_edit_key` in shared LibZoo. Both capacity cases match all 14 selected fields; the comparator reports zero unexplained differences.
- `tools/runtime-compat/editor_flood_fill.c::run_text_window_edit_limit_checks` exercises the production text-window editor with the same 1,023- and 1,024-line initial states. A dedicated bounded test allocator gives this large document probe enough space without changing the existing editor test harness allocator limits.
- `tools/runtime-compat/text-window-edit-limits-smoke.js` asserts both expected shared-engine snapshots. It runs from `tools/runtime-compat/verify.ps1`; the full focused runtime verifier exited 0 both standalone and within the Pascal-focused command.
- Commands (both exited 0):

  ```text
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
  ```

- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WASM test; Node v22.19.0; Python 3.13.7.

## Remaining limits

The comparison samples line 1, line 2, and the last line rather than serializing every line in the document. Per-key cursor and line-position checkpoints, line-length limits, empty-window Escape, malformed editor state, allocation-failure behavior, CP437 edit bytes, and the rest of the finite E2-09 mutation inventory remain open. No Windows or Android frontend build was run for this test-harness-only checkpoint; no shared engine implementation file changed.

## Checkpoint provenance

The probe and regression are local commit `815738d7193b2e50eba9948f2e11dab1070b91b5`, tree `e6e47d418f1e2e8238fb6d4df647314187fb44f6`, parent `7276df1ce4553781fbb4696c9156a27822e1005e`. The connected GitHub integration published the same tree as [`b328b7a1cd0e93b598a9335a5d9abfef134644d2`](https://github.com/kerryhigh/zzt-port/commit/b328b7a1cd0e93b598a9335a5d9abfef134644d2), parented to the previously published checkpoint `ef5fea61ec3ecd18f996d2ddeef17527b93b353c`.
