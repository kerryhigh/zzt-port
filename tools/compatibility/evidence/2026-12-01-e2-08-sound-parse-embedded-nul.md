# E2-08 AC003: SoundParse embedded NUL inputs

**Result:** direct compiled Turbo Pascal 5.5 and the bounded production parser match for three length-prefixed strings containing embedded NUL bytes. The focused parser matrix now matches **31/31 cases**, **31/31 result lengths**, and **649/649 output bytes**. E2-08-AC003 remains partial; this routine-level comparison does not add integrated replay, clean-suite, or blocker-closure credit.

## Behavior and production boundary

`SOUNDS.PAS::SoundParse` loops while `Length(input) <> 0` and advances one short-string byte for unrecognized input. An embedded `#0` is therefore ignored as a character and parsing continues to later bytes. The added direct Pascal rows verify: `C,#0,D#` produces `[48,1,51,1]`; `#0,C` produces `[48,1]`; and `C,#0,D,#0,E` produces `[48,1,50,1,52,1]`.

The old LibZoo parser accepted a NUL-terminated C string and could not represent those input bytes. `zoo_sound_parse_n` now receives the byte length explicitly, caps it to the Pascal short-string limit, continues over embedded NUL bytes, and bounds output by both the caller's buffer and Pascal's 255-byte result limit. The existing `zoo_sound_parse` wrapper retains the NUL-terminated interface used by production `#PLAY` and other current callers.

`OOP.PAS::OopReadLineToEnd` itself stops when `OopChar = #0`, before calling `SoundParse`; consequently, embedded bytes after NUL are not reachable through a `#PLAY` script line. That existing gameplay behavior is unchanged. The explicit-length entry point models the standalone Pascal routine's full input contract without changing the OOP line reader.

## Verification

- Direct compiled-Pascal differential: **31/31 cases**, **424 input bytes**, **649 parsed bytes**, and 31 result lengths matched. Output: [`2026-12-01-e2-08-sound-parse-embedded-nul.out`](2026-12-01-e2-08-sound-parse-embedded-nul.out), 3,164 bytes, SHA-256 `AAB899D20843392A92F3800C4E55689D20D173D853C11A599A59595197EDFD7D`.
- The focused runtime suite exited 0. Its deterministic C-vs-Pascal-model parser checks cover 5,007 inputs, including embedded NUL inputs; direct parser regressions check embedded NUL continuation and the separate 255-byte output boundary.
- The real OOP `#PLAY`-to-SoundQueue differential was rerun after the parser refactor and remains **6/6 cases, 337/337 fields**; no embedded-NUL behavior is attributed to this gameplay route.
- Commands used:

```powershell
tools/pascal-compat/verify.ps1 -SoundParseOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'

tools/pascal-compat/verify.ps1 -SoundPlayOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

Both commands exited 0. The first invokes the full production runtime compatibility suite before compiling, running, and comparing the focused Pascal probe.

## Evidence class and provenance

- **D:** `SNDPRB.PAS` calls the untouched `SOUNDS.PAS::SoundParse` compiled by Borland Turbo Pascal 5.5. The only probe intervention is `SoundUninstall` after unit initialization to restore the DOS timer vector; no gameplay/parser semantics are patched. The original `SOUNDS.PAS` SHA-256 is `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378`.
- **DP:** each numeric input byte, including zero, is staged in the production WASM memory and passed with its explicit length to `zoo_sound_parse_n`; all output bytes and result lengths are compared against the direct Pascal file.
- **P:** runtime regressions verify the two embedded-NUL routes, the 255-byte truncation boundary, and 5,007 deterministic parser inputs against the production C implementation.
- **S:** the continuation past `#0` follows the source's length-based loop and default `AdvanceInput` branch. Its inaccessibility through OOP `#PLAY` follows `OopReadLineToEnd`'s explicit `OopChar <> #0` stop condition.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2026.10.01 (executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262AC94C7D11971D3`); Node.js `v22.19.0`; Python `3.13.7`; Android NDK `27.2.12479018`, Clang `18.0.3`.

This resolves the direct SoundParse embedded-NUL question without adding an acceptance ID or changing acceptance status. Gameplay-wide sound producer ordering and remaining AC003 coverage stay open.
