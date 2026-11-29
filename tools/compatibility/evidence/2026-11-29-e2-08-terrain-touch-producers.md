# E2-08-AC003 supplemental terrain-touch sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The direct compiled-Pascal `TERRAIN.PAS` probe and the production touch callbacks match across six cases and 70/70 state/sound fields:

- `ElementInvisibleTouch` changes the tile to Normal and queues priority 3, bytes `[18,1,16,1]`.
- `ElementForestTouch` first-use and repeat cases both clear the tile and queue priority 3, bytes `[57,1]`; only the first case creates the message timer.
- `ElementFakeTouch` first-use and repeat cases preserve the Fake tile and emit no sound; only the first case creates the message timer.
- `ElementWaterTouch` preserves the Water tile and queues priority 3, bytes `[64,1,80,1]`.

The cases also compare tile colors, message lengths, first-message flags, timer fields where present, queue priority/length/bytes, and touch deltas. The production runtime harness separately checks exact message text; the differential compares message length rather than message bytes.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TerrainTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Engine unit build: exit 0 using `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS`.
- Direct Pascal compile/run: exit 0; one focused session using `TPC.EXE /B /EBIN /UBIN TERRAIN.PAS` and `BIN\TERRAIN.EXE`.
- Runtime compatibility suite: exit 0.
- Pascal/production comparator: exit 0; 6/6 cases and 70/70 state/sound fields matched; unexplained differences: 0.
- Output: `build/pascal-compat-terrain-touch/TERRAIN.OUT`, 259 bytes, SHA-256 `FD522F673818A4FEAE056A1996C03DD01FD70B7026EF36D1DDFB2F1C24E5972C` (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: `build/runtime-compatibility/oop_movement.wasm`, 186,450 bytes, SHA-256 `345D784DEE8D97A94C921B506C1F2A23113210A4C8CAD5457A78760C29D22500`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 Clang 18.0.3.

## Instrumentation and boundaries

The clean reconstructed `ELEMENTS.PAS` and production `zoo_elements.c` gameplay routines were not modified. The focused runner stages the source in ignored build output and invokes original `ElementDefs[...].TouchProc` routines for Invisible, Forest, Fake, and Water. The production capture invokes the corresponding actual `zoo_element_defs[...].touch_func` callbacks. Only deterministic output capture was added to the production test harness; no Pascal gameplay semantics were patched.

The six cases cover three sound-producing touch callbacks, their first/repeat message branches, and the Fake callback's no-sound behavior. Physical sound output and rendered message cells are excluded. This supplemental comparison is outside the last completed clean-suite totals and integrated replay fixture count.

## Source and fixture hashes

- Clean reconstructed `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- Production `zoo_elements.c`: `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`
- `TERRAIN.PAS`: `4B0BA8874A8CDFB63AA40BF61BA3A34E257B17D2C25E094A9BBC6964318D8FAF`
- `compare-terrain-touch.js`: `6BDB3FD084F98FA3D029D15D59EA1120FBBF79E096D04B47375A44190D1BAE0C`
- `oop_movement.c`: `A748AD356188750BB7D3BE6778EDF15D5CA00981B272D678AD1EE561F3636ACF`
- Runtime runner `run.js`: `134B30E4285C21CD1C1A73D37F4EF96ABD5F7A7152FCBC7A7AFA7300C7E621BA`
- Pascal runner `verify.ps1`: `A94A57F268673AE2450A62E9051E6C65B74A4368A56D3E6DEEBA533B144E4A98`
- Runtime runner `verify.ps1`: `E0693A65596FEA4D07F3DAE2689BAE197FAD151CCD9099EF6E392456877052DE`

Tested local source commit: `41ecb7373dfecc2e600a578f48b397511240743e` (tree `07ec66967e92fbafe68fdb5f10f467eef8b76cb0`). Published mirror: `7df3cb1c79b466a6d30c3ab2d969347700b339c1` (same tree). The public implementation files were verified through the connected GitHub integration. The frozen acceptance inventory remains 54 cases.
