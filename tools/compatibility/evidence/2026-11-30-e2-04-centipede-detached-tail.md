# E2-04: Centipede detached-segment tail pickup

Date: 2026-11-30  
Evidence: **D+DP+S**  
Result: focused direct-Pascal and production comparison passed; E2-04 remains open.

## Verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Turbo Pascal 5.5 compiled the reconstructed engine and `CENTIPR.PAS`; the probe ran its tick and three attack/deviance modes. The runner rebuilt and passed the production runtime compatibility suite, then compared direct Pascal output with the shared Head callback. Exit code: **0**. All nine pinned `CENTIP.OUT` rows matched the compiled Pascal output.

The Head/Segment comparison matched **9/9 cases and 360/360 fields**. The no-follower, follower, and P2-deviance attack cases matched **3/3 cases and 261/261 fields**. Combined: **12/12 cases, 621/621 fields**, zero mismatches. The production runtime suite exited 0. This is a focused run; it adds no complete-clean-suite or integrated-replay credit.

## Frozen branch `E2-04-BR-ELEMENTS-0277`

Source: `ELEMENTS.PAS:277`, `if (Board.Tiles[tx - ix][ty - iy].Element = E_CENTIPEDE_SEGMENT)`.

Both compiled-Pascal routes use deterministic `RandSeed=0` and `Random(10)=0` for the initial non-aligned Head step:

| Case | Search cell and stat state | Result |
| --- | --- | --- |
| `follow` | The first reverse search cell `(8,10)` is Empty. | False; no detached Stat is attached. |
| `detached-first-neighbor` | After the Head and attached segment move, the moving tail checks `(8,10)`, which contains Centipede Segment Stat 3 with `Leader < 0`. | True; Stat 3 is linked to Stat 2 and advances into `(9,10)`. The captured result has `Stats[2].Follower=3`, `Stats[3].Leader=2`, and Stat 3 at `(9,10)`. |

This route also runs frozen repeat branch `E2-04-BR-ELEMENTS-0270` through three follower iterations and exits when `statId=-1`. The production comparison captures stat positions and links, RNG request maxima, row tile elements/colors, and the Stat 1 tile. Local Pascal branch booleans are not emitted, so route identity is **S**; direct compiled state and production field equality are **D+DP**.

## Reference and instrumentation

Reconstructed gameplay source and production gameplay code were unchanged. `CENTIPR.PAS` controls the attached and detached Stat links and reports the resulting state. Existing `QuietWrite` suppresses video output only. The C/WASM harness extension captures the same callback state.

Source hashes:

- `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- `zoo_elements.c`: `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`
- `CENTIPR.PAS`: `67EE7AB2E741C6966D6A3E7CD02E41CD7D42E6D165991B3BFC0A16EDD9D225B0`
- `compare-centipede-tick.js`: `13CA71282AE8BDF609437DDB70573F5488EDA2287BC070C2931C88D6997E33BD`
- `verify.ps1`: `A43EFD9728C2CE615BB7B33CE2764D08C5EFBD4DCE73C3EC99F1A4C50C018BDB`
- `oop_movement.c`: `F5572E27BB43C4DEEA8633642327440F4A428904F8AC2AA2CD33A2EE43FCFBA1`

Captured files in ignored build staging (not redistributed):

- `CENTIP.OUT`: 1,333 bytes; SHA-256 `3321E80C5EBF7689D9A8B6D3DD69C2146F18813274C702714B121DA2304DDAB8`
- `CENTIA1.OUT`: 246 bytes; SHA-256 `4DF31E049BEF71408C7919B142A90020F12CF3C482FBB52804A4CC9E219AE3A3`
- `CENTIA2.OUT`: 241 bytes; SHA-256 `5D382E7BC2071AC3F939E036820C0A969AD6911AB6DA1B344B082F87D80769E5`
- `CENTIA3.OUT`: 242 bytes; SHA-256 `7906EEC589B02159BEEE76E74992662CFD8B449E27E2D513336B27C6BC55CFDF`
- `oop_movement.wasm`: 217,449 bytes; SHA-256 `0E36131BA6FB8547E0081EE9FE6D1B1BF03ADAB89F98353EE2EB9A09D0448733`

Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Android NDK 27.2.12479018 for the production C/WASM harness. Proprietary compiler/emulator binaries remain external.

Only existing Head routine/callback and branch inventory rows were updated. The acceptance IDs remain frozen, no release blocker closed, and no integrated replay or clean-suite credit was added. Display-write ordering, longer chains, the remaining element callbacks, and integrated gameplay interactions remain open.
