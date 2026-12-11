# Supplemental E2-10-F03: repeated Ammo pickup with a live message timer

## Result

**Passed on 2026-12-11.** The existing F03 integrated replay now runs seven cycles and verifies a second Ammo pickup while the first pickup's `E_MESSAGE_TIMER` remains live. This is a follow-up to the fixed F03 scenario, not a new fixture or acceptance case. E2-10 remains 10/10 fixtures; no blocker or clean-suite credit is added.

At cycle C6 the player is at `(10,5)` with 5 Ammo. At C7 the player is at `(11,5)` with 10 Ammo. In both checkpoints the timer remains at `(0,0)`, its tile is `E_MESSAGE_TIMER`, and timer stat 1 has positive P2. The assertion uses Pascal's `Board.StatCount` convention: it stores the highest live stat index, so stat 1 means the value is 1.

## Comparison results

| Comparison | Result |
|---|---:|
| Named checkpoints | 13: L0, S0, T1, C1–C7, T2, T3, F0 |
| State fields | 44,591 / 44,591 matched |
| Per-checkpoint fields | 3,419; 3,419; 3,458; 3,458; 3,427; 3,427; 3,427; 3,433; 3,433; 3,433; 3,419; 3,419; 3,419 |
| Logical sound events | 8 events / 212 fields matched |
| Ordered playfield writes | 703 events / 2,812 fields matched |
| Fresh-world `.SAV` | 561 stable bytes matched; 326 undefined/pointer positions classified; 0 stable-byte differences |
| Loaded-file round-trip `.SAV` | 879 preserved bytes matched; 8 process-pointer positions classified; 0 differences |
| Pascal / production load result | `WorldLoad=true` / `zoo_world_load=0` |
| Runtime compatibility suite | exit code 0 |
| Unexplained mismatches | 0 |

The complete focused Pascal runner exited 0. Its first comparator invocation had a test assertion off by one: the test treated `Board.StatCount` as a number of stats rather than the highest live index. Pascal and production state fields had already matched. Correcting that assertion to require stat index 1 made the rerun pass; no engine behavior or expected oracle output was changed.

## Setup and interventions

- `COMBATIN.PAS` initializes the existing combat/key/door/pickup board, adds a second Ammo tile at `(11,5)`, and drives `RFRRRRRR` through the original reconstructed Pascal `GamePlayLoop` for seven zero-speed cycles. The normalized input tape is injected only into the staged `INPUT.PAS` used for this probe.
- The production harness runs the same input and state through shared LibZoo `zoo_tick`; it is not a behavioral model.
- `RandSeed=0`, `World.Info.unk1=0`, and the deterministic sound/logical-clock probe setup are unchanged. Video writes and sound events are captured at the engine boundary.
- The comparator checks every cycle snapshot, ordered cell-write and sound-event streams, and generated/load-round-trip `.SAV` bytes. Undefined Pascal padding and process-specific pointers remain classified according to the existing nondeterminism contract.
- The oracle remains the untouched reconstructed Pascal source. `GAME.PAS` SHA-256 is `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `ELEMENTS.PAS` SHA-256 is `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`. Full reference hashes remain in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -IntegratedF03Only -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9. The current direct Pascal output was captured once in a separate run session after compilation; fresh-session repeatability was not rerun or claimed.

The local code checkpoint is `98b7f54dcc2c2de9f2d812c3987c57273604844c` (tree `a13b587035afe605f21809ae1ee3dac66cfcbcb1`, parent `65b763a71583cb8b6cbcc1baf2a9e77d1584626f`). It is published through the connected GitHub integration as [`856a2cc5ec7b81ac54261741977c2961730d8b09`](https://github.com/kerryhigh/zzt-port/commit/856a2cc5ec7b81ac54261741977c2961730d8b09), tree `a13b587035afe605f21809ae1ee3dac66cfcbcb1`, parent `da84ae2aef4ff34d0f40bcb7004adb6703e24a8c`. The local and remote parent trees both equal `9102dbf2879a8fd5b32806c47e20a63cf5a1c5dd`.

## Captured output hashes

| Output | Bytes | SHA-256 |
|---|---:|---|
| `INTEGPR.OUT` | 93,981 | `769264717b0c634ae5296b9636df63bdb89530726a4db848a2b68b44f89dfced` |
| `INTEGSND.OUT` | 533 | `b35b23e51951481036931c70250a459bd345d983e50c6399883e7c425a5e1abd` |
| `INTEGCEL.OUT` | 9,356 | `2c4342f28ce2be410da7c1e3968dc33b8a99c723dada2764fe0e52da7544da0e` |
| `INTEGSAV.SAV` and `INTEG2SV.SAV` | 887 each | `0f21fee85059050232d1876faab92fb398dc637d6c39f738cc49030f62ba3c26` |
| `INTEGLOD.OUT` | 3 | `f1b2f662800122bed0ff255693df89c4487fbdcf453d3524a42d4ec20c3d9c04` |

This focused verification does not replace the eventual fresh-staging E2-11 clean suite. Android and Windows UI/device builds were not run for this test-only checkpoint.
