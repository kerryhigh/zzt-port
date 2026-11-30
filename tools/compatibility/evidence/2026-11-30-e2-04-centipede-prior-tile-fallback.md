# E2-04: Centipede Head prior-tile fallback

Date: 2026-11-30  
Evidence: **D+DP+S**  
Result: focused direct-Pascal and production comparison passed; E2-04 remains open.

## Verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Turbo Pascal 5.5 compiled the reconstructed engine and `CENTIPR.PAS`; the probe ran its tick and three attack/deviance modes. The runner rebuilt and passed the production runtime compatibility suite, then compared the direct Pascal output with the shared Head callback. Exit code: **0**. All eight pinned `CENTIP.OUT` rows matched the direct output.

The Head/Segment comparison matched **8/8 cases and 320/320 fields**. The no-follower, follower, and P2-deviance attack cases matched **3/3 cases and 261/261 fields**. Combined: **11/11 cases, 581/581 fields**, zero mismatches. Runtime suite exit code: **0**. This focused run adds no complete-clean-suite or integrated-replay credit.

## Frozen branch `E2-04-BR-ELEMENTS-0231`

Source: `ELEMENTS.PAS:231`, `if ElementDefs[Board.Tiles[X - ix][Y - iy].Element].Walkable`.

Both outcomes run through the compiled Pascal callback with deterministic `RandSeed=256` and the same three Random results `0, 0, 0`:

| Case | Prior-step tile | Result |
| --- | --- | --- |
| `reverse` | A Centipede Segment, which is not walkable | False; the callback reaches the zero-step reversal path. |
| `perpendicular-prior-open` | Empty at `(9,10)` after the forward, first perpendicular, and opposite perpendicular candidates are blocked | True; the Head sets `Step=(-1,0)` and advances into `(9,10)`. |

The C/WASM capture uses the same deterministic random values and compares Stat 1 coordinates/step/links, RNG maxima, row tile elements/colors, and the Stat 1 tile. Local Pascal condition booleans are not emitted; the exact branch route has **S** attribution from the controlled tile, source expression, and observed transition. The compared callback fields carry **D+DP** evidence.

## Reference and instrumentation

Reconstructed gameplay source and production gameplay code were unchanged. `CENTIPR.PAS` adds only the controlled prior-tile fixture and its state output. Existing `QuietWrite` suppresses video output only. The production harness extension is isolated to `tools/runtime-compat/oop_movement.c`.

Source hashes:

- `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- `zoo_elements.c`: `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`
- `CENTIPR.PAS`: `8E5B6FDE4CEDF0A3BD03DDE59552133E51F5C00BFDD8BCA63E6A38F97A9EB582`
- `compare-centipede-tick.js`: `CF742E1A97376F933BEBEBF1756C778166B48D8F43D3597D9C663B986886A7FA`
- `verify.ps1`: `BC22E0197348027DA23513E2E7F22058A61EB800419832C2BC0AE79B1724B842`
- `oop_movement.c`: `A94C954CC3D79F42A26DDB7E07B68EE151797B8828E12BF2BF5E5E580EC4D47C`

Captured files in ignored build staging (not redistributed):

- `CENTIP.OUT`: 1,163 bytes; SHA-256 `21A9A16123E39915756E9C6FF9FA5BD6C174FDCA571E54C1F079D78E506685FE`
- `CENTIA1.OUT`: 246 bytes; SHA-256 `4DF31E049BEF71408C7919B142A90020F12CF3C482FBB52804A4CC9E219AE3A3`
- `CENTIA2.OUT`: 241 bytes; SHA-256 `5D382E7BC2071AC3F939E036820C0A969AD6911AB6DA1B344B082F87D80769E5`
- `CENTIA3.OUT`: 242 bytes; SHA-256 `7906EEC589B02159BEEE76E74992662CFD8B449E27E2D513336B27C6BC55CFDF`
- `oop_movement.wasm`: 217,393 bytes; SHA-256 `36EBED96B480C34C25458A53C971C076825E9CDCF8048EB827EAB208582D6A0F`

Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Android NDK 27.2.12479018 for the production C/WASM harness. Proprietary compiler/emulator binaries remain external.

Only existing Head routine/callback and branch inventory rows were updated. Acceptance IDs remain frozen, no release blocker closed, and no integrated replay or clean-suite credit was added. Other callback routes, display-write ordering, detached-segment reattachment, broader chain lengths, and integrated gameplay interactions remain open.
