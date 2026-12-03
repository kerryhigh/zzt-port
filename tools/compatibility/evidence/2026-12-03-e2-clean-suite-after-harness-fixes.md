# Clean Engine 2.0 verification after replay-harness corrections

**Result: complete clean runner passed; no acceptance or blocker was closed by this run.**

- Date: 2026-12-03.
- Tested local source commit: `7564ee53b17fe227b0a32fda5d4466e6260b96bf`; source tree `34fce39323d900fd085e9bed1ba779ea309a8489`.
- Published checkpoint verified through the connected GitHub integration: `kerryhigh/zzt-port` commit `ffb0168e2a5bd06b6db3e0299c8cfe126563dfee`, same tree, parent `eb5b0cb40677e18aa5dc7c06fefab4b1c6de39bd`. The local parent is `f55f838b8b643c75d90f4ebc44a72157726f541f`.
- Command: `tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- Exit code: **0**. Run ID: `2026-12-03-7564ee5-clean-suite`.
- Toolchain: Borland Turbo Pascal 5.5 (external/proprietary); DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0; Python 3.13.7.
- Direct Pascal sessions: **173/173** (68 standard probes, 105 standalone/fixture sessions). Pinned direct outputs: **82/82**.
- Configured Pascal-to-production comparisons: **88/88** passed; **0** failed.
- E2-10 integrated replay: **10/10** frozen fixtures; **238** state/checkpoint comparisons; **824,821** state fields; **169** logical-cycle checkpoints, **587,560** cycle fields; zero reported differences.
- High-score byte/truncation matrix, serializer boundaries, runtime probes, scheduler checks, and the expected-divergence negative control passed. Unexplained comparable mismatches: **0**.
- The F08 and E2-03 issues were replay-harness caller-order omissions. The correction followed the reconstructed Pascal callers after world loads; gameplay code and reference Pascal semantics were unchanged. The initial failed attempts remain in the machine-readable run record for provenance.
- This run grants clean-suite evidence only. The finite acceptance inventory is unchanged; E2-03 and E2-10 are not newly closed by this run.

Machine-readable record: [`latest_verification.json`](../latest_verification.json).
