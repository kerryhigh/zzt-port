# E2-04-AC003 Bear attack branch differential

**Date:** 2026-11-29  
**Result:** passed (D/DP; production runtime suite P also passed)  
**Acceptance status:** E2-04-AC003 remains partial. No acceptance ID or blocker status changed, and this run adds no E2-10 fixture or clean-suite credit.

## Comparison

The direct compiled reconstructed-Pascal `ElementBearTick` probe and the production LibZoo Bear callback match all six cases: **86/86 captured integers**, comprising **80 behavioral fields plus six case identifiers**. There are zero unexplained differences.

| Case | Verified behavior |
|---|---|
| `horizontal_first` | Bear moves one cell toward the player horizontally. |
| `aligned_vertical` | When X is already aligned, Bear moves one cell vertically. |
| `range_stop` | P1 range threshold leaves Bear and tiles unchanged. |
| `solid_block` | A non-walkable, non-attackable Solid tile blocks movement and remains unchanged. |
| `player_attack_nonlethal` | Bear attacks the player through `BoardAttack`; health changes 15→5, the player tile becomes color `$7F`, `Ouch!` is displayed with the expected message-timer stat at `(0,0)`, and the priority-4 eight-byte hit sound survives later lower-priority requests. |
| `breakable_attack` | Bear and the Breakable are removed, the target's `$3A` color byte remains, player health and message stay unchanged, and the priority-3 Bear-damage sound survives the lower-priority attack sound. |

The final two rows capture health, stat count and current stat tick, target and Bear tile element/color, the message-timer tile, timer stat coordinates/P2, message bytes, sound priority/length, and all eight active sound bytes. The earlier four rows retain their six movement/tile fields.

Turbo Pascal's direct output is 213 bytes, SHA-256 `71C26A7DF8C80237BE52AEB887C23397D3508D7E3364144CE3B1C6BF91846A1C`. Production's `oop_movement.wasm` capture module is 197,810 bytes, SHA-256 `D001066D30C65A27F0368B3EB10001EE19ECBBC83BEB649F917E1669A30BCB74`.

## Oracle controls and evidence classes

The untouched reconstructed Pascal routines remain the oracle. The probe adds setup and output capture only: it creates a fresh world/board per attack case; explicitly sets player/Bear stats, health, tick position, target tile/color, and sound-queue state; replaces `VideoWriteText` with a quiet sink; and captures the logical `SoundBuffer` with hardware sound disabled. It does not patch `GAME.PAS`, `ELEMENTS.PAS`, or any gameplay routine.

The production side invokes the actual shared `zoo_e_bear_tick` element callback and its production attack, damage, stat-removal, message, and sound-queue routines. The compiled-Pascal/production comparison is **D+DP**. The full runtime compatibility runner is separate **P** evidence; it passed, but does not replace the direct comparison or authentic executable testing.

This probe tests a nonlethal player hit. Separate existing DamageStat probes cover health-edge behavior. Integrated Bear interaction in the ten-fixture replay and comparison with an authentic shipped `ZZT.EXE` remain open; no claim of complete Bear or Engine 2.0 compatibility is made.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BearTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The command exited 0. It compiled the reference units and `BEARPROBE.PAS` with Borland Turbo Pascal 5.5, ran the direct probe in DOSBox-X, ran the shared runtime compatibility suite, and completed the D/DP field comparison.

| Tool | Version / identity |
|---|---|
| Turbo Pascal | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | executable file/product version `2022.09.0`; SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |
| Node.js | `v22.19.0` |
| Python | `3.13.7` |
| Android NDK Clang | NDK `27.2.12479018`, Clang `18.0.3`; SHA-256 `DCDDC0336730B1053998E305CC41B93614C62209ACB96B4875D44FC3A2B2D522` |

Reference-source hashes: `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `GAMEVARS.PAS` `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`; `SOUNDS.PAS` `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378`.

Tested source revision: local `9988aeed21269d229eb49ae0f7cafb6f4d1458d7`, tree `9e58d693f877ea6698885e7c59dd9bb580ba06aa`. The corresponding implementation checkpoint is published on [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port/commit/5906b81254bb7a830940023c12e88d0fdd4f60ef), with the same tree.
