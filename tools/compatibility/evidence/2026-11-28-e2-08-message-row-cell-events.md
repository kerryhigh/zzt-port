# E2-08: Message-row ordered cell writes

**Acceptance case:** E2-08-AC002 (partial; no new case or fixture)  
**Evidence:** D + DP  
**Verification date:** 2026-11-28  
**Verified local source commit:** `8f49a26fa29135e6532aa3da42a21a9aaa2c0877`  
**Verified tree:** `d348f77c1cc7c0151cead10ab6c67b0761f02d6e`  
**Published mirror commit:** [`d74c7199f1fbf2537f8de6e395e2de2ca94f6e58`](https://github.com/kerryhigh/zzt-port/commit/d74c7199f1fbf2537f8de6e395e2de2ca94f6e58)

## Scope

The existing seven-case `MSGTIK` probe now records ordered writes to logical row y=24 through the original Pascal `VideoWriteText` callback and the shared LibZoo video callback. The comparator checks event count, overflow, x/y coordinates, complete DOS attribute byte, CP437 byte, and event order. It also retains the existing final-row and timer-state comparison. No reconstructed gameplay or LibZoo production behavior was changed.

The probe drives the original `DisplayMessage` setup and `ElementMessageTimerTick` callback. On expiration, the source-defined `BoardDrawBorder` redraw remains in the trace. Event totals by existing case are: `hold` 4, `expire-current` 68, `expire-before` 67, `nonzero-x` 0, `byte-wrap` 6, `zero-x-side-y` 6, and `zero-wrap` 6. All **157** events and **642** compared fields (including per-case count/overflow) matched byte-for-byte; there was no overflow or unexplained mismatch.

## Oracle and production outputs

- `MSGTIK.OUT`: **2,491 bytes**, SHA-256 `2d27f0a4446267df0c4b5ab9a3fb2a12ed2fd6a7dc4bc4f088e2e2e1f341a4e8`.
- `MSGCEL.OUT`: **2,095 bytes**, SHA-256 `b31cd7a34a39c92cf6afce1f62bdc0b67a6b451ee932c96ccf58e243a53a8c63`.
- Production capture module `oop_movement.wasm`: **173,987 bytes**, SHA-256 `d679ac9a9293402a944d33930fed9fc60cf5985dd57a03adfdf2e3569db15bd3`.
- Output files and the WASM module are generated in ignored build staging, not distributed as source fixtures.

The probe is outside the reconstructed Pascal gameplay units. It installs only a test `VideoWriteText` callback; reference source identity remains recorded by [`reference_source_hashes.sha256`](../reference_source_hashes.sha256). The production callback is enabled only for the message-timer test cases.

## Clean suite result

The full clean Turbo Pascal 5.5/DOSBox-X 2026.10.01 runner passed on the verified source tree: **163** direct Pascal sessions (61 standard and 102 standalone), **87/87** configured direct Pascal/production comparison invocations, and E2-10 F01–F10 at **238 checkpoints / 824,821 state fields / 169 logical cycles**, with zero unexplained comparable mismatches. The runner exited 0. `tools/runtime-compat/verify.ps1` also exited 0. The new message-row events run inside the existing comparator, so the frozen acceptance inventory stays at 54 cases and no integrated fixture credit is added.

## Remaining AC002 work

This covers only ordered row-24 message writes and timer-expiration border redraws. Gameplay cell ranges beyond this path and Scroll/text-window title/body, label jump, append, and close/restore cell events remain outstanding. AC002 stays partial.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
node tools/pascal-compat/compare-message-timer.js build/pascal-compat-verification/MSGTIK.OUT build/pascal-compat-verification/MSGCEL.OUT build/runtime-compatibility/oop_movement.wasm
```

Turbo Pascal and DOSBox-X are external verification dependencies and are not redistributed.
