# E2-08 AC003: SoundParse 255-byte result boundary

**Result:** a previously unknown Turbo Pascal short-string truncation case exposed a production parser mismatch. The untouched Pascal `SoundParse` returns a 255-byte result for 128 `C` notes: 127 complete `[48,1]` pairs plus a final tone byte `48` without its duration. LibZoo previously stopped at 254 bytes. The production parser now reproduces the 255-byte result with bounded writes. The direct parser matrix passes **28/28 cases**, **28/28 output lengths**, and **637/637 output bytes**; the direct `OopExecute #PLAY` producer matrix passes **6/6 cases and 337/337 state/queue fields**. E2-08-AC003 remains partial because other producers, ordering, and timer behavior are still outstanding.

## Observed behavior and correction

The new direct-Pascal case appends 128 `C` notes to the existing `SNDPRB.PAS` matrix. The 28th row reports input length 128, output length 255, and output bytes `48,1` repeated 127 times followed by `48`. This exact row is retained in [`2026-12-01-e2-08-sound-parse-255-byte-overflow.out`](2026-12-01-e2-08-sound-parse-255-byte-overflow.out), SHA-256 `09B9946E6141553F70267565CA7C2C97C35AAD99096E095DBC4A1A22AB10E367`.

Before the production change, the direct differential failed on case 28: production returned 254 bytes while compiled Turbo Pascal returned 255. The 27 earlier grammar and boundary cases still matched. The corrected C parser caps the result at the Pascal `string[255]` data capacity, appends a tone when one slot remains, and appends the duration only when another slot is available. The guard uses the caller's output capacity and never writes beyond it. A production regression sets byte 255 to a sentinel when `out_max` is 256, verifies it remains untouched, and verifies all 127 complete pairs plus the final tone.

The direct `OopExecute #PLAY` probe adds the same 128-note tune through the actual producer and queue path. Its final cycle remains 7, the queue length is 255, and all queue bytes match the original Pascal run. This exact six-case Pascal output is retained in [`2026-12-01-e2-08-oop-play-128-note-boundary.out`](2026-12-01-e2-08-oop-play-128-note-boundary.out), SHA-256 `FBB65A658DF4F505014AECAE2A1E0B9D48A50ED71AA2A679D1FD4345134E6C93`. This also verifies the C runtime's real `zoo_oop_execute`, `zoo_sound_parse`, and `zoo_sound_queue` path. No sound device or physical audio output is used.

The unpaired last tone is not consumed by the original timer loop: after the 127 complete pairs, Pascal advances `SoundBufferPos` to the length and stops before reading another tone. LibZoo's existing incomplete-pair boundary also stops before consuming the final byte. This timer boundary is source-derived for the exact 255-byte case; the differential in this record compares parser results and queued producer state, not hardware audio.

## Verification

Both focused commands exited 0. Each rebuilt and passed the full production runtime compatibility suite before comparing direct Pascal output:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -SoundParseOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'

powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -SoundPlayOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

The SoundParse matrix stages 413 controlled ASCII input bytes and compares all 637 output bytes plus 28 result lengths (665 compared fields total). The `#PLAY` matrix compares 337 fields: ten queue/control fields and up to 255 active sound bytes for each of six cases. The focused runtime suite exits 0, including the new parser capacity sentinel and real `#PLAY` queue assertions.

## Evidence class and provenance

- **D:** untouched `SOUNDS.PAS::SoundParse` and `OOP.PAS::OopExecute` ran under Borland Turbo Pascal 5.5. The only parser-probe intervention is `SoundUninstall` after unit initialization to restore the DOS timer vector; no gameplay or parser routine was patched. The output file is retained above.
- **DP:** the comparator feeds each captured parser input into production `zoo_sound_parse`, and compares `OopExecute #PLAY` state and the actual sound queue against Turbo Pascal. The former 254-versus-255 discrepancy is resolved; no comparable mismatch remains in these two focused matrices.
- **P:** production-only assertions verify the 255-byte cap, the last tone byte, all complete note pairs, and the untouched out-of-capacity sentinel.
- **S:** `SOUNDS.PAS` defines a `string` result; the direct compiled result establishes the observed 255-byte truncation. The source timer's stop check implies the last unmatched tone is not read. No allocator-dependent or hardware-dependent byte is used by the captured output.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2026.10.01 executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262AC94C7D11971D3`; Node.js `v22.19.0`; Python `3.13.7`; Android NDK `27.2.12479018`, Clang `18.0.3`.

Untouched `SOUNDS.PAS` SHA-256: `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378`. Production `zoo_sound.c` after the fix SHA-256: `8DC9F81CA347EBD9899707974578DF5AB784C792C737A0F26302DE477C5F2115`. The direct Pascal outputs and production WASM are pinned by hashes in `latest_verification.json`; generated WASM files remain in ignored `build/`.

This resolves the listed 128-note parser overflow question without adding an acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure. Arbitrary bytes after embedded NUL, broad gameplay producer ordering, and remaining E2-08 AC003 coverage stay open.
