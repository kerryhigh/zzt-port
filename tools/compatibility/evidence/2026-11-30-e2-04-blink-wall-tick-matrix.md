# E2-04: Blink Wall tick matrix

**Result:** direct compiled-Pascal and production comparison passed. This focused run adds evidence to the frozen source inventory; it does not close an Engine 2.0 acceptance case or release blocker.

## Verification

- Reference routine: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementBlinkWallTick` at line 802, source SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production callback: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_blink_wall_tick`.
- Production implementation SHA-256: `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`.
- Direct Pascal fixture: `tools/pascal-compat/BLINKPRB.PAS`; comparator: `tools/pascal-compat/compare-blink-wall-tick.js`; production fixture: `tools/runtime-compat/oop_movement.c::run_blink_wall_tick_capture_checks`.
- The probe compiles and calls the reconstructed Pascal callback directly. Its only output intervention is `QuietWrite`, a no-op video writer; the controlled board, player, wall, phase, and tick setup is identical in the Pascal probe and the production capture. The gameplay source is not patched.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BlinkWallTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` exited 0. It freshly compiled and ran the Pascal probe with Borland Turbo Pascal 5.5 under DOSBox-X and ran the production runtime suite.
- Direct Pascal-to-production comparison: **15/15 scenarios and 600/600 captured fields matched**; comparator exit code 0. Runtime compatibility suite exit code 0.
- D evidence: one fresh Turbo Pascal probe session. DP evidence: one direct differential comparison. P runtime-suite results are recorded separately and are not counted as additional DP cases.

## Captured cases and state

Cases cover the P3 countdown and P1-derived phase, horizontal and vertical ray growth/clearing, a wrong-color ray, solid and destructible Gem targets, both horizontal player-push outcomes, both vertical player-push outcomes, trapped-player damage, and the original vertical fallback that checks left but moves right.

Each case compares 40 values: player position and health; stat count and current stat tick; message timer and bytes; player under-tile; Blink Wall position and P1/P2/P3; five ray cells with colors; four cells adjacent to the first target; and the player’s final tile. The field names and earliest differing case/field are maintained in the comparator.

The compiled Pascal output is `build/pascal-compat-blink-wall-tick/BLINKPRB.OUT`, **1,580 bytes**, SHA-256 `9bf9b8367841b4101c370cc50782d6046f2fa70eb2035ebfff6d430d01cf2251`. The production capture is `build/runtime-compatibility/oop_movement.wasm`, **214,776 bytes**, SHA-256 `8c0fcc9e1b8193ac703f33de9c359048f8da71008b265881cc506b55cbce67ec`.

Tool identifiers: Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X executable file version `2022.09.0`, SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`; Node `v22.19.0`; Python `3.13.7`. The proprietary Pascal compiler/runtime files remain external and are not redistributed.

## Frozen inventory mapping

The direct matrix maps the existing `ElementBlinkWallTick` routine, callback, and 16 enumerated branch-site rows, with no acceptance IDs added or changed. Cases 1–2 verify initialization/countdown; 3–7 and 14–15 exercise ray phase, orientation, clearing, first-target, destructible, and repeat paths; 8–10 cover horizontal player handling; 11–13 cover vertical handling including the preserved fallback quirk and damage loop. Exact row-level fixture and output mappings are in `tools/compatibility/acceptance_inventory.json`.

## Limits

This matrix compares callback state and tile outcomes; it does not capture the sound queue bytes emitted by `DamageStat`, exercise malformed/out-of-board Blink Wall coordinates, or add an integrated replay fixture. Sound behavior remains covered by its existing Engine 2.0 evidence. No integrated fixture, clean-suite credit, acceptance-case closure, or blocker closure is claimed. E2-04 remains open pending its other engine callbacks, interactions, and release-gate requirements.

Implementation checkpoint: local `31db95c7d783bf0e80d0e6c7286c5dd5713fc7c6`, tree `6013b2e8f0948a3b6dedd270180017f0fab233db`. The pinned runner checkpoint used for the final focused pass is local `d1f37f58a9b5a61977b2b913a3337c3dbf3af726`, tree `82a25bc99d1e356ea4aad43adb9e93d9fc99023e`; published checkpoint: [`f853710496fc277663f098443a9b4ba2cc2e4f2b`](https://github.com/kerryhigh/zzt-port/commit/f853710496fc277663f098443a9b4ba2cc2e4f2b), same tree.
