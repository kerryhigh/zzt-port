# E2-09: ZZT.DAT-backed text-window resource route

**Date:** 2026-12-03  
**Evidence classes:** D, S, DP, P  
**Related frozen cases:** E2-09-AC001, AC002, AC004, AC005 (all remain partial)

## Result

The shared `zoo_window_open_file` path now reads a packaged help entry from the original `ZZT.DAT` resource container when the caller does not request the external-only `*` route. It lazily reads the 1,322-byte Pascal resource header, compares names case-insensitively, scans the complete entry list so the last duplicate wins, seeks to the selected offset, and reads Pascal short-string lines. The terminal `@` record is retained as an empty final line, matching `TXTWIND.PAS`.

The focused direct compiled-Pascal / production comparison matched **14/14 captured bytes**. The probe contains two `RESOURCE.HLP` entries and opens `resource.hlp`; the captured second entry is `SECOND`, followed by an empty record and the empty line created from the `@` terminator. The cached header reports two entries, the route opens `ZZT.DAT` twice (header, then selected body), and final `IOResult` is zero.

Pinned `TWDAT.OUT` is 14 bytes with SHA-256 `A24F81EB60190BA7187C7C09BF96CEC31EA43E2181F535E625472B9CF0A193C0` and bytes:

```text
00 03 00 02 00 06 53 45 43 4F 4E 44 00 00
```

The initial comparator run found a stale test assertion expecting one header entry even though the strengthened fixture contained two. The Pascal bytes already showed the intended second duplicate. The assertion was corrected to expect two; the repeat run then passed its pinned-output check and the production comparison. No oracle output was changed to fit production.

## Direct Pascal setup and interventions

`tools/pascal-compat/TWDAT.PAS` compiles against the untouched reconstructed `TXTWIND.PAS`. It builds a synthetic `ZZT.DAT` using Pascal's own `TResourceDataHeader` record, writes two duplicate names at distinct offsets, and encodes each record as a Pascal short string. It sets `ResourceDataHeader.EntryCount` back to zero to exercise the original lazy-load path, invokes `TextWindowOpenFile('resource.hlp', state)`, and captures the entry count and resulting line lengths/bytes. The probe changes no reference gameplay or text-window semantics; its setup, file creation, and capture are separate Pascal fixture code.

The verifier compiled and ran the probe in **two fresh DOSBox-X sessions**. Both runs produced the pinned 14-byte file. The output remains a raw binary oracle, with no text conversion or newline normalization.

## Production and platform verification

- `tools/pascal-compat/verify.ps1 -TextWindowFileOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'`: exit 0; the resource probe repeated across two fresh sessions, the existing focused text-file probes passed, and the production runtime suite passed.
- `tools/pascal-compat/compare-text-window-resource.js`: exit 0; 14/14 bytes matched, with production metadata assertions for two opens, two entries, successful open, no path mismatch, and `IOResult=0`.
- `tools/runtime-compat/verify.ps1`, run by the focused verifier: exit 0; the production regression asserts the same duplicate-last result and line sequence.
- `windows/build.ps1`: exit 0; native Windows executable built and CTest passed **3/3** (`win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, and `win32_pcm_pascal_drum_timing`). MSVC emitted an existing size-to-`int16_t` conversion warning in `zoo_window.c:97`, outside the added resource parser.
- `gradlew.bat assembleDebug`: exit 0 for Android `arm64-v8a` and `x86_64`. The build printed the existing SDK XML-version and Android metrics-permission warnings.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android Gradle 8.11.1 / NDK 27.2.12479018; Visual Studio 2022 MSBuild 17.14.19.

## Scope limits

This route verifies one valid resource header and two valid duplicate short-string entries. It does not establish behavior for missing or truncated `ZZT.DAT`, entry counts outside the 24-slot table, invalid offsets, incomplete short-string payloads, malformed `@` records, allocation failure, or every packaged help entry. Such malformed cases may reach Pascal uninitialized-memory behavior and need controlled histories before a differential can classify them. External `.HLP` loading and missing-file behavior have separate focused records.

No acceptance inventory row was added or marked complete. The frozen 54-case denominator is unchanged; E2-09 remains open. This focused work gives no integrated fixture or clean-suite credit and does not close a release blocker.
