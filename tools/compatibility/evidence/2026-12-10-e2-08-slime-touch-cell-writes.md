# E2-08 ElementSlimeTouch Ordered Cell Writes

The direct compiled-Pascal SlimeTouch probe now records the nested `BoardDrawTile` output at `ELEMENTS.PAS:776`. The route first enters `DamageStat` and `RemoveStat`, which restores and draws the underlying empty tile; `ElementSlimeTouch` then changes it to Breakable and explicitly redraws it. Both callbacks record the target screen coordinate `(10,9)` in order:

1. `RemoveStat` restoration: attribute `$0F`, CP437 space `$20`.
2. `ElementSlimeTouch` Breakable redraw: attribute `$3A`, CP437 character `$B1`.

## Verification

- Direct reference: Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DamagingTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh DOSBox-X sessions produced byte-identical complete `DAMAGE.OUT` captures: 968 DOS-CRLF bytes, SHA-256 `44d2999a021af1a2cacab6622536520f607f44d4417a75a41677059273d75941`. Retained output: [`2026-12-10-e2-08-slime-touch-cell-events.out`](2026-12-10-e2-08-slime-touch-cell-events.out).
- The direct SlimeTouch Pascal/production comparison matched 1/1 state route (19/19 fields) plus two ordered cell writes (9/9 event fields; 28/28 total). The same focused run matched ElementDamagingTouch (20/20 fields), DamageStat sound routes (139/139 fields), and passed the production runtime suite.
- Production WASM capture: 304,548 bytes, SHA-256 `3a485a0f5aa5abc67914b687fad27d903784be36d3dc46ba01818a7ade3808c6`.

## Scope and interventions

`DAMAGE.PAS` assigns an output-capture-only `VideoWriteText` callback, prepares the Slime and its under-tile, and calls the original `ElementDefs[E_SLIME].TouchProc`. The callback records only video coordinate `(10,9)` and suppresses physical output. Production calls the actual `zoo_e_slime_touch`, `zoo_board_damage_stat`, `zoo_stat_remove`, `zoo_board_draw_tile`, and video callback paths, then compares the two events in source order. No gameplay semantics, RNG, timer, allocator outcome, pointer value, physical audio device, or host framebuffer is substituted.

This verifies `E2-08-DRAW-ELEMENTS-0776` for this SlimeTouch route only. It adds no checklist acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
