# E2-03 source-routine map: direction helpers

## Scope

This maps the existing frozen `GAME.PAS` routine rows `CalcDirectionRnd` and `CalcDirectionSeek` to the shared LibZoo helpers `zoo_calc_direction_rnd` and `zoo_calc_direction_seek`. Current-source Lion and Shark callback probes were rerun through the direct compiled-Pascal/production comparison. They repeat existing callback routes; they add no new unique route, acceptance ID, E2-10 fixture, clean-suite credit, or blocker closure.

The helpers are reached as nested calls from the original `ElementLionTick` and `ElementSharkTick` routines. This evidence does not test either helper as a standalone function over every coordinate or RNG state.

## Current-source results

| Direct Pascal callback | `CalcDirectionRnd` routes | `CalcDirectionSeek` routes | Result |
|---|---:|---:|---|
| Lion | 3 | 2 | 5/5 cases; 155/155 captured fields matched |
| Shark | 1 | 3 | 4/4 cases; 124/124 captured fields matched |

Each focused runner compiled the reconstructed Pascal units and probe, ran `tools/runtime-compat/verify.ps1`, then compared the Pascal capture with the shared production callback. Both runner invocations exited 0. The regenerated CRLF output matched the corresponding expected output rows in `tools/pascal-compat/verify.ps1` byte-for-byte.

The raw captures are preserved as [`LION.OUT`](../../pascal-compat/oracle-outputs/LION.OUT) (429 bytes, SHA-256 `76ff7c707f21e87779c4bcc3924b11689b270d58f3424445110f47cfc4f9bbec`) and [`SHARK.OUT`](../../pascal-compat/oracle-outputs/SHARK.OUT) (331 bytes, SHA-256 `a3ba221d30f7d19431271eb598400504563791b1186b13cbce9874c2bce2fa7e`).

## Source inventory audit

The current routine inventory audit passed: 326/326 Pascal declaration sites matched, with no missing, stale, or redundant source locations. The ten `test_routine_inventory_audit.py` unit tests also passed. The updated source inventory has 165/223 mapped or scoped routines, 58 still pending, and 13 partial mappings; this does not close E2-01-AC001.

## Source identity and toolchain

- Tested local source revision: `240ec16b45f75488bc2012864372069acc290f97`, tree `72aff238e1d5312c464f10bb95e501ffc4b125ea`.
- Published source mirror for that tree: `2a01cd3bb1f65f5d2c0ff10a265b46b645726e43`.
- Reconstructed Pascal `GAME.PAS`: SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `ELEMENTS.PAS`: SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Shared production source: `zoo_game.c` SHA-256 `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`; `zoo_elements.c` SHA-256 `09d754012504974ab46ca6349b94454ee3a8220d31c4b45a838b95c7268711e8`.
- Current helper function-body SHA-256: `zoo_calc_direction_rnd` `e950b1079c4b12db9136fc495a030e1555f70967782675c465e2e54c6c14acce`; `zoo_calc_direction_seek` `3dbda64cfd43e56cb2858dd2687b26fc208f9fe6015bfb0ed2d4e222cb3180b0`.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), DOSBox-X 2022.09.0, Node v22.19.0, Python 3.13.7.

Commands:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -LionTickOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SharkTickOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Both comparators reported zero unexplained mismatches. E2-03 source-routine mapping coverage improves by two rows; E2-03-AC001 and E2-03-AC004 remain partial, and the E2-04 callback inventory remains open.
