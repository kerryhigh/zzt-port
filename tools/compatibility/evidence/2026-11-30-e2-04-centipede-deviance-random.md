# E2-04 Centipede Head P2 random-direction route

## Result

The direct Turbo Pascal callback and shared production callback matched the existing five Centipede Head/Segment rows plus three Head-route rows: **8/8 cases and 451/451 fields**. The new `deviance-random` row matched **87/87 fields** and exercises the true outcome of `ElementCentipedeHeadTick`'s `P2` random-direction condition at `ELEMENTS.PAS:211`. The runtime compatibility suite exited 0.

This updates the already frozen source row `E2-04-BR-ELEMENTS-0211`; it creates no acceptance ID and closes no blocker. E2-04 remains partial. The branch result is **S** because the probe records the deterministic input and resulting trace, not a separately instrumented local Pascal Boolean.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The command exited 0. It rebuilt the reconstructed Pascal engine units and `CENTIPR.PAS` with Borland Turbo Pascal 5.5, ran three attack/deviation probe cases as separate Pascal processes, rebuilt and ran the shared runtime compatibility harness, and compared the direct Pascal output with the production Head callback. The comparator's eight rows contain 190 Head/Segment fields and 261 Head-route fields.

## Controlled route

The new case reuses the attack fixture with a single Head, player at `(11,10)`, Head at `(10,10)`, initial step `(1,0)`, `P1=0`, `P2=40`, and `RandSeed=0`. The two alignment/deviation draws are `Random(10)=0` and `Random(10)=6`. The second draw makes `6*4 < 40` true. `CalcDirectionRnd` then returns `Random(3)=2`, selecting `(StepX, StepY)=(1,0)`; no `Random(2)` call is required. The Head attacks the adjacent Player. The post-callback trace reader replays only those same three bounded draws from seed 0, records the results, and restores the callback's final seed. It does not change gameplay state or patch reconstructed gameplay semantics.

The compared row includes the draw count, all four possible random bounds/results, final RNG seed, health, stat order/count, player and message state, board time, selected tile attributes, three stat snapshots, and queued sound state/bytes. The exact Pascal line is pinned in `tools/pascal-compat/verify.ps1` under `CENTIA3.OUT`.

## Outputs and toolchain

| Output | Bytes | SHA-256 | Result |
|---|---:|---|---:|
| `build/pascal-compat-centipede-tick/CENTIP.OUT` | 561 | `5752E88CF3CB5BCE8B8547C4C68BC79E84D36851E28D767155EC93DE21AE8723` | 5 prior Head/Segment rows |
| `build/pascal-compat-centipede-tick/CENTIA1.OUT` | 246 | `4DF31E049BEF71408C7919B142A90020F12CF3C482FBB52804A4CC9E219AE3A3` | 1/1, 87 fields |
| `build/pascal-compat-centipede-tick/CENTIA2.OUT` | 241 | `5D382E7BC2071AC3F939E036820C0A969AD6911AB6DA1B344B082F87D80769E5` | 1/1, 87 fields |
| `build/pascal-compat-centipede-tick/CENTIA3.OUT` | 242 | `7906EEC589B02159BEEE76E74992662CFD8B449E27E2D513336B27C6BC55CFDF` | 1/1, 87 fields |
| `build/runtime-compatibility/oop_movement.wasm` | 217125 | `D2336E8DF8D8B25A8D45169FD69F0A6410045BBD8BAF5DDB3AE741A084C59828` | production callback capture |

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X file version `2022.09.0`, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Android NDK/Clang `27.2.12479018` for the WASM test harness; Node `v22.19.0`; Python `3.13.7`.

Reference-source hashes: reconstructed `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`. Production `zoo_elements.c` was unchanged, SHA-256 `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`.

Tested local code commit: `9f2f1b80c25607ffc14b676014485cd04de5383c`, tree `5498769f89038eff2271373892ee8ead381c4647`. The corresponding published code checkpoint is [`bab372534c2e26bc91fd9bb9951e92f4a27c50cf`](https://github.com/kerryhigh/zzt-port/commit/bab372534c2e26bc91fd9bb9951e92f4a27c50cf).

## Scope limits

The probe suppresses video output with the existing `QuietWrite` callback. It compares resulting tile/color and sound state, not ordered screen writes. This focused run adds no integrated replay or clean-suite credit, and it does not close E2-04.
