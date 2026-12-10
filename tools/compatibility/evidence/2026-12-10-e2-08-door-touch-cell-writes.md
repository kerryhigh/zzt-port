# E2-08 ElementDoorTouch cell write

The isolated `DOORCEL.PAS` probe calls the reconstructed source's unmodified `ElementDefs[E_DOOR].TouchProc` for the same 17 locked/open routes exercised by the established door-state probes. Its capture-only `VideoWriteText` callback records only screen coordinate `(9,9)`, the playfield cell for `BoardDrawTile(10,10)`. The existing `DOORPRB.PAS` sound and message oracle remains unchanged.

The 17 routes are three Black-door gem cases and wrong-key/matching-key cases for each of the seven colored doors. Nine successful opens issue one ordered empty-tile write at `(9,9)`, DOS attribute `$0F`, CP437 byte `$20`; the eight locked cases issue no write. `GAME.PAS:366` maps board `(x,y)` to screen `(x-1,y-1)`, and `ELEMENTS.PAS:1105` performs the explicit draw after opening the door.

## Verification

- Two focused `-DoorSoundOnly` runs each captured the direct Pascal cell output in two fresh DOSBox-X sessions. All four 235-byte outputs were byte-identical, SHA-256 `5AA61BE56D7A18297F0BB26FB636D99081140617849AA270FBA873541484988A`. The retained raw bytes are [`2026-12-10-e2-08-door-touch-cell-events.out`](2026-12-10-e2-08-door-touch-cell-events.out).
- Both focused runs compiled Turbo Pascal 5.5 and the reconstructed units, ran the unchanged `DOORPRB.PAS` state/sound/message oracle, and passed the shared runtime compatibility suite.
- Both direct Pascal/production comparisons matched 17/17 route headers, 9/9 ordered writes, and 87/87 header/event fields. Existing door sound (272/272 sound fields), door message (1054/1054 fields), Black-key message, and key-touch message comparisons also passed.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.

## Scope and interventions

The direct Pascal probe initializes each door route, assigns the cell-only video callback, and invokes the original door touch callback. It captures a single board tile's screen write while suppressing physical video output. The production harness invokes the shared `zoo_e_door_touch` and `zoo_board_draw_tile` implementations and captures the same video coordinate. Its controlled setup removes the synthetic test stat before placing the door at `(10,10)`, matching the Pascal probe's `WorldCreate` board, whose `StatCount` is zero. No gameplay source, RNG, timer, allocator result, sound device, or file serializer is replaced by this capture.

An initial attempt added the logger to the broader `DOORPRB.PAS`; its additional global/text-file instrumentation changed an unrelated direct Pascal key-sound `SoundIsPlaying` observation. The unmodified baseline probe under the same compiler retained the expected value. The logger was moved to isolated `DOORCEL.PAS`; the original probe then passed unchanged. This was a probe-layout perturbation, not a production mismatch.

This verifies frozen subordinate source-call row `E2-08-DRAW-ELEMENTS-1105` for the listed door routes only. It adds no acceptance case, integrated fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
