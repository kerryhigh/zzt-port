# E2-04 pushable Transporter chain: direct Pascal differential

Date: 2026-12-05  
Result: **12/12 routes and 744/744 fields matched in two fresh runs; E2-04 remains partial**

## Scope and comparison

The existing `PUSHTCH.PAS` probe now covers four additional push-mediated Transporter outcomes alongside its eight earlier Boulder/slider routes:

1. An eastward Boulder push meets a west-facing Transporter and does not move through it.
2. An east-facing Transporter links to a west-facing Transporter, then moves the Boulder to the first open cell beyond the linked gate.
3. An east-facing Transporter links to a same-facing gate, which does not open a destination.
4. An east-facing Transporter has a Solid-blocked exit and leaves the Boulder in place.

The comparison includes the player position and input delta; element/color for cells x=10..14 and (11,11); `StatCount` and both relevant transporter stats; sound priority, play state, length, and all 16 sound bytes; and ordered video cell writes. The direct Pascal output is 2,159 bytes, SHA-256 `C3C1C428967C9AAC116C084BD21B97624BAEF4E08FC212DE9864B8C0C581CFA2`. The pinned output in this repository is the raw compiled-Pascal output. Two fresh Turbo Pascal/DOSBox-X sessions produced identical bytes. Each production differential matched **12/12 routes and 744/744 fields**. The shared runtime compatibility suite passed **2/2** focused runs. Unexplained mismatches: **0**.

The production WASM capture was 277,186 bytes, SHA-256 `766AD2F3164FFC5C278EC882AA52C102A12A91F05A1D7FEE5DF6077E30F0E779`. The comparator calls the actual shared Boulder and slider `TouchProc` implementations and reaches the production transporter mover through `zoo_element_push`; it does not use a separate behavior model.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The final two focused invocations exited 0. They freshly compiled and ran the Pascal probe, rebuilt the shared-runtime capture, ran the runtime compatibility suite, and compared the direct output. The clean verifier now pins all 12 oracle rows in `tools/pascal-compat/PUSHTCH.EXPECTED`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 for the shared-runtime build; Node 22.19.0; Python 3.13.7. The WASM comparator uses the existing deterministic bump allocator (8 MiB start, 8-byte alignment, 15 MiB limit).

## Oracle interventions and provenance

The reconstructed gameplay source `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` was not edited (SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`). The production gameplay implementation was not edited for this probe (`third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`). Instrumentation is limited to fixed board/stat setup and `VideoWriteText` capture in the Pascal probe, plus equivalent state setup and output capture in the production harness. Both states include the same explicit `E_BOARD_EDGE` at x=15 to bound failed transporter searches. No RNG, clock, or gameplay semantic hook is used; pointer values are not compared.

An initial harness run stopped before comparison because the synthetic production board had no boundary tile and the same-facing linked-gate route scanned beyond its initialized board storage. This was test setup, not an engine differential. Adding the same edge tile to the Pascal and production fixture bounded that route; the next two independent sessions passed identically.

## Interpretation and remaining coverage

This extends direct D/DP evidence for the frozen `ElementPushableTouch` and `ElementPushablePush` inventory rows. It does not add an acceptance ID or close a blocker. E2-04 AC002/AC003 remain partial. Destructible push targets/damage, other pushable element classes, true board-edge interactions, and integrated player movement through the actual game loop remain open. No E2-10 fixture or complete clean Engine 2.0 suite is claimed.
