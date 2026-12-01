# E2-05 existing OOP command cross-reference

## Scope and result

This pass reuses existing direct compiled-Pascal outputs and compares them
against the current production OOP harness. It adds no Pascal compile/run
session, acceptance ID, E2-10 fixture, or blocker closure. The current
comparators passed for `BECOME`'s malformed-tile route, `BIND`, `IF`, `PLAY`,
`PUT`, `SEND`, `SHOOT`, and `WALK`; `CYCLE` is mapped from the already-recorded
`#GIVE/#TAKE` differential, where its cycle field is captured after the
same-line command.

The inventory now has **117/122** OOP token rows with direct Pascal and
production-differential evidence and **117/122** source-mapped rows. The five
still-unclassified words are `DIE`, `RESTORE`, `THEN`, `THROWSTAR`, and `ZAP`.
`#BECOME` is only covered on its invalid-tile error route here; its successful
tile replacement still needs direct verification. The `#CHAR` fixture's
skipped same-line `#CYCLE` remains uncounted; the separate `OOPGIV` matrix is
the evidence for `CYCLE`.

## Current production rechecks

| Token route | Reused direct Pascal fixture | Current production result | Pinned output |
|---|---|---:|---|
| `#BECOME` invalid-tile dispatch | `OOPERR.PAS` case `become-tile`; error matrix also covers eight other error routes | 9/9 error cases, 144/144 stable fields; the token-specific route is the named `become-tile` row | `2026-11-30-e2-05-oop-errors.out`, 625 bytes, SHA-256 `e7b1ffa47ef82518b1376f35483d2615d50df0d1fad5233acb94c816565a20cb` |
| `#BIND` | `BINDSEL.PAS`, cases 1–5 | 5/5 cases, 25/25 fields | `2026-12-01-e2-05-oop-bindsel.out`, 61 bytes, SHA-256 `ab8298aebc840856a2e71783af301f262b8f8a88cdfc08ce059d3b5d95ba7b02` |
| `#CYCLE` | `OOPGIV.PAS`, cases 1–24; already compared in the counter cross-reference | 24/24 cases, 72/72 fields, including the captured post-command cycle | `2026-12-01-e2-05-oop-give-take.out`, 231 bytes, SHA-256 `5e6bf9345cee8ccb7e2756a3b338cc4ea0006e922e0c6dc54e2e42f47ceb7e85` |
| `#IF` dispatch | `OOPIFPRB.PAS`, cases 1–55 | 55/55 outcomes | `2026-12-01-e2-05-oop-if.out`, 321 bytes, SHA-256 `d752ee7b54ed2194d4490703879ad90aabd8606ffc155ff4adeee4cc92dda5e4` |
| `#PLAY` | `OOPPLAY.PAS`, five sound-queue scenarios | 5/5 cases, 72/72 state and active-queue fields | `2026-12-01-e2-05-oop-play.out`, 169 bytes, SHA-256 `e4fc8e0821e4c20566a088349eac2022b0083d9fddf955c1284c711aa8c22f79` |
| `#PUT` | `OOPPUT.PAS`, cases 1–8 | 8/8 cases, 80/80 fields | `2026-12-01-e2-05-oop-put.out`, 214 bytes, SHA-256 `02c313a22a4f394d2c0ff9dd14a2d5972f8dccbe6a92b7378fcb140a06f263cd` |
| `#SEND` | `OOPSEND.PAS`, rows S/E/X/D/Q | 5/5 rows, 13/13 fields | `2026-12-01-e2-05-oop-send.out`, 43 bytes, SHA-256 `a92090817a92e6741bc6af28dcfa9b21d18b5bdc8d692ae6d8b11c530f4f9b3b` |
| `#SHOOT` | `OOPSHOOT.PAS`, successful and blocked shot | 2/2 cases, 24/24 state and active-queue fields | `2026-12-01-e2-05-oop-shoot.out`, 55 bytes, SHA-256 `f9ef60dc9b53e82c8abaaf8308db23a9b46f308791250808d1e1101ff91e4ea7` |
| `#WALK` | `OOPDIR.PAS`, cases 1–28, plus `OOPRND.PAS`, cases 1–6 | 28/28 direction cases and 420/420 fields; 6/6 random-walk cases and 66/66 fields | `2026-11-30-e2-05-oop-directions.out`, 1,040 bytes, SHA-256 `f872bff3b70ce969107300ca37a8e0f54ac971892b85f7be685fa315f1fb6bb4`; `2026-12-01-e2-05-oop-random-walk.out`, 173 bytes, SHA-256 `5e53a9179a593566fb882ef4c6764a1d92997f5e2992c3749cce290322170de7` |

The current production artifacts were built from source revision
`ee2c24537676f906924c4cc7e3ba49effebdec23`, tree
`2d99996a6a60b2398eb153e4cfd860c5c7962ee8`: `oop_label.wasm` (62,716 bytes,
SHA-256 `f836eed80d240d9f4f81850ac3ece2050494f23302925c0fbe28256f140593b1`)
and `oop_errors.wasm` (73,563 bytes, SHA-256
`e21b91336f80cad11af321f94e5ac81a807a018de49b13a58deddc14da4e6575`). The
full runtime compatibility suite passed on this production source build in
the preceding OOP direction verification; it was not rerun here. Node.js
`v22.19.0` ran the focused comparisons on 2026-12-01.

The `PLAY` and `SHOOT` direct outputs came from their focused 2026-11-29
Turbo Pascal 5.5 probes (DOSBox-X 2022.09.0); their reconstructed `OOP.PAS`
hash matches the untouched reference hash. `OOPERR` reuses the direct
2026-11-30 Turbo Pascal 5.5/DOSBox-X 2026.10.01 capture. `BINDSEL`, `OOPIF`,
`OOPPUT`, `OOPSEND`, and `OOPRND` reuse the 2026-11-29 clean-suite output;
`OOPDIR` is the already-pinned direct output from the 2026-11-30 probe. No
reference gameplay source was modified for these captures.

The OOP error comparator was first pointed at `oop_label.wasm`, and the
direction comparator was also first pointed at that artifact. Both exited
before comparing because their expected exports belong to `oop_errors.wasm`.
Rerunning each with the correct current module passed; these harness-selection
errors were not compatibility mismatches. The production sound harness for
`#SHOOT` controls only `BoardShoot` success/failure to isolate the sound branch;
the comparison does not claim that production `BoardShoot` itself was
differentially verified.

No unexplained mismatch was found. These command/token cross-references do
not complete E2-05 or the full parser, successful `#BECOME`, label mutation,
`#DIE`, literal `THEN`, or `#THROWSTAR` behavior.
