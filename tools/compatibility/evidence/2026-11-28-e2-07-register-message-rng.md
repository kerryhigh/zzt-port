# E2-07: GamePrintRegisterMessage RNG caller

This evidence closes frozen caller row `E2-07-RNG-GAME-1699`. It adds no acceptance case and does not close E2-07-AC003 because DOS-time `Randomize` seeding remains pending.

## Scope boundary

`ZZT.PAS:187` calls `GamePrintRegisterMessage` after `SoundUninstall` and `VideoUninstall`. The procedure chooses an `END1.MSG` through `END4.MSG` resource, reads that file, writes text through DOS video calls, waits for a physical key, and restores DOS text state. Engine 2.0 excludes that shutdown presentation adapter. The `Random(4)` call is still checked because it consumes the shared PRNG state and selects the resource name.

## Direct compiled-Pascal caller

`REGMSG.PAS` sets `ResourceDataHeader.EntryCount := 0`, assigns `RandSeed` values 0 through 15, and calls the compiled original `GamePrintRegisterMessage` for each seed. The reference `Random(4)` expression and filename construction remain unchanged. `verify.ps1` applies a staging-only `WriteLn` capture immediately after that expression; it does not change the random call or subsequent Pascal semantics. EntryCount zero makes the loop skip DOS resource-file access, display writes, and the physical key wait. This probe therefore verifies the caller selection and PRNG transition, not the excluded shutdown UI.

| Initial seed | Selected name | Resulting `RandSeed` low:high |
|---:|---|---:|
| 0 | `END1.MSG` | 1:0 |
| 2 | `END2.MSG` | 2059:4113 |
| 4 | `END3.MSG` | 4117:8226 |
| 6 | `END4.MSG` | 6175:12339 |

All 16 seeds selected the same name as the shared production PRNG, and both resulting seed words matched for every case (16/16 names, 32/32 words, zero differences). All four resource names were observed. The generated `REGMSG.OUT` is 630 bytes, SHA-256 `3a594bcd51793fa1a81d1d09a1414a4ea19bdf887f6d169be003cab1a4d3d675`; it is build output and is not committed.

The untouched reference file `third_party/reconstruction-of-zzt/SRC/GAME.PAS` remains SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

## Production comparison

`compare-register-message.js` calls `rng_vector_next(4)`, which reaches the shared `zoo_random_next` implementation used by the production engine. It compares the direct Pascal selected resource name and both final seed words. The comparator does not implement or claim the DOS resource-file/text/key-wait behavior.

Evidence class: **D+DP+S**. The D result is the compiled original caller; DP compares the draw, selected name, and final seed words with the shared production PRNG; S records the explicit presentation-adapter scope classification.

## Clean verification run

The full clean verifier ran with Turbo Pascal 5.5 and DOSBox-X 2026.10.01:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\Users\Kerry\Downloads\MallVR_v0.13.2_Loader\MallVR_v0.13.2_Loader\engine\dosbox-x.exe'
```

The run exited 0: 157 direct Pascal sessions (60 standard, 97 standalone), 82/82 configured Pascal-to-production comparisons, and F01–F10 with 238 checkpoints, 824,821 state fields, and 169 logical cycles. There were zero unexplained comparable mismatches. The direct RNG caller inventory is now 29/29; DOS-time `Randomize` seeding remains open. Engine 2.0 remains at 1/11 closed blockers.

Tested local source commit: `73679f6dbc128ce8a027466af57ce75c6421046a`, tree `cfae3aeae5e9fd912bbe8fa973f0dc7857961a68`. Published code mirror: `29a84a4a359581bc44a75a570f93bcefaee5aa27`, same tree. The proprietary Turbo Pascal toolchain is external and is not redistributed.
