# E2-08 BoardPrepareTileForPlacement cell writes

**Date:** 2026-12-10  
**Evidence:** D+DP  
**Result:** The frozen `BoardPrepareTileForPlacement` draw call at `GAME.PAS:1002` now has exact ordered-write evidence across five controlled calls. E2-08-AC002 remains partial; E2-08-AC005 remains pending.

## Results

Two fresh Turbo Pascal 5.5/DOSBox-X sessions emitted byte-identical 262-byte `STATPREP.OUT` captures (SHA-256 `E177B48F954FC6FC8286E739F4A80E550681B606D9F8F643BE31D18D0381DE9B`). One current D/DP comparison matched all 100 fields across five real calls and seven ordered video writes (28 x/y/DOS-attribute/CP437 fields).

| Route | BoardPrepare behavior | Ordered video writes |
| --- | --- | --- |
| Player/stat 0 at tile (30,12) | Refuse placement and still redraw the player | `(29,11,31,2)` |
| Object stat at (20,10) over water | Remove the stat, then execute the unconditional outer draw | `(19,9,31,176)`, `(19,9,31,176)` |
| Solid tile (25,10) | Clear the non-placeable tile, retain color byte `$4E`, then draw empty | `(24,9,15,32)` |
| Water tile (26,10) | Preserve placeable-on-top water and its color, then draw it | `(25,9,47,176)` |
| Zero-length aliased script at (20,10) | Remove the stat without freeing the shared script, then execute the outer draw | `(19,9,15,32)`, `(19,9,15,32)` |

The tuple format is video x, video y, DOS color attribute, and CP437 byte. The duplicate writes for the object and zero-length-alias routes are source order: `RemoveStat` redraw first, then the unconditional `BoardPrepareTileForPlacement` draw. The shared active script allocation remains intact in the alias route.

## Source and test implementation

- Reference routine and callsite: unchanged reconstructed `GAME.PAS:1002`; `BoardPrepareTileForPlacement` calls `BoardDrawTile(x, y)` after each result branch.
- Reference `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Probe: [`STATPREP.PAS`](../../pascal-compat/STATPREP.PAS), SHA-256 `813A7BE5847410B5C592453532A716D1203038851DCA3E1DF7CE3DD274453EBE`. It captures the output-only Pascal `VideoWriteText` callback during the unchanged routine calls.
- Comparator: [`compare-stat-prepare.js`](../../pascal-compat/compare-stat-prepare.js), SHA-256 `D95C92FAE0D50C5C712E5A63BA919FA9469D9CEACBEB9831906A9952E8853FD6`. It enforces route write counts, compares all tuple fields, and includes surrounding fields on a mismatch.
- Production path: `zoo_board_prepare_tile_for_placement` -> `zoo_stat_remove` when applicable -> `zoo_board_draw_tile` -> the actual video callback, captured by `run_oop_board_prepare_capture_checks` in `oop_movement.c`. Production capture harness SHA-256 `BB62A48A79644AA72FB396A223F15580D7980A86378BBB2646D98451AC8ADA30`.
- The test harness initializes the player's glyph to 2, matching `zoo_state_init` and the Pascal element default. It does not change production gameplay.
- Retained direct Pascal capture: [`2026-12-10-e2-08-board-prepare-cell-events.out`](2026-12-10-e2-08-board-prepare-cell-events.out), 262 bytes with SHA-256 `E177B48F954FC6FC8286E739F4A80E550681B606D9F8F643BE31D18D0381DE9B`.
- Compared production WebAssembly module: 303,107 bytes, SHA-256 `14B09EDCDA6A6AE2AB4811A03AEDC7E3DE474BD30368B2F0D97291C35E80D95E`.

## Verification boundary

- Passing command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardPrepareOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit 0).
- The final run compiled the reconstructed Pascal engine and probe, repeated two fresh direct Pascal sessions, rebuilt and passed the production runtime suite, then matched 100/100 fields and 7/7 ordered writes.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Tested local source revision `5e4dc7d1e802d2314cde940a1e9a69c6c4bbb8a1`, tree `e30185ce5e07bb3c4e0bbb58328c5e9419d4171b`; published code checkpoint `e52d92939086fdfed21f509bc13125bee48a14ef` has the same tree.
- Three preliminary focused invocations exposed harness-only issues (one comparator syntax error; the player glyph was not initialized in the production test setup; and the captured alias-route tuple block was placed after the replacement AddStat instead of at the Pascal call boundary). The harness was corrected to mirror the source-defined initial player glyph and capture order. The final direct differential passed. These attempts exposed no production gameplay change and are not counted as unexplained compatibility mismatches.
- This verifies the `GAME.PAS:1002` callsite in these five routes only. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure. Other E2-08 source callers and branches remain open.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -BoardPrepareOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```
