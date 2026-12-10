# E2-08 OopPlaceTile cell writes

The isolated `OOPCLL.PAS` direct probe calls the reconstructed Pascal `OopPlaceTile` routine for the 261 routes already covered by `OOPPLC.PAS`: 256 incoming color bytes, the nonzero special-color case, the `E_SOLID` color case, two same-element Door replacements, and the protected Player tile. It records only `VideoWriteText` calls at screen coordinate `(9,9)`, the cell for board tile `(10,10)`. The existing state probe and its expected output remain unchanged.

For changed tiles (routes 1–258), `OopPlaceTile` first calls `BoardDamageTile`, which clears and draws the previous cell, then its explicit `BoardDrawTile` call at `OOP.PAS:438` draws the placed tile. The captured order is therefore two one-byte cell writes. Same-element replacement skips `BoardDamageTile` and redraws once; the protected Player route returns without a cell write. All observed writes target `(9,9)` and have one CP437 character byte.

## Verification

- Command: `pwsh -NoProfile -File tools/pascal-compat/verify.ps1 -OopPlaceTileOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh Turbo Pascal 5.5/DOSBox-X sessions each compiled and ran the isolated cell probe. Their 8,620-byte captures were byte-identical and match the pinned [`OOPCLL.OUT`](../../pascal-compat/oracle-outputs/OOPCLL.OUT), SHA-256 `53F282A15C57FFAFE8F249A7C97F3835625216C69EAAA9C149121C2F741161D4`.
- The retained Pascal/production state probe passed all 261/261 routes and 2,088/2,088 fields. The new D/DP cell comparison passed 261/261 route headers, 518 ordered writes, and 2,855/2,855 route/header/cell values; the Pascal one-character length field and zero-overflow field are checked for every emitted route.
- The complete shared runtime compatibility suite passed during the focused run. The production capture invokes the actual `zoo_oop_place_tile`, `zoo_board_damage_tile`, and `zoo_board_draw_tile` implementations through a controlled video callback.
- Generated production WASM capture: 52,541 bytes, SHA-256 `394DB9C43D9240FDB71FB537F360201E371C740AE1C5913DEAE66085051E2CB9` (ignored build output).
- Toolchain: Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0; PowerShell 7.6.9; Android NDK 27.2.12479018 / Clang 18.0.3. Reconstructed source hashes are pinned in `tools/compatibility/reference_source_hashes.sha256` (`OOP.PAS`: `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`; `GAME.PAS`: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`).

## Scope and interventions

`verify.ps1 -OopPlaceTileOnly` inserts a public wrapper around the original private Pascal `OopPlaceTile` only in the temporary verification copy. The probe uses explicit controlled tile/color inputs and `WorldCreate`/`BoardCreate`; a `VideoWriteText` callback suppresses physical output and records coordinates, attributes, lengths, and CP437 bytes only while the original placement routine runs. Each fresh DOSBox-X capture session compiles and runs the Pascal probe in that same session; launching the already compiled probe in a later fresh DOSBox-X session stalled without output, so the compile/run sequence is deliberately repeated as one normalized session operation.

The production harness includes the actual private `zoo_oop_place_tile` implementation in its test translation unit and links the real shared board-damage and board-draw functions. It records callback output for the same 261 inputs; it does not add an engine API or substitute a behavioral model. This verifies subordinate frozen call-site row `E2-08-DRAW-OOP-0438` only for the listed existing placement routes. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
