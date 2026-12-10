# E2-08 Duplicator tick cell writes

**Date:** 2026-12-10  
**Evidence:** D+DP  
**Result:** The four frozen `ElementDuplicatorTick` BoardDrawTile call sites below now have direct compiled-Pascal and current-production cell-event evidence. E2-08-AC002 remains partial; E2-08-AC005 remains pending.

## Result

Four independent Turbo Pascal 5.5/DOSBox-X sessions wrote the same 272-byte `PUSHCEL.OUT` capture (SHA-256 `89D3ABD2952B13BAB61B2F52F9299F41F1D26296D15A042A4CE8E1799616C440`). Three fresh current-source Pascal/production differential runs passed; each focused runtime compatibility suite passed. One earlier differential attempt exposed a capture-boundary issue in the test harness, described below.

| Routes | Output coverage | Result |
| ---: | --- | --- |
| 8 | 14 ordered cell writes; 56 x/y/attribute/CP437 tuple fields | 8/8 routes match |
| 12 | Existing Pusher/Duplicator state and sound matrix; 828 fields | 12/12 cases match |

The eight direct Duplicator routes cover the cooldown draw at `ELEMENTS.PAS:970` (route 1), object-stat clone draw at `:988` (route 2), non-stat tile-copy draw at `:993` (route 3), and the final self redraw at `:1003` (routes 2–8). Routes 4–8 retain the existing stat-limit, player-source, blocked-target, and player-contact conditions. Event output records x, y, DOS attribute, CP437 byte, and call order.

Route 8 contacts an object while the player occupies the preceding tile. Pascal finishes this call synchronously. LibZoo suspends the callback while its OOP touch continuation runs; the production harness therefore keeps the cell capture active through the existing `zoo_tick` continuation. This compares the complete observable callback effect. All 14 events match.

## Capture and repeatability

- Direct Pascal source: unchanged reconstructed `ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- `PUSHDUP.PAS` assigns an output-only `VideoWriteText` callback. It records cells only while each original `ElementDefs[E_DUPLICATOR].TickProc(1)` call is active. The original gameplay callback is not replaced or modified.
- `PUSHCEL.OUT` is a valid DOS 8.3 output name. `PUSHCEL.EXPECTED` pins the exact DOS bytes and the focused verifier compares the capture byte-for-byte.
- Production calls the actual `zoo_e_duplicator_tick`, `zoo_board_draw_tile`, and the real video-write callback. Event storage is probe instrumentation only.
- The source matrix controls board tiles, stat fields, sound state, and the callback route. Route 8 uses the existing production call-stack continuation. No clock, RNG, allocator history, or hardware output was substituted.
- Current production engine sources were unchanged: `zoo_elements.c` SHA-256 `507f742c07739db55c8a81ab4b151dd85bbbe828bd7cf16f62740e19f43e9aac`; `zoo_game.c` SHA-256 `c7015a92de656529f82463128c7e611660578e9e308709e55f03279eb4af5606`.
- Captured output is retained at [`PUSHCEL.EXPECTED`](../../pascal-compat/PUSHCEL.EXPECTED) and [`2026-12-10-e2-08-duplicator-tick-cell-events.out`](2026-12-10-e2-08-duplicator-tick-cell-events.out). Both are 272 bytes and SHA-256 `89D3ABD2952B13BAB61B2F52F9299F41F1D26296D15A042A4CE8E1799616C440`.

## Harness diagnostics

The first version named its DOS output `PUSHDUP-CELL.OUT`, which DOSBox's DOS filesystem truncated to `PUSHDUP-.OUT`; the verifier correctly refused to count the missing expected filename. The probe now uses `PUSHCEL.OUT`.

The first cell differential captured only the direct LibZoo callback invocation. Its player-contact route returned while the production OOP continuation remained on the call stack, so the final draw was not captured yet. Pascal performs that draw before returning from the corresponding callback. The capture now spans the already-required `zoo_tick` continuation for that route. Three rebuilt D/DP comparisons then passed. A manual check against the pre-rebuild WebAssembly harness was discarded; the final verified wasm was rebuilt by the focused verifier. No gameplay source change or unexplained production mismatch resulted.

## Reproduction

From the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -PusherDuplicatorTickOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The command completed successfully three times after the capture-boundary correction. Each run compiled the reconstructed Pascal units, executed the direct Pascal matrix, rebuilt and ran `tools/runtime-compat/verify.ps1`, compared the direct state/sound and ordered-cell captures against the current production callbacks, and checked the pinned Pascal output. Exit code: 0 on all three runs. The first diagnostic differential before correction returned 1 and is not counted as a pass.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.

Tested capture-harness source revision is local commit `38bc98f7dd6c7f7a953ac52b235885775543779c`, tree `724e34089aabb614a72b2ca0a5db060100762a4b`, published as [GitHub checkpoint `809d010d`](https://github.com/kerryhigh/zzt-port/commit/809d010d8f3154d37d2cd94ca88a2667d747723c). Production wasm: 302,035 bytes; SHA-256 `65CD9D5F3AA350CCDCF5B6D5208A8AB4DDFE66BB5056461DD0F14EBB9D62B66C`.

This verifies four source call sites and selected Duplicator routes only. It adds no acceptance IDs, integrated replay fixture, clean E2-11 suite credit, or blocker closure. Other gameplay draw callers and broad cell/color cross-products remain outstanding.
