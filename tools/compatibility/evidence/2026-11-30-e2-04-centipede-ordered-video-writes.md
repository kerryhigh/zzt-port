# E2-04: Centipede ordered board-write comparison

Date: 2026-11-30  
Evidence: **D+DP**  
Result: focused direct-Pascal and production comparison passed; E2-04 remains open.

## Verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Turbo Pascal 5.5 rebuilt the reconstructed engine and compiled `CENTIPR.PAS`. The focused runner compared its 11 pinned `CENTIP.OUT` rows with the production callback capture and passed the runtime compatibility suite. Exit code: **0**.

The callback state comparison matched **11/11 cases and 440/440 fields**; the attack/deviance comparison matched **3/3 cases and 261/261 fields**. In the same tick cases, the comparator matched **36 ordered video-write events** (180 event fields) and all eleven per-case write counts. The largest case produced six writes; the 16-event capture capacity did not overflow. No unexplained differences were found.

## Ordered write counts

| Case | Writes |
| --- | ---: |
| `follow` | 4 |
| `reverse` | 0 |
| `perpendicular-first-open` | 6 |
| `perpendicular-second-open` | 6 |
| `perpendicular-prior-open` | 2 |
| `segment-pending` | 0 |
| `segment-head` | 0 |
| `segment-linked` | 0 |
| `detached-first-neighbor` | 6 |
| `detached-second-neighbor` | 6 |
| `detached-third-neighbor` | 6 |

Each event records the zero-based video coordinate, DOS color attribute, text length, and character byte in call order. All captured writes are single-cell `BoardDrawTile` writes; the character byte remains CP437 data. The three Segment callback cases produce no video writes in these direct fixtures. A zero-write reversal route is also preserved and compared.

## Reference and production instrumentation

The reconstructed gameplay units and LibZoo gameplay implementation were unchanged. `CENTIPR.PAS` enables a capture-only `QuietWrite` wrapper around each original Head or Segment `TickProc`; the wrapper records the `VideoWriteText` calls and still suppresses physical output. The C/WASM harness enables a logger in `test_video_write` only around the same callback invocation. Both paths compare the ordered event tuples, not just the final board cells.

The focused runner checks `CENTIP.OUT` against the checked-in [`CENTIP-TICK.EXPECTED`](../../pascal-compat/CENTIP-TICK.EXPECTED) pin. The full Pascal verification maps the same pin into its expected-output manifest. The capture is isolated to this probe and makes no gameplay changes.

## Hashes and toolchain

- `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- `zoo_elements.c`: `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`
- `CENTIPR.PAS`: `82528A1333230AC9D10EF1996636E060F82B55B8504B8DD64B0FB2DAFC5E2B8C`
- `compare-centipede-tick.js`: `985D7F0A2FB4752F854BA22E24A6F54DD32F37AFE8EF41CB20CDB96ECCA05C34`
- `verify.ps1`: `660B54071712C73ED7EBDB00E460FCFA65C054910E4037DFF16A1869C2C4A087`
- `CENTIP-TICK.EXPECTED`: 2,219 bytes; SHA-256 `DC84F7BF77FCFBCE2AEF7C5F2365CF3ADAF226A0B591BFA350F98F0A299A2AC9`
- `oop_movement.c`: `B2B290099C3C2CB5C1351AB71E22FDBE18F6AB402525F6EB24938AF24648B56F`
- captured `CENTIP.OUT`: 2,219 bytes; SHA-256 `DC84F7BF77FCFBCE2AEF7C5F2365CF3ADAF226A0B591BFA350F98F0A299A2AC9`
- captured `oop_movement.wasm`: 218,099 bytes; SHA-256 `139C1C463F1AF4087F080326796AC6DDDD3CCF42A32C46D25794E624C0E8FA88`

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Android NDK 27.2.12479018; Python 3.13.7. Compiler and emulator binaries remain external.

This focused run adds only callback write-order evidence. It adds no acceptance IDs, E2-10 fixture credit, or complete-clean-suite credit, and closes no blocker. The complete clean suite remains required before Engine 2.0 can close.
