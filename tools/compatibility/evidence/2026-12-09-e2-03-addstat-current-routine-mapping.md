# E2-03 / E2-06 current source mapping: AddStat

## Result

The focused current-checkout Pascal/production comparison repeated **2/2 fresh allocation traces** and matched **344/344 fields** (172 per trace). The current production runtime suite passed. This supports a partial mapping for `GAME.PAS::AddStat` through `zoo_stat_add`; it does not close E2-03-AC001 or E2-06-AC001/AC002/AC003/AC004, earn integrated-fixture or clean-suite credit, or close a blocker.

Each trace starts with a `#BIND TARGET` source sharing its script allocation with a follower stat. `AddStat` then allocates a new object using the 27-byte request, reusing the released allocation. The follower executes the replacement script and reaches cycle 7. The comparison checks defined stat fields, alias relationships, the new tile, and 27 script bytes exposed through each stat. It compares logical aliases, not numeric pointers.

## Current-source verification

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindReuseOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Exit code: **0**. The runner compiled the reconstructed Pascal engine, compiled and ran the probe twice in fresh DOSBox-X sessions, confirmed both outputs were identical, ran the production runtime suite, and compared each trace against the current production WASM capture.

| Evidence | Result |
|---|---:|
| Turbo Pascal/DOSBox-X sessions | 3/3 passed (engine compile plus two probe compile/run sessions) |
| Fresh direct allocation traces | 2/2 byte-identical |
| Pascal-to-production trace comparisons | 2/2 passed |
| Compared fields | 344/344 matched |
| Production runtime suite | 1/1 passed |
| Unexplained mismatches | 0 |

Both fresh Pascal outputs exactly match the retained [`2026-12-02-e2-06-bind-alias-addstat.out`](2026-12-02-e2-06-bind-alias-addstat.out): 513 bytes, SHA-256 `699fb61629bd3b4632707f47d497e00682790846ba740dae402779ebb904a1c4`. The current production capture was 288,917 bytes, SHA-256 `9e11ccdf1b7fa82f34add8c41b4f79ec155190804e4f7bbf5073f42a2d8804c0`.

## Mapping and remaining limits

| Pascal routine | Shared production path | Verified portion |
|---|---|---|
| `AddStat` (`GAME.PAS:898`) | `zoo_game.c::zoo_stat_add` | One controlled 27-byte allocation reuse following `OopExecute` / `#BIND`, with an aliased follower executing the replacement script |

This is one selected allocation/free history and request size. Other sizes, multiple freed blocks, first-fit ordering, repeated binds, self/cross-object aliases, source/recipient removals, other callers, board cleanup/change, and failure paths remain open. E2-06 AC001/AC002/AC003/AC004 remain partial; AC005 remains pending.

## Oracle controls and provenance

The reconstructed `GAME.PAS::AddStat` and `OOP.PAS::OopExecute` routines are compiled unchanged. The probe calls `New(IoTmpBuf)`, creates the source allocations in a fixed order, and zeroes the three seeded `TStat` records so compared fields are defined. `VideoWriteText` is replaced only with a quiet capture callback. The production harness uses its bounded allocation arena. No numeric pointer values are compared; no gameplay semantics or expected oracle output was modified.

Reference hashes: `GAME.PAS` `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `OOP.PAS` `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`. Current production hashes: `zoo_game.c` `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`; `zoo_oop.c` `25c4ea0b5865ed67d6b8a78032a47cde138d932c623bd5fdd6efb0c35971211f`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node.js 22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3. Proprietary toolchain binaries are external and are not included in the repository.

The tested local source revision was `4655f45c659df611f1dfb09abdeb70f6ffc03296`, tree `8ade2de3310007c54a3c718d16122279a75680c9`. Its production-source checkpoint is publicly available at [`ff11a6c2e674e308c99b2cda68723c4490b3d743`](https://github.com/kerryhigh/zzt-port/commit/ff11a6c2e674e308c99b2cda68723c4490b3d743), with the same tree. This mapping record follows that checkpoint.
