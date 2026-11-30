# E2-04 Centipede Head tick source cross-reference

**Result:** the two Head tick traces in the fresh Centipede capture match production across 76/76 fields. This reuses the same focused run as the segment evidence; it is not a second test invocation.

## Verification and provenance

- Shared focused command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` — exit 0. It compiled the reconstructed Pascal units and `CENTIPR.PAS` with Turbo Pascal 5.5 under DOSBox-X 2026.10.01, ran the runtime compatibility suite (exit 0), and compared all five Head/segment rows (190/190 fields, exit 0).
- The two Head rows are `follow` and `reverse`; together they matched **2/2 cases and 76/76 fields**. The captured fields include random-call count/bounds, stat count, three stat snapshots, and four tile element/color pairs.
- Direct output `build/pascal-compat-centipede-tick/CENTIP.OUT`: 561 bytes, SHA-256 `5752E88CF3CB5BCE8B8547C4C68BC79E84D36851E28D767155EC93DE21AE8723`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 214,831 bytes, SHA-256 `231275907A4B01B5D0722D7BD437F89F8684875B5A2A9D4ECEF32BF55B97B0B7`.
- Tested local source revision `0dfbd35f8ccc33a67c36f0e652a93be31b0caaae`, tree `10984c5edb1ac0a2744541cf7300c92f63d96775`. The corresponding code checkpoint is published as [`fa368e22296bb5b2670a7fbd94b07f647dd9b568`](https://github.com/kerryhigh/zzt-port/commit/fa368e22296bb5b2670a7fbd94b07f647dd9b568).
- Reconstructed `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `CENTIPR.PAS` `352D580BE8233FAB8A60DA68726CCDCD1F68151777975F30DFFFF81237D9F91B`; production `zoo_elements.c` `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`; production capture harness `oop_movement.c` `37840F48F7627A801429411B426C6FD86F5C5EE8E66BE6E853E957C7EBC44C87`; comparator `compare-centipede-tick.js` `C37F22756004984B541B4E01BBE61449F92A4BFB023433133571CA26524FC7B8`.

The reference gameplay units were not modified. The probe sets up controlled board/stat states and substitutes `QuietWrite` only for video output; the source-route conclusions below carry **S** because local Pascal branch booleans are not captured separately.

## Direct Head routes

| Case | Controlled initial state | Captured result |
|---|---|---|
| `follow` | Player `(2,2)`, Head `(10,10)`, `Step=(1,0)`, `P1=4`, `P2=0`, one following segment, open cell at `(11,10)` | Head advances to `(11,10)`; the segment follows into `(10,10)`; the follow loop reaches the terminal segment. |
| `reverse` | Player `(2,2)`, Head `(10,10)`, `Step=(1,0)`, `P1=4`, `P2=0`, two following segments; Solid tiles at `(11,10)`, `(10,9)`, `(10,11)` | The forward and two perpendicular candidates are blocked; the tail cell contains a non-walkable Centipede Segment, so the callback sets the step to zero, reverses the chain links, and makes the former tail the Head. |

The direct rows are:

```text
follow seed 0 draws 0 count 2 s1 11 10 1 0 -1 2 4 0 s2 10 10 1 0 1 -1 4 0 row 0 0 0 112 45 15 44 15 seed-after 1
reverse seed 256 draws 0 0 0 count 3 s1 10 10 0 0 2 -1 4 0 s2 9 10 1 0 3 1 4 0 s3 8 10 1 0 2 2 4 0 row 44 255 45 255 45 255 21 0 seed-after 1260005663
```

## Frozen branch rows covered by these routes

Routes are attributed from the controlled fixture, source expressions, and final state. They are partial branch evidence, not a claim that the whole callback is complete.

| Frozen branch ID | Source condition / operation | Observed route in this run |
|---|---|---|
| `E2-04-BR-ELEMENTS-0211` | Random-deviance or zero-step direction choice | False in `follow` and `reverse`: `P2=0`, and the incoming step is `(1,0)`. True remains open. |
| `E2-04-BR-ELEMENTS-0215` | First destination is non-walkable and not Player | False in `follow`; true in `reverse`. |
| `E2-04-BR-ELEMENTS-0223` | First perpendicular destination is blocked | True in `reverse`; the false outcome remains open. |
| `E2-04-BR-ELEMENTS-0228` | Opposite perpendicular destination is blocked | True in `reverse`; the false outcome remains open. |
| `E2-04-BR-ELEMENTS-0231` | Reverse-to-prior-step destination is walkable or Player | False in `reverse`: the destination contains a non-walkable Centipede Segment, followed by the zero-step reversal. True remains open. |
| `E2-04-BR-ELEMENTS-0244` | Step is `(0,0)` and the chain reverses | False in `follow`; true in `reverse`. |
| `E2-04-BR-ELEMENTS-0247` | Reversal loop while the current follower stat is positive | True twice, then false at the tail in `reverse`. |
| `E2-04-BR-ELEMENTS-0255` | Next tile contains Player | False in `follow`; the true/player-attack route remains open. |
| `E2-04-BR-ELEMENTS-0270` | Repeat loop that transfers head movement through followers | `follow` enters the body twice and exits when `statId=-1`. |
| `E2-04-BR-ELEMENTS-0276` | Current stat has no follower (`Follower < 0`) | Both outcomes in `follow`: false at the Head, then true at the terminal segment. |
| `E2-04-BR-ELEMENTS-0277` | First neighboring tile is a detached Centipede Segment | False in the terminal-segment search during `follow`; true remains open. |
| `E2-04-BR-ELEMENTS-0281` | Second neighboring tile is a detached Centipede Segment | False in the terminal-segment search during `follow`; true remains open. |
| `E2-04-BR-ELEMENTS-0285` | Third neighboring tile is a detached Centipede Segment | False in the terminal-segment search during `follow`; true remains open. |
| `E2-04-BR-ELEMENTS-0292` | Current follower stat is positive | Both outcomes in `follow`: true while moving the existing follower, false at the terminal segment. |

`E2-04-BR-ELEMENTS-0256` (the follower-present player-attack branch) is not reached by either case and remains unclassified. Other Centipede outcomes, integrated gameplay interactions, and broader stat-order contexts also remain open. This reused evidence adds no acceptance IDs, clean-suite credit, E2-10 fixture credit, or blocker closure.
