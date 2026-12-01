# E2-06 zero-size AddStat with no reusable stat-data block

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) and direct Pascal/production comparison (**DP**). Supplemental to E2-06-AC002 and AC004; both remain partial.

## Result

The existing `BINDTAIL.PAS` probe now has an `N0` route that creates no stat-data free block before calling the real Pascal `AddStat` with `DataLen = 0`. It records whether the zero-length stat receives a non-`nil` pointer, whether that pointer aliases the next one-byte stat, and a three-bit check of the latter stat's length, pointer, and copied `Q` byte. The direct output is `N0 1 1 7`; mask `7` means all three follow-up checks passed.

Two fresh Turbo Pascal sessions produced byte-identical 10-byte DOS-CRLF captures. Each fresh production WASM instance ran the actual `zoo_stat_add` implementation and matched all 49 allocation scenarios: the existing 48 request-size histories plus `N0`. Both direct comparisons matched 147/147 fields; combined, **294/294 fields** matched. The original reconstructed Pascal gameplay source was not modified, and numeric host pointers were not compared.

This verifies one controlled no-reusable-stat-block history. It does not verify alternate startup/free histories, alias bytes beyond the copied `Q`, text-window allocations, repeated binds, removals, or board cleanup/change. The evidence adds no inventory case, integrated fixture, clean-suite credit, or blocker closure.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindTailOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused command compiled and ran the untouched reconstructed Pascal engine in two fresh DOSBox-X sessions, rebuilt the production runtime compatibility WASM, ran the runtime compatibility suite, and completed the two D/DP comparisons. Exit code: **0**.

- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0 executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Node.js `v22.19.0`; Python `3.13.7`.
- Retained Pascal output: [`2026-12-01-e2-06-bind-zero-no-free.out`](2026-12-01-e2-06-bind-zero-no-free.out), 10 bytes, SHA-256 `DBE53CAC245121C7BFF90FDA61DA24468C0CCA0F0AC3420117D94942348A4F56`.
- Production WASM capture: 231,653 bytes, SHA-256 `9935CDB9DEBB4AA91412A086C5D58EC812AD4C5F7C99B3539F533DC6DCE27324`; generated and not retained.
