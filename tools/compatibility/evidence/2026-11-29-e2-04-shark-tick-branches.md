# E2-04 Shark tick branch differential

## Result

The reconstructed Turbo Pascal 5.5 `ElementSharkTick` and the shared LibZoo production callback match **4/4 cases and 124/124 captured integers** (120 behavior fields plus four case identifiers). Evidence is **D+DP**. The shared runtime compatibility suite and the focused Shark comparator both exited 0.

This accounts for the Shark routine, callback, and its three existing branch inventory records. It does not close E2-04, add an E2-10 integrated fixture, or establish compatibility with the shipped DOS executable.

## Direct cases

| Case | Setup and source path | Result |
|---|---|---|
| 1 | Seed 3; `Random(10)=9` selects `CalcDirectionRnd`; `Random(3)=2` moves right onto Water. | Shark moves onto Water; final RNG seed and tile/under-tile fields match. |
| 2 | Seed 0; `Random(10)=0` selects `CalcDirectionSeek`; player is on the same row and Water is adjacent. | Shark moves onto Water; final RNG seed and tile/under-tile fields match. |
| 3 | Seed 0; seek selects the adjacent empty tile. | Shark remains in place; source/destination tile and under-tile fields match. |
| 4 | Seed 0; seek selects an adjacent player. | Shark attack removes the Shark, reduces player health from 15 to 5, sets the player damage color and `Ouch!` message timer, adjusts the active stat tick, and resets board time; all captured fields match. |

Each case captures the random results, maximums, call count, final 32-bit seed, stat position and under-tile, source/destination elements and colors, player health/color, message bytes, stat count, current stat tick, and board time.

## Oracle and instrumentation

- Direct oracle: `tools/pascal-compat/SHARKPRB.PAS`, compiled and executed against the reconstructed Pascal engine in Turbo Pascal 5.5 under DOSBox-X.
- Production: `zoo_e_shark_tick` in `third_party/libzoo/src/libzoo/zoo_elements.c`, called through the production callback table by `tools/runtime-compat/oop_movement.c`.
- Comparator: `tools/pascal-compat/compare-shark-tick.js`.
- The Pascal reference gameplay source was not modified. The probe uses deterministic board/player setup, seeds 3 and 0, and a `QuietWrite` sink so DOS text output does not affect captured behavior. Production uses the same Turbo Pascal 5.5 RNG recurrence with the matching seeds and records each requested maximum/value.
- `BoardCreate` defines the `(0,0)` board-edge sentinel. The production fixture now seeds that sentinel because the player-attack route creates the message timer there. Shark and Player colors come from their Pascal element definitions.
- An initial harness attempt used a hard-coded Shark color and omitted the `(0,0)` sentinel; those fixture-only differences were corrected. No engine gameplay change was needed, and they are not counted as compatibility mismatches.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -SharkTickOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Result: exit 0. The focused runner compiled the reconstructed engine and probe, ran the shared runtime suite, and compared the direct Pascal result to production. DOSBox-X file version was 2022.09.0; Turbo Pascal `TPC.EXE` SHA-256 was `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; Node was v22.19.0; Python was 3.13.7.

## Artifacts and source identity

- `SHARK.OUT`: 331 bytes; SHA-256 `A3BA221D30F7D19431271EB598400504563791B1186B13CBCE9874C2BCE2FA7E`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 198,217 bytes; SHA-256 `A72D26CE37F696E23A291F78DFF896F45147130DD676B3EB1D891DC27160E7D5`.
- Reconstructed reference `ELEMENTS.PAS`: SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Reconstructed reference `GAME.PAS`: SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

The probe compares the reconstructed Pascal implementation, not an authentic original `ZZT.EXE`. Broader element-pair behavior and integrated-game-loop effects remain open under E2-04 and E2-10.
