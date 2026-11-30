# E2-04 Conveyor draw cycle matrix

Date: 2026-11-29  
Result: **passed after a shared-engine compatibility fix: 48/48 callback cases and 96/96 fields**

## Direct Pascal and production comparison

The fresh `DRAWPRB.PAS` probe invokes both original Conveyor draw callbacks for every `CurrentTick` from 0 through 23. The range spans the complete combined 12-tick phase cycle and repeats it twice. Source-defined cycle lengths are 3 for Clockwise and 2 for Counterclockwise.

The first direct production comparison exposed a real discrepancy. All 24 Clockwise ticks matched. Counterclockwise differed on 18 of 24 ticks: 2, 4-19, and 21. The first difference was tick 2, where compiled Pascal returned character byte 196 and production returned 92. Inspection confirmed `zoo_e_conveyor_ccw_draw` divided `CurrentTick` by the Clockwise cycle (3) instead of the source-defined Counterclockwise cycle (2).

The shared callback now divides by `zoo_element_defs[ZOO_E_CONVEYOR_CCW].cycle`. After the fix, the actual shared production callbacks match all 48 compiled-Pascal tick cases and all 96 tick/character fields. The focused runtime suite and complete deterministic draw comparator both exited 0.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The direct Pascal output is 3,494 bytes with SHA-256 `F0FDBA2171CD680DAEE04E4C60A89F9A384BE45E39A3CF2E62886A55A1F17848`. The production capture module is 213,849 bytes with SHA-256 `7F6E3A25CCBFEFA0A9905BEAC3F8E5F47F03A21964413A42D3412331652F2179`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one fresh compiled-Pascal probe session, one direct Pascal/production differential, and a passing shared runtime suite. The source discrepancy is resolved in production. E2-04 remains partial: this does not complete E2-04-AC001, claim integrated replay fixture credit, or close the blocker.

The original callbacks are `ElementConveyorCWDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:512` and `ElementConveyorCCWDraw` at line 529; their four-way phase branches are at lines 514 and 531. The shared callbacks are `zoo_e_conveyor_cw_draw` at `third_party/libzoo/src/libzoo/zoo_elements.c:541` and `zoo_e_conveyor_ccw_draw` at line 556. The root commit is `df8731f7bbcca11b65b0cc6c03b9e0add794f75c` (tree `9f4d5ed1a12927f2ebc5c0a5da3baffddd2f115c`), published to `kerryhigh/zzt-port` as mirror commit [`9ecee3c1c2d9af3f52de6f3b44fd7bdcf014869a`](https://github.com/kerryhigh/zzt-port/commit/9ecee3c1c2d9af3f52de6f3b44fd7bdcf014869a), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
