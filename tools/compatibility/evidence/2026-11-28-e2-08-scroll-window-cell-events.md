# E2-08-AC002 Scroll text-window cell events

**Date:** 2026-11-28  
**Status:** Partial D+DP pass for the focused Scroll title/body path; AC002 remains open.  
**Inventory:** Existing E2-08-AC002 only. The 54-case acceptance inventory and E2-10 corpus are unchanged.

## Question and source path

The comparison checks the original Pascal classic `TextWindow` used by `Scroll` against LibZoo's shared classic text-window implementation. The standard startup geometry is `TextWindowInit(5,3,50,18)`. Pascal presents a 50-column by 19-row rectangle (inclusive y extent); LibZoo's classic window uses a 50-cell width and 19-cell height representation. The source routines exercised include title rendering, line rendering, the Scroll touch continuation, and the cell restoration/removal draw. The visible write order is part of the result.

Production fixes in this checkpoint align title-row clearing, animation border ordering, exact title/line bytes, without-formatting behavior, centered `$` handling, and the close/removal top-and-bottom row sequence with the compiled Pascal trace. These changes stay in shared LibZoo engine code; they do not add frontend or gameplay features.

## Evidence and instrumentation

- **D:** `tools/pascal-compat/SCROLLTH.PAS` compiles against the preserved reconstructed Pascal units using Borland Turbo Pascal 5.5. The original `TextWindowInit`, title/line drawing, Scroll continuation, and underlying `VideoWriteText` calls run.
- **DP:** `tools/runtime-compat/oop_movement.c::run_scroll_touch_capture_checks` invokes the production classic window and resumes the production Scroll continuation. The same fixture text and logical setup are used.
- **Oracle interventions:** only verification-stage copies of `VIDEO.PAS` and `TXTWIND.PAS` add a deterministic virtual screen/cell-event capture and controlled Escape acknowledgement so the direct probe can finish. The hooks capture outputs and provide controlled setup/exit; they do not replace or alter window, Scroll, or gameplay semantics. The clean source copy remains untouched.
- **Comparator:** `tools/pascal-compat/compare-scroll-touch.js` compares two default/custom-title cases, each with `First line` and `Second line`, the ordered in-window cell events, and final screen contents. The production harness includes the consumed Scroll removal draw.
- **Toolchain:** Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X `2026.10.01`, executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`; Node `v22.19.0`. Proprietary compiler/runtime binaries remain external and are not redistributed. Clean reference unit hashes: `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`, `VIDEO.PAS` `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC`. Probe and comparator hashes and production source hashes are recorded in `latest_verification.json`.

## Result

Focused command:

```powershell
node tools/pascal-compat/compare-scroll-touch.js build/pascal-compat-scroll-window/SCROLLTH.OUT build/pascal-compat-scroll-window/SCROLLCE.OUT build/pascal-compat-scroll-window/SCROLLSC.OUT build/runtime-compatibility/oop_movement.wasm
```

The direct Pascal probe was compiled with `TPC.EXE /B /EBIN /ISRC /USRC SCROLLTH.PAS > SCROLLTH.LOG` and executed as `BIN\SCROLLTH.EXE` in a fresh DOSBox-X session. The comparator exited 0. Both title/line cases matched (2/2); all 9,782 ordered in-window cell events matched across 39,128 event fields; all 8,000 final screen bytes matched, including the Scroll removal draw. No unexplained difference was observed. Outputs were produced in ignored build staging and are identified by hashes in `tools/compatibility/acceptance_inventory.json`; the generated binaries are not retained in the repository.

The focused runner can now be reproduced without starting the full Pascal suite:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ScrollTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

That standalone mode runs the staged direct Pascal probe, rebuilds and runs the production runtime compatibility suite, then invokes the D/DP comparator. It passed with exit code 0 and reproduced the same Pascal output and production-module hashes above. The focused result is supplemental D+DP evidence only; it does not count as an integrated replay fixture or a full clean Pascal-suite run.

## Full-suite status and remaining scope

A separate fresh full Pascal-runner attempt compiled the existing `SHORTRD` probe with TPC but DOSBox-X timed out during its run. `SHORTRD.OUT` was not created and the runner stopped before reaching the new Scroll probe. The attempted run is a timeout, not a pass. The last completed full clean run remains the earlier 2026-11-28 result: 163 direct Pascal sessions, 87/87 configured differentials, F01-F10 at 238 checkpoints / 824,821 state fields / 169 logical cycles, and zero unexplained mismatches; that run predates this Scroll work.

AC002 remains partial. Gameplay-wide draw routes, label jump, append, and the remaining close/restore behaviors still need direct coverage. No E2-10 fixture credit is claimed.
