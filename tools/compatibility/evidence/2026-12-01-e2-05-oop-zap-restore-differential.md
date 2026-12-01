# E2-05 `#ZAP` and `#RESTORE` direct differential

## Result

The direct compiled Turbo Pascal 5.5 probe and current production match at both
execution checkpoints: **2/2 checkpoints and 116/116 captured fields**. Each
checkpoint records the cursor, `DataPos`, `DataLen`, and all 54 object-code
bytes. The complete runtime compatibility suite also passed with exit code 0.

The comparison confirms an observable source quirk. One `#ZAP FOO` invocation
changes only the first matching `:FOO` marker in the current object. The next
`#RESTORE FOO` invocation restores all matching apostrophe-prefixed `FOO` lines,
including an apostrophe line that was already present before the zap. The final
bytes alone hide the one-label-at-a-time `#ZAP` behavior; both checkpoints are
therefore retained.

## Direct Pascal setup and output

`tools/pascal-compat/OOPZR.PAS` creates one object with this script:

```text
#ZAP FOO
#IDLE
:FOO
:FOO
'FOO
#RESTORE FOO
#IDLE
#END
```

The probe calls the original `OopExecute` twice, continuing from the first
call's cursor. It records the full script buffer after each call. The
reconstructed `OOP.PAS` gameplay routine is not instrumented or modified; the
probe only constructs deterministic world/board/stat state, suppresses video
writes, and captures the state after each execution.

| Checkpoint | Cursor | `DataPos` | `DataLen` | Colon markers | Apostrophe markers |
|---|---:|---:|---:|---:|---:|
| after `#ZAP` and `#IDLE` | 15 | 0 | 54 | 1 | 2 |
| after `#RESTORE` and `#IDLE` | 49 | 0 | 54 | 3 | 0 |

Direct compiled-Pascal output is pinned at
[`2026-12-01-e2-05-oop-zap-restore.out`](2026-12-01-e2-05-oop-zap-restore.out),
344 canonical repository bytes, SHA-256
`a67952c03c9d92eb580ad0773b905a7d5c7836ad146887e25844318064a92ff2`.

## Production comparison

`tools/pascal-compat/compare-oop-zap-restore.js` invokes the real shared
`zoo_oop_execute` implementation through the runtime harness and compares both
checkpoint identifiers, cursors, stat fields, and every object-code byte.
There were no differing fields. The harness also asserts the source-defined
intermediate and final marker counts so the production-only regression checks
cannot silently regress to a final-state-only check.

The untouched reconstructed reference source `OOP.PAS` has SHA-256
`d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
Relevant source is `OopExecute`'s `ZAP` and `RESTORE` branches at
`third_party/reconstruction-of-zzt/SRC/OOP.PAS:702` and `:712`, plus
`OopFindLabel` at `:262`. `ZAP` repeatedly calls the unqualified lookup, which
only returns the current stat once. `RESTORE` explicitly loops over subsequent
matching strings in that stat.

## Reproduction and scope

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopZapRestoreOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<DOSBox-X 2026.10.01 executable>'`; exit code 0.
- Direct Pascal sessions: 1/1; direct differential invocations: 1/1; runtime suite: exit 0.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2026.10.01 (SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`); Node.js v22.19.0; Python 3.13.7; Android NDK Clang 18.0.3.
- Runtime WASM capture: `build/runtime-compatibility/oop_label.wasm`, 66,655 bytes, SHA-256 `4C6981D41D0A3D271951896B1D3735A22CEC61C7CBAC45132866315D79BCC301`.
- No acceptance case or E2-10 fixture was added or closed. E2-05 remains open; `THROWSTAR` is the only OOP token row still lacking D/DP evidence after this comparison. This is a focused differential, not a clean-suite pass or a claim of complete OOP compatibility.
