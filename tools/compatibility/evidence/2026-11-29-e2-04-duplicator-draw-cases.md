# E2-04 Duplicator draw cases

Date: 2026-11-29  
Result: **passed for all six tested `P1` values; E2-04 remains partial**

## Direct Pascal and production comparison

The focused `DRAWPRB.PAS` probe invokes `ElementDefs[E_DUPLICATOR].DrawProc` with a valid Duplicator stat for each explicit `case P1` arm and representative default value:

| `P1` | Expected CP437 character byte | Pascal output |
|---:|---:|---|
| 0 | 250 | `duplicator 0 250` |
| 1 | 250 | `duplicator 1 250` |
| 2 | 249 | `duplicator 2 249` |
| 3 | 248 | `duplicator 3 248` |
| 4 | 111 | `duplicator 4 111` |
| 5 | 79 | `duplicator 5 79` |

Turbo Pascal's default branch and LibZoo's default switch case both produce glyph 250 for `P1=0`; no mismatch was found. Fresh compiled Pascal output and the actual shared `zoo_element_defs[ZOO_E_DUPLICATOR].draw_func` capture match all six routes and 12 `P1`/character values. The full existing `DRAWPRB.OUT` differential also passed. The focused command rebuilt/reran the runtime compatibility suite; both checks exited 0.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The direct output is 1,861 bytes with SHA-256 `C66699F31F591A2EA0CF6BB6C99D26E73E206D443693032BB86648BCB862D475`. The production capture module is 211,251 bytes with SHA-256 `E77DEAB0BA69AFEDB58BF8D46A084BD28EEF0CEEBE30707721BB9A83E27BD4AA`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one fresh compiled-Pascal session, one direct Pascal/production draw comparison, and a passing production runtime suite. It does not claim integrated replay fixture credit, completion of E2-04-AC001, or closure of E2-04. No engine gameplay code changed.

The original callback is `ElementDuplicatorDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:920`; the shared production callback is `zoo_e_duplicator_draw` in `third_party/libzoo/src/libzoo/zoo_elements.c:962`. The test harness, comparator, and production capture are local commit `a736e96f7a6384e6e422363403c675f14566707d` (tree `5d2eb60a0e13de8913bf1a73b3e3e3f853921692`) and were published to `kerryhigh/zzt-port` as mirror commit [`5dc4960f7b75289e44e4031e4c08a26897cfab78`](https://github.com/kerryhigh/zzt-port/commit/5dc4960f7b75289e44e4031e4c08a26897cfab78), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
