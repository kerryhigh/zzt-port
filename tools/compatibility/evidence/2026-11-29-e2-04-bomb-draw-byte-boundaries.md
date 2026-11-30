# E2-04 Bomb draw byte boundaries

Date: 2026-11-29  
Result: **passed for nine selected raw `P1` inputs; E2-04 remains partial**

## Direct Pascal and production comparison

The focused probe assigns each raw integer to the original `TStat.P1` field, whose reconstructed Pascal declaration is `byte`, then calls `ElementDefs[E_BOMB].DrawProc`. It records the raw input, the value stored in the byte field, and the output character byte.

| Raw probe input | Stored `P1` byte | Character byte |
|---:|---:|---:|
| -1 | 255 | 47 |
| 0 | 0 | 11 |
| 1 | 1 | 11 |
| 2 | 2 | 50 |
| 8 | 8 | 56 |
| 207 | 207 | 255 |
| 208 | 208 | 0 |
| 255 | 255 | 47 |
| 256 | 0 | 11 |

These cases cross both sides of the `P1 <= 1` branch and verify byte wrap in `48 + P1`. Fresh compiled Pascal and the production `zoo_element_defs[ZOO_E_BOMB].draw_func` match all nine cases and 27 raw-input/stored-byte/character fields. A first comparator draft mistakenly evaluated the branch against the raw signed probe integer. The direct output and source declaration showed that Pascal first stores `P1` as a byte; the harness now records and compares that stored value. The focused runtime suite and full draw comparator then both exited 0. No Pascal-to-production mismatch remains in these cases.

This probe uses a valid Bomb stat. It does not evaluate calls made without a matching stat or claim the entire Bomb draw context is covered.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ElementDrawOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The direct Pascal output is 2,292 bytes with SHA-256 `3F566DDBF5BBA7E0B814B403295BF46A8B9D4BC50D45F19E7E048173A703A5A0`. The production capture module is 212,697 bytes with SHA-256 `7980B5917AE62361722EBEC6E93CB219309AEE60DA829A1E62F8DE262115D542`.

## Evidence boundary and provenance

This is **D+DP+P** evidence: one compiled-Pascal probe session, one direct Pascal/production draw comparison, and a passing production runtime suite. It does not claim integrated replay fixture credit, completion of E2-04-AC001, or closure of E2-04. No engine gameplay code changed.

The original callback is `ElementBombDraw` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:546`; its `P1 <= 1` branch is at line 549. The shared production callback is `zoo_e_bomb_draw` at `third_party/libzoo/src/libzoo/zoo_elements.c:571`. The probe, comparator, and production capture are local commit `1902cb2c8f2f402e59b68e7064aa597d7ce302f6` (tree `d7a06c911bf0ebe67a27277b4210a41106630915`) and were published to `kerryhigh/zzt-port` as mirror commit [`3f0625d204e5308f08b62d7488e194925d73faca`](https://github.com/kerryhigh/zzt-port/commit/3f0625d204e5308f08b62d7488e194925d73faca), with the exact same tree.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.
