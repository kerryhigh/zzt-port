# E2-04 Lion tick branch differential

## Result

The reconstructed Turbo Pascal 5.5 `ElementLionTick` and the shared LibZoo production callback match **5/5 cases and 155/155 captured fields** (150 behavioral fields plus five case identifiers). Evidence is **D+DP**. The focused runtime suite and Lion comparator exited 0.

This maps the Lion callback routine and its three existing branch records. It does not close E2-04, add an E2-10 fixture, or establish compatibility with the shipped DOS executable.

## Direct cases

| Case | Setup and source path | Result |
|---|---|---|
| 1 | Seed 3; `Random(10)=9` selects `CalcDirectionRnd`; `Random(3)=2` selects a horizontal step onto Empty. | Lion moves right; position, tile bytes, under-tile, random requests/results, and final RNG state match. |
| 2 | Seed 26; random direction yields `Random(10)=9`, `Random(3)=1`, and `Random(2)=1`. | Lion moves down; all captured values and final RNG state match. |
| 3 | Seed 0; `Random(10)=0` selects `CalcDirectionSeek`; player and Lion share a row. | Lion seeks right onto Empty; random-call order and final seed match. |
| 4 | Seed 3; random direction points right onto Solid. | Lion remains in place; the non-walkable, non-player route matches. |
| 5 | Seed 0; player is immediately right of the Lion on the same row. | Seek enters `BoardAttack`; player health changes from 15 to 5, the player receives damage color and `Ouch!`, the active stat tick and board timer change, and the message timer uses the `(0,0)` board-edge sentinel. All captured fields match. |

Each case records the actual Random call count, maximums and values, final 32-bit seed, Lion position, source and target coordinates/elements/colors, under-tile, health, stat count, player color, message bytes, active stat tick, and board time. The logical sound queue is not included in this probe's 31-field capture and remains covered by the separate E2-08 producer work.

## Oracle and instrumentation

- Direct oracle: `tools/pascal-compat/LIONPRB.PAS`, compiled and executed against the reconstructed Pascal engine in Turbo Pascal 5.5 under DOSBox-X.
- Production: `zoo_e_lion_tick` in `third_party/libzoo/src/libzoo/zoo_elements.c`, called through the production callback table by `tools/runtime-compat/oop_movement.c`.
- Comparator: `tools/pascal-compat/compare-lion-tick.js`.
- The Pascal gameplay source was not modified. The direct probe uses deterministic board/player setup, seeds 3, 26, and 0, and a `QuietWrite` sink. Production uses the same Pascal RNG recurrence with matching seeds and captures every requested maximum/result.
- `BoardCreate` initializes the `(0,0)` board-edge sentinel. The production fixture also seeds this sentinel because the attack route creates a message-timer stat there.
- Two early harness-only errors were corrected before the passing run: the vertical-route trace condition was aligned with `CalcDirectionRnd`'s `deltaX=0` condition, and the production fixture was given the board-edge sentinel. These were setup/trace errors, not engine behavior mismatches.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -LionTickOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Result: exit 0. The runner compiled the reconstructed engine and probe, ran the shared runtime compatibility suite, then compared the direct Pascal trace with production. Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X file version `2022.09.0`; Android NDK `27.2.12479018` Clang `18.0.3`; Node `v22.19.0`; Python `3.13.7`.

## Artifacts and source identity

- `LION.OUT`: 429 bytes; SHA-256 `76FF7C707F21E87779C4BCC3924B11689B270D58F3424445110F47CFC4F9BBEC`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 195,955 bytes; SHA-256 `8F884698DC81A9DA2963B2F787CDC089C6EF1CCCBFF039DFEBE76FD9966E2B2A`.
- Tested production/test source revision: local commit `6c3524047df0c0b25e84612684ac4d2e1b4f9a7d`, tree `124d01ac4b8af33391c0e35b3665b8e72b6b88db`.
- Reconstructed reference `ELEMENTS.PAS`: SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Reconstructed reference `GAME.PAS`: SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Production callback source `zoo_elements.c`: SHA-256 `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`.

The oracle is reconstructed Pascal, not an authentic shipped `ZZT.EXE`. Lethal damage through this Lion path, sound queue capture in this specific callback differential, broader element-pair interactions, and integrated game-loop effects remain open under E2-04/E2-10.
