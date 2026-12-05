# E2-04 DrawPlayerSurroundings Star bomb-damage differential

Result: **the Star bomb route now matches direct compiled Pascal in 1/1 route, 30/30 state fields, and 249/249 ordered cell writes (996/996 event fields).** The focused production runtime suite exited 0. E2-04 remains partial; this adds no acceptance ID or integrated fixture.

## Route and setup

`DRAWSTAR.PAS` calls the original `DrawPlayerSurroundings(30, 12, 1)` with a seeded `RandSeed=7`. The board is solid except for the Player at `(30,12)`, a Star stat at `(31,12)`, and a following Object stat at `(32,12)`. `CurrentStatTicked=2`, and health is zero so the center Player does not add unrelated damage effects. A solid tile at `(31,13)` uses color `0x5A`, matching the existing `DRAWRNG` fixture.

After `WorldCreate`, the probe calls `SoundUninstall` to stop the DOS timer interrupt from asynchronously advancing the sound cursor while the callback runs. This controls hardware timing only; the original `SoundQueue` remains active, and the logical queue state is compared. The Pascal gameplay units and `DrawPlayerSurroundings` are unchanged.

## Compared behavior

The source special case in `ELEMENTS.PAS` sends Star to `BoardDamageTile`, which removes its stat, restores the under tile, decrements `CurrentStatTicked`, changes the restored Empty tile to Breakable, consumes one `Random(7)`, and queues the logical destruction sound. The following Object remains stat 1 at `(32,12)`.

| Measurement | Compiled Pascal | Shared engine | Result |
|---|---:|---:|---|
| Random calls | one `Random(7)`, result 3 | one `Random(7)`, result 3 | match |
| Final RandSeed words | 39972 / 14395 | 39972 / 14395 | match |
| Stat count / current stat tick | 1 / 1 | 1 / 1 | match |
| Shifted stat 1 | Object at `(32,12)`, cycle 4, Empty under color `0x70` | same | match |
| Star position tile | Breakable, color 12 | same | match |
| Object tile | Object, color 255 | same | match |
| Logical sound queue | priority 3, playing, bytes `64 01 10 01 50 01 30 01` | same | match |
| Ordered playfield writes | 249 events / 996 fields | 249 events / 996 fields | match |

Raw direct-Pascal captures are [the state row](2026-12-05-e2-04-draw-star-bomb.out) and [ordered cell writes](2026-12-05-e2-04-draw-star-bomb-cells.out). The comparison was run with `compare-draw-star-damage.js` against the actual `zoo_draw_player_surroundings` production callback.

## Baseline control

With the previous production condition (`destructible` only), the same controlled source output differed in **19/30 state fields**: production made no random call, retained two stats, left the Star tile in place, and queued no sound. It emitted 247 cell writes instead of 249. The broader production runtime suite still exited 0 on that baseline, confirming that the prior suite did not cover this Star callback path.

## Verification record

- Direct compiled-Pascal session: 1/1 passed under Turbo Pascal 5.5 in DOSBox-X 2022.09.0.
- Direct differential: 1/1 passed; 30/30 state fields and 249/249 ordered cell writes matched.
- Production runtime regression suite: 1/1 passed, exit code 0.
- Final command: `tools/pascal-compat/verify.ps1 -DrawSurroundingsStarOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`.
- Comparison intervention: fixed deterministic board/stat state, RNG seed 7, and disabled only the asynchronous DOS timer handler for stable logical sound-queue capture.

This is supplemental D/DP/P evidence for the existing `DrawPlayerSurroundings` callback inventory. Other phases, text-bearing targets, board edges, and integrated bomb effects remain open; AC003 remains partial and no clean Engine 2.0 suite or E2-10 fixture credit is claimed.
