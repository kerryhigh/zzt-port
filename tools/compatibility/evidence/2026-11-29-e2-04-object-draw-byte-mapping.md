# E2-04 Object draw byte mapping

Date: 2026-11-29  
Result: **passed for all seven tested `P1` inputs; E2-04 remains partial**

## Direct Pascal and production comparison

The focused `DRAWPRB.PAS` probe invokes `ElementDefs[E_OBJECT].DrawProc` with an Object stat for ordinary, high CP437, and byte-boundary `P1` values. The `ch` output is a Pascal `byte`.

| `P1` integer | Captured character byte | Pascal output |
|---:|---:|---|
| 0 | 0 | `object 0 0` |
| 1 | 1 | `object 1 1` |
| 65 | 65 | `object 65 65` |
| 130 | 130 | `object 130 130` |
| 255 | 255 | `object 255 255` |
| 256 | 0 | `object 256 0` |
| -1 | 255 | `object -1 255` |

Fresh compiled Pascal output and the actual shared `zoo_element_defs[ZOO_E_OBJECT].draw_func` capture match all seven cases and 14 `P1`/character fields. The `256` and `-1` observations verify low-byte conversion at the `byte` output in this compiled setup. The focused runtime compatibility suite and the complete deterministic `DRAWPRB.OUT` comparator both exited 0.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
node tools/pascal-compat/compare-element-draw.js build/pascal-compat-element-draw/DRAWPRB.OUT build/runtime-compatibility/oop_movement.wasm
```

The direct Pascal output is 1,960 bytes with SHA-256 `912BD5D42CC11E1F64AC51AC87B9766DE38DFCDE663DE670263143B57921CEED`. The production capture module is 211,692 bytes with SHA-256 `CD740E907A08A749FE1C88DCA8CA6266967152D1DD570DE31DEC70180DA69FC1`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one compiled-Pascal probe session, one direct Pascal/production draw comparison, and a passing production runtime suite. It does not claim integrated replay fixture credit, completion of E2-04-AC001, or closure of E2-04. No engine gameplay code changed.

The original callback is `ElementObjectDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:949`; the shared production callback is `zoo_e_object_draw` at `third_party/libzoo/src/libzoo/zoo_elements.c:1003`. The probe, comparator, and production capture are local commit `ca0358929577ea0c215ad9de9b86baccb84b4881` (tree `f3444ea80a0f775ab4d54e1cd4b09164311a20e2`) and were published to `kerryhigh/zzt-port` as mirror commit [`3291bc37c2fdf70febe8a992d9a851f5b200fa68`](https://github.com/kerryhigh/zzt-port/commit/3291bc37c2fdf70febe8a992d9a851f5b200fa68), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
