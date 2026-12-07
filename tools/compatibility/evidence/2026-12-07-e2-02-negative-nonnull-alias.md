# E2-02: non-nil zero-length script alias investigation

**Status: known mismatch, fix in progress.** Two fresh compiled-Pascal sessions load a board whose first object has zero-length script data with a non-nil DOS pointer; two later stats contain negative `DataLen` references to the first and then the second. Original `BoardOpen` preserves a non-nil pointer in all three stats. At local engine checkpoint `7ad930f906f48bb5ea95d69b95c626ae91ef87d1`, shared `zoo_board_open` returned success but made all three pointers null. Thirteen of 16 normalized fields matched; the three pointer-nullness fields differed. The cause is the current loader's zero-length pointer handling, and the discrepancy is not counted as a passing comparison.

The probe uses the unmodified reconstructed `WorldCreate`, `BoardClose`, and `BoardOpen`: it seeds a static non-nil source pointer and nil alias-record pointers, then patches only the two serialized `DataLen` words. It suppresses video output and captures stat positions, lengths, nullness and alias topology; numeric host-pointer equality is never required. It also captures a canonical Pascal BoardClose record after the aliases are resolved. The source is [`NNEGZERO.PAS`](../../pascal-compat/NNEGZERO.PAS); representative Pascal files are pinned under `tools/pascal-compat/oracle-outputs/NNEGZERO.*` and `NNEGCAN.BRD`. The comparator checks deterministic bytes and logical pointer relationships; original DOS pointer bytes are treated as input data rather than host addresses.

The focused runner below currently **fails** on the first differing pointer-nullness field, as expected until the shared engine is corrected. The previously passing full regression predates this supplemental probe and does not cover the discrepancy.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -NegativeNonNullAliasOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The observed input-board SHA-256 was `0adf1c0e87983679849f6e0ba0aa7c34f6520aa4deca8b3fbd0ba8f1f22fd387`, canonical-board SHA-256 `bd3d00eb229cd2a142ce35b8e1aba21ac29bf4ec168fb0ab4b0c0b5f6db58dbf`, and output SHA-256 `dbc8d49186e93f50573fb03d9955c516029812c9d057fbb07c09f440d9667cde`. The board hashes include DOS pointer bytes, which may differ across environments; acceptance compares nullness, alias relationships and the corresponding deterministic bytes instead. This is within existing E2-02 acceptance scope and adds no new mandatory acceptance ID.
