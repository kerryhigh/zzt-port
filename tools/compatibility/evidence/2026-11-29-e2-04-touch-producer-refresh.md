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

## Follow-up: BulletTick target and event branches

This follow-up supersedes only the earlier `ElementBulletTick` row and the earlier aggregate totals; the table above remains an accurate record of its original five-command run. The direct probe now exercises 11 cases: the original six movement/water/ricochet/blocked cases plus `bullet-breakable`, scored-Lion `bullet-score`, `bullet-object-shot`, `bullet-scroll-shot`, and the missing-label `bullet-object-no-shot` control. The current direct Pascal/production comparison matches **11/11 cases and 352/352 captured fields**, including score, event `DataPos`, tile/stat state, and up to ten logical sound bytes.

The four previously unclassified callback branch rows are now mapped to D/DP evidence: `E2-04-BR-ELEMENTS-0349` (breakable target), `0352` (nonzero score value), `0382` (Object/Scroll target), and `0384` (successful and missing `SHOT` dispatch outcomes). The refreshed focused callback subset therefore covers **26/26 cases and 724/724 fields across the same nine callback routines**; these counts describe unique selected cases, not repeated invocations. The frozen 54-case inventory is unchanged. ElementBombTick's odd-beep route, Energizer repeat, BombTouch push/blocked field-by-field differential, other callbacks, and the authentic shipped `ZZT.EXE` check remain open.

There were eight direct Pascal sessions, eight successful D/DP comparator invocations, and eight focused runtime-suite invocations across the two refresh checkpoints. Seven runtime-suite invocations passed. One preliminary runtime run failed in the test harness when the newly exercised score path called an uninitialized sidebar callback; the Pascal oracle had already emitted its capture, but that attempt did not reach a D/DP comparison. The harness now initializes `test_sidebar_update`; the corrected pre-commit run and the rerun against the tested commit both pass. This was a harness setup failure, not a production compatibility mismatch. The latest committed run passes all 11 BulletTick cases and fields. No clean-suite, E2-10 integrated-fixture, acceptance-case closure, or blocker-closure credit is added.

Latest tested implementation: local commit `7ead50903c56af19d9d86da928b3e37c5793ab0e` (tree `bd8989d5cdfd91b6526e4b0478d1290307bb6701`), published code mirror `2d0a80c0c2b2d58046e2f83740b5241eb2997bd3` (same tree). Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BulletSoundOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Latest artifacts: `BULLETPR.OUT` is 1,663 bytes, SHA-256 `578225679A9AEA55F6FCAF3E1480FB1A9147B711F80E8CA6683507DF722FA070`; `oop_movement.wasm` is 192,374 bytes, SHA-256 `92996FC9DD1E0E3D729C46DC46829900CF2B03A3AF4F54E67AD8B7B4DBE504C8`. The direct Pascal probe hash is `311905711C45DAE54E426F66518B90CE7CA2C1277FBD6F29F33BB20543186B0D`, the comparator hash is `87200E1129608B73203764C2DAEF1330DDD205C22F105B63E56619B2E92F9FBF`, and the runtime capture harness hash is `51D3AA131EBCBFEDA052E0EF173029F6C81DF6754B2A4A5098D4DB05D7C50D95`. Toolchain remains Borland Turbo Pascal 5.5 with DOSBox-X 2022.09.0, Node v22.19.0, and Python 3.13.7.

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
| `build/pascal-compat-bullet-sound/BULLETPR.OUT` | 1,663 | `578225679A9AEA55F6FCAF3E1480FB1A9147B711F80E8CA6683507DF722FA070` |
| `build/runtime-compatibility/oop_movement.wasm` | 192,374 | `92996FC9DD1E0E3D729C46DC46829900CF2B03A3AF4F54E67AD8B7B4DBE504C8` |

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` (proprietary and excluded); DOSBox-X 2022.09.0 executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0; Python 3.13.7.

Reference hashes: reconstructed `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

Current implementation and harness hashes: `zoo_elements.c` `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`; `zoo_game.c` `17757078359757B6DE4335DA04758D66BD36760E5F4F52E1D82DF33CC91275A6`; `oop_movement.c` `51D3AA131EBCBFEDA052E0EF173029F6C81DF6754B2A4A5098D4DB05D7C50D95`; `tools/pascal-compat/verify.ps1` `A4D0FA9A2E83A61B8BB4E38D4FAE87960B9CE46074A832D40D8D198951F4A707`; `tools/runtime-compat/verify.ps1` `0D0DBBFEB82C4238F289C2012D38A17D31958351D2E5BABBA67AB75CB70DC311`.

Current direct-probe and comparator source hashes: `BOMBPRB.PAS` `AF8D8B47E1D8CB4E984D511BD8691E35B35DD3B78C653F165B6859DB7AA543B9`; `compare-bomb-touch.js` `C6F21E5A1F0D08D6D8D1D8F5AEC3EB959752A61846A10A2045F01D254717CD5B`; `compare-bomb-tick.js` `E5161A9BC634B0317169508335808CDB446DB36508A2345EAF23381D5CBDCE9A`; `TORCHPR.PAS` `8A6F16581FBCA0545FC923CD8307BFF8E3F2CDE82B0505E1D45F1EE76709F4FF`; `compare-torch-touch.js` `F04CAED928DEF85BF74DEB93F20F4DB12B8E92DB076464FDB87AAF2F5CCF872E`; `ENERGYPR.PAS` `F6F135E84BCE6C9C9D48AEF2B11FF40AAF899536353B0586C5877935A85A0544`; `compare-energizer-touch.js` `E7C8780145DC897D86AB5AB56F972B443565DBFE2EF12E9F44D7B0E73EBE17F7`; `TERRAIN.PAS` `4B0BA8874A8CDFB63AA40BF61BA3A34E257B17D2C25E094A9BBC6964318D8FAF`; `compare-terrain-touch.js` `6BDB3FD084F98FA3D029D15D59EA1120FBBF79E096D04B47375A44190D1BAE0C`; `BULLETPR.PAS` `311905711C45DAE54E426F66518B90CE7CA2C1277FBD6F29F33BB20543186B0D`; `compare-bullet-sound.js` `87200E1129608B73203764C2DAEF1330DDD205C22F105B63E56619B2E92F9FBF`.

## Remaining E2-04 work

These results add evidence to existing callback and branch inventory entries only. They do not close a callback routine, the E2-04 blocker, or any release requirement. The four newly covered `ElementBulletTick` branch records are identified above; other callback branches and interactions remain outstanding. The integrated gameplay gate, full callback inventory, original shipped `ZZT.EXE` comparison, and clean final verification remain required.
