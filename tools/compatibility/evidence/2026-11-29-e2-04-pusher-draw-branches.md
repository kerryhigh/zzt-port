# E2-04 Pusher draw direction branches

Date: 2026-11-29  
Result: **passed for all four tested Pusher direction branches; E2-04 remains partial**

## Direct Pascal and production comparison

The focused `DRAWPRB.PAS` probe now invokes `ElementDefs[E_PUSHER].DrawProc` with a valid Pusher stat for each source-defined direction branch:

| Step | Expected CP437 character byte | Pascal output |
|---|---:|---|
| East `(1,0)` | 16 | `pusher 0 16` |
| West `(-1,0)` | 17 | `pusher 1 17` |
| North `(0,-1)` | 30 | `pusher 2 30` |
| South `(0,1)` | 31 | `pusher 3 31` |

Fresh compiled Turbo Pascal output and the actual shared `zoo_element_defs[ZOO_E_PUSHER].draw_func` capture match all four rows and eight direction/character values. The full existing `DRAWPRB.OUT` differential also passed. The focused command rebuilt/reran the runtime compatibility suite; both the direct comparison and runtime suite exited 0.

## Frozen branch-site mapping

The existing four direction routes also cover all three frozen conditional sites in `ElementPusherDraw`. `D+DP` is the existing direct compiled-Pascal/production evidence; `S` maps the controlled step vector to each source predicate. The source callback does not expose its local branch decisions.

| Frozen inventory ID | Source condition | True route(s) | False route(s) |
| --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-1127` | `StepX = 1` | East | West, North, South |
| `E2-04-BR-ELEMENTS-1129` | `StepX = -1` in the `else if` | West | North, South |
| `E2-04-BR-ELEMENTS-1131` | `StepY = -1` in the final `else if` | North | South |

East short-circuits the `StepX = -1` test; East and West both bypass the `StepY = -1` test. The direct fixtures use a valid Pusher stat at the draw coordinates. Reuse of this D/DP output adds no Pascal session or differential invocation. The current production `zoo_e_pusher_draw` function body was compared with the tested local revision and is unchanged.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The direct output is 1,754 bytes with SHA-256 `92674C18BC7CD2775FBAEAE14A613B1C09747DA0D0B9F9FB83ACF733C22CF415`. The production capture module is 210,806 bytes with SHA-256 `603050807F7A6C69BAD3D9878E7366472379B7F0FB791AD4C3DA9AFFB1182232`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one fresh compiled-Pascal session, one direct comparison of the Pascal draw matrix with the production callback, and a passing production runtime suite. It does not claim integrated replay fixture credit, completion of E2-04-AC001, or closure of E2-04. No engine gameplay code changed.

The original callback is `ElementPusherDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:1124`; the shared production callback is `zoo_e_pusher_draw` in `third_party/libzoo/src/libzoo/zoo_elements.c:1239`. Both source files were unchanged for this probe. The Pascal source hash is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; the LibZoo source hash is `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`.

The test harness, comparator, and focused verifier are local commit `26550f27cdfa1e5cf28f0bae69e741724584e207` (tree `453553e5dd28b79ec19024bdd4538d6e320230f5`) and were published to `kerryhigh/zzt-port` as mirror commit [`46740605004df663f3467a74ad7ea8eb90844eb1`](https://github.com/kerryhigh/zzt-port/commit/46740605004df663f3467a74ad7ea8eb90844eb1), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
