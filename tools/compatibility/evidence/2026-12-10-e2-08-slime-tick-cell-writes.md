# E2-08 ElementSlimeTick cell writes

The probe invokes the original compiled `ElementDefs[E_SLIME].TickProc` for six controlled routes. Its existing video callback suppresses physical screen output and captures ordered logical writes during each call. The production comparison invokes the shared Slime tick routine and the real board/video callback.

| Route | Input path | Ordered direct Pascal writes (screen x,y; DOS attribute; CP437 byte) |
| --- | --- | --- |
| 1 | Growth-delay tick (`P1 < P2`) | none |
| 2 | Spread with all four neighbors open | (9,8; `$0A`; `$2A`), (9,9; `$0F`; `$20`), (9,9; `$2A`; `$B1`), (9,10; `$2A`; `$2A`), (8,9; `$2A`; `$2A`), (10,9; `$2A`; `$2A`) |
| 3 | Single east opening with `P1 > P2` | (10,9; `$0A`; `$2A`), (9,9; `$0F`; `$20`), (9,9; `$2A`; `$B1`) |
| 4 | Trapped slime removal | (9,9; `$0F`; `$20`), (9,9; `$2A`; `$B1`) |
| 5 | Two openings, first spread tick | (9,8; `$0A`; `$2A`), (9,9; `$0F`; `$20`), (9,9; `$2A`; `$B1`), (9,10; `$2A`; `$2A`) |
| 6 | Child slime delay tick | none |

The explicit `BoardDrawTile(startX,startY)` at `ELEMENTS.PAS:747` appears in routes 2, 3, and 5 as the `$2A` attribute / CP437 `$B1` write at screen `(9,9)`. In the trapped route, `RemoveStat` first redraws the underlying empty cell (`$0F`, `$20`), followed by the explicit call at `ELEMENTS.PAS:762` that redraws the Breakable (`$2A`, `$B1`). The order is part of the captured result.

The retained direct Pascal `SLIMCE.OUT` capture is [`2026-12-10-e2-08-slime-tick-cell-events.out`](2026-12-10-e2-08-slime-tick-cell-events.out), 230 bytes, SHA-256 `DE9EDE81E2EE8505715154A1C6BED9D74C459B5C2500C70B21AB95BD92970680`. Each of two focused verification runs executed two fresh Turbo Pascal 5.5 / DOSBox-X sessions; each pair repeated both its 557-byte state output and 230-byte cell output byte-for-byte.

Both focused runs passed the five-route state differential, the six-route cell differential (15 ordered writes; 78/78 compared route-header and event values), and the shared runtime compatibility suite. All captured writes contain exactly one CP437 byte. This is D/DP evidence for the listed paths at `ELEMENTS.PAS:747` and `:762`; it adds no acceptance case, integrated replay, clean-suite credit, or blocker closure. E2-08-AC002 remains partial and AC005 remains pending.
