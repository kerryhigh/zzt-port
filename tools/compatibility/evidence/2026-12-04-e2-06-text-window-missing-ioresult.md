# E2-06 — Missing external .HLP IOResult differential

**Status:** the missing-file IOResult subcase is verified as D+DP+P. E2-06-AC002 and the E2-06 blocker remain partial. No acceptance case or integrated replay fixture is added.

## Direct reference and production paths

The reconstructed TXTWIND.PAS TextWindowOpenFile routine is unchanged (SHA-256 F389F2E73FC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A). The checked-in TWMISS.PAS probe selects the external-file branch by setting ResourceDataHeader.EntryCount to -1, calls the original TextWindowOpenFile, and captures both LineCount and the IOResult returned by the original runtime call. The probe does not replace or patch gameplay code.

Two fresh Turbo Pascal 5.5 / DOSBox-X runs produced identical four-byte TWMISS.OUT records: 00 00 67 00, meaning zero lines and IOResult 103. The output matches the pinned oracle (SHA-256 B7979B30C698FA3B1AFA487737A18CABCA0978EEFF039C9812B4C5447D993A2B). The paired TWFILE.PAS corpus also repeated identically in two fresh sessions.

The shared production zoo_window_open_file path already reports the DOS-compatible 103 through zoo_io_result. The updated direct comparator reads the result captured from the actual production call and compares it to the four-byte Pascal record. It also checks the next production zoo_io_result read clears the result to zero. This follow-up changes only test comparison coverage; the engine implementation is unchanged.

## Verification result

- Ten populated-file routes and all 15 line records match the direct Pascal captures.
- The absent external file returns zero lines and IOResult 103 on both Pascal and production paths: 1/1 comparison.
- Production IOResult is cleared to zero on its next read; this is a P-only assertion.
- All 11 normalized filename routes match.
- The focused Pascal runner completed with exit code 0, including four fresh direct sessions and one production runtime-suite run. The updated node comparator completed with exit code 0.
- Unexplained differences: zero.

Evidence classes: **D** for the two repeated compiled-Pascal sessions; **S** for the preserved source operation order and IOResult call; **DP** for the exact captured value comparison; **P** for the consumed-result clearing assertion and runtime suite. The follow-up closes only the previous comparison gap. Other ResourceDataHeader entry, fallback, malformed-offset cases and the broader E2-06 allocation, alias, editor, and file-operation matrices remain open. No E2-10, clean-suite, or blocker-closure credit is claimed.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowFileOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
node tools/pascal-compat/compare-text-window-files.js build/pascal-compat-text-window-files/TWFILE.OUT build/pascal-compat-text-window-files/TWMISS.OUT build/runtime-compatibility/window_file.wasm
```

Toolchain and artifacts: Turbo Pascal 5.5; DOSBox-X metadata version 2022.09.0; Node.js v22.19.0; comparator SHA-256 9618F1FF6E998C2D497C0F2017C2000754A21153CB02D10C180347BE1E1C1C9D; production WebAssembly harness SHA-256 91E4E73A1CCCAFB821D6BF10C0ECA705CC160B3148314358180BE38E919A83C2. The proprietary compiler and emulator binaries are not included.
