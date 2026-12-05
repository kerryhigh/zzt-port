# E2-04 pushable Player exclusion: direct Pascal differential

Date: 2026-12-04 local (2026-12-05 UTC)  
Result: **14/14 routes and 882/882 fields matched in two focused runs; E2-04 remains partial**

## Route exercised

`PUSHTCH` case 14 places the Player stat at `(12,10)`, a Boulder at `(11,10)`, and a Solid at `(13,10)`, then invokes the original Boulder `TouchProc` eastward. The Player is both pushable and destructible in `InitElementDefs`, but is not walkable. Recursive pushing reaches the Solid and stops. The Boulder then evaluates the destructible-target condition at `ELEMENTS.PAS:907`; its explicit `Element <> E_PLAYER` term skips `BoardDamageTile`. The Boulder and Player remain in place and Player health stays at 100. The case captures health so an accidental call to `DamageStat(0)` would be visible.

The fixed Pascal and production setups use equivalent board, stat, under-tile, and health values. The direct trace records 63 fields per route: input delta, Player coordinates and health, five tile element/color pairs, an adjacent tile pair, stat count and selected stat positions/steps, sound queue state and bytes, and ordered video writes. The frozen E2-04 branch row is unchanged; this is an additional route for `E2-04-BR-ELEMENTS-0907`, not a new acceptance ID.

## Verification

Two fresh focused invocations passed. Each compiled and ran the direct Turbo Pascal probe, ran the shared runtime compatibility suite (exit 0), and compared the actual shared production callback capture against Pascal. Both matched **14/14 routes and 882/882 fields**, with zero unexplained mismatches. The two raw Pascal outputs were byte-identical and match the pinned expected file.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The raw DOS output is 2,576 bytes with SHA-256 `1A748BA1FFA90F340C95D4DA362E432F8A131372847BA73D91269FDEC7A589E9`. It is preserved without line-ending conversion in the adjacent `.out` file (Git blob SHA-1 `0023157E75843AD41A3B5E24C3C24A3A3CA9F6B3`) and all fourteen rows are pinned in `tools/pascal-compat/PUSHTCH.EXPECTED`. The production WASM capture is 277,414 bytes, SHA-256 `E9EDA4FFE5574304F8D875655BFB34993B9820D1E1439FB5754FC05FB0448E85`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; proprietary, not redistributed); DOSBox-X 2022.09.0 (external executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 Clang 18.0.3; Node 22.19.0; Python 3.13.7. The direct probe uses deterministic local board setup and captures `VideoWriteText`; production calls the shared Boulder callback and movement/damage routines. No gameplay source, RNG, clock, or filesystem behavior was substituted.

Reconstructed `ELEMENTS.PAS` is unchanged (SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`), as is production `zoo_elements.c` (SHA-256 `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`). Probe and capture harness changes are in local checkpoint `b91454506f8969fa911b6fa1c73a281644da4b39` (tree `e656f53685770215c64135002b471d6426830cb9`), published as [`9c20aa9686b7a5b0f1495ceffcf84cb4645d1451`](https://github.com/kerryhigh/zzt-port/commit/9c20aa9686b7a5b0f1495ceffcf84cb4645d1451) with the same tree and its mapped parent.

This verifies the blocked Player exclusion route only. It adds no acceptance case, E2-10 integrated fixture, clean-suite credit, or blocker closure. Other destructible targets and broader stat layouts, board edges, and integrated PlayerTick/GamePlayLoop movement remain open.
