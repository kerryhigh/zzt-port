# E2-04 Centipede Head player-attack branches

## Result

The reconstructed Pascal `ElementCentipedeHeadTick` and shared production `zoo_e_centipede_head_tick` matched both player-attack routes: a Head without a follower and a Head with one linked Segment. The direct Pascal outputs matched **166/166** attack-state fields across **2/2** cases. In the same focused run, the five existing Head/Segment cases matched **190/190** fields, for **356/356** fields in the combined comparator.

This verifies both existing frozen source branch rows `E2-04-BR-ELEMENTS-0255` and `E2-04-BR-ELEMENTS-0256`. It adds no acceptance IDs, integrated-replay credit, clean-suite credit, or blocker closure. E2-04 remains partial.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The run exited 0. It compiled the reconstructed engine units and probe with Borland Turbo Pascal 5.5, ran the original callbacks under DOSBox-X, ran the runtime compatibility suite (exit 0), then compared direct Pascal output with the production WASM capture. The probe program ran its ordinary five cases and each attack case in a separate DOS program process. The production capture calls the real shared LibZoo Head callback; it does not use a separate Centipede behavior model.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X file version `2022.09.0` (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node `v22.19.0`.

## Controlled cases and captured state

Both cases place the player at `(11,10)` and the Head at `(10,10)` with step `(1,0)`, `P1=0`, and `P2=0`. `RandSeed` begins at 0. The aligned-player checks consume two `Random(10)` draws (0 and 6), leave the Head moving right, and take the player-attack branch. The emitted post-callback RNG trace replays those two draws from the same seed and restores the callback's final `RandSeed`; it does not alter the callback state. The engine and reconstructed gameplay source are not instrumented or patched.

| Case | Chain | Pascal/production outcome |
|---|---:|---|
| `attack-no-follower` | Head only | Health 15→5; Head stat removed; player color/message/timer/board time/current-stat index and priority-4 sound queue match. |
| `attack-follower` | Head + one Segment | Health 15→5; attacking Head stat removed; former follower remains at `(9,10)` as the new Head and is renumbered; message timer, links, tiles/colors, board time/current-stat index, and sound queue match. |

Each row compares 83 numeric fields: RNG draw ranges/values and final seed; health, board stat count, tick index and timer; player/message/tile state; stats 0–2 with links, parameters and tile attributes; and sound priority, buffer length/position/play state and bytes. Pascal's one-based sound position is compared to production after normalizing the C offset by one.

## Evidence files

| Output | Bytes | SHA-256 | Cases / fields |
|---|---:|---|---:|
| `build/pascal-compat-centipede-tick/CENTIA1.OUT` | 234 | `893073AE2CFED17304E6B2E8874A4F2C534F3C3752B7B029951FEE16E558F144` | 1 / 83 |
| `build/pascal-compat-centipede-tick/CENTIA2.OUT` | 229 | `8A7FAB16825176A02CE386C4B25828C36539E06D07F1DDCE63076D5EEB52A2F1` | 1 / 83 |
| `build/runtime-compatibility/oop_movement.wasm` | 216827 | `8F5D794F157F1584E564258FDCDF2983034EE91020126DF01DBDC6F04A3669A2` | 2 / 166 attack fields |

Relevant immutable reference-source hashes: `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `SOUNDS.PAS` `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378`. Production gameplay sources were unchanged: `zoo_elements.c` `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747` and `zoo_game.c` `17757078359757B6DE4335DA04758D66BD36760E5F4F52E1D82DF33CC91275A6`.

## Evidence classification and limits

- **D:** The Turbo Pascal 5.5-compiled reconstructed engine invoked the original Head callback, `BoardAttack`, damage, stat-removal, message and sound routines.
- **DP:** The 166 attack fields matched the production shared-engine capture; the five earlier cases in the same comparator also passed.
- **S:** Branch attribution comes from the controlled initial tile/follower state and the source expressions. Local Pascal branch booleans were not instrumented.

`VideoWriteText` is intentionally quiet in this direct callback probe. The resulting tile and color state is compared, but this run does not compare ordered display-write events or the attack through the integrated gameplay loop. Those requirements remain in scope elsewhere in E2-04/E2-10. No unexplained mismatch was observed in these captured fields.
