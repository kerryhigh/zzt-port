# E2-07 AC003: Sound drum initialization RNG callers

**Acceptance cases:** `E2-07-RNG-SOUNDS-0118`, `E2-07-RNG-SOUNDS-0121`, `E2-07-RNG-SOUNDS-0128`, `E2-07-RNG-SOUNDS-0130`  
**Evidence:** direct compiled Pascal (**D**), direct production differential (**DP**), source mapping (**S**)  
**Result:** all four caller rows passed; E2-07-AC003 remains partial.

## Source path and initialization order

The untouched reconstructed `SOUNDS.PAS` SHA-256 is `9a24453f13ea86cf832719f204bef135b41a0fd6fed4c1d80657551516406378`. `SoundInitDrumTable` runs in the `Sounds` unit initializer at `SOUNDS.PAS:105,343`, before the program body in `ZZT.PAS` calls `Randomize` at line 146. The generated table therefore uses the Turbo Pascal process-start `RandSeed`; `ZZT.PAS` subsequently resets that seed before gameplay.

The four inventoried call sites are:

- `SOUNDS.PAS:118`: fourteen `Random(5000)` calls populate drum 4.
- `SOUNDS.PAS:121`: eight `Random(1600)` calls populate even slots 2 through 16 in drum 5.
- `SOUNDS.PAS:128`: fourteen calls with ranges 40, 80, …, 560 populate drum 8.
- `SOUNDS.PAS:130`: fourteen `Random(440)` calls populate drum 9.

Together they execute 50 calls. Drum 5 has `Len=14`, so its eighth random value is stored in `Data[16]` but is not played. That call still advances `RandSeed` and affects the later drum 8/9 values. The probe records it explicitly.

## Direct probe and production comparison

`tools/pascal-compat/DRUMRNG.PAS` uses the unmodified `Sounds` unit. Unit initialization calls the original `SoundInitDrumTable` before the probe body; the probe captures the four table rows, drum 5's otherwise unplayed `Data[16]`, call count, and final `RandSeed`. It does not override the seed or alter the reference source.

`tools/runtime-compat/sound_tick.c::run_sound_drum_table_checks` uses the actual shared production `zoo_sound_tick` dispatcher to capture the four 14-frequency drum patterns. It also advances the shared `zoo_random_next` from seed zero through the 50 source-mapped ranges, including the hidden drum-5 draw, and captures final seed words. `tools/pascal-compat/compare-drum-table.js` compares all 50 ranges/results and both final 16-bit seed words, then compares the 56 frequencies emitted by production dispatch against Pascal's played table entries.

All **50/50** Pascal range/value pairs and the final `RandSeed` words matched production. All four 14-frequency patterns matched (**56/56** frequencies). The Pascal final seed was low/high `32598/46406`. The drum-5 hidden `Data[16]` value was `1723` and was included in the RNG differential even though the 14-entry pattern does not play it. No sound device or hardware output is involved.

The direct probe does not sample `RandSeed` before unit initialization, since adding a hook there would change the path under test. The comparator reverses the verified 50-step Turbo Pascal LCG from the captured final state and infers initial `RandSeed=0`. That starting value is therefore a derived inference supported by the compiled-Pascal table output and production comparison, rather than a directly sampled pre-initialization field.

The generated `build/pascal-compat-verification/DRUMRNG.OUT` is intentionally not committed. It was 358 bytes with SHA-256 `4f1782149134871f431e21f462072c3c70ffaf6c7ad71bcbfae4c7d128ad1c37`; all six output lines are frozen in `tools/pascal-compat/verify.ps1`.

## Verification run

- Borland Turbo Pascal 5.5 under DOSBox-X 2026.10.01; runtime comparator under Node.js 22.19.0.
- Clean command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'` — exit code **0**.
- Full run: **156/156** direct Pascal sessions (59 standard, 97 standalone), **81/81** configured direct Pascal/production comparisons, and F01–F10 (**238** integrated checkpoints, **824,821** state fields, **169** logical cycles); zero unexplained comparable mismatches.
- Runtime command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` — exit code **0**.
- After the full suite, the focused comparator was rerun with the reverse-state inference assertion enabled; it exited **0**. This focused rerun is recorded separately and is not counted as an extra full-suite comparison.
- Tested local commit: `94c5a7157b6add21e7d4c6885f54722020fc3acf`; tree: `b5bb4ec30177876907e835c82cd9464f3055fb60`.
- Published mirror commit: `e41c2ad0525ce4b7016a59b251f7368322ce48a7` (same tree).

These results close only the four listed caller rows. AC003 is now 26/29 directly verified; the remaining direct caller rows are the three `GAME.PAS` sites at 1515, 1564, and 1699. `Randomize` time seeding and the register-message path remain open.
