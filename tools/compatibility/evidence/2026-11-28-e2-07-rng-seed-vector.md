# E2-07-AC003: seeded RNG primitive and call-site inventory

**Date:** 2026-11-28  
**Acceptance case:** E2-07-AC003 only; it remains partial. The frozen inventory remains at 54 cases.  
**Evidence:** direct compiled Pascal (**D**), direct differential (**DP**), and source-derived call-site mapping (**S**).  
**Tested code:** local commit `820ce38e3139ae8810998eafe084ab5bc477393f`, tree `2f63a92fbc7f2f0f3fb28b8a1646fc2ed718e7c7`; published code mirror `853ef9de7bc9f8e1ae374d5121d294bca56fb473`. The untouched reconstructed source hashes are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

## Direct seeded vector

`RNGVEC.PAS` assigns `RandSeed` directly and calls Turbo Pascal 5.5 `Random` for 16 seeds and 14 ranges, producing 224 rows. Seeds include zero, signed high-bit values, wrap edges, and seeds already used by gameplay probes. Ranges include 0, 1, small movement ranges, existing gameplay ranges, 5,000, and the maximum positive Pascal `Integer` value 32,767. Each row records its seed/range identity, the returned value, and both 16-bit halves of the resulting 32-bit `RandSeed`.

`compare-rng-vector.js` compares all six numeric columns for all rows against the production `zoo_random_next` primitive. All **1,344/1,344 numeric fields** matched, including `Random(0)` returning zero while advancing the seed. The direct Pascal output is `build/pascal-compat-verification/RNGVEC.OUT`, 5,235 bytes, SHA-256 `300DFDD9F8C62887731B5D5E9DB88FB51F2D3C068CF643CD0FA98D7488B2C980`. The output is generated during verification and is not committed as a binary fixture.

The direct probe sets only the documented `RandSeed` input and writes results to a text file. It does not patch Turbo Pascal's `Random`, alter reference gameplay routines, or change expected output to match production.

## Random call-site coverage

The frozen source inventory maps **29/29** `Random` call sites to reconstructed Pascal source. When this primitive-vector evidence was first recorded, direct D/DP caller probes covered 15/29 sites: `GAME.PAS:1276,1279,1289` and `ELEMENTS.PAS:90,113,135,136,142,151,211,220,221,426,427,785`. Follow-up caller probes have since closed the remaining 14 rows, so the current direct count is **29/29**. The specific Pascal probe and production implementation mapping is recorded on each stable `E2-07-RNG-*` inventory row. No call-site coverage is inferred from the primitive vector alone.

Three of those sites have related **I** evidence in the existing integrated corpus: F06 directly runs `GenerateTransitionTable` during startup (`GAME.PAS:140`), and F07 runs the original `GamePlayLoop` start/resume scheduler paths (`GAME.PAS:1515,1564`). Direct D/DP caller comparisons now cover all three: `GenerateTransitionTable` has its own direct probe, while F07 asserts the two caller values against the original compiled-Pascal snapshots and production state. F07's fixture credit remains counted only under E2-10.

This fixed-seed vector does not exercise individual callers or BIOS-time seeding. Follow-up evidence directly checks `GAME.PAS:1699` (`GamePrintRegisterMessage`) for 16 seeds against the shared production PRNG; the selected filename and resulting seed words match, while the post-shutdown resource-file/text/key-wait adapter is explicitly excluded from Engine 2.0. The randomized `SoundInitDrumTable` caller and played production drum patterns are also directly reconciled in [sound drum RNG evidence](2026-11-28-e2-07-sound-drum-rng.md). DOS-time `Randomize`/initial time-seed behavior is directly verified under controlled DOS guest time; see [Randomize time-seed evidence](2026-11-28-e2-07-randomize-time-seed.md).

## Full-suite result

The original clean Turbo Pascal 5.5 / DOSBox-X 2026.10.01 run passed with the vector in its normal staged run: **151/151 direct Pascal sessions** (56 standard, 95 standalone) and **76/76 configured Pascal-to-production comparisons**, exit code 0. E2-10 fixtures F01–F10 had 238 checkpoints, 824,821 state fields, and 169 logical-cycle snapshots; there were zero unexplained comparable mismatches. The latest complete run passed **158 direct sessions** (61 standard, 97 standalone) and **83/83 comparisons**, including the controlled-time Randomize probe and register-message caller, with the same F01–F10 totals; see [Randomize time-seed evidence](2026-11-28-e2-07-randomize-time-seed.md) and [register-message caller evidence](2026-11-28-e2-07-register-message-rng.md). DOSBox-X executable SHA-256: `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`. The proprietary Turbo Pascal 5.5 toolchain remains external and is not redistributed.

The direct suite command was:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\path\to\dosbox-x.exe'
```

The full seed list, range list, results, output hash, per-site mappings, status counts, and pending call-site IDs are maintained in `tools/compatibility/latest_verification.json` and `tools/compatibility/acceptance_inventory.json`. All 29 frozen Random call sites have direct D/DP coverage; AC003 is complete after direct controlled-time Randomize verification. AC004 timer-path coverage remains outstanding.
