# E2-04: Centipede second and third detached-neighbor searches

Date: 2026-11-30  
Evidence: **D+DP+S**  
Result: focused direct-Pascal and production comparison passed; E2-04 remains open.

## Verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Turbo Pascal 5.5 compiled the reconstructed engine and `CENTIPR.PAS`; the probe ran its tick and three attack/deviance modes. The runner rebuilt and passed the production runtime compatibility suite, then compared direct Pascal output with the shared Centipede Head callback. Exit code: **0**. All eleven pinned `CENTIP.OUT` rows matched the compiled Pascal output.

The Head/Segment comparison matched **11/11 cases and 440/440 fields**. The no-follower, follower, and P2-deviance attack cases matched **3/3 cases and 261/261 fields**. Combined: **14/14 cases, 701/701 fields**, zero mismatches. The production runtime suite exited 0. This focused run adds no complete-clean-suite or integrated-replay credit.

## Frozen branches `E2-04-BR-ELEMENTS-0281` and `E2-04-BR-ELEMENTS-0285`

The probe creates a three-Stat chain, moves the head and attached follower, and leaves Stat 3 detached with `Leader < 0`. It makes the first reverse-search cell `(8,10)` Empty, then places the detached segment at only one candidate cell. `RandSeed=0` makes the initial non-aligned Head step use `Random(10)=0` in all three routes. The probe captures the post-tick stats, links, tiles, and RNG state; it does not instrument Pascal local branch booleans.

| Branch | Direct Pascal case | Candidate route | Outcome |
| --- | --- | --- | --- |
| `ELEMENTS.PAS:281` | `follow` | Second candidate `(9,9)` is Empty. | False |
| `ELEMENTS.PAS:281` | `detached-second-neighbor` | Second candidate `(9,9)` holds detached Centipede Segment Stat 3. | True; Stat 3 attaches to Stat 2 and advances to `(9,10)`, with `Step=(0,1)`. |
| `ELEMENTS.PAS:285` | `follow` | Third candidate `(9,11)` is Empty. | False |
| `ELEMENTS.PAS:285` | `detached-third-neighbor` | First and second candidates are Empty; third candidate `(9,11)` holds detached Stat 3. | True; Stat 3 attaches to Stat 2 and advances to `(9,10)`, with `Step=(0,-1)`. |

The `follow` fixture is shared by both branch comparisons. Each branch has two outcome cases and **80/80** compared callback fields. The captured branch route is **S-class** evidence from the controlled fixture, the source expression, and the resulting state; state equality is **D+DP**. This does not establish local-boolean instrumentation.

## Reference and instrumentation

Reconstructed gameplay source and production gameplay code were unchanged. `CENTIPR.PAS` sets the detached Stat and candidate tile for each route, then calls the original `ElementDefs[E_CENTIPEDE_HEAD].TickProc`. Existing `QuietWrite` suppresses video output only. The C/WASM harness mirrors the state setup and captures the same callback state.

Source hashes:

- `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- `zoo_elements.c`: `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`
- `CENTIPR.PAS`: `ED6504FFD274E6ED06A1E87673AF5E6BA3DBDA710AB3DCEDD84815AC4357FB39`
- `compare-centipede-tick.js`: `8C3F296C65D00FBE1164A6C6353CA4946A7736221E2E218F2A96013400BC702E`
- `verify.ps1`: `863EAC8DFFE57FA7CA6FC348CC2B8F55565230BC5D43B2CBC5A366EB2B527632`
- `oop_movement.c`: `24E6176718F66A0AC1ECF7F07E23372680C26B3B622C3A7820613D057F67D5D6`

Captured files in ignored build staging (not redistributed):

- `CENTIP.OUT`: 1,675 bytes; SHA-256 `C0681D3D64A7BD5933E8890B00D6458933C16AC1D3711CD3A5A4A09DBD94D81F`
- `CENTIA1.OUT`: 246 bytes; SHA-256 `4DF31E049BEF71408C7919B142A90020F12CF3C482FBB52804A4CC9E219AE3A3`
- `CENTIA2.OUT`: 241 bytes; SHA-256 `5D382E7BC2071AC3F939E036820C0A969AD6911AB6DA1B344B082F87D80769E5`
- `CENTIA3.OUT`: 242 bytes; SHA-256 `7906EEC589B02159BEEE76E74992662CFD8B449E27E2D513336B27C6BC55CFDF`
- `oop_movement.wasm`: 217,637 bytes; SHA-256 `E2FEDF9599A07836009B2052AA6736195E5BB32E190DA872C84360D48DDCEAE8`

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Android NDK 27.2.12479018; Python 3.13.7. Proprietary compiler and emulator binaries remain external.

Only existing source inventory rows were updated. The 54 acceptance IDs remain frozen, no release blocker closed, and no integrated replay or complete-clean-suite credit was added. The remaining Head draw-write ordering, broader chain lengths, other element callback paths, and integrated gameplay interactions stay open.
