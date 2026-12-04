# E2-06: External text-window file loading

**Status:** supplemental direct evidence; E2-06 remains open. No acceptance case, integrated fixture, clean-suite credit, or blocker closure is claimed.

## Scope

This check covers the external-file route of the original `TextWindowOpenFile` routine and the shared LibZoo line loader. The compiled-Pascal probe sets `ResourceDataHeader.EntryCount := -1` to force the external `.HLP` route. That is controlled setup; the reference gameplay routines are not patched. A separate missing-file probe captures `IOResult` immediately after the call.

The untouched reference routine is `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS` (`TextWindowOpenFile`, source hash SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`; the complete reference hash manifest is `tools/compatibility/reference_source_hashes.sha256`). Instrumentation lives in `TWFILE.PAS`, `TWMISS.PAS`, and the verification runner.

## Direct Pascal and differential results

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowFileOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`) and DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`) were used. Each probe ran in two fresh DOSBox-X sessions. The two `TWFILE` captures were byte-identical; the two `TWMISS` captures were byte-identical.

The ten populated-file routes cover: empty file; CRLF with empty middle lines; CRLF without a trailing terminator; standalone LF as content; 60-byte line truncation to 50 bytes; CP437/high bytes and embedded NUL; extensionless `.HLP` suffixing; bare CR separators; Ctrl+Z text EOF; and lower-case filename uppercasing. Direct Pascal output is pinned at:

- `tools/pascal-compat/oracle-outputs/TWFILE.OUT` — 113 bytes, SHA-256 `C012FAA60108B563852B2C13120370A5CE697F8F3649E002BFCE035059A1B411`.
- `tools/pascal-compat/oracle-outputs/TWMISS.OUT` — 4 bytes, SHA-256 `B7979B30C698FA3B1AFA487737A18CABCA0978EEFF039C9812B4C5447D993A2B`; it records zero loaded lines and Pascal `IOResult=103` for the absent file.

The production comparator reports **10/10 populated-file routes and all 15 line records matched**. It also reports **1/1 missing-file line-count checks** and **11/11 normalized paths**. That missing-file check does not compare `IOResult`: the shared `zoo_io_handle` API has no Pascal-compatible sticky I/O result state, so the production side cannot currently expose the reference value 103. This is a known unmodeled behavior, not a passing I/O-result differential.

## Production regressions and shared builds

The shared runtime suite passed, including 11 external-file path/line captures and the production-only sort regression that verifies `zoo_window_sort` keeps explicit line-length metadata associated with each line. This P-only sorting check is counted separately from the direct D/DP comparisons.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

The same shared engine revision built for Windows and Android. Windows Release x64 built with MSVC 19.44.35215; CTest passed **3/3** (`win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, `win32_pcm_pascal_drum_timing`). `build/windows-x64/Release/ZZT.exe` is 142,336 bytes, SHA-256 `DFDDCB5E367ECA4EF222AED6B24C618F97F256296C0178A56DF45D27D5732185`. Android `assembleDebug` passed for `arm64-v8a` and `x86_64`; the APK is 1,089,214 bytes, SHA-256 `8005D22FBA97A5A7E7E411B536F002C745BCFFFE739D20045AB6CCAC95817BD1`. No Android device test is included.

## Remaining scope

- `ResourceDataHeader` lookup/fallback precedence is not exercised; this probe deliberately forces the external-file branch.
- Missing-file Pascal `IOResult=103` is not represented by the shared file API.
- `TextWindowSaveFile`, editor text edits/dispatch, write failures, and round-trip `.HLP` behavior remain unverified.
- This route does not complete text-window allocation-history boundaries or any E2-06 acceptance case. E2-06-AC002 and E2-09-AC001 remain partial; no E2-10 fixture is added.

The source and evidence checkpoint was local commit `c2e99f0a2ebb6ec5bad104ac3624d07e8a994556`, tree `e9fe70dd29bc346709a3b17faee084905ef68a88`, published through the connected GitHub integration as [`cff96d1330eaaae509f3aceb0eaa363966ef8f08`](https://github.com/kerryhigh/zzt-port/commit/cff96d1330eaaae509f3aceb0eaa363966ef8f08), with the matching tree and mapped parent `1eb1b35895d25d235cee0003dc34b82d3ad76f0b`.

## 2026-12-04 follow-up

The initial comparison above omitted the Pascal IOResult field, but the shared API was already preserving the compatible value. Two new fresh Pascal captures still produced IOResult=103, and the updated comparator now matches that value against production on the absent external .HLP route; the next production read clears it to zero. See [the focused missing-file differential](2026-12-04-e2-06-text-window-missing-ioresult.md). The separate TextWindowSaveFile byte differential is recorded in its own evidence file. This follow-up closes only the IOResult comparison gap; E2-06 remains partial.
