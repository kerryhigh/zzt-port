# E2-04 Water push target: direct Pascal differential

Date: 2026-12-05  
Result: **15/15 routes and 945/945 fields matched in two focused runs; E2-04 remains partial**

## Route exercised

`PUSHTCH` case 15 places a Boulder at `(11,10)` and Water at `(12,10)`, then invokes the original Boulder `TouchProc` eastward. This reaches the non-empty recursive-push path at `ELEMENTS.PAS:904` and the walkability decision at `ELEMENTS.PAS:914`. The compiled Pascal trace leaves both Boulder and Water in their original cells. The production capture uses the same board and callback setup and matches the trace.

The route adds no acceptance ID. It supplements the frozen `E2-04-BR-ELEMENTS-0904` and `E2-04-BR-ELEMENTS-0914` rows and the existing `E2-04-AC002` touch-handler requirement. Each of the fifteen routes captures 63 fields, including delta, Player position and health, five tile element/color pairs, a neighboring tile, stat fields, sound queue bytes, and ordered video writes.

## Verification

Two independent invocations of the focused runner passed. Each compiled and ran the direct Turbo Pascal probe, ran the production runtime compatibility suite, and compared the direct output with the actual shared production callback capture. Both matched **15/15 routes and 945/945 fields**, with zero unexplained differences; each runtime suite passed. The raw Pascal outputs were byte-identical.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The raw DOS output is 2,764 bytes, SHA-256 `3FB4ACC5F75160FA1357C4C8E5C4EB9E2A4CB39F332F737E0D24F3B29F0100A8`, and is pinned as all fifteen rows in `tools/pascal-compat/PUSHTCH.EXPECTED`. Its evidence copy retains CRLF bytes (Git blob SHA-1 `279EFFD85AB01632D67CF109E531584E6B3CA6C4`). The production WASM harness is 277,463 bytes, SHA-256 `EC60B519B1260F618F6F97ECA8CE1FC1C726C7EB2A2A38B250D4ACA50963D51C`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; proprietary, not redistributed); DOSBox-X 2022.09.0 (external executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 Clang 18.0.3; Node 22.19.0; Python 3.13.7.

Reconstructed gameplay `ELEMENTS.PAS` is unchanged (SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`), as is production gameplay `zoo_elements.c` (SHA-256 `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`). The test harness and probe are in local source checkpoint `783d6ee31f7b4995331f0a5e2d88ef884652280e` (tree `0af691e5f6c62f2b536bd4e3818f6f23161dbfad`), published as [`d60fc49fe27779de80819440f985b472d7c4cb25`](https://github.com/kerryhigh/zzt-port/commit/d60fc49fe27779de80819440f985b472d7c4cb25) with the same tree and mapped parent.

This verifies one Water target route. It adds no acceptance ID, E2-10 integrated fixture, full-suite credit, or blocker closure. Other destructible targets, board-edge push cases, remaining touch-handler routes, and integrated PlayerTick/GamePlayLoop movement remain open.
