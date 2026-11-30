# E2-04 Spinning Gun and Blink Wall draws

Date: 2026-11-29  
Result: **passed for all 16 Spinning Gun ticks and the Blink Wall glyph; E2-04 remains partial**

## Direct Pascal and production comparison

The `DRAWPRB.PAS` extension directly invokes both original callbacks. Spinning Gun was tested at `CurrentTick` 0 through 15, covering all eight `CurrentTick mod 8` arms twice. Blink Wall was invoked once with a valid board setup.

| Current tick | Spinning Gun character byte |
|---:|---:|
| 0, 1, 8, 9 | 24 |
| 2, 3, 10, 11 | 26 |
| 4, 5, 12, 13 | 25 |
| 6, 7, 14, 15 | 27 |

Blink Wall returns character byte **206**. The direct Pascal output and actual shared production callbacks match all 17 combined cases and 33 tick/character fields. Thus the frozen `ElementSpinningGunDraw` case arms and its fixed animation cycle agree, while `ElementBlinkWallDraw` returns its fixed glyph. The focused runtime suite and complete draw comparator both exited 0.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The direct Pascal output is 2,554 bytes with SHA-256 `86139C2CB2B7385DD9A38EF01BDEEA8C4B6CEDB831C39C553AB0CF64CA77DABE`. The production capture module is 213,238 bytes with SHA-256 `A9EA130B0FAE3B826EFE38C68D015EC8C50409374C0B29825635B2762F208735`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one compiled-Pascal probe session, one direct Pascal/production comparison, and a passing production runtime suite. It does not claim integrated replay fixture credit, completion of E2-04-AC001, or closure of E2-04. No engine gameplay code changed.

The original routines are `ElementSpinningGunDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:389` and `ElementBlinkWallDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:797`. The production callbacks are `zoo_e_spinning_gun_draw` at `third_party/libzoo/src/libzoo/zoo_elements.c:433` and `zoo_e_blink_wall_draw` at line 837. The probe, comparator, and production capture are local commit `1a202cee288429799b0e2ce9789b6041d19ba8f9` (tree `f277510ff37f88f79497fb25fe84f47eab08a076`) and were published to `kerryhigh/zzt-port` as mirror commit [`0546ccc6e3f2c719aad9cd40aa10d1b1dc20cec5`](https://github.com/kerryhigh/zzt-port/commit/0546ccc6e3f2c719aad9cd40aa10d1b1dc20cec5), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
