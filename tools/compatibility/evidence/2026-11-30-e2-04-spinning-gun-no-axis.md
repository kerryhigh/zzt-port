# E2-04 Spinning Gun no-axis tick differential

**Result:** seven focused traces and 84 captured fields match; E2-04 remains open.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SpinningGunTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` — exit 0.
- The focused runner compiled the reconstructed engine and `SPINGUN.PAS` with Borland Turbo Pascal 5.5 under DOSBox-X 2026.10.01, ran the production runtime compatibility suite (exit 0), and ran `compare-spinning-gun.js` (exit 0).
- The direct Pascal output at `build/pascal-compat-spinning-gun-tick/SPINGUN.OUT` is 719 bytes, SHA-256 `A998242E0379C01A0911FD93C72C57E4A6BF284FA27FB0CA9AE171E71C88063E`.
- The actual shared production callback capture `build/runtime-compatibility/spinning_gun.wasm` is 2,652 bytes, SHA-256 `7CC1503A00A72BFF6F1EAC115444BCA5A4766825793B5F1B526FB31E8F834317`.
- Source revision: local commit `baf6ffdca247645a2353a8c9342c5b163e469fc0`, tree `094b2bf2bc5fab7f1fa5997ccabb7c41a2ce549d`.
- Relevant hashes: reconstructed `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `SPINGUN.PAS` `1B858E3B36DB42C67153E8604301F08F31A66793E9B9506BD4C0B6AEB54EA9E1`; production `zoo_elements.c` `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`; harness `spinning_gun.c` `A403DDA6B6F0BA14DCC3C7C08A2D91FD5DF67C9FEBF8FF116D2038117D081219`; comparator `compare-spinning-gun.js` `FA40A52CA02FDAD89D2B0CA770C33642022D734233FF107625843E84089CFBB9`.

## Direct cases

Each row invokes the original `ElementSpinningGunTick` callback once after deterministic board setup and `RandSeed := 0`. `QuietWrite` suppresses video output only. The output and production comparator cover stat count, player/gun positions, signed RNG state, projectile element and next position, movement step, and shot source parameter.

| Row | Case | Player / gun | P1 / P2 | Direct result |
|---:|---|---|---|---|
| 1 | `aimed-vertical-bullet` | (10,20) / (12,10) | 8 / 1 | Bullet, vertical shot |
| 2 | `aimed-same-row-bullet` | (20,10) / (10,12) | 8 / 1 | Bullet, horizontal fallback |
| 3 | `aimed-no-axis` | (30,20) / (12,10) | 8 / 1 | No projectile; RNG ends at 134775814 |
| 4 | `vertical-bullet` | (10,20) / (12,10) | 0 / 1 | Random Bullet direction |
| 5 | `same-row-bullet` | (20,10) / (10,12) | 0 / 1 | Random Bullet direction |
| 6 | `vertical-star` | (10,20) / (12,10) | 0 / 129 | Random Star direction |
| 7 | `fire-rate-zero` | (10,20) / (12,10) | 8 / 0 | No projectile; one RNG advance |

All seven rows match production: **7/7 cases, 84/84 fields**, zero unexplained differences.

## Frozen branch inventory mapping

The six existing `ElementSpinningGunTick` branch-site records retain their IDs. The row mapping below comes from the direct fixture inputs, fixed RNG seed, original Pascal branch expressions, and captured callback outputs. The probe does not log local branch booleans; branch-route claims therefore include **S** (source-derived) alongside **D+DP** (direct Pascal output and production comparison).

| Frozen branch ID | True rows | False rows |
|---|---|---|
| `E2-04-BR-ELEMENTS-0423` P2 star selection | 6 | 1, 2, 3, 4, 5, 7 |
| `E2-04-BR-ELEMENTS-0426` firing-rate gate | 1, 2, 3, 4, 5, 6 | 7 |
| `E2-04-BR-ELEMENTS-0427` aimed/random gate | 1, 2, 3 | 4, 5, 6 |
| `E2-04-BR-ELEMENTS-0428` vertical-axis proximity | 1, 4, 6 | 2, 3, 5 |
| `E2-04-BR-ELEMENTS-0434` failed-first-shot fallback | 2, 3 | 1 |
| `E2-04-BR-ELEMENTS-0435` horizontal-axis fallback proximity | 2 | 3 |

The new row 3 supplies the false outcome for line 435: the player is farther than two cells from the gun on both axes, so the aimed path creates no shot. Existing case row 2 supplies its true outcome. The branch rows remain partial: this does not establish every board interaction, timing context, shot-blocking effect, or ordinary stat iteration.

## Scope and limitations

This focused run updates no acceptance IDs, earns no E2-10 integrated-fixture credit, reruns no full clean suite, and closes no release blocker. It verifies the mapped callback path and finite branch outcomes only; Spinning Gun draw behavior and integrated interactions remain open. The output is reproducible from the committed probe and toolchain, but the proprietary Turbo Pascal binaries remain external and are not redistributed.
