# E2-04 `ElementMonitorTick` source-to-evidence branch map

**Result:** the one frozen `ElementMonitorTick` branch site, `E2-04-BR-ELEMENTS-1499`, has both outcomes represented by the existing 28-case compiled-Pascal and production matrix. Route assignment is S-derived from the source's `UpCase(InputKeyPressed)` set membership and the controlled key values. The callback matrix already carries D/DP evidence; this cross-reference adds no new Pascal sessions or differential invocations, and no acceptance case or blocker is closed.

## Frozen branch mapping

Source (`ELEMENTS.PAS:1499`):

```pascal
if UpCase(InputKeyPressed) in [#27, 'A', 'E', 'H', 'N', 'P', 'Q', 'R', 'S', 'W', '|'] then
```

| Outcome | Existing `MONPRB.OUT` cases | Count |
|---|---|---:|
| True | ESC (`27`); lowercase `a,e,h,n,p,q,r,s,w`; uppercase `A,E,H,N,P,Q,R,S,W`; `|` | 20 |
| False, exit initially false | SPACE, `b`, `f`, `x`, `0`, CR (`13`), byte `200` | 7 |
| False, exit already true | `x` with `GamePlayExitRequested=true` | 1 |
| Not reached | none | 0 |

The sticky-exit case is important: output `GamePlayExitRequested=1` does not mean the branch was true, because it was already true before the callback. The key is retained for all 28 routes. The direct probe prints input byte, final exit flag, and retained key; it does not print the predicate bit. Thus the state transitions are D/DP, while assigning each key to the set-membership branch is S.

## Reused verification evidence

- Direct compiled-Pascal output: `build/pascal-compat-verification/MONPRB.OUT`, 278 bytes, SHA-256 `b539a426411a706ad4b18f729eb8473fbeed83f8f275e7a674fabd542366ad51`; 28 rows, from clean run `2026-11-29-c785d2a-clean-suite`.
- Existing D/DP comparison: 28/28 routes and 84/84 output fields matched the production capture. No extra Pascal or differential run was performed for this source map.
- Current production runtime suite was rebuilt and exited 0 during the 2026-11-30 focused BoardEdge verification. The Monitor production capture is `build/runtime-compatibility/monitor.wasm`, 2,763 bytes, SHA-256 `37d7ed3a9e053c1fc3ecd5a9cbe298a6beb463b56f15f22930730e43d986337e`; its callback test checks the same 28 key/flag cases, plus production input normalization and direction-key regressions.
- `MONPRB.PAS` SHA-256 `ddefa2a5bb6a08fb895ac043c384a183d1dc9be76c9b44cfba9568a68a08a5da`; `monitor.c` SHA-256 `f122cfe2a29da98688c61718f565a8411d6ee408ebcb0320b7ff4e20615e5c83`.
- Reconstructed `ELEMENTS.PAS` SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`; production `zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`.

The production-only UI-input normalization checks remain separately classified as P and do not change the direct Pascal callback route count. No E2-10 fixture credit is claimed. ElementMonitorTick's broader gameplay lifecycle and the remaining E2-04 callback inventory remain open.
