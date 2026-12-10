# E2-08 ElementEnergizerTouch Cell Redraws

The direct compiled-Pascal Energizer probe records the `BoardDrawTile(x, y)` redraw at `ELEMENTS.PAS:713` for all three existing touch routes: the broadcast path, the first pickup path, and the repeat pickup path.

| Route | Screen coordinate | Attribute | CP437 character |
| --- | --- | --- | --- |
| Broadcast | `(10,9)` | `$0F` | `$20` (space) |
| First pickup | `(10,9)` | `$0F` | `$20` (space) |
| Repeat pickup | `(11,9)` | `$0F` | `$20` (space) |

Each callback emits exactly one redraw. The production harness calls the real `zoo_e_energizer_touch`, `zoo_board_draw_tile`, and video callback paths. It compares event count, coordinates, attribute, and CP437 byte for each route.

## Verification

- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EnergizerTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Direct reference: Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- `ENERGYPR.PAS` was compiled separately, then run in two fresh DOSBox-X sessions. Both complete captures were byte-identical: 1,579 bytes, SHA-256 `3735F7962A74138CB86D5C21D9D02BBA91FD846A857E673A44E69C5F2D81B479`. Retained output: [`2026-12-10-e2-08-energizer-touch-cell-events.out`](2026-12-10-e2-08-energizer-touch-cell-events.out).
- Turbo Pascal versus production matched the existing state/message/sound vectors (484/484 fields) and the three ordered cell redraw rows (15/15 fields), 499/499 compared fields total. The focused runtime compatibility suite passed.
- Production WASM harness: 305,143 bytes, SHA-256 `41A0B2CDAC18DA5A2BA4C4923B11BEBCF906F79F097A7A450FC56407E7CAFD6E`.
- Reconstructed reference source: `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; source call is unchanged.

## Scope and interventions

`ENERGYPR.PAS` installs an output-capture-only `VideoWriteText` callback, sets up the pre-existing Energizer touch scenes, and calls the original `ElementDefs[E_ENERGIZER].TouchProc`. The callback records the target cell and suppresses physical video output. The production harness invokes the corresponding actual shared element callback and renderer path. No gameplay semantics, sound-device output, RNG state, clock, allocator result, or framebuffer is replaced.

This verifies `E2-08-DRAW-ELEMENTS-0713` for the three listed routes only. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
