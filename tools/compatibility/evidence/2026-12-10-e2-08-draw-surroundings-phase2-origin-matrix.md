# E2-08 `DrawPlayerSurroundings` phase-2 origin matrix

**Classification:** supplemental D+DP evidence for E2-08-AC002. The case stays partial; this adds no acceptance ID, E2-10 fixture, clean-suite credit, or blocker-closure credit.

## Scope and result

The compiled reconstructed Pascal probe calls the original `DrawPlayerSurroundings(x,y,2)` for every legal origin (`x=1..60`, `y=1..25`). The shared production comparator calls LibZoo's actual `zoo_draw_player_surroundings` routine for the same ordered origins. Each case starts from `BoardCreate`, a deterministic board with Breakable, Empty, and Solid tiles, varied 8-bit tile attributes, and the Player at the tested origin. The random seed is set to zero. The fixture is rebuilt for each case.

For each origin, the capture compares the ordered virtual cell writes (X, Y, DOS attribute, CP437 byte), the final element and color of every tile in the scanned rectangle, the clipped scan-cell count, the event count and overflow flag, and the final RNG word. The matrix matched **1,500/1,500 origins**, **297,150 ordered writes**, **1,188,600 event fields**, **594,300 final tile fields**, and **10,500 origin/header fields**, totaling **1,793,400 compared fields**. No capture overflow or unexplained difference occurred. Phase 2 made no random calls.

The raw direct-Pascal matrix is [`2026-12-10-e2-08-draw-surroundings-phase2-origin-matrix.bin`](2026-12-10-e2-08-draw-surroundings-phase2-origin-matrix.bin), 3,586,800 bytes, SHA-256 `5C5FBB7E4B2E1D8770B4C230CBBE53F53237AB793632FA07E4E8C72EEFBC76B8`. Each row contains seven header integers, ordered four-integer draw events, then two final tile fields per scanned board cell. Values are 16-bit little-endian Turbo Pascal integers.

Two fresh DOSBox-X sessions produced byte-identical captures. The focused verification runner and a separate comparator replay both passed (2/2 differential executions); the shared runtime compatibility suite exited 0. The production renderer and Pascal gameplay routine were not changed. Probe instrumentation captures the original `VideoWriteText` callback and compares the production routine directly.

## Controlled inputs and remaining limits

The tile pattern is derived from `(x*3 + y*5) mod 4`: one quarter of cells are Breakable, one quarter Empty, and the rest Solid. Every tile color is `(x*13 + y*7) mod 256`. The player stat and tile are aligned with each tested origin. The scan region follows the source bounds `x±(TORCH_DX+1)` and `y±(TORCH_DY+1)`, clipped to the 60×25 board. The reference gameplay source remains untouched; `ELEMENTS.PAS` SHA-256 is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.

This is a deterministic direct routine matrix, not an integrated bomb-stat gameplay replay. Wider gameplay draw callers and modal policies remain open under AC002. The frozen acceptance inventory remains at 58 cases, AC002 remains partial, and this result earns no E2-10, clean-suite, or blocker-closure credit.

## Reproduction

With Turbo Pascal 5.5 staged at `build/pascal-compat-run/Z` and DOSBox-X 2022.09.0 at `C:\DOSBox-X\dosbox-x.exe`:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -DrawSurroundingsRngOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The command compiles the untouched reference engine units and the output-capture probe, repeats the direct Pascal run in separate DOSBox-X sessions, builds the shared production runtime harness, runs its compatibility suite, and performs the D/DP comparison. The focused verification exited 0. A second direct comparison used the same pinned capture and built WASM output.

Local source checkpoint: `d75b48a8a4c7ca28b8874ebb0ee27f2f197fb7f6`, tree `81d856021e80b63875d37e8dcdbf57b183038c73`. Published through the connected GitHub integration as [`a84d6df564ac85e5089bfd5d43b2553baa4767ab`](https://github.com/kerryhigh/zzt-port/commit/a84d6df564ac85e5089bfd5d43b2553baa4767ab), with the same tree and the mapped prior remote commit as parent.
