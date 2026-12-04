# E2-05 AC002: OOP `#IF` cursor and state comparison

Date: 2026-12-04  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial.  
Evidence class: D+DP.

## What was compared

The 55 existing OOP `#IF` cases were captured from the reconstructed Pascal engine and compared with the production `zoo_oop_execute` path. Each case reports 27 state values: the resulting cycle and `DataPos`, object stat fields, world counters and time fields, stat count, and the object, obstacle, and player tile element/color pairs. All 1,485 fields matched in each of three focused runs.

The Pascal probe now calls `OopExecute(1, Board.Stats[1].DataPos, ...)` directly. This exercises the by-reference cursor alias used by `ElementObjectTick` at `ELEMENTS.PAS:932-938`, rather than a separate probe-local cursor. The production harness likewise passes `&test_state.board.stats[1].data_pos` to `zoo_oop_execute`.

The cases cover the current matrix of energized/not-energized, aligned/contact, blocked directions, `ANY` element and door/key colors, message/flag lookup, board edges, and repeated `NOT` conditions. The output is the direct oracle capture at [`2026-12-04-e2-05-oop-if-cursor-state.out`](2026-12-04-e2-05-oop-if-cursor-state.out), SHA-256 `858AA4610C1FFF71CE7C9E0571F7578FACF2E1EBAD62D04875B43F387E4C558B` (3,646 bytes, 55 rows).

## Reproduction and result

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopIfOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Three separate invocations passed: the staged Turbo Pascal 5.5 probe compiled and produced all 55 rows, the production differential matched 55/55 cases and 1,485/1,485 fields, and `tools/runtime-compat/verify.ps1` exited 0 on all three runs. The output hash was identical across the three runs. The final invocation exercised the pinned-output check in focused mode; the full-suite path now loads the same pinned rows and invokes that check, but was not exercised by this focused command. The first harness attempt exposed a setup mismatch only: the production fixture omitted `WorldCreate` health 100 and `BoardCreate` tile initialization. Those fixture defaults were corrected from the Pascal setup; no Pascal gameplay semantics or expected oracle values were changed.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js 22.19.0; Python 3.13.7. Production WASM SHA-256 after the passing run: `C3A17393862277184EBC0EA9A58527E197EF9703CCBE8D6117D01ED7453E1AAD`.

The untouched reconstructed source files used to establish this call path have these SHA-256 values: `OOP.PAS` `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`, `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`, and `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`. Probe source SHA-256: `1F7BA09A10AF29F3AB6F805A09F5402517A1463A50DCFB3A9E26AE13968303A8`; production harness SHA-256: `A0351C1474A87E987C32C73C514D434151C303695B3C84951F65253A5B0B8D36`.

## Limits

This adds no frozen acceptance case, integrated replay fixture, complete-suite result, or blocker-closure credit. It covers the existing `#IF` matrix only. AC002 still requires the per-command consumed-byte/cursor/state matrix and the frozen malformed-input, lock, parser, recursion, termination, and compound-interaction cases. The reconstructed Pascal source remains untouched; only the explicit probe and production test harness set up state and capture output.
