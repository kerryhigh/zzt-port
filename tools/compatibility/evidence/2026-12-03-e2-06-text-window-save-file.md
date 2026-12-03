# E2-06: TextWindowSaveFile byte compatibility

Date: 2026-12-03  
Evidence classes: D + S + DP + P  
Result: focused output differential passed; E2-06 remains open.

## Reference behavior

The untouched reconstructed `TXTWIND.PAS` `TextWindowSaveFile` routine assigns the exact supplied filename, calls `Rewrite`, then writes each `string[50]` line with `WriteLn`. On DOS this produces the line bytes followed by CRLF, including for an empty line and the final line. A zero-line state creates a zero-byte file. The probe does not modify Pascal source semantics; it calls this routine and reads the produced file in binary mode.

## Direct-Pascal corpus

`tools/pascal-compat/TWSAVE.PAS` creates six ordinary states and one controlled failed-open state:

1. Zero lines.
2. One ASCII line.
3. An empty line followed by `B`.
4. CP437 high bytes with an embedded NUL.
5. A full 50-byte line.
6. Embedded CR/LF bytes within a line.
7. An empty state saved to a path under a missing directory; the original routine silently fails at `Rewrite`, and no output file can be read.

Two separate fresh DOSBox-X sessions produced byte-identical output. The original six-case success-only capture is retained as `tools/pascal-compat/oracle-outputs/TWSAVE.OUT` (95 bytes; SHA-256 `F181CBAD25F349B09FE317B9C41E2F460529892E336AA7FFA95ACABD177AFD08`). The expanded seven-case capture is `tools/pascal-compat/oracle-outputs/TWSAVF.OUT` (99 bytes; SHA-256 `DC2F831D13A328F65AE9E6D4C899AE10E5663DBA33C33A1413364F0841EF0225`). Turbo Pascal 5.5 compiled the probe against the untouched reconstructed units; the probe only turns off runtime I/O exceptions so it can record the failed open, and it changes no gameplay or file-writing semantics.

## Shared implementation and differential

`zoo_window_save_file` in `third_party/libzoo/src/libzoo/zoo_window.c` opens the exact supplied path in `MODE_WRITE`, checks the handle's open status, writes explicit line-length bytes (so embedded NUL and CP437 bytes survive), and writes DOS CRLF after every line. The `zoo_io_handle.opened` flag distinguishes a failed open from a valid zero-byte file. The production test in `tools/runtime-compat/window_file.c` runs the shared function through a recording file driver and a failed-open handle.

The direct-Pascal/shared comparison passed 7/7 cases, including the failed-open result; all 71 normal saved-file bytes matched, and all seven filenames and `MODE_WRITE` routes matched. The complete runtime compatibility verifier passed, including the text-file smoke (11 load routes and 7 save routes).

## Remaining limits

The shared API now distinguishes successful empty-file creation from failed open, but it does not expose Turbo Pascal's numeric `IOResult` or report flush/close errors. Short writes are detected; production closes the handle for cleanup, while Pascal exits on the first failed `WriteLn` without calling `Close`. Direct disk-write-failure behavior, editor `.HLP` dispatch, text editing, `TextWindowOpenFile` to save round trips, and `ResourceDataHeader` fallback remain unverified. These limits keep E2-06 acceptance cases partial; this work receives no integrated fixture, clean-suite, or blocker-closure credit.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -TextWindowFileOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The runner compiles with Borland Turbo Pascal 5.5, executes the probe twice in fresh DOSBox-X 2022.09.0 sessions, builds the shared runtime harness with Android NDK 27.2.12479018 / Clang 18.0.3, and compares the result with the pinned oracle.
