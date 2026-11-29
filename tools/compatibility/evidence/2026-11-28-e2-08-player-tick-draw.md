# E2-08-AC004: Player tick glyph and cell-write comparison

**Date:** 2026-11-28 (America/Chicago)  
**Acceptance case:** E2-08-AC004 only. The fixed inventory remains at 54 cases; E2-08 remains open.  
**Evidence:** direct compiled Pascal (**D**) and direct Pascal/production differential (**DP**).  
**Tested code:** local commit [`7eea238`](https://github.com/kerryhigh/zzt-port/commit/aff820546816e1fa0dc5cc9edee3f5c4fdd84079), tree `04e208dd1c91fd21b8bab37968c1ec926a53a20d`; published code mirror `aff820546816e1fa0dc5cc9edee3f5c4fdd84079`.

## Coverage and result

`DRAWPRB.PAS` invokes the original `ElementDefs[E_PLAYER].TickProc(0)` and intercepts `VideoWriteText` only to capture emitted cell writes. It exercises 18 Player tick routes:

- Every `CurrentTick` residue 0 through 13 while energized, covering the seven even-phase colors and the odd-phase color, with both glyph-toggle directions.
- Energizer expiration on the current tick, including its two ordered duplicate writes.
- Normal reset caused by a stale Player glyph while the tile color is already `$1F`.
- Normal reset caused by a stale tile color while the Player glyph is already `#2`.
- Stable normal state, which must not redraw.

The comparison checks Player character state, raw tile color attribute, remaining energizer ticks, write count, and each emitted `(x, y, attribute, CP437 byte)` tuple. All **144 Player state/write fields matched** with no differences. In the 14 energized phase cases, even residues emit attributes `$1F`, `$3F`, `$5F`, `$7F`, `$2F`, `$4F`, and `$6F`; odd residues emit `$0F`. The expiry case emits two identical writes at `(9,9)` with attribute `$1F` and glyph byte `1`.

This directly verifies the known metadata adaptation: Pascal mutates `ElementDefs[E_PLAYER].Character`, while LibZoo stores `state.player_character` and renders it through its Player draw callback. The comparison confirms the resulting virtual cells for every tick phase and reset branch in this callback behavior.

The focused command was:

```powershell
node tools/pascal-compat/compare-element-draw.js `
  build/pascal-compat-verification/DRAWPRB.OUT `
  build/runtime-compatibility/oop_movement.wasm
```

It exited **0** and reported that all 14 Player phase residues, energizer expiry, both reset predicates, and stable no-redraw match. The oracle output is 1,702 bytes, SHA-256 `63E3664E6E6927296612723F1D4250646E506E440BF658AFA58B76B0CBA82895`; it is generated in ignored build staging and is not retained.

## Source locations and oracle interventions

- Reconstructed Pascal: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementPlayerTick` (source SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`) and `GAMEVARS.PAS` state declarations (SHA-256 `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`).
- Production semantics: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_player_tick` and `zoo_e_player_draw` (source SHA-256 `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`).
- Production capture: `tools/runtime-compat/oop_movement.c::run_element_draw_capture_checks` and `test_player_glyph_tick_write`.
- Probe/comparator: `tools/pascal-compat/DRAWPRB.PAS` (SHA-256 `CF6EFB9D3A4D185FB3DF0F5608CBA682F2C8C777F2E7A083652395CA0681AAB4`), `compare-element-draw.js` (SHA-256 `78733DAC2253B3D918EED53F2C78303A886DDE5947778937FFDF0EDD0DAD41EE`), and production harness (SHA-256 `8396D5DA10897D7993C2822CEFC521C1CA2180B4EB4A3C78618BA2E75D653250`).

The direct probe controls world/player state and `CurrentTick`, then replaces only `VideoWriteText` with a quiet cell-write capture stub. It invokes the original Player tick callback; no Pascal gameplay body is changed. The production side invokes the shared LibZoo Player tick with the equivalent controlled state and captures its actual virtual-cell callback writes. There is no integrated-fixture credit from this focused case.

## Clean verification

The complete clean Turbo Pascal 5.5/DOSBox-X runner passed on the tested source tree: **163/163 direct Pascal sessions**, **87/87 configured direct comparisons**, E2-10 fixtures **F01–F10** with **238 checkpoints / 824,821 state fields / 169 logical cycles**, and zero unexplained comparable mismatches. The runner exit code was **0**. The element-draw differential is already included in those counts; it is not added a second time.

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X 2026.10.01 SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`; Node.js v22.19.0; Python 3.13.7. The compiler and emulator remain external, proprietary verification dependencies and are not redistributed.

This evidence closes only E2-08-AC004. General 80×25 engine-cell capture, text-window state/restore cases, and complete logical sound-event comparison remain open under E2-08. It does not complete a broader rendering adapter or add an E2-10 fixture.
