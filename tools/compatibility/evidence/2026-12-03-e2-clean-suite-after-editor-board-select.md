# E2 clean verification after editor board-selection probe

**Result:** complete clean Engine verification passed, exit code **0**. No release blocker or acceptance case was closed by the run.

## Reproduction

The runner was invoked from the repository root after the inventory JSON had been restored and its static audit passed:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The runner used `build/pascal-compat-verification` as its clean staging directory. Tested local source commit: `92c0b3c415a58c3044d309afa315c600bd228b6b`, tree `1f3325abd6d33f6e00ef563c660988f1750da40f`. The same tree is available on `kerryhigh/zzt-port` at integration commit `2ed145895cc18eceace1e9933f72c2af34a40a9a`.

## Results

- 175 direct Turbo Pascal 5.5 compile/run sessions passed: 68 standard programs and 107 standalone or fixture sessions.
- 84/84 pinned Pascal outputs and 89/89 configured direct Pascal-to-production comparisons passed.
- All 10/10 frozen integrated replay fixtures passed: 238 checkpoints, 824,821 compared state fields, 169 logical-cycle checkpoints, and 587,560 logical-cycle state fields.
- All 1,590 high-score input truncation lengths passed; the 1,590-byte output comparison had zero differing bytes.
- The expected-divergence negative control identified its injected first difference. The complete run reported zero unexplained comparable mismatches.
- The new `EDBSEL` board-selection probe is included as D-only evidence: one direct Pascal session and one pinned output; no new D/DP comparison or integrated-fixture credit.

## Toolchain and limits

- Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), excluded from the repository.
- DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), external and not redistributed.
- Node.js v22.19.0 and Python 3.13.7.

The run included the missing-current-board title W/P route. Its defined world/game fields matched; the observed stale `Title screen` board-name tail is allocator-dependent and remains excluded under the established nondeterminism contract. That behavior is recorded in the existing E2-02 discrepancy evidence and is not a new unexplained mismatch.

The first attempted clean run stopped before compatibility probes because the acceptance inventory temporarily contained a literal `\n` suffix. That tooling attempt earned no test credit. The JSON was restored from the prior committed version, parsed and audited, and this complete clean run passed afterward.
