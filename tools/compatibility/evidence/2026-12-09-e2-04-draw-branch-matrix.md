# E2-04 transporter and duplicator draw branch matrix

**Status:** two existing frozen branch rows now have direct compiled-Pascal and production evidence. E2-04-AC001 and AC005 remain partial.

## Results from one focused run

The 2026-12-09 `ElementDrawOnly` run compiled and executed `DRAWPRB.PAS`, rebuilt the current production capture, and ran `compare-element-draw.js` once. The relevant output covers **22 cases and 28 comparable values** across two callbacks:

| Frozen branch | Routes | Direct cases | Compared values | Result |
|---|---|---:|---:|---|
| `E2-04-BR-ELEMENTS-0662`, `ElementTransporterDraw` `StepX = 0` | North/south are true; west/east are false; four phases per direction | 16/16 | 16/16 glyph bytes | Pass |
| `E2-04-BR-ELEMENTS-0923`, `ElementDuplicatorDraw` `case P1 of` | P1 1–5 select explicit arms; P1 0 selects `else` | 6/6 | 12/12 P1/glyph fields | Pass |

The duplicated glyph values for P1=0 and P1=1 are both 250, but the fixture pins the input P1 and source-derived mapping distinguishes the default arm from the explicit `1` arm. These predicate and case-arm labels are **S** evidence from the probe setup and source; neither Pascal routine is instrumented.

The focused Pascal verifier and production runtime compatibility suite exited 0. The runtime suite passed twice: as a separate run and again inside `ElementDrawOnly`. No unexplained differences were observed. This is one D probe session and one D/DP comparator invocation, not two independent oracle captures.

## Reproduction and artifacts

From the repository root, run the production runtime harness, then the focused direct-Pascal verifier with the machine's configured DOSBox-X path:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -ElementDrawOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable <configured-DOSBox-X-executable>
```

Toolchain: Turbo Pascal 5.5, DOSBox-X file version 2026.10.01, Android NDK 27.2.12479018, Node v22.19.0, and Python 3.13.7. Proprietary compiler/emulator binaries remain external and are not included.

- Exact direct Pascal output: [`DRAWPRB.OUT`](../../pascal-compat/oracle-outputs/DRAWPRB.OUT), 3,494 bytes, SHA-256 `f0fdba2171cd680daee04e4c60a89f9a384be45e39a3cf2e62886a55a1f17848`; Git blob `04c37ad9cfc5c4cc3431cffd58b8954bdc638a32`. `.gitattributes` keeps this oracle file's DOS CRLF bytes unchanged.
- Current production capture used by the comparator: `build/runtime-compatibility/oop_movement.wasm`, 287,524 bytes, SHA-256 `dbd94bd1983f8c0f27b665346fd3c9aadf00c6218fc2f0a7d798712bf1324e49`.
- Reconstructed `ELEMENTS.PAS` SHA-256: `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production `zoo_elements.c` SHA-256: `09d754012504974ab46ca6349b94454ee3a8220d31c4b45a838b95c7268711e8`.
- Tested source revision: `f03cf332a26ad23f17d4e938b6e7067345267b34`, tree `90d64c22047bcf5fcd3cc2241398ae819d1e04d4`.

This cross-reference adds no acceptance case, integrated fixture, clean-suite credit, or blocker closure. Other draw contexts and the remaining element callback inventory remain open. For the transporter route details, see [StepX branch evidence](2026-12-09-e2-04-transporter-draw-stepx-branch.md); the earlier Duplicator matrix is documented in [Duplicator draw cases](2026-11-29-e2-04-duplicator-draw-cases.md).
