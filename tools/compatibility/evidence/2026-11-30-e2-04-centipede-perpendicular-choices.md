# E2-04: Centipede Head perpendicular choices

Date: 2026-11-30  
Evidence: **D+DP+S**  
Result: focused direct-Pascal and production comparison passed; E2-04 remains open.

## Verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused runner compiled the reconstructed Pascal engine and `CENTIPR.PAS` with Borland Turbo Pascal 5.5, ran the tick and three attack/deviance probe modes, rebuilt and ran the production runtime compatibility suite, and compared the direct Pascal output with the shared production callback. Exit code: **0**. A separate pin check matched all seven `CENTIP.OUT` rows to the expected strings in `verify.ps1`.

The Centipede tick differential matched **7/7 cases and 280/280 fields**. The no-follower, follower, and P2-deviance attack rows matched **3/3 cases and 261/261 fields**. Across the direct differential: **10/10 cases, 541/541 fields**, zero mismatches. The production runtime suite exited 0. This was a focused run; it adds no clean-suite or integrated-replay credit.

## Branch routes

The new cases enter the blocked-forward callback path with deterministic `RandSeed=256`, producing the three source Random results `0, 0, 0`:

| Frozen branch | Case | Route observed |
| --- | --- | --- |
| `E2-04-BR-ELEMENTS-0223` | `perpendicular-first-open` | Forward tile is Solid; the first perpendicular tile `(10,9)` is Empty, so the first blocked-candidate condition is false and the Head moves north. |
| `E2-04-BR-ELEMENTS-0223` | `reverse`, `perpendicular-second-open` | The first perpendicular tile `(10,9)` is Solid, so the first blocked-candidate condition is true. |
| `E2-04-BR-ELEMENTS-0228` | `reverse` | Both perpendicular tiles are Solid, so the opposite-candidate blocked condition is true. |
| `E2-04-BR-ELEMENTS-0228` | `perpendicular-second-open` | First perpendicular tile `(10,9)` is Solid; opposite tile `(10,11)` is Empty, so the opposite-candidate blocked condition is false and the Head moves south. |

Pascal local condition booleans were not emitted. `D` is the compiled Pascal callback state, `DP` is the field-by-field comparison with the production callback, and `S` identifies the route from the deterministic setup, reconstructed source condition, and resulting state. The new output captures the element and color under Stat 1 as well as its coordinates, step, chain links, RNG maxima, and the existing row tiles.

## Reference and instrumentation

Reference gameplay source was unchanged. `CENTIPR.PAS` supplies controlled board/stat states and writes one additional Stat 1 tile observation; the existing `QuietWrite` substitution suppresses display output only. The production gameplay implementation `zoo_e_centipede_head_tick` was unchanged. Runtime state capture was extended only in `tools/runtime-compat/oop_movement.c`.

Source hashes:

- `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- `zoo_elements.c`: `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`
- `CENTIPR.PAS`: `DE9E441362A85E8138BC8BCA0C81FADAC14E92D488C82DBD79783E391668F875`
- `compare-centipede-tick.js`: `07972559559C9CFE160D1FA59D9BA85616F66D035E6FAE8E138C0E1B3557BC4D`
- `verify.ps1`: `1ED6589003903C7F3C7472C5C95DDDE2C666B8A826A947BFDD6B4791C7BECF46`
- `oop_movement.c`: `20CC0F85C4CBCBD3E9FB355EBCD7049BE9CA0D4F2D5B95BFBA1EC4ED034C2C1E`

Captured files in ignored build staging (not redistributed):

- `CENTIP.OUT`: 1,021 bytes; SHA-256 `A0C7847F2B45E617725774D7CDD69A4119836579F2967752E2FEC494E0033B45`
- `CENTIA1.OUT`: 246 bytes; SHA-256 `4DF31E049BEF71408C7919B142A90020F12CF3C482FBB52804A4CC9E219AE3A3`
- `CENTIA2.OUT`: 241 bytes; SHA-256 `5D382E7BC2071AC3F939E036820C0A969AD6911AB6DA1B344B082F87D80769E5`
- `CENTIA3.OUT`: 242 bytes; SHA-256 `7906EEC589B02159BEEE76E74992662CFD8B449E27E2D513336B27C6BC55CFDF`
- `oop_movement.wasm`: 217,317 bytes; SHA-256 `30E1525B398E2CABF177FBBD7E815D28EC6AA6D48F73F82892C4BEBEB72541A4`

Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Android NDK 27.2.12479018 for the production C/WASM harness. Proprietary compiler/emulator binaries remain external and are not included.

The source inventory rows updated are the Head routine/callback and frozen branches `0223` and `0228`. No acceptance IDs were added or closed, no integrated fixture was credited, no production gameplay source was changed, and no blocker was closed. Other callback contexts, ordered draw-write behavior, detached-segment reattachment, and full integrated Head interactions remain open.
