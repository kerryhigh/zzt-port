# E2-09 supplemental: TextWindowEdit CP437 byte preservation

Date: 2026-12-03  
Blocker: E2-09  
Related frozen cases: E2-09-AC002, E2-09-AC004, and E2-09-AC005  
Evidence class: D + S + DP + P  
Result: passed focused direct-Pascal/shared-engine comparison; acceptance statuses remain partial.

## Scope and source behavior

This focused route starts with a text line containing CP437 bytes `0x80`, `0x82`, and `0xFF`. The deterministic key tape moves right, inserts `0xFF`, and exits with Escape. The original `TXTWIND.PAS::TextWindowEdit` result is one line containing `0x80, 0xFF, 0x82, 0xFF`; the existing high-bit bytes and the inserted byte are preserved exactly.

The direct probe calls the untouched reconstructed source `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS`, SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`. `EDTBRCH.PAS::CaptureTextWindowCp437` seeds the original `TTextWindowState` with `TextWindowAppend`, injects only the deterministic key tape through the staged `InputUpdate` hook, and records the final line count, length, and byte ordinals. Screen output is suppressed. The compiled Pascal editor semantics and operation order are not patched.

## Results

- `tools/pascal-compat/oracle-outputs/EDTCP437.OUT` is a 21-byte raw DOS CRLF output with SHA-256 `3685F84426CF0E502189BB06AF3687D815BE63873273029645DE8658A6C88BAC`. Its row is `1 4 128 255 130 255`.
- Two focused invocations each repeated the output in two fresh Turbo Pascal 5.5/DOSBox-X sessions: **4/4 sessions** matched the pinned bytes.
- The direct Pascal/shared LibZoo comparison matched all six line-count, length, and byte fields in each invocation: **6/6 per run**, **12/12 field observations total**, with one distinct route repeated twice.
- The production-only smoke assertion confirmed the same six final values on both runs. The full runtime compatibility suite passed in both invocations (exit 0).
- No unexplained mismatch or production engine change resulted. This adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WASM harness; Node v22.19.0; Python 3.13.7.

Code checkpoint: local `3dba00bd4e436d3c3ce52600b237548fcd8f7a98`, tree `97557bd9e883ff6ab1b6f5328eda44d7861a6fdf`; published integration commit `33675a1182b731c3cba98e2097b93768bc916ff3` has the same tree and is a fast-forward child of the previous published checkpoint.

## Limits

This checks one insertion location and three high-bit byte values. It does not cover all CP437 input bytes, other cursor positions, overwrite/delete behavior, malformed editor state, allocation failures, other editor mutations, or integrated gameplay. E2-09 AC002, AC004, and AC005 remain partial. The frozen 54-case inventory is unchanged. No full clean suite, integrated-fixture, or frontend build is claimed.
