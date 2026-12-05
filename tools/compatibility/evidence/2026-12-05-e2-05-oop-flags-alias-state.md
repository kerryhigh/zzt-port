# E2-05 AC002: flag commands with the real aliased cursor

Date: 2026-12-05 UTC  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial.  
Evidence class: D+DP, with separate production-only runtime regressions (P).

## What was compared

The existing two-route `OOPFLAGS.PAS` probe now passes `Board.Stats[1].DataPos` by reference into the original `OopExecute`, matching the alias used by `ElementObjectTick`. The first route checks duplicate `#CLEAR`, first-empty-slot `#SET`, and the lookups after those mutations. The second checks `#SET OVERFLOW` when all ten flag slots are occupied. The production harness passes the corresponding `stats[1].data_pos` field to real `zoo_oop_execute`.

In addition to the existing 420 flag-map bytes and seven lookup results, each route captures `DataPos`, Cycle, P2, and DataLen. The two routes match 435/435 compared values in each of two focused runs. Both aliased cursors end at -1; the Cycle and P2 values remain 3 and 0, and DataLen remains 48 and 19 respectively. The second run matches the pinned direct-Pascal output byte for byte. The complete shared runtime compatibility suite passed in both runs.

Pinned direct-Pascal output: [`2026-12-05-e2-05-oop-flags-alias-state.out`](2026-12-05-e2-05-oop-flags-alias-state.out), 1,750 bytes, SHA-256 `B0769C77998BAC793E290AF584B5FA4F5679A033E9309556E5DD98AE481CF593`.

## Reproduction and result

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlagsAliasOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Two independent invocations passed: D 2/2 direct compiled-Pascal sessions; DP 2/2 production comparisons, covering both routes and 435/435 values per run; and P 2/2 full shared runtime-suite runs. The second invocation checked the pinned output hash and rows. One earlier harness attempt stopped in an existing P assertion because its full-table byte offset still described the old output layout; the `run.js` offset was updated to the new layout, after which both complete runs passed. No Pascal/production differential mismatch was found.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js 22.19.0; Python 3.13.7. The production comparison used `oop_label.wasm` SHA-256 `0F523073314CDBCCBDD8E9BAC47E792B879583C0447BB2275E95DA9FFDFC6610`.

Reference gameplay source was not modified. `OOP.PAS` SHA-256 is `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `ELEMENTS.PAS` SHA-256 is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Instrumentation sets deterministic flags and script buffers, captures state, and silences display output. The command execution and flag semantics remain the reconstructed Pascal and shared production routines.

## Limits

This adds no acceptance ID and does not close AC002. It covers only the two existing flag-map routes and four additional per-route state fields. Full command/state combinations, parser interactions, integrated replay, and the E2-11 clean suite remain open. No E2-10 fixture credit or release-blocker closure is claimed.
