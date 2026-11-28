# E2-07 AC003: DrawPlayerSurroundings RNG caller

**Acceptance case:** `E2-07-RNG-ELEMENTS-1290`  
**Evidence:** direct compiled Pascal (**D**), direct production differential (**DP**), source mapping (**S**)  
**Result:** passed for this caller; E2-07-AC003 remains partial.

## Source and implementation

The untouched reconstructed reference at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:1290` contains `Color := $09 + Random(7);` in `DrawPlayerSurroundings`. Its SHA-256 is `9850c7c2f3b8bfa16b2d4842a8a7b1fe5100630c3c7d3c73c5007ebc095c4f71`. The production mapping is `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_draw_player_surroundings`.

## Probe and controlled inputs

`tools/pascal-compat/DRAWRNG.PAS` compiles and calls the original Pascal `DrawPlayerSurroundings(30, 12, 1)`. It creates one player at `(30,12)`, one exposed empty cell at `(31,12)`, and solid neighboring cells. Seeds `0, 1, 2, 3, 4, 5, 7` were chosen to exercise every possible `Random(7)` result. The probe records the result, both 16-bit words of the resulting `RandSeed`, the target tile element/color, and an adjacent sentinel tile.

The compiled reference source was not changed to produce these results. The runner uses the reconstructed Pascal source in its clean verification staging copy. The probe calls `New(IoTmpBuf)` before `WorldCreate` to preserve startup allocation order, assigns a no-op `VideoWriteText` callback to suppress display output, and initializes deterministic board state. It previews the random value, resets `RandSeed` to the same starting seed, then invokes the original caller.

The production harness invokes the shared `zoo_draw_player_surroundings` routine and supplies `zoo_random_next` through a deterministic test callback. It captures the same seed words, random range/result, call count, and board cells. The comparator checks all eleven numeric fields for each seed.

## Results

All seven outcomes `0..6` occurred. Pascal and production matched **77/77 numeric fields** with zero differences. The resulting tile colors were `9, 14, 13, 11, 10, 15, 12` for seeds `0, 1, 2, 3, 4, 5, 7`, respectively. Each case made one call with range `7`; target element/color and sentinel element/color matched.

| Seed | `Random(7)` | Final `RandSeed` low/high | Target color |
|---:|---:|---:|---:|
| 0 | 0 | 1 / 0 | 9 |
| 1 | 5 | 33798 / 2056 | 14 |
| 2 | 4 | 2059 / 4113 | 13 |
| 3 | 2 | 35856 / 6169 | 11 |
| 4 | 1 | 4117 / 8226 | 10 |
| 5 | 6 | 37914 / 10282 | 15 |
| 7 | 3 | 39972 / 14395 | 12 |

The generated `build/pascal-compat-verification/DRAWRNG.OUT` is intentionally not committed. It was 279 bytes with SHA-256 `67d816ab231ac99d29df8ebc467da6b29d2e17cef3d59701c4f700aee85e1005`; its seven rows are also frozen in `tools/pascal-compat/verify.ps1` and checked during the clean run.

## Verification run

- Turbo Pascal 5.5 (`TPC.EXE`, external dependency) under DOSBox-X 2026.10.01.
- Runtime comparator: Node.js 22.19.0 and the production WASM harness built by `tools/runtime-compat/verify.ps1`.
- Pascal command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'` — exit code **0**.
- Full run: **155/155** direct Pascal sessions (58 standard, 97 standalone), **80/80** configured direct Pascal/production comparisons, and F01–F10 (**238** integrated checkpoints, **824,821** state fields, **169** logical cycles); zero unexplained comparable mismatches.
- Runtime compatibility command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` — exit code **0**.
- Tested local commit: `414e4e6de2405d3aa857e976703928fd95a68ee5`; tested tree: `c0a44290ba7d5d857902634434d3e3d4acf76a1c`.
- Published mirror commit: `313d27f6d5b8ecd2c2cf902e4b7573b396cce83f` (same tree).

This case closes only the direct caller row `E2-07-RNG-ELEMENTS-1290`. The frozen AC003 inventory remains 22/29 direct callers, with seven callers still lacking direct D/DP evidence. `Randomize` time seeding and the unresolved `GAME.PAS:1699` register-message path remain open.
