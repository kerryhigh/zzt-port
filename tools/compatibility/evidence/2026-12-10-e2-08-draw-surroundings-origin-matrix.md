# E2-08 AC002 `DrawPlayerSurroundings` origin matrix

**Acceptance case:** E2-08-AC002 (partial; no new case)  
**Evidence:** D + DP  
**Verification date:** 2026-12-10  
**Probe implementation commit:** `fdc4cb19c2031d9502d1e2985c33deccb0cde73c`  
**Probe tree:** `e72c4f2936cde29c8fc2bbb7ece558373b25c8bf`  
**Published probe checkpoint:** [`4bac27d3a0a0075655b1f888aa72f08ec4af1207`](https://github.com/kerryhigh/zzt-port/commit/4bac27d3a0a0075655b1f888aa72f08ec4af1207), parent `cc26753d9745a95d5600e84d1937cf381c321924`, same tree.

## Scope and result

The direct compiled-Pascal probe invokes the original `DrawPlayerSurroundings(x,y,0)` for every legal playable origin, `x=1..60` and `y=1..25`. The production comparator invokes the actual shared `zoo_draw_player_surroundings` routine for the same ordered origins. Phase 0 isolates the normal redraw scan. A later supplemental D/DP capture covers phase 1 at all 1,500 origins; see [phase-1 origin matrix evidence](2026-12-10-e2-08-draw-surroundings-phase1-origin-matrix.md).

All **1,500/1,500 origins** matched. The matrix contains **297,150 ordered cell writes**, with **1,188,600 event fields** (zero-based x/y, DOS attribute byte, CP437 byte) and **6,000 origin-header fields**, for **1,194,600 total compared fields**. There were no capture overflows, out-of-board writes, or unexplained differences. The existing seven centered phase-1 RNG cases still match 77/77 state fields and 1,736 ordered writes / 6,958 event fields. The supplemental phase-1 origin matrix matches another 297,256 ordered writes; it is recorded separately and does not increase the acceptance inventory.

AC002 remains partial. This sweep covers the source-defined playfield scan at every legal player origin; it does not cover the full set of gameplay callers, message rows, or text-window draw/restore paths. It adds no acceptance case, E2-10 fixture credit, clean-suite credit, or blocker-closure credit.

## Controlled setup and interventions

Each Pascal case calls original `BoardCreate`, fills the 60×25 board with Solid tiles, installs the same initial empty and special-colored cells as the existing seeded probe, then moves the player stat/tile to that case's origin. The old center player tile is restored to the initial Solid state. It installs an output-only `VideoWriteText` capture and invokes the original procedure with `bombPhase=0`.

The production test harness reconstructs that same board and player-stat setup, enables the existing video callback capture only around the production call, and copies the bounded ordered event list to a test output buffer. The harness does not change production gameplay source. The reconstructed Pascal gameplay units were not instrumented or modified; only the standalone probe records values returned through the existing display callback. No timer, audio device, allocator address, or host pointer is compared.

The retained `file of integer` capture uses Turbo Pascal's 16-bit integer records, in little-endian order. Every origin record stores the 1-based input origin, event count, overflow flag, then each callback event's x, y, attribute, and character values. The comparator validates origin order, header bounds, complete event order, and that the raw file has no trailing bytes. Maximum observed event count was bounded by the source scan rectangle (19×13); no buffer overflow occurred.

## Reproduction and toolchain

Focused command from the repository root:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -DrawSurroundingsRngOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Exit code: **0**. The focused runner compiled the reconstructed engine and probe, captured twice in fresh DOSBox-X sessions, confirmed byte-identical Pascal outputs, rebuilt and passed the shared runtime compatibility suite, then passed the Pascal/production differential. A second direct invocation of the comparator over the retained capture also passed; it repeats the same case set and is not additional acceptance coverage.

The two successful Pascal captures of `DRAWPOS.BIN` were **2,389,200 bytes** each and repeated byte-identically; SHA-256: `9D65475C76258C8F7E0A66C45190909F301FE03AD3457582F21344F761BBAF4E`. The retained raw output is [`2026-12-10-e2-08-draw-surroundings-origin-matrix.bin`](2026-12-10-e2-08-draw-surroundings-origin-matrix.bin).

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; PowerShell 7.6.9.

## Source and capture hashes

- Untouched reference `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Untouched reference `GAME.PAS`: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- `DRAWRNG.PAS`: `140F3436D3FE10920AEBD6ECDC42DC94C8D89C41D02004DAB2CC36FD0CBCE34D`.
- Comparator: `27E2AE5C93E92888D53E16BDE991DA00241C477D771F2DAFF2150F58A44F04CA`.
- Pascal verifier: `005E337BD69A1AD6BC463153D97D21D5F7D007690DA28FCA666314F3CFB3A0FC`.
- Production capture harness: `1FB00BFDC9E34B35B4962642D9CBA5BFFEB6855442E97E989D6A89FB5BF8F4FA`.
- Runtime verifier: `44CEE07F4D733A4972F8B6986BBEA9A017CAA0A06091C2D9A43E6274EAFE2810`.
- Rebuilt `oop_movement.wasm`: 310,801 bytes, SHA-256 `7D4C1C7409B1F1CAF8B60B4F114C4DDAA12F7A27E8A366F9F02A05B94F031BBF`.

No Pascal gameplay routine, expected oracle output, or production gameplay implementation was changed to resolve a differential. AC002 remains partial and the frozen inventory remains at 58 top-level cases.
