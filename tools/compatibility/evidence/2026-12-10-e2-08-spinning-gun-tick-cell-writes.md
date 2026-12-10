# E2-08 Spinning Gun Tick Cell Redraw

This supplemental D/DP verification covers the unconditional `BoardDrawTile(X, Y)` call at `ELEMENTS.PAS:420` at the start of `ElementSpinningGunTick`. The seven existing probe routes cover aimed vertical, aimed same-row, aimed no-axis, random vertical, random same-row, star selection, and zero fire-rate behavior.

| Probe routes | Screen coordinate | DOS attribute | CP437 character |
| --- | --- | --- | --- |
| Aimed vertical, aimed no-axis, random vertical, star, zero fire-rate | `(11,9)` | `$FF` | `$18` |
| Aimed same-row, random same-row | `(9,11)` | `$FF` | `$18` |

Each direct Pascal run records the first video callback event made during the tick. This is the source call at line 420; later projectile output uses a different cell. The production comparison filters the same gun-cell coordinates while running the actual shared tick and renderer.

## Verification

- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SpinningGunTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Direct reference: Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Two fresh DOSBox-X sessions produced byte-identical state and cell-event captures. State trace: 719 bytes, SHA-256 `A998242E0379C01A0911FD93C72C57E4A6BF284FA27FB0CA9AE171E71C88063E`. Cell events: 224 bytes, SHA-256 `09C8E7836CA87519451B96EC0DADDFE9DE6040FD0BF124478DB78A2B20AD98CB`. The raw captures are retained in [`state output`](2026-12-10-e2-08-spinning-gun-tick-state.out) and [`cell events`](2026-12-10-e2-08-spinning-gun-tick-cell-events.out).
- D/DP comparison: seven existing state rows matched 84/84 state fields. The full shared LibZoo gameplay harness called the real `zoo_e_spinning_gun_tick` and `zoo_board_draw_tile`; its seven first gun-cell writes matched 35/35 fields (write count, coordinates, attribute, and CP437 byte). The focused runtime compatibility suite passed.
- State-trace WASM: 2,652 bytes, SHA-256 `0E151B4F3B06F9782B399A89037666766CF3CDA7F64E6BDDDC8F4E026B53D7C2`. Full shared gameplay capture WASM: 306,813 bytes, SHA-256 `159498915542B48E67EE77C879114148050EFA207A0C1D80999359CADDC600E1`.
- Tools: Android NDK 27.2.12479018 Clang 18.0.3, Node.js v22.19.0, Python 3.13.7, PowerShell 7.6.9.
- Reference `ELEMENTS.PAS` SHA-256: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Production `zoo_elements.c` SHA-256: `507F742C07739DB55C8A81AB4B151DD85BBBE828BD7CF16F62740E19F43E9AAC`. Production `zoo_game.c` SHA-256: `C7015A92DE656529F82463128C7E611660578E9E308709E55F03279EB4AF5606`.

## Scope and interventions

`SPINGUN.PAS` sets up the existing seven probe scenes, uses seed zero as recorded by each case, and replaces `VideoWriteText` with an output-capture callback. The callback records the first event and suppresses physical video output; it does not change the tick or its inputs. Production cell capture runs the actual shared `ElementSpinningGunTick`, `BoardShoot`, `BoardDrawTile`, and video callback in the existing gameplay harness. The separate existing spinning-gun state harness continues to compare the seven state, projectile-request, and RNG traces. No reference gameplay semantics, RNG calls, allocation results, or platform output are substituted.

This verifies `E2-08-DRAW-ELEMENTS-0420` for the seven existing configurations. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
