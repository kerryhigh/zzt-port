# E2-05 `#PLAY` sound producer with aliased script cursor

**Evidence classes:** D + DP; the shared runtime suite is separately classified P.  
**Acceptance case:** E2-05-AC002 remains partial. This reuses the six existing producer routes and adds no acceptance ID, integrated-replay credit, or clean-suite credit.

## Scope and setup

The direct Turbo Pascal probe initializes a world and board, places one object at (10,10), and runs the existing six scripts: normal tune parsing, an empty tune, sequential `#PLAY` commands, appending to an active sound buffer, blocked queueing, and the 128-note short-string boundary. In every route, `OopExecute` receives `Board.Stats[1].DataPos` itself as its `var` cursor. Output includes the real `DataPos`, `DataLen`, cycle, sound flags/cursors, and active queue bytes.

The production harness executes LibZoo's real `zoo_oop_execute` and sound queue path with the corresponding scripts and initial sound states. It passes `stats[1].data_pos` by reference and compares the same values. The 128-note case still validates the existing 255-byte Pascal short-string result and following cycle state.

## Results

Two independent focused runs passed:

- D: 2/2 direct compiled-Pascal sessions reproduced the pinned output byte-for-byte.
- DP: 2/2 Pascal-to-production comparisons matched all six cases and 343/343 state and active queue values per run. Each run compared 11 scalar values per route (66 total) and 277 active sound-queue bytes across the routes.
- P: the shared runtime compatibility suite passed in both focused runs.
- Unexplained mismatches: 0.

The pinned direct-Pascal output is [`2026-12-05-e2-05-oop-play-sound-alias-state.out`](2026-12-05-e2-05-oop-play-sound-alias-state.out): 851 bytes, SHA-256 `7A5E4260DCD9EC4FE9B9374B8A4AF2BBAE017A5779B604BACC8B613C57333F21`.

## Oracle and interventions

The reference gameplay units were not edited. Each route calls `WorldCreate` and `BoardCreate`, constructs the stated object/script/sound state, resets `DataPos`, and invokes original `OopExecute` with `Board.Stats[1].DataPos` passed by reference. The probe allocates the text I/O buffer required by the compiled Pascal program and writes captured values to `OOPPLAY.OUT`. The production harness initializes corresponding state, executes the real OOP and queue routines, and captures their state. It normalizes LibZoo's zero-based sound-buffer cursor to Pascal's one-based `SoundBufferPos`; it does not compare host pointers or environment-dependent memory bytes.

Reference source hashes:

- `third_party/reconstruction-of-zzt/SRC/OOP.PAS`: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`
- `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`

Probe/tool fingerprints:

- `tools/pascal-compat/OOPPLAY.PAS`: SHA-256 `E24ED0AFD953FED61F898282FF5852C9C3E843C90A10C85AB2FBC243CD226036`
- `tools/runtime-compat/oop_label.c`: SHA-256 `262A0A33F4C49541DA7F84027E6D3F0B10E9A558735EF8F07E727793B94012A3`
- `tools/pascal-compat/compare-oop-play.js`: SHA-256 `186141903925A8A5D2D30490220B822D65495D43B35C02C6ED8C48949B323934`
- Built production harness `oop_label.wasm`: SHA-256 `85ED74298C813DC33727CD21EB97B1487DBF3287D65EDC56C4EAD680AF3B19FA`
- Borland Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`
- DOSBox-X 2022.09.0: SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`
- Node.js 22.19.0; Python 3.13.7.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SoundPlayOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Turbo Pascal and DOSBox-X are external verification dependencies and are not redistributed by this project.

## Limit

This adds cursor-alias evidence to the six existing `#PLAY` sound routes. It does not finish the frozen command-by-command OOP cursor/state matrix, test the full game loop, or close AC002.
