# E2-08 `DrawPlayerSurroundings` phase-1 origin matrix

**Classification:** supplemental D+DP evidence for E2-08-AC002. The acceptance case remains partial; this adds no acceptance ID, E2-10 fixture, clean-suite credit, or blocker-closure credit.

## Scope and result

The existing `DRAWRNG.PAS` direct compiled-Pascal probe now calls the original `DrawPlayerSurroundings(x,y,1)` for every legal player origin (`x=1..60`, `y=1..25`). The comparator runs LibZoo's actual `zoo_draw_player_surroundings` routine for the same ordered origins. For each independent matrix row, both sides start with deterministic seed zero and player health 100. The Pascal reference gameplay routine and the production engine were not modified.

All **1,500/1,500 origins** matched. The capture contains **297,256 ordered cell writes**, **1,189,024 event fields**, and **12,000 origin/state header fields**, for **1,201,024 compared fields**. Every row matched its write count, overflow state, resulting RNG words, captured tile element and color, coordinates, DOS attribute, and CP437 character byte. There were no capture overflows, out-of-board writes, or unexplained differences. The controlled seed changed at 106 origins. The maximum row contained 248 events.

The raw Turbo Pascal `file of integer` output is [`2026-12-10-e2-08-draw-surroundings-phase1-origin-matrix.bin`](2026-12-10-e2-08-draw-surroundings-phase1-origin-matrix.bin), 2,402,048 bytes, SHA-256 `D4CED09335BD12AB588C5DCA83585DB4128A095A0DB3013C2E5645D5BCBDF551`. Each header stores the 1-based origin, event count and overflow flag, final `RandSeed` low/high words, and the element/color at `[31][12]`; each ordered event stores x, y, DOS attribute, and CP437 byte as 16-bit little-endian Turbo Pascal integers.

## Controlled setup and diagnostics

Each origin calls the same staged `BoardCreate` setup, prepares the probe's solid board and special cells, moves the player stat/tile to that origin, explicitly sets `World.Info.Health := 100`, and sets `RandSeed := 0` immediately before the original call. Production initializes the same per-origin board, health, and seed. The health reset makes the 1,500 rows independent; it does not change either implementation's gameplay semantics.

Two early harness diagnostics were corrected before the passing comparison and are not counted as failed engine differentials. First, the Pascal `WorldCreate` call is performed once for the probe, so health otherwise carried across rows; the production helper already reset health on each call. Making the Pascal per-row initial health explicit aligned the intended independent-case setup. Second, an early comparator assumed the phase-0-specific 247-event maximum; origin `(24,12)` emits 248 phase-1 events. The production test output stride and comparator bound now use the existing 512-event capture capacity. All final rows report no overflow.

The direct Pascal callback capture records output at the original `VideoWriteText` boundary and suppresses physical display output. The production capture wraps the actual shared routine and copies its ordered callback events. There is no replacement movement model, changed oracle expectation, timer, audio device, allocator-address comparison, or framebuffer substitute in this probe.

## Verification

Focused verification command from the repository root:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -DrawSurroundingsRngOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Exit code: **0**. It compiled the reconstructed Pascal engine and probe with Turbo Pascal 5.5, executed two fresh DOSBox-X capture sessions and verified byte-identical output, ran the shared runtime compatibility suite (exit 0), and passed the D/DP comparator. A second standalone comparator replay over the retained outputs also passed. The complete clean E2-11 suite was not run by this focused command.

Per-run totals: 1,500 origins, 297,256 ordered writes, 1,201,024 total fields, zero overflows, zero out-of-board writes, and zero unexplained mismatches. The same run retained the earlier phase-0 matrix result (1,500 origins / 297,150 writes) and the seven centered phase-1 RNG cases (77/77 state fields and 1,736 writes); those totals are not added to the phase-1 origin count.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.

## Revisions and hashes

The verified probe/harness checkpoint is local commit `ed7fecfbe1524b9f2994d1a615784a629cdaab4c`, tree `222fb572d12cb9e04a775111721662e98e495bf7`. Its connected-integration publication is commit [`7f158b7f05042a914c112f6e85097bd89969d606`](https://github.com/kerryhigh/zzt-port/commit/7f158b7f05042a914c112f6e85097bd89969d606), parent `da2247c1def6756dab0686e95dd0e1e3d2258e11`, same tree.

| Input or tool | SHA-256 |
| --- | --- |
| Untouched reference `ELEMENTS.PAS` | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| Untouched reference `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| Pascal probe `DRAWRNG.PAS` | `4F5BDE4DC83CD376C966D75CF8C46726A9BFBEC61309A560C949D617B32EAECD` |
| Comparator | `316230E969859A5C1E829DF4D8DBD9EB86D89FABB65A1388B5F67C7D5A6B2937` |
| Production capture harness | `AAFEA6D3F505974842D11F44A9015639A7950CE7C0032FD4EA793435EA428257` |
| Pascal verifier | `3FAE8AA6C1B73FC7AB778ADE0F1244FB6EBC6DF156DF758EF3684C91BC86E5DC` |
| Runtime verifier | `CA3E2A655035A090F6CADA270AD0D5A1EEA091D28530C2E6EBBB4E694743DA96` |
| Built `oop_movement.wasm` (311,603 bytes) | `D811D0666365CDDFEFB2C5A766946BA71298135B0734B119DC61FD158E8FD970` |
| Raw phase-1 capture | `D4CED09335BD12AB588C5DCA83585DB4128A095A0DB3013C2E5645D5BCBDF551` |

The frozen acceptance inventory remains at 58 top-level cases. E2-08-AC002 remains partial because the broader cell-output/caller inventory is still open. This evidence does not claim an integrated replay, clean-suite result, or blocker closure.
