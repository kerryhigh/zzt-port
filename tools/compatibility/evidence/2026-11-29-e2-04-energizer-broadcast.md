# E2-04/E2-08 Energizer broadcast-recipient differential

**Date:** 2026-11-29  
**Result:** passed direct compiled-Pascal/production comparison (**D+DP**); shared runtime assertions passed (**P**).  
**Acceptance status:** E2-04-AC003 and E2-08-AC003 remain partial. This adds no acceptance ID, blocker closure, clean-suite credit, or E2-10 replay credit.

## Compared routes

The focused probe directly invokes the reconstructed Pascal `ElementDefs[E_ENERGIZER].TouchProc` and the production `zoo_e_energizer_touch` callback. It compares three routes in deterministic board state:

| Route | Captured fields | Result |
| --- | ---: | --- |
| Broadcast recipients: two unlocked `:ENERGIZE` labels, one locked match, and one nonmatching label | 164 | Passed |
| First pickup with the one-time message enabled | 160 | Passed |
| Repeat pickup with the message already active | 160 | Passed |
| **Total** | **484/484** | **Passed** |

The broadcast row compares 22 state fields, all 30 message bytes, and all 112 queued sound bytes. Stats 1 and 2 advance to `DataPos=4`; locked stat 3 keeps `P2=1` and `DataPos=63`; nonmatching stat 4 keeps `DataPos=74`. The callback clears the Energizer tile while retaining color 63, sets the timer to 75, queues the priority-9 tune, and preserves the four-byte `KEEP` message plus its zero-filled captured tail. The first-use and repeat rows retain their earlier message/timer and complete sound-queue comparisons.

All three routes queue the same 112-byte logical sound pattern. The focused runtime suite additionally asserts the production sidebar-update flag. Sound-device output and frontend rendering are outside this engine comparison.

## Source-derived touch-origin audit

`ElementEnergizerTouch` accepts `sourceStatId`, `deltaX`, and `deltaY`, but its Pascal body does not read any of them. The in-scope call sites are player movement (`ELEMENTS.PAS:1391`), paused movement (`GAME.PAS:1540`), duplicator-triggered touch (`ELEMENTS.PAS:975`), and board-edge forwarding (`ELEMENTS.PAS:1240`, whose caller supplies zero). The source-defined calls therefore reach this callback with `sourceStatId=0`; the callback has no source-ID or delta-dependent branch. The direct probe exercises source ID zero with three distinct delta pairs. E2-10-F06 already supplies an integrated player-origin Energizer route. This focused case does not separately replay the duplicator and board-edge call chains; no new acceptance case is added for those contexts.

The Pascal callback's `OopSend(0, 'ALL:ENERGIZE', false)` side effect is compared across multiple recipients. `OopSend`'s Boolean return is discarded by the callback, so this probe does not treat that unused return as an additional observable callback result.

## Verification and provenance

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EnergizerTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- Engine-unit build, direct Pascal compile/run, shared runtime suite, and Pascal/production comparator all exited 0 on the committed run.
- Direct output matched 3/3 routes and 484/484 fields: 58 state fields, 90 message bytes, and 336 sound bytes.
- One earlier attempt in this supplemental run stopped at a test-fixture mismatch because the setup cleared stat 0 before the message-timer case. Preserving stat 0 fixed the fixture; the corrected pre-commit and committed comparisons both passed. No production mismatch was observed.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK Clang 18.0.3 for the shared runtime harness.
- Tested local source commit `735692f5ad1287416f42009a6266ee360936d7f9` (tree `f4f329d970b76609e81747a3fd23e68e799af9e0`); published mirror [`ac15218a23df24517084741d9288842ef90d0f8c`](https://github.com/kerryhigh/zzt-port/commit/ac15218a23df24517084741d9288842ef90d0f8c) has the same tree. The connected GitHub integration confirmed all five changed file blobs match local.

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `ENERGY.OUT` | 1,475 | `B3D052D8320C36ABC4974E665820052070D332373728C9DD042EFD91F1443D00` |
| `oop_movement.wasm` | 196,010 | `30D8F4AB02982427BB09E43F7D56D2C2F12A949001AED730BE57D25E66901895` |
| `ENERGYPR.PAS` | 6,831 | `66124B0B9B3D938C3B4CE24BB87DCA3D4A5AFA00A5A8BB0ACAF23CE09D9A4E3C` |
| `compare-energizer-touch.js` | 5,988 | `8DF4BDB464F5284538043312FD8046AD927CA5218F08E689928BD5535EBD155D` |
| `oop_movement.c` | 318,861 | `7BD1AE25269D5C1C33AA3A4BA6616E32BD5A1C3675524F6B8B2BA97903BFA2B4` |
| `runtime-compat/verify.ps1` | 40,897 | `A5A590CCD4F054A16F8D0CAC1DCD6B6BD37541A1DE27A02960F3608E3EB0A90A` |
| `runtime-compat/run.js` | 49,620 | `0D2108387FCBFB3BF97F6AD57B5A3887C6314E9890561CD420FBAFCF59726E56` |

The clean reconstructed `ELEMENTS.PAS` hash remains `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; production `zoo_elements.c` remains `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`. No reference gameplay or production engine semantics were modified.
