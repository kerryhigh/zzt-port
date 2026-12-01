# E2-08 AC003: SoundParse to timer stop boundary

**Result:** direct compiled Turbo Pascal and the shared production engine match at the maximum `SoundParse` result boundary. The parser produces 255 bytes from 128 `C` notes: 127 complete tone/duration pairs followed by a lone tone byte `48`. After consuming 127 pairs, both implementations stop on the next timer call without advancing past the lone tail. E2-08 AC003 remains partial because other gameplay sound producers and ordering/timer cases remain open.

## Compared route

The Pascal probe calls the original `SoundParse`, passes its result to the original `SoundQueue`, invokes the original `SoundTimerHandler` 127 times, captures the pending tail boundary, then invokes it once more and captures the stop state. It also retains the existing one-byte, odd/even, and zero-duration wrap cases.

The production harness calls `zoo_sound_parse_n` with the same 128 input bytes, passes all 255 output bytes to `zoo_sound_queue`, and steps the real `zoo_sound_tick` routine for 127 and then one additional logical tick. The comparator normalizes only the Pascal one-based and LibZoo zero-based cursor. It checks cursor, duration counter, playing state, queue length, and final queue byte at all ten checkpoints: **50/50 fields matched**, with no differing fields.

The two parser-boundary checkpoints are:

| Checkpoint | Calls | Pascal cursor / duration / playing | Production cursor / duration / playing | Length / final byte |
| --- | ---: | --- | --- | --- |
| Before lone tail | 127 | 255 / 1 / 1 | 254 / 1 / 1 | 255 / 48 |
| Lone-tail stop | 128 | 255 / 0 / 0 | 254 / 0 / 0 | 255 / 48 |

Production position is zero-based in the table; the comparator normalizes it to the Pascal value before comparing.

## Verification

- Direct compiled-Pascal/production differential: **10/10 checkpoints**, **50/50 state fields**, zero differences.
- The complete production runtime compatibility suite exited 0, including 5,007 deterministic parser inputs and the sound-timer harness.
- Direct Pascal output as generated in the verification staging folder: 271 bytes with DOS CRLF line endings, SHA-256 `6A08A2B52F5E8217B16F93F01D5FD0466FFA5DA5DF261ADC6C625A042EFB9D67`.
- Tracked output: [`2026-12-01-e2-08-sound-parse-timer-boundary.out`](2026-12-01-e2-08-sound-parse-timer-boundary.out), 261 bytes after Git's CRLF-to-LF normalization, SHA-256 `9E9049C01FB45D71EB17C8DB2CB67BEF8EF44BDBF9F2DA0C8548C15DB3147285`.
- Commands:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1

powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -SoundTickOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Both commands exited 0. The focused verifier compiles and runs `SOUNDTIK.PAS` against the configured WASM harness, checks the exact Pascal rows, then runs the direct comparator.

## Oracle intervention and provenance

- **D:** the reference `third_party/reconstruction-of-zzt/SRC/SOUNDS.PAS` is not modified. In a disposable staged copy only, the verifier removes the `interrupt` directive so the original handler body can be called normally, exposes `SoundProbeTick` as a wrapper around that body, and removes the unit initializer's `SetIntVec($1C, ...)` call to avoid replacing DOSBox's timer vector. The probe supplies fixed input and call counts. No parser, queue, timer, or gameplay operation is replaced.
- **DP:** `compare-sound-tick.js` compares the compiled Pascal output with state captured after the same fixed logical calls to shared LibZoo `zoo_sound_parse_n`, `zoo_sound_queue`, and `zoo_sound_tick`.
- Source snapshot at test time: local commit `0c6b80b1c60797c44833442f9bebdfe38349cfda`, tree `ab7489777ddd1e70d28ae79d858da14b8c95bcdf`. Changed source files are pinned by these SHA-256 values: `SOUNDTIK.PAS` `CBFF09F9D21AC932B42C67579433962E1B60869D45F4D83BE1D1C26E6B42158E`; `compare-sound-tick.js` `43CDA5FE9570BDDDC1C1B86C19D95AB207B146024506FDB219FAA4C90ED74713`; `sound_tick.c` `2457ECDD65AF77A3AC9C34C532CC51700412614326A7D4E79EE583F83E3E9BCA`; `verify.ps1` `C02B10A6034E2870A684172F36C5AECDB1A508688399DFA242C64CBA3E97ACF4`; `run.js` `B7E2B38E2FADE6CDBA36B5DF49C14647BBD0B2F2CFEBBB0952DCFF9105C45EF0`.
- Untouched Pascal `SOUNDS.PAS` SHA-256: `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378`.
- Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X executable file version `2022.09.0`, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`; Android NDK `27.2.12479018` WASM Clang; Python `3.13.7`.

This supplemental direct differential adds no acceptance ID, clean-suite credit, integrated replay fixture credit, or blocker closure. It verifies the parser-to-queue timer boundary and does not compare PC-speaker hardware output.
