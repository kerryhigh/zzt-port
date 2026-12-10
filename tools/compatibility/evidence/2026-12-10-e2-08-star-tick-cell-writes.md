# E2-08 ElementStarTick Ordered Redraws

The direct Star-tick probe records the odd-countdown `BoardDrawTile(X, Y)` branch at `ELEMENTS.PAS:697`. The branch runs after the countdown changes from 4 to 3 on tick 1 and from 2 to 1 on tick 3.

| Tick | Screen coordinate | Attribute | CP437 character |
| --- | --- | --- | --- |
| 1 | `(9,9)` | `$09` | `$B3` |
| 3 | `(10,9)` | `$0A` | `$B3` |

Each tick emits exactly one cell write. The direct capture is enabled only around those two calls. The other three Star-tick cadence, movement, water, and expiry states remain covered by the existing probe; the six additional direct Pascal branch cases remain compared by the existing branch comparator.

## Verification

- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StarTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Direct reference: Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- `STARPRB.PAS` was compiled separately and run in two fresh DOSBox-X sessions. Both complete captures were byte-identical: 330 bytes, SHA-256 `921A97C9E2C3D8614D9138A5E4D8BFF54ED8223E569FCAE0F159F073715260E8`. Retained output: [`2026-12-10-e2-08-star-tick-cell-events.out`](2026-12-10-e2-08-star-tick-cell-events.out).
- Turbo Pascal versus production matched the existing cadence and branch matrix (226/226 fields) plus the two ordered cell events (12/12 fields), 238/238 fields total. The focused runtime compatibility suite passed.
- Production WASM harness: 305,531 bytes, SHA-256 `22F63F299C3CFBB41397D49075AAA5D5471766BE934A3BBFD2ECBF2392BE1562`.
- Reconstructed reference source: `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; source call is unchanged.

## Scope and interventions

`STARPRB.PAS` installs an output-capture-only `VideoWriteText` callback and enables capture around the original `ElementDefs[E_STAR].TickProc` calls for ticks 1 and 3. It records each callback event and suppresses physical video output. Production enables the corresponding capture around the actual shared Star callback on the same two countdown phases. No gameplay semantics, RNG, timer, allocator outcome, pointer value, audio device, or framebuffer is substituted.

This verifies `E2-08-DRAW-ELEMENTS-0697` for the two odd-countdown redraws. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
