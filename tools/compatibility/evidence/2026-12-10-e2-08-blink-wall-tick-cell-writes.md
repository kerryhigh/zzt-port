# E2-08 current-source BlinkWall tick cell writes

## Result

The corrected focused run directly compiled and executed the reconstructed Pascal `ElementBlinkWallTick`, then compared its callback state and ordered display writes with the shared production tick and real `zoo_board_draw_tile` renderer. The final comparison passed **15/15 routes, 600/600 state fields, 3,082/3,082 ordered cell writes, and 12,328/12,328 event fields**. Routes 10 and 13 each redraw 1,530 cells after trapped-player damage.

The existing call-site entries exercised are `E2-08-DRAW-ELEMENTS-0825` (`BoardDrawTile` while clearing matching rays) and `E2-08-DRAW-ELEMENTS-0861` (`BoardDrawTile` while extending a ray into empty cells). The existing fifteen-route fixture also captures downstream player movement, damage, and redraw writes. No acceptance case was added: E2-08-AC002 remains partial, E2-08-AC005 remains pending, and this evidence does not close a blocker or earn integrated-fixture or clean-suite credit.

## Test-fixture correction found by the first run

The first capture comparison matched the BlinkWall state matrix but found a display-byte mismatch and trace overflow. The production harness had zeroed `zoo_state` and called `zoo_world_create` directly, omitting the player glyph initialization performed by the real `zoo_state_init` path. Pascal began with glyph byte 2 while the harness drew byte 0. Setting the harness fixture's `player_character` to 2 made the initial states agree. The 128-event buffer also truncated the 1,530-write fatal-damage redraws; the capture capacity is now 2,048 events per route. These were test-harness defects, not a gameplay-source change. The initial diagnostic comparator exit was 1; the corrected full focused command exited 0. The explained diagnostic is retained here and is not an unresolved compatibility mismatch.

## Reproduction

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BlinkWallTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Corrected command exit code: **0**. It freshly compiled and ran the Turbo Pascal probe, ran the focused production runtime suite (exit 0), and invoked `compare-blink-wall-tick.js` against the built `oop_movement.wasm` plus the Pascal cell-event capture.

The raw direct-Pascal captures are retained beside this note:

| Capture | Bytes | SHA-256 |
|---|---:|---|
| [`2026-12-10-e2-08-blink-wall-tick-state.out`](2026-12-10-e2-08-blink-wall-tick-state.out) | 1,580 | `9BF9B8367841B4101C370CC50782D6046F2FA70EB2035EBFFF6D430D01CF2251` |
| [`2026-12-10-e2-08-blink-wall-tick-cell-events.out`](2026-12-10-e2-08-blink-wall-tick-cell-events.out) | 38,065 | `6ABB0B4DA59504441531114F9201AD683F885B45579E15909A6CFBD87FA1D46D` |

The generated production capture was `build/runtime-compatibility/oop_movement.wasm`, 300,829 bytes, SHA-256 `FF2A0D7F9B901F4170B0005913B01E8269D816F32864B9AA8AE74ADB38B11EF5` (ignored build output; not distributed).

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.

## Oracle controls and scope

`BLINKPRB.PAS` initializes the world and fixture fields, then calls the original `ElementDefs[E_BLINK_WALL].TickProc(1)`. Its `QuietWrite` name is historical: during the tick it now captures each emitted CP437 byte with its video coordinate and color into a separate output file. It does not replace, skip, or modify a Pascal gameplay routine. The production capture records writes from the actual `zoo_board_draw_tile` path and character callback. There is no controlled clock, RNG override, allocation-history substitution, or hardware display dependency in these routes. The reconstructed Pascal source remains untouched.

The first run is counted as a direct probe session and an explained failed diagnostic comparison. The corrected run is the one successful direct differential recorded for this evidence. The focused runtime suite passed on both invocations. No integrated replay fixture or final clean verification suite was run.
