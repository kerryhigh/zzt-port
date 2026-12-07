# Full compatibility runner rerun on reused staging

**Date:** 2026-12-07  
**Result:** passed; regression rerun only, not the E2-11 clean-staging release gate  
**Evidence classes:** D, DP, P, I  
**Local source revision:** `231138da65b0e029aca23549a26b86c4ac363e00` (tree `8f3b61f9d064089abcfd0ef3437cc29c26f4c418`)  
**Published mirror:** [GitHub commit `b1d81fac8e0b2293e4a445fab52b688c84aab223`](https://github.com/kerryhigh/zzt-port/commit/b1d81fac8e0b2293e4a445fab52b688c84aab223), same tree, mapped parent `0c51a5f699cfa913482c9fa43a84c798386809af`

## Verification result

The complete Pascal compatibility runner exited 0:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

- **D:** 182 direct Turbo Pascal 5.5 sessions passed: 72 standard probes and 110 standalone/fixture sessions.
- **DP:** 89/89 configured Pascal-to-production comparison invocations passed; 0 failed.
- **P:** `tools/runtime-compat/verify.ps1` exited 0.
- **I:** all 10 existing E2-10 fixtures passed: 238 checkpoints, 824,821 compared state fields, and 169 logical-cycle checkpoints.
- Unexplained comparable mismatches: **0**.
- No new integrated fixture, acceptance case, or blocker closure was added.

The current fixture totals agree with the frozen replay corpus: F01 41,604 fields / 12 checkpoints; F02 42,414 / 12; F03 41,158 / 12; F04 41,940 / 12; F05 51,562 / 15; F06 438,702 / 126; F07 44,226 / 13; F08 58,328 / 17; F09 40,872 / 12; F10 24,015 / 7. The 169 cycle checkpoints compare 587,560 state fields. The report retains the per-fixture records in `latest_verification.json` and the frozen fixture manifest; this rerun did not expand the corpus.

## Runner corrections exercised

The rerun exposed two harness setup defects before it passed. The focused RUFFIAN engine compile initially hit the DOSBox-X 3,000-cycle default with an empty `ENGINE.LOG`; the compatibility runner now gives that compile `max` cycles. The focused `-RuffianTickOnly` rerun passed 8/8 cases and 272/272 fields.

The player-tick WASM comparator had imported `malloc` as a stub that always returned zero, causing `zoo_call_push` to fail with `ZOO_ERROR_NOMEM` before comparison. It now uses deterministic bump allocation backed by the WASM memory and exports `__heap_base`. The isolated save action also resumes through the actual two `zoo_tick` calls required by its `RETURN_IMMEDIATE` then `RETURN_NEXT_CYCLE` path. The production engine semantics were not changed to accommodate the comparator.

The corrected SCROLLTH pin check normalizes only the checked-in LF pin before hashing. Direct Pascal output remains raw DOS CRLF. Its focused `-ScrollTouchOnly` rerun passed 2/2 title/line cases, 522/522 sound-queue fields (40 active bytes), 9,782/9,782 ordered cell events (39,128 event fields), 8,000/8,000 screen bytes, and the runtime suite.

## Toolchain and limits

Turbo Pascal 5.5; DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3 for the WASM harness.

Existing build and staging directories were reused. This is not the fresh staging run required by E2-11 and earns no final-gate credit. The historical allocator-dependent stale Pascal board-name tail on the missing-current-board title route remains excluded under the existing nondeterminism contract. The F10 API maps the Pascal malformed-world `False` result to production `WRONGVER`; the state comparator passed and this is not an unexplained mismatch.
