# Missing current board through title selection and play

**Date:** 2026-11-28 (America/Chicago)  
**Evidence:** supplemental direct compiled-Pascal and direct differential (**D/DP**), included in the 2026-11-28 clean Pascal runner; no E2-10 fixture credit and no acceptance closure.  
**Inventory:** existing E2-02-AC001/AC003/AC004 and E2-03-AC001 only. The finite inventory remains at 54 cases, with every status unchanged.

## Fixture and route

`FULLBRD1.ZZT` is 1,649 bytes (SHA-256 `16DFA254B93AAAB39E73CC3BF1A99ED2A367FCBE859D2CED24DEB4F2CB00A344`). It derives from the existing `FULLFILE.ZZT`: the header declares 15 boards, only board 0 has a complete record, and the two-byte current-board field at offsets 17–18 is set to 1. Thus the original `WorldLoad` opens board 1 even though its record is absent and has zero length.

`TITLEIN.PAS` mode `N` starts from `WorldCreate` without preloading the malformed selected file. The title loop then runs the original W selector, `GameWorldLoad`, `WorldLoad`, `BoardOpen`, P play, one real paused gameplay cycle, and return-to-title. Temporary staged `GAME.PAS` hooks inject Enter at the existing selector boundary and queue P after successful selection. The reference `GAME.PAS` gameplay and file routines are not changed.

The production replay starts from the same created-world state, supplies the exact selected file bytes through the memory I/O driver, and runs the shared world-load, title/play, tick, and return routines. This avoids comparing host directory enumeration or physical filesystem behavior.

## Result and comparison boundary

Three P/C/T checkpoints completed. The comparator matched **36/36 defined world-header and game-state fields** (12 per checkpoint) with zero differences. These are the first eleven world scalar fields plus the game-state marker. `Board.StatCount` and the board/stat/tile/script bytes read after `BoardOpen` advances beyond the zero-length serialized record are excluded because the Pascal values depend on allocator contents outside the file.

The excluded tail was visible in this DOSBox-X history. At P and C, Pascal's snapshot contains a 12-byte board name `Title screen` while production's safe empty buffer yields an empty board name. Those bytes account for the 12-field snapshot-length difference (Pascal 3,418 fields; production 3,406). At T, both sides return to the valid title board name `Demonstration Screen` and both snapshots contain 3,426 fields. `Board.StatCount` happened to be zero on both sides in this run, but remains excluded with the other fields sourced from the absent record. This is recorded as allocator-dependent original behavior, not an unexplained comparable mismatch.

This run demonstrates that the original W/P route returns through the title loop after opening the missing current board in this controlled history. It does not establish portable values for memory read beyond the file, nor does it complete the four-format truncation matrix or close an acceptance case.

## Clean verification record

The full clean Pascal compatibility runner exited **0** on local source checkpoint [`b2a2b55`](https://github.com/kerryhigh/zzt-port/commit/4c60433311ee02491cf53be02a6b019f3b4f6e2c), local tree `9052a861b47fd9446bd1e6e0a5c2ce7ade5a2017`. It passed **163 direct Turbo Pascal sessions** (61 standard probes and 102 standalone sessions), **87/87 configured direct Pascal/production comparisons**, and E2-10 fixtures F01–F10 (**238 checkpoints, 824,821 state fields, 169 logical cycles**). Unexplained comparable mismatches: **0**. The two missing-trailing-board title routes each add one standalone session and one direct comparison to this runner; neither adds an E2-10 fixture.

The exact command was:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

The run used Borland Turbo Pascal 5.5 `TPC.EXE` (SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), external DOSBox-X 2026.10.01 (SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`), Node.js v22.19.0, and Python 3.13.7. The proprietary compiler and emulator are external and are not redistributed.

Generated oracle record `build/pascal-compat-verification/TITLBRD1/INTEGPR.OUT` is 75,846 bytes (SHA-256 `C041514D6706466041EEC6E43CEA14223951B5B8C03D3BD47F2A19C4DA44D3AB`) and is not retained in the repository. Reproduction sources at the verified local checkpoint have these SHA-256 values:

- `tools/pascal-compat/TITLEIN.PAS`: `D1227BDB1A5DCF93A85A3BF697B1305B503627E896229555C37A665C4A8D2640`
- `tools/pascal-compat/verify.ps1`: `352B72AF0353211FC5CAC064E7FEEA3745B9F5472DAEE2A4956B7F2AAE0CF8DB`
- `tools/pascal-compat/compare-title-lifecycle.js`: `8EAF7D9DBA3249E0C091FF5B76370989DBA7926B2EFCBCA877FCC74D6DF6927E`
- `tools/runtime-compat/oop_movement.c`: `4DD947CFDBC99C56A28D9880C9FD4C63AD40DACD318FEC0DC9E52B2569B57331`
- `tools/runtime-compat/verify.ps1`: `A63701C2E3EBAD58858AC21B2A3684080B4E362DEAD430C96A70EFA34021E7CE`

The separate runtime compatibility verifier also rebuilt and passed after the production replay entry point was added. The clean Pascal runner then rebuilt the same harnesses and completed all configured checks.
