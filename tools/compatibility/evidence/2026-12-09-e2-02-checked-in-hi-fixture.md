# E2-02 checked-in source-produced `.HI` fixture — 2026-12-09

The synthetic 1,590-byte high-score table produced by the reconstructed Pascal `HISAVPRB.PAS` is now checked in at `tools/pascal-compat/oracle-outputs/PASPROBE.HI`. Its SHA-256 is `419fceab58ebf6880d90ba7d87b3584f08ac8af63564eab0d86276e7544da09c`, matching the existing source-produced fixture manifest entry. The probe constructs synthetic test names and scores; this file contains no shipped ZZT world content.

## Verification

- Direct Pascal evidence: reused from the existing compiled-Pascal `HighScoresSave` comparison in `tools/compatibility/latest_verification.json` (`verification.high_score_differential`). No Pascal compiler or DOSBox sessions ran in this focused check.
- Production differential: `tools/highscore-compat/verify.ps1` was run against the checked-in fixture and exited 0. All **1,590/1,590** bytes matched the shared LibZoo output.
- The same focused verifier also passed its shared table initialization, load/save/error-reset and stale-tail checks and 256 source-derived insertion rows; those P/S results are not counted as additional D/DP fixture cases here.
- Toolchain: Node v22.19.0; Android NDK 27.2.12479018. The verifier invokes the NDK Clang harness. Turbo Pascal 5.5 output is reused from existing evidence.

This adds one checked-in valid format sample out of four. E2-02-AC001, AC004, and AC005 remain partial; no acceptance case, integrated replay fixture, clean-suite gate, or blocker is closed.
