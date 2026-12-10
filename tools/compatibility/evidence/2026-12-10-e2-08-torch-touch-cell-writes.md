# E2-08 ElementTorchTouch Cell Write

The direct compiled-Pascal `ElementTorchTouch` probe and the shared production callback now compare the `BoardDrawTile` write at `ELEMENTS.PAS:1171`, in addition to the existing state and logical sound fields.

Both controlled routes call `TouchProc(10, 10, ...)` on the same coordinates in Pascal and production. The callback records writes to video coordinate `(9,9)`, which isolates the torch tile draw from the sidebar and first-use message. First-use and repeat each produce exactly one tuple `(x=9, y=9, DOS attribute=$0F, CP437 character=$20)`. The torch tile retains its tile color `$2E` while its now-empty display uses attribute `$0F`.

## Verification

- Direct reference: Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TorchTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (final exit code 0).
- Two fresh DOSBox-X executions of the compiled probe produced byte-identical `TORCH.OUT` captures: 184 raw DOS-CRLF bytes, SHA-256 `9589197461F2E5B6436C33DBA5709691CB92B724420F2A465C7C6EEF704A17F1`. The retained bytes are [`2026-12-10-e2-08-torch-touch-cell-events.out`](2026-12-10-e2-08-torch-touch-cell-events.out).
- The final two current Turbo Pascal/production comparisons each matched 2/2 routes and 45/45 fields: the existing 35 state/sound fields plus write count, coordinates, attribute, and CP437 byte for both routes.
- The focused runtime compatibility suite passed all three times it ran during this probe work (exit codes 0, 0, 0).
- One earlier differential attempt read the repeat-route tile state from a stale production-harness coordinate and reported `production=49, Pascal=46`. The differential capture showed the cell tuple itself matched. The test harness state-field coordinate was corrected; both final comparisons then passed. This was a probe-harness defect, not an unexplained production mismatch.

## Scope and interventions

`TORCHPR.PAS` initializes the original world and board routines, controls the torch tile and relevant counters, assigns a capture-only `VideoWriteText` callback, and invokes the unmodified `ElementDefs[E_TORCH].TouchProc` in first-use and repeat routes. The callback records the target coordinate and suppresses physical video output. Production invokes the real `zoo_e_torch_touch`, `zoo_board_draw_tile`, and `test_video_write`; its probe records only writes to the same target video coordinate. No gameplay implementation, timer, RNG, allocator outcome, pointer value, sound device, or host framebuffer is substituted.

This verifies the frozen subordinate source-call row `E2-08-DRAW-ELEMENTS-1171` for these two routes only. It adds no acceptance case, integrated fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
