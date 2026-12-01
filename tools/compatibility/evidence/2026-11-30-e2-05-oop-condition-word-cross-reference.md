# E2-05 ZZT-OOP condition-word cross-reference

## Scope

This note maps six existing frozen word records to the existing 55-case `#IF`
direct Pascal probe. It adds no acceptance IDs and closes no E2-05 acceptance
case. The conditions under test are `ALLIGNED`, `ANY`, `BLOCKED`, `CONTACT`,
`ENERGIZED`, and recursive `NOT`.

## Evidence

- Source: `third_party/reconstruction-of-zzt/SRC/OOP.PAS`,
  `OopCheckCondition` at lines 449–461.
- Production: `third_party/libzoo/src/libzoo/zoo_oop.c`,
  `zoo_oop_check_condition` at line 581; `zoo_oop_execute` dispatches `#IF`
  through it at line 852.
- Direct Pascal probe: `tools/pascal-compat/OOPIFPRB.PAS`, cases 1–55.
- Production fixture: `tools/runtime-compat/oop_label.c`,
  `run_oop_if_condition_checks`.
- Comparator: `tools/pascal-compat/compare-oop-if.js`; the clean verifier
  compares the consolidated `OOPIF.OUT` against `build/runtime-compatibility/oop_label.wasm`.
- Oracle output: ignored staging artifact `build/pascal-compat-verification/OOPIF.OUT`,
  321 bytes, SHA-256
  `d752ee7b54ed2194d4490703879ad90aabd8606ffc155ff4adeee4cc92dda5e4`.
- Production module: ignored build artifact `build/runtime-compatibility/oop_label.wasm`,
  62,531 bytes, SHA-256
  `911798cb6bffb04d4c523e09dfe65dc1ad21ef420a5cbc8669026c5228c9ff90`.
- Clean run: `2026-11-29-c785d2a-clean-suite`, source revision
  `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree
  `721abc67c9a72ab61b63a7417ff33090bd38416f`; Turbo Pascal 5.5,
  DOSBox-X 2026.10.01, Node v22.19.0, Python 3.13.7; full runner exit 0.
  The clean run recorded 167 direct Pascal sessions, 81/81 pinned outputs,
  and 87/87 direct Pascal-to-production comparisons with zero unexplained
  comparable mismatches.
- Current-production recheck: ran
  `node tools/pascal-compat/compare-oop-if.js build/pascal-compat-verification/OOPIF.OUT build/runtime-compatibility/oop_label.wasm`
  at local revision `f1893c5a50c9b35dddf3537d8e8e8eacba6ed5cf`; exit 0,
  55/55 outcomes matched. This adds one focused DP invocation and no Pascal
  compile/run session. The OOP interpreter source is unchanged from the clean
  run; the only LibZoo source delta is an unrelated conveyor counterclockwise
  draw cycle reference in `zoo_elements.c`.

## Per-word routes

The probe observes the condition's effect on the following `#CYCLE 7`
instruction. Its output does not expose the interpreter's internal Boolean;
the source-to-case association is therefore classified `S`, while each listed
case also has direct compiled-Pascal (`D`) and production differential (`DP`)
evidence. The six rows contain 61 word-to-case associations over 53 unique
case IDs. The probe contains 55 cases total; the current production recheck
matched all 55. The reused clean-suite run and this focused comparison are
recorded separately, without duplicating the aggregate clean-suite totals.

| Frozen word ID | Pascal case IDs | Coverage represented |
|---|---|---|
| `E2-05-OOP-WORD-ALLIGNED` | 5, 6, 29 | Both aligned axes and a second aligned route |
| `E2-05-OOP-WORD-ANY` | 11–26, 34–37, 46–47 | Solid, all seven door colors, Water, blue Key, final playable cell, and outside-playable search bound |
| `E2-05-OOP-WORD-BLOCKED` | 9–10, 32–33, 38–45, 52–53 | Four directions, open/blocked routes, board-edge sentinels, and nested negation |
| `E2-05-OOP-WORD-CONTACT` | 7–8, 30–31 | Horizontal, vertical, and diagonal-distance outcomes |
| `E2-05-OOP-WORD-ENERGIZED` | 1–4, 48–51 | Positive/negative state and double/triple recursive negation |
| `E2-05-OOP-WORD-NOT` | 3–4, 48–55 | Single, double, and triple recursion across Energized, Blocked, and flag predicates |

`OOPIFPRB.PAS` calls `OopExecute` with controlled board/player/stat state,
`TickSpeed=4`, a `QuietWrite` video callback, and `IoTmpBuf` allocated before
`WorldCreate` to match startup allocation order. These are explicit probe
environment/setup interventions; no Pascal gameplay semantics are changed.

The mapped records remain source inventory evidence only. This probe does not
cover every command, alias, argument token, parser boundary, malformed line,
or integrated multi-object interaction in E2-05. The other OOP word records
remain pending until their own existing direct evidence is mapped or new
verification is justified. No E2-10 integrated replay fixture credit is
claimed.
