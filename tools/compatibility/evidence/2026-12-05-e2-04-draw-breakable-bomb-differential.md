# E2-04 DrawPlayerSurroundings Breakable bomb-route differential

Result: **the initial Breakable route matches direct compiled Pascal in 1/1 comparable route, 30/30 captured state fields, and 248/248 ordered cell writes (992/992 event fields).** The focused production runtime suite exited 0. This verifies the explicit `E_BREAKABLE` true route at `ELEMENTS.PAS:1288`; E2-04-AC003 remains partial.

## Route and controlled setup

`DRAWBRK.PAS` calls the original `DrawPlayerSurroundings(30, 12, 1)` with a `Breakable` at `(31,12)` and `RandSeed=7`. The board is otherwise solid, with the Player at `(30,12)`. The target starts with color `$44`; the source route changes it to `E_BREAKABLE` color `$09 + Random(7)`, which is 12 for this seed.

The probe calls `WorldCreate`, then `SoundUninstall` only to stop the DOS timer from moving the sound cursor during capture. The logical sound state remains active for comparison. The Player stat's otherwise irrelevant `Cycle`, `StepX`, and `StepY` values are explicitly set to `1`, `-2`, and `3` in both Pascal and production so uninitialized allocator bytes do not enter this route comparison. Health is zero to avoid unrelated damage from the center Player tile. No Pascal gameplay source changed.

## Comparison

| Measurement | Compiled Pascal | Shared engine | Result |
|---|---:|---:|---|
| Random calls | one `Random(7)`, result 3 | one `Random(7)`, result 3 | match |
| Final RandSeed words | 39972 / 14395 | 39972 / 14395 | match |
| Stat count / current stat tick | 0 / 0 | 0 / 0 | match |
| Controlled Player stat fields | cycle 1, steps -2 / 3 | same | match |
| Target tile | Breakable, color 12 | same | match |
| Logical sound queue | priority -1, stopped, length 0 | same | match |
| Ordered playfield writes | 248 events / 992 fields | same | match |

The empty queue's internal cursor and bytes beyond its zero length are not compared: Pascal's inactive cursor reports a different sentinel from LibZoo's zero-based storage, and those bytes are not observable while the queue is empty. The meaningful queue state (priority, playing flag, and length) matches.

## Excluded calibration attempt

The first harness attempt left the Player stat's `Cycle`, `StepX`, and `StepY` uninitialized on the Pascal side. It captured `1`, `21582`, and `17715`, while the zeroed production fixture captured `0`, `0`, and `0`; it also exposed the empty-queue cursor and stale-byte representation difference above. The raw route output did not differ in Breakable behavior. After both fixtures seeded the irrelevant stat fields and the comparator limited the empty-sound comparison to logical state, the controlled Pascal/production comparison passed. The initial harness attempt adds no passing differential count and is not an unexplained engine mismatch.

## Verification record

- Final direct compiled-Pascal/production differential: 1/1 comparable route; 30/30 captured fields and 248/248 ordered writes matched.
- Production runtime suite: 2/2 runs exited 0, including the calibration attempt; the first comparator invocation was excluded as a non-comparable setup.
- Final command: `tools/pascal-compat/verify.ps1 -DrawSurroundingsBreakableOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`.
- Evidence classification: D/DP for the branch route, P for the shared runtime regression suite, and S for the source branch mapping.
- No new acceptance ID, integrated fixture, clean-suite credit, or blocker closure. The other callback branches, interactions, and integrated gameplay remain open.

Raw direct-Pascal captures are [`DRAWBRK.OUT`](2026-12-05-e2-04-draw-breakable-bomb.out) and [`DRWBCEL.OUT`](2026-12-05-e2-04-draw-breakable-bomb-cells.out).
