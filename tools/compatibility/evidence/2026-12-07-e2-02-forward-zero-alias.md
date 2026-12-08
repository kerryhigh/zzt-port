# E2-02: forward `DataLen` reference to a seeded empty stat

**Status: verified for this controlled history; E2-02 remains partial.** Direct compiled-Pascal evidence and a direct differential now agree for the in-bounds forward reference from stat 1 to the previously seeded nil, zero-length stat 2. The shared engine change is in local source commit `28350adeb1adf274f33fe5d5980ac1b4220fbf1b`, tree `9e320ba88dacc0f8726ead207a2e8d415592eca7`, published as connector commit [`d66de3d`](https://github.com/kerryhigh/zzt-port/commit/d66de3d541fc6f9ff0e6de3c20b51df665c5f74c).

## Direct Pascal and production comparison (D + DP)

The probe [`FWDZERO.PAS`](../../pascal-compat/FWDZERO.PAS) calls original `WorldCreate`, `AddStat`, `BoardClose`, and `BoardOpen`. It verifies stat 2 starts nil with length zero, changes only stat 1's serialized `DataLen` word to `-2`, then checks the opened state. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced byte-identical captures. Pascal accepts the board and reports three stats with nil pointers, zero lengths, and equal nil aliases; no numeric pointer values or unspecified allocator bytes are compared.

The source-produced board fixture [`FWDZERO.BRD`](../../pascal-compat/oracle-outputs/FWDZERO.BRD) is 432 bytes, SHA-256 `49ba9eae8eaf1f9b0c7c729fa974278e1322afdb7a08c762f6b9990e4917a85d`; the 46-byte [`FWDZERO.OUT`](../../pascal-compat/oracle-outputs/FWDZERO.OUT) SHA-256 is `8378176519a6a25a5917d1de7bece3fcff49e5bcb05252837d514d458c771c84`.

The comparator uses the production `zoo_board_open` path with equivalent known-nil initial stat state:

```powershell
node tools/pascal-compat/compare-forward-zero-alias.js build/serializer-compatibility/world_roundtrip.wasm tools/pascal-compat/oracle-outputs/FWDZERO.BRD tools/pascal-compat/oracle-outputs/FWDZERO.OUT
```

Result: **16/16 normalized state fields match**. This directly verifies the controlled in-bounds forward-to-known-nil case. The implementation tracks when the engine has definitely reset a stat to nil, rather than treating every zero-length or unknown target as nil.

Production-only regression guards (P evidence) also cover the `.BRD` parser and actual `BoardClose` → `BoardOpen` history, and retain rejection for uncontrolled self references with nonzero or unknown pointer words, targets beyond the serialized stat count, nonnil targets, and cleared/unknown targets after heap reset. The controlled nil self-reference is covered separately by AC007. These guards are production checks; they are not Pascal behavior evidence.

## Full regression and platform builds

The reused-stage full compatibility regression passed on this source tree with exit code 0: **185 direct Pascal sessions** (75 standard probes plus 110 standalone and fixture sessions), **91/91 configured direct differential routes**, and all **10/10 E2-10 integrated fixtures**. The replay comparison covered 238 checkpoints, 824,821 state fields, and 169 logical-cycle checkpoints / 587,560 cycle fields, with zero unexplained mismatches. Full log: `build/e2-forward-alias-full-regression.log`, SHA-256 `D1E0FE5541FBC1FA1D7F36ACC8AADEBF7D0DA862497A6AFD3CF6C9484E9A2FAE`. Staging was reused, so this is not the E2-11 clean release gate.

The Windows Release x64 build and CTest passed (3/3). The Android debug and androidTest targets built offline for the configured architectures. No Android device or emulator smoke was run in this verification.

## Remaining scope

This result resolves only the controlled in-bounds forward alias to a previously nil, zero-length target. Other self references with nonzero or unknown pointer words, nonnil or unknown targets, out-of-range offsets, other allocator histories, and the remaining valid/malformed `.ZZT`, `.SAV`, `.BRD`, and `.HI` serialization matrix remain in E2-02. No acceptance IDs were added, no integrated fixture was added, and no release blocker was closed by this case alone.
