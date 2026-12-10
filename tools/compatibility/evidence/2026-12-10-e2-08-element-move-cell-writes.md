# E2-08 ElementMove tile-only cell writes

The existing `ELMOVE.PAS` direct Pascal probe covers both `ElementMove` branches: a stat-present route, which delegates to `MoveStat`, and a tile-only route, which copies a tile and clears its old location. The tile-only route exercises the frozen `BoardDrawTile` call sites at `ELEMENTS.PAS:888` and `:890` in order.

At the first call, the Boulder is written at screen coordinate `(11,9)` with DOS attribute `$2E` and CP437 byte `$FE`. At the second call, the vacated cell is written at `(10,9)` with attribute `$0F` and CP437 byte `$20`. The stat-present route's MoveStat redraws are retained as separate outputs in the same probe and are not attributed to these two ElementMove call sites.

## Verification

- Command: `pwsh -NoProfile -File tools/pascal-compat/verify.ps1 -ElementMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh Turbo Pascal 5.5/DOSBox-X 2022.09.0 sessions produced identical 214-byte `ELMOVE.OUT` captures. Both matched the pinned [`ELMOVE.OUT`](../../pascal-compat/oracle-outputs/ELMOVE.OUT), SHA-256 `821E2629E156A1EE16FF397DE3C41CFA8DB41437FE63E9E12A1FB8B9BA74E28C`.
- The current direct Pascal/production comparison matched both routes and all 68/68 state and draw fields, including the two ordered tile-only writes above. The shared runtime compatibility suite passed in the same focused run.
- Toolchain: `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9. Production WASM capture: 308,334 bytes, SHA-256 `B42D9512CB3453BF91D61ABAAF815BAE9271F1CDF3EA646EB25DAB24D2064C18`.

## Scope and interventions

`ELMOVE.PAS` initializes a small controlled board with `WorldCreate`/`BoardCreate`, assigns a `VideoWriteText` capture callback, and invokes the original `ElementMove` routine for one stat-present and one tile-only move. The callback records cell positions, attributes, and character bytes while suppressing physical text output. Production invokes the shared `zoo_element_move` and `zoo_board_draw_tile` code through its video callback. The comparator provides controlled WASM allocation callbacks and compares only the finite state and draw output captured by the probe; no host pointer equality is required.

This reuses the existing frozen probe and adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. The two source-call rows are verified only for the recorded tile-only path. E2-08 AC002 remains partial and AC005 remains pending.
