# E2-06 AC002 — adjacent free blocks and reuse

Date: 2026-12-11  
Evidence classes: **D + DP + P**  
Frozen inventory: `engine-2.0-initial-freeze-correction-26`, 59 cases (unchanged)

## Result

Two fresh Turbo Pascal 5.5 sessions ran the unchanged reconstructed `GAME.PAS` routines and emitted identical 75-byte captures. The direct Pascal/production comparator matched all **26/26** captured fields. The complete focused production runtime suite exited 0, including the new adjacent-free regression. No unexplained mismatch was found.

The controlled allocation sequence adds scripts of 32, 48, and 16 bytes in that order; removes stat 1 twice so the first two script blocks become adjacent frees; then adds a 64-byte script. Pascal's heap and the shared production allocator both reuse the first freed block for the replacement. The surviving 16-byte keeper remains intact. The capture checks stat counts, tile restoration, replacement state, script edge bytes, and logical identity relationships against all three prior allocations. It compares pointer identity as booleans only; numeric addresses are not compared.

## Oracle and production routes

- Direct oracle: `tools/pascal-compat/ADJFRE.PAS` calls original `WorldCreate`, `BoardCreate`, `AddStat`, and `RemoveStat`; it does not patch gameplay code. `IoTmpBuf` is initialized and `VideoWriteText` is replaced with a no-op solely to suppress display output.
- Original routines: `third_party/reconstruction-of-zzt/SRC/GAME.PAS:898` (`AddStat`) and `:927` (`RemoveStat`). Pascal source SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Production implementation: `third_party/libzoo/src/libzoo/zoo_game.c:557` (`zoo_stat_add`) and `:637` (`zoo_stat_remove`); source SHA-256: `5ACA5421C6C3C703403AA8A2B37DA5BFE5BD96493335D5A2168998859775B848`.
- Production capture invokes those actual shared APIs from `tools/runtime-compat/oop_movement.c::run_oop_stat_adjacent_free_checks`; `stat-adjacent-free-smoke.js` checks the 26-field expected capture. `compare-stat-adjacent-free.js` then differentially compares the shared-engine output to both direct Pascal outputs.
- Oracle output: [`2026-12-11-e2-06-adjacent-free.out`](2026-12-11-e2-06-adjacent-free.out), 75 bytes, SHA-256 `8E92C9FD492E02D2FCBF4F903AB488BA17B6B4B695527F168BB33AB35C37DF7B`. The two fresh output files had the same hash.
- Focused command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatAdjacentFreeOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit 0). The route runs the runtime verifier and then the direct differential comparator.
- Runtime verification: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` (exit 0; included in the focused command).

## Toolchain and provenance

- Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` (external proprietary dependency; not redistributed).
- DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3 for the runtime WebAssembly harness; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production WASM capture: `build/runtime-compatibility/oop_movement.wasm`, SHA-256 `4031C4976998595B2ECD20DEFA76DCCA421F217CBCC022B006B2CA9AFB49909A` (ignored generated artifact).
- Tested atop root source revision `e299a920b6a30e2fec2d97f7e8106ae9b1d0f25d`, tree `defdc6b6230e26e004a73a4422d6dbfced321afa`, with the recorded working-tree probe and harness changes.

This adds supplemental evidence to existing `E2-06-AC002`; it adds no acceptance ID, integrated fixture, or clean-suite credit. AC002 and blocker E2-06 remain partial. Other allocation/free histories, aliases, and text-window boundaries in the frozen requirement remain unverified.
