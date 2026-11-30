# E2-04 Centipede segment linked-object differential

**Result:** all three `ElementCentipedeSegmentTick` state routes match the compiled Pascal oracle and production callback across 114/114 fields. E2-04 remains open.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` — exit 0.
- The focused runner compiled the reconstructed engine units and `CENTIPR.PAS` using Borland Turbo Pascal 5.5 in DOSBox-X 2026.10.01. The direct probe, production runtime compatibility suite, and Pascal/production comparator all exited 0.
- The direct output `build/pascal-compat-centipede-tick/CENTIP.OUT` is 561 bytes, SHA-256 `5752E88CF3CB5BCE8B8547C4C68BC79E84D36851E28D767155EC93DE21AE8723`.
- The production capture `build/runtime-compatibility/oop_movement.wasm` is 214,831 bytes, SHA-256 `231275907A4B01B5D0722D7BD437F89F8684875B5A2A9D4ECEF32BF55B97B0B7`.
- Local source revision `0dfbd35f8ccc33a67c36f0e652a93be31b0caaae`, tree `10984c5edb1ac0a2744541cf7300c92f63d96775`; code checkpoint published through the GitHub integration as [`fa368e22296bb5b2670a7fbd94b07f647dd9b568`](https://github.com/kerryhigh/zzt-port/commit/fa368e22296bb5b2670a7fbd94b07f647dd9b568), same tree.
- Relevant source hashes: reconstructed `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `CENTIPR.PAS` `352D580BE8233FAB8A60DA68726CCDCD1F68151777975F30DFFFF81237D9F91B`; production `zoo_elements.c` `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`; production harness `oop_movement.c` `37840F48F7627A801429411B426C6FD86F5C5EE8E66BE6E853E957C7EBC44C87`; comparator `compare-centipede-tick.js` `C37F22756004984B541B4E01BBE61449F92A4BFB023433133571CA26524FC7B8`.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2026.10.01 (SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`), Node v22.19.0.

## Direct callback cases

The Pascal fixture initializes the board and sets `RandSeed` to zero before the pending route. `QuietWrite` suppresses video output only; it does not replace or modify reference gameplay code. The linked route uses a valid stat index `Leader = 0`. The actual shared production callback is invoked in each corresponding production fixture.

| Row | Initial `Leader` | Direct callback outcome | Production comparison |
|---|---:|---|---:|
| `segment-pending` | -1 | Enters `Leader < 0`, takes `Leader < -1` false, decrements leader to -2; segment tile remains | 38/38 fields |
| `segment-head` | -2 | Enters both conditions and changes the tile to Centipede Head | 38/38 fields |
| `segment-linked` | 0 | Skips the outer `Leader < 0` body; leader and segment tile remain unchanged | 38/38 fields |

Each capture contains random-call count/bounds, stat count, three stat snapshots (eight fields each), and four adjacent tile element/color pairs. All three segment routes matched: **3/3 cases, 114/114 fields**. The same focused comparator also rechecked two Centipede Head cases, so the total run result was **5/5 cases, 190/190 fields**; those head rows are not credited to this segment routine.

## Frozen branch mapping

The direct fixture observes state before and after the callback but does not instrument Pascal local branch booleans. The branch outcomes below combine the captured initial/final state with the exact source expressions, so route classification carries **S** in addition to **D+DP**.

| Frozen branch ID | Source condition | True route | False route |
|---|---|---|---|
| `E2-04-BR-ELEMENTS-0310` | `Leader < 0` | `segment-pending`, `segment-head` | `segment-linked` |
| `E2-04-BR-ELEMENTS-0311` | `Leader < -1` (only reached when the outer condition is true) | `segment-head` | `segment-pending` |

## Scope and limitations

The 54 top-level acceptance IDs and integrated replay corpus are unchanged. This focused run earns no clean-suite or E2-10 fixture credit and closes no release blocker. The callback is mapped and the two source branches have both outcomes covered, but other Centipede behavior, full-loop interactions, and integrated gameplay remain open. The comparison is deterministic and uses no allocator-dependent output for this callback.
