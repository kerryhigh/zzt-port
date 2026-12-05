# E2-05 directional script-entry push differential

Date: 2026-12-05  
Blocker: E2-05  
Acceptance context: E2-05-AC002 (remains partial)  
Frozen branch rows: `E2-05-BR-OOP-0578` (`OOP.PAS:578`) and `E2-05-BR-OOP-0581` (`OOP.PAS:581`)  
Evidence class: D + DP + P, with the branch source mapping retained as S

## Scope

The original `OopExecute` directional-entry path checks whether the adjacent tile is non-walkable and, if so, calls `ElementPushablePush` before deciding whether the object can move. Existing `OOPENT.PAS` cases exercised only an Empty, walkable destination, so they did not execute this nested push branch or the false outcome of the post-push walkability check at `OOP.PAS:581`.

The focused `OOPBENT.PAS` probe directly invokes the unmodified reconstructed Pascal `OopExecute` for four fixed East-entry cases:

1. `/EAST` with an open Boulder destination.
2. `?EAST` with an open Boulder destination.
3. `/EAST` with a Boulder followed by Solid.
4. `?EAST` with a Boulder followed by Solid.

Each case captures 25 values: instruction cursor, stat count, object position/cycle/DataPos/under-tile, four board tile element/color pairs, and Boulder stat position/steps/cycle/DataPos/under-tile. The checked-in raw direct-Pascal output is [`2026-12-05-e2-05-oop-entry-push.out`](2026-12-05-e2-05-oop-entry-push.out), 262 bytes, SHA-256 `E170942F84E8D2CC0C3A060E3614CB54C87E47FBD07EF9A0480BC48DB0BF6E52`.

## Results

The two open cases both move the Boulder from x=11 to x=12 and move the object from x=10 to x=11; both cursors finish at 6. The post-push destination is walkable and the object moves. With Solid blocking the push, the post-push destination remains non-walkable, so the object does not move. The slash form rewinds its cursor to 0 for retry, while the question form finishes at cursor 6.

Two direct Turbo Pascal 5.5 sessions were run. Two successful direct-Pascal/production comparisons matched 4/4 routes and 100/100 captured fields. The complete runtime compatibility suite passed twice (exit 0), and the source-inventory audit remained at 55 frozen acceptance cases. There are zero Pascal/production field mismatches.

The first comparator invocation completed all 100 field comparisons but failed its additional board sanity assertion because that assertion mistakenly expected Solid element ID 26. The original element table assigns Solid ID 21. The assertion was corrected and the same oracle snapshot then passed; a second focused verifier run also passed. This was a test assertion error, not an engine differential.

## Reproduction and interventions

Run from the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\pascal-compat\verify.ps1 -OopScriptEntryPushOnly -PascalToolchain 'build\pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused verifier compiles the untouched reconstructed engine, then compiles `OOPBENT.PAS` with Turbo Pascal 5.5 and runs cases 1–4 under DOSBox-X. `VideoWriteText` is replaced with a no-op only to suppress display output. Each case creates a deterministic board, initializes its Object/Boulder stats, runs the original `OopExecute`, and captures its state. The probe does not patch OOP gameplay semantics or alter expected output.

The production side is `tools/runtime-compat/oop_movement.c::run_oop_entry_push_capture_checks`, built by the existing runtime verifier as `oop_movement.wasm`. That harness includes the shared `zoo_oop.c`, `zoo_elements.c`, and game/stat implementations, so `zoo_oop_execute`, `zoo_element_push`, and `zoo_stat_move` run as production code. The Node comparator compares all 25 fields in every case and checks the open/blocked tile arrangement and slash/query cursor distinction.

Toolchain used: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, not redistributed); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK `27.2.12479018` Clang 18.0.3; Node v22.19.0; Python 3.13.7.

Reference source: `OOP.PAS` SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. Local code checkpoint: `69142fc34ba0d5e6d51957a9024927eb64fb9bff`, tree `9969a118ea6434df27e7855a07b764d3054ef610`. Published mapped checkpoint: [`239e41a1c292aaf5dd4a1d54d2d07602e8901b2a`](https://github.com/kerryhigh/zzt-port/commit/239e41a1c292aaf5dd4a1d54d2d07602e8901b2a), same tree and parent-aligned remote ancestry.

## Limit

This supplements evidence for the existing `E2-05-BR-OOP-0578` and `E2-05-BR-OOP-0581` rows; it adds no acceptance ID, changes no denominator, earns no E2-10 fixture or clean-suite credit, and does not close E2-05-AC002 or E2-05. It covers East slash/question entry with a Boulder and Solid. Other entry directions and further push-chain/transport behavior remain governed by their existing inventory rows and evidence.
