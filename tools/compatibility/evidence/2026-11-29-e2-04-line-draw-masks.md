# E2-04 Line draw masks

Date: 2026-11-29  
Result: **passed for all 16 neighbor masks; E2-04 remains partial**

## Direct Pascal and production comparison

The expanded `DRAWPRB.PAS` probe calls `ElementDefs[E_LINE].DrawProc` for every four-neighbor mask. Bit order follows the source loop: north, south, west, east. For set bits, even direction indexes use `E_LINE` and odd indexes use `E_BOARD_EDGE`; unset bits use `E_EMPTY`. This covers both alternatives in the Pascal `case` arm and its default for every direction.

| Neighbor mask | Character byte |
|---:|---:|
| 0 | 249 |
| 1 | 208 |
| 2 | 210 |
| 3 | 186 |
| 4 | 181 |
| 5 | 188 |
| 6 | 187 |
| 7 | 185 |
| 8 | 198 |
| 9 | 200 |
| 10 | 201 |
| 11 | 204 |
| 12 | 205 |
| 13 | 202 |
| 14 | 203 |
| 15 | 206 |

Fresh compiled Pascal output and the actual shared `zoo_element_defs[ZOO_E_LINE].draw_func` match all 16 cases and 32 mask/character fields. The Pascal routine starts its one-based string index at 1; the production routine uses a zero-based bit mask. Both select the same CP437 bytes for all masks. The focused runtime compatibility suite and complete deterministic `DRAWPRB.OUT` comparator both exited 0.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The direct Pascal output is 2,158 bytes with SHA-256 `0477AA970F433FC4CA2B9BE33E24F15AC38A16441E394FA657B97AAB41A5CD9D`. The production capture module is 212,202 bytes with SHA-256 `0C4E4212B478D6BB17758B7BE0072CA5CF6D07760C50041C53A3CDEF7AFAD529`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one compiled-Pascal probe session, one direct Pascal/production draw comparison, and a passing production runtime suite. It does not claim integrated replay fixture credit, completion of E2-04-AC001, or closure of E2-04. No engine gameplay code changed.

The original routine is `ElementLineDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:398`; its loop and neighbor classification are at lines 404-405. The shared production callback is `zoo_e_line_draw` at `third_party/libzoo/src/libzoo/zoo_elements.c:442`. The probe, comparator, and production capture are local commit `2a06529a13bd05726f1245adabe193ec7703803d` (tree `01ef08636ee71494b9facbfb73a4d1f8a0ef7f5f`) and were published to `kerryhigh/zzt-port` as mirror commit [`d90001c7729b06c76ab61777732fb40575100c54`](https://github.com/kerryhigh/zzt-port/commit/d90001c7729b06c76ab61777732fb40575100c54), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
