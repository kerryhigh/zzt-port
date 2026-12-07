# E2-02: forward DataLen reference to a seeded empty stat

**Status: known mismatch.** Two fresh Turbo Pascal 5.5 sessions compiled from the reconstructed reference accept a board whose stat 1 has `DataLen=-2` while the previously existing stat 2 is explicitly nil and zero-length. Original `BoardOpen` copies that controlled state, then reads stat 2's own record. The shared engine at local checkpoint `94eff1293202c002033e9d980934b3bed5969feb` instead rejects the same board with `ZOO_ERROR_INVAL (-2)` before producing a comparable state.

The probe [`FWDZERO.PAS`](../../pascal-compat/FWDZERO.PAS) calls original `WorldCreate`, `AddStat`, `BoardClose` and `BoardOpen`. It verifies the old stat 2 pointer and length are nil/zero, changes only stat 1's serialized `DataLen` word to `-2`, and suppresses video output. Two fresh DOSBox-X captures were byte-identical. The resulting Pascal state has three stats, zero script lengths, nil pointers, and equal nil aliases. No host pointer values or unspecified allocator bytes are compared.

The source-produced board fixture [`FWDZERO.BRD`](../../pascal-compat/oracle-outputs/FWDZERO.BRD) is 432 bytes, SHA-256 `49ba9eae8eaf1f9b0c7c729fa974278e1322afdb7a08c762f6b9990e4917a85d`; the 46-byte [`FWDZERO.OUT`](../../pascal-compat/oracle-outputs/FWDZERO.OUT) SHA-256 is `8378176519a6a25a5917d1de7bece3fcff49e5bcb05252837d514d458c771c84`. The comparator uses the actual shared `zoo_board_open` with equivalent initially nil stat state:

```powershell
node tools/pascal-compat/compare-forward-zero-alias.js build/serializer-compatibility/world_roundtrip.wasm tools/pascal-compat/oracle-outputs/FWDZERO.BRD tools/pascal-compat/oracle-outputs/FWDZERO.OUT
```

The command currently fails with error `-2`, as expected. Build the production harness first with `tools/serializer-compat/verify.ps1`. This is a controlled in-bounds forward-reference history; other prior stat states, self references, out-of-range references, and allocator-dependent stale pointers are not assumed equivalent. The case belongs to the existing E2-02 malformed and alias coverage; it adds no acceptance ID or blocker closure.
