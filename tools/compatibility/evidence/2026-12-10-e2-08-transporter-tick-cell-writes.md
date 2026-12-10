# E2-08 ElementTransporterTick cell writes

The compiled original Pascal probe calls `ElementDefs[E_TRANSPORTER].TickProc(1)` for each of four transporter directions and four animation phases. It records the actual `BoardDrawTile` output callback as a single ordered cell event per route.

| Direction | Phase glyphs (CP437) | Screen cell | DOS attribute |
| --- | --- | --- | --- |
| North | `$5E`, `$7E`, `$5E`, `$2D` | `(9,9)` | `$0F` |
| South | `$76`, `$5F`, `$76`, `$2D` | `(9,9)` | `$0F` |
| West | `$28`, `$3C`, `$28`, `$B3` | `(9,9)` | `$0F` |
| East | `$29`, `$3E`, `$29`, `$B3` | `(9,9)` | `$0F` |

The complete 3,661-byte direct Pascal `DRAWPRB.OUT` capture is retained in [`2026-12-10-e2-08-transporter-tick-cell-events.out`](2026-12-10-e2-08-transporter-tick-cell-events.out). Its SHA-256 is `4FCC13DA1B6B8AAA8ADACD4A908631507BDD05066B57531DBF067D261B26066A`. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced byte-identical output.

Two runs of `tools/pascal-compat/verify.ps1 -ElementDrawOnly` passed. Each compiled-Pascal/production comparison matched all 16 transporter tick routes and 112/112 values: the 32 direction/phase route identifiers and 80 event fields (one write count, X, Y, attribute, and character per route). The existing comparator also checked the rest of the frozen element-draw probe. The complete shared runtime compatibility suite passed in both runs.

Production reaches the actual `zoo_e_transporter_tick` callback, `zoo_board_draw_tile`, and the test video callback. The Pascal probe suppresses physical display output only to capture the original callback arguments; it does not replace gameplay logic, tick state, RNG, or memory behavior. This is D/DP evidence for `ELEMENTS.PAS:656`. It adds no acceptance case, integrated replay, clean-suite credit, or blocker closure; E2-08-AC002 and AC005 remain open.
