# E2-04 supplemental callback-producer differential refresh

**Date:** 2026-11-29  
**Result:** passed (D/DP; selected P assertions recorded separately)  
**Acceptance status:** E2-04 remains open; no new acceptance ID, no clean-suite credit, and no E2-10 fixture credit.

## Scope and verification

This refresh reran existing direct Pascal producer probes against the current shared production build before mapping evidence into the frozen callback and branch inventories. It covers nine specific callbacks, not the full 58-routine callback inventory. Each focused invocation rebuilt the reconstructed Pascal units, compiled and ran the probe in DOSBox-X, ran the complete runtime compatibility script, and invoked the configured Pascal/production comparator. All five engine/probe invocations, all five runtime-suite runs, and all six differential invocations exited 0.

| Callback | Direct cases | Compared fields | Production capture | Result limits |
| --- | ---: | ---: | --- | --- |
| `ElementBombTouch` | 1/1 | 22/22 | `zoo_e_bomb_touch` | D/DP covers activation. The direct probe also executes push and blocked routes; production runtime checks those routes separately (P), without a field-by-field DP result. |
| `ElementBombTick` | 5/5 | 115/115 | `zoo_e_bomb_tick` | Covers idle fuse, countdown, detonation, alternating beep, and negative-byte wrap cases. |
| `ElementTorchTouch` | 2/2 | 35/35 | `zoo_e_torch_touch` | First-use and repeat. Message length and logical sound queue are compared; text bytes, sidebar adapter output, and physical audio are not part of the DP field count. |
| `ElementEnergizerTouch` | 1/1 | 130/130 | `zoo_e_energizer_touch` | First-use, including all 112 logical sound bytes and the `ALL:ENERGIZE` script-position effect. Repeat and other event targets remain open. |
| `ElementInvisibleTouch` | 1/1 | 15/15 | `zoo_e_invisible_touch` | One reveal route. |
| `ElementForestTouch` | 2/2 | 23/23 | `zoo_e_forest_touch` | First-use and repeat; exact text bytes are not part of the DP field count. |
| `ElementFakeTouch` | 2/2 | 19/19 | `zoo_e_fake_touch` | First-use and repeat; exact text bytes are not part of the DP field count. |
| `ElementWaterTouch` | 1/1 | 13/13 | `zoo_e_water_touch` | One water-touch route. |
| `ElementBulletTick` | 6/6 | 132/132 | `zoo_e_bullet_tick` | Movement, water, direct ricochet, both side ricochets, and blocked route; compares logical queue bytes, not physical sound output. |
| **Total for these probes** | **21/21** | **504/504** | 9 callbacks | Totals cover only the table above and do not imply complete callback coverage. |

The `ElementBombTouch` direct fixture asserts the push and blocked Pascal outcomes; production runtime assertions check those outcomes independently. They are classified as **D+P**, not **DP**. The remaining case and field totals above come from the direct differential comparators. The production runtime suite's exact message-text/sidebar assertions are recorded as **P** where applicable; those assertions are not counted as Pascal byte comparisons.

## Reproduction

Run each command from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TorchTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EnergizerTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TerrainTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BulletSoundOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The Bomb command runs both the Bomb-touch and Bomb-tick comparators. The five commands ran sequentially against local root commit `5e06bfbd6fe245e74f64427ac62b9b06fbda34d0` (tree `8e24bc4a122b633cd764e90e94fe5199c2c5cd66`), whose code is the published probe checkpoint `e7a0290db269260151e230efe65ef7ba436cdf98` (tree `a95e617acd52c1043b2d842a7193cc019ef3f36f`); the additional local commit contains only documentation and generated progress updates. The current public mirror of the root tree is `e372ff43dc264c5344e2cdbdbd51a8894e070168`.

## Captures and toolchain

| Output | Bytes | SHA-256 |
| --- | ---: | --- |
| `build/pascal-compat-bomb-touch/BOMB.OUT` | 536 | `F2AB559C7E0CCB93F772934F738B49C91F3B3F695DAC22AA37C511DCFA5D9056` |
| `build/pascal-compat-torch-touch/TORCH.OUT` | 129 | `C6BE21C959C90ED9DEC9F3549BB1286BC99E43E4DA2C21CA85B2472BEA0018EF` |
| `build/pascal-compat-energizer-touch/ENERGY.OUT` | 370 | `9D6425D1240CEC3C3A4F4087BE5BA6A513B15ACF3D3A35965B2E958A3F6E5347` |
| `build/pascal-compat-terrain-touch/TERRAIN.OUT` | 259 | `FD522F673818A4FEAE056A1996C03DD01FD70B7026EF36D1DDFB2F1C24E5972C` |
| `build/pascal-compat-bullet-sound/BULLETPR.OUT` | 800 | `488C049A2E7958581A4926A993CAD84E7C53054624CF1CBA27DF6FCD262EA4A7` |
| `build/runtime-compatibility/oop_movement.wasm` | 190,771 | `83F4D3E92149953B4C9B30D5FF922EFD14A8E9DDA314E0ED1E4B6CA03F057AA3` |

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` (proprietary and excluded); DOSBox-X 2022.09.0 executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0; Python 3.13.7.

Reference hashes: reconstructed `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

Current implementation and harness hashes: `zoo_elements.c` `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`; `zoo_game.c` `17757078359757B6DE4335DA04758D66BD36760E5F4F52E1D82DF33CC91275A6`; `oop_movement.c` `12C109E9CB56C0590C2D26F27E1EFDA075BD8986FC02DD7C5DE5B1BCF9B11DC2`; `tools/pascal-compat/verify.ps1` `A4D0FA9A2E83A61B8BB4E38D4FAE87960B9CE46074A832D40D8D198951F4A707`; `tools/runtime-compat/verify.ps1` `0D0DBBFEB82C4238F289C2012D38A17D31958351D2E5BABBA67AB75CB70DC311`.

Current direct-probe and comparator source hashes: `BOMBPRB.PAS` `AF8D8B47E1D8CB4E984D511BD8691E35B35DD3B78C653F165B6859DB7AA543B9`; `compare-bomb-touch.js` `C6F21E5A1F0D08D6D8D1D8F5AEC3EB959752A61846A10A2045F01D254717CD5B`; `compare-bomb-tick.js` `E5161A9BC634B0317169508335808CDB446DB36508A2345EAF23381D5CBDCE9A`; `TORCHPR.PAS` `8A6F16581FBCA0545FC923CD8307BFF8E3F2CDE82B0505E1D45F1EE76709F4FF`; `compare-torch-touch.js` `F04CAED928DEF85BF74DEB93F20F4DB12B8E92DB076464FDB87AAF2F5CCF872E`; `ENERGYPR.PAS` `F6F135E84BCE6C9C9D48AEF2B11FF40AAF899536353B0586C5877935A85A0544`; `compare-energizer-touch.js` `E7C8780145DC897D86AB5AB56F972B443565DBFE2EF12E9F44D7B0E73EBE17F7`; `TERRAIN.PAS` `4B0BA8874A8CDFB63AA40BF61BA3A34E257B17D2C25E094A9BBC6964318D8FAF`; `compare-terrain-touch.js` `6BDB3FD084F98FA3D029D15D59EA1120FBBF79E096D04B47375A44190D1BAE0C`; `BULLETPR.PAS` `B5578729293DABB500AF7375DB8514E041AB69EF48A1B9AE125986A786A36188`; `compare-bullet-sound.js` `3076698F00770AF1E21C7267619040F3D5CED58B948D4B9B4FDACFD8BB2D424E`.

## Remaining E2-04 work

These results add evidence to existing callback and branch inventory entries only. They do not close a callback routine, the E2-04 blocker, or any release requirement. Other callback branches and interactions remain outstanding; four additional `ElementBulletTick` branch records (breakable tiles, score-valued targets, Object/Scroll targets, and the OOP `SHOT` event path) were not covered by this probe. The integrated gameplay gate, full callback inventory, original shipped `ZZT.EXE` comparison, and clean final verification remain required.
