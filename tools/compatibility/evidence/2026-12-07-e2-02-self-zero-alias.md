# E2-02-AC007: controlled nil self-reference in `.BRD`

**Status: complete for this case; E2-02 remains partial.** This case was added after direct evidence exposed a deterministic compatibility defect: original Pascal `BoardOpen` accepts a self-reference to a controlled nil pointer and preserves `DataLen=-1`, while the shared implementation previously returned `ZOO_ERROR_INVAL (-2)`.

## Direct Pascal capture (D)

[`SELZERO.PAS`](../../pascal-compat/SELZERO.PAS) starts from `WorldCreate`, adds three empty object stats, and calls `BoardClose`. It verifies stat 1 is nil with length zero, changes only its serialized `DataLen` to `-1`, writes `SELZERO.BRD`, then invokes original `BoardOpen` and captures the normalized result in `SELZERO.OUT`.

Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced byte-identical board and state captures. The board is 432 bytes (SHA-256 `b544ac9d3727b53e8d9f948bd4a068073a9d95914c9adea46ef54904d90d2dd7`); the 47-byte state output hash is `661ad80f0a1e0857270ce71a46c8724129a9ce9025b7973cb442159adcc81bf4`. The serialized pointer bytes for stat 1 are all zero. `BoardOpen` returns success and reports `DataLen=-1`, nil data, and the self-equality result. No numeric DOS pointer value or allocator-dependent address is compared.

## Shared-engine differential and safety guards (DP + P)

The direct comparator [`compare-self-zero-alias.js`](../../pascal-compat/compare-self-zero-alias.js) exercises the real production `zoo_board_open` path and compares full signed 16-bit `DataLen` values, coordinates, nilness, and alias relations: **19/19 normalized fields matched for each of two fresh Pascal captures**. The serializer regression also exercises the production `.BRD` import path and confirms it preserves the same nil pointer and negative length.

The shared loader now accepts an in-range self-reference only when the copied stat has a nil data pointer, zero serialized pointer bytes, and no cleared/unknown heap history. It preserves the Pascal self-assignment result instead of resolving the reference to a host address. The `.BRD` editor parser uses the same controlled rule. Production-only guards continue to reject nonzero self-pointer words, heap-cleared/unknown states, nonnil forward targets, and out-of-range references. These guards are P evidence; Pascal equivalence is established by the D/DP captures above.

Verification commands:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SelfZeroAliasOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1
```

Both focused commands passed. The full reused-stage Pascal/production regression then passed with exit code 0: **186 direct Pascal sessions** (76 standard plus 110 standalone/fixture sessions), **92/92 configured direct differential routes**, all **10/10** integrated fixtures, 238 integrated checkpoints / 824,821 state fields, and 169 logical-cycle checkpoints / 587,560 cycle fields. There were zero unexplained comparable mismatches. The full-run log is `build/e2-self-zero-alias-full-regression.log`, SHA-256 `0868740ACC41872D31F89BD4B0D2B180528C7EEF442C34D6CF137BB0DA91F8DE`. Staging was reused, so this is not the E2-11 clean release gate.

The Windows Release x64 build and CTest passed (3/3). Android `assembleDebug` and `assembleAndroidTest` passed offline; no device/emulator test was run. Toolchain versions remain recorded in [`latest_verification.json`](../latest_verification.json); proprietary Turbo Pascal binaries are not distributed.

This case closes only the deterministic nil self-reference. Nonzero DOS pointer bytes and allocator-dependent self-alias histories remain outside this case; the remaining `.ZZT`, `.SAV`, `.BRD`, and `.HI` matrix remains open. It adds one evidence-driven acceptance case (E2-02-AC007) and does not close E2-02.
