# E2-04 PlayerTick movement sound gates

**Status:** The three remaining `ElementPlayerTick` sound-gated movement branch rows now have direct compiled-Pascal and production differential evidence (D+DP). E2-04 remains partial. This adds no acceptance IDs, integrated replay credit, or blocker closure.

## Oracle capture and intervention

The direct probe `PLAYERMS.PAS` calls the reconstructed Pascal `ElementPlayerTick` with controlled `WorldCreate` state. The source oracle remains untouched: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` has SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.

In the isolated staging copy only, `verify.ps1` adds an opt-in recorder at the PC-speaker output boundary. The one `Sound(110)` and two movement `NoSound` call sites are redirected to recorder wrappers. With the hook disabled, the wrappers call the original CRT routines; the probe enables capture to record and suppress only those hardware output requests. The PlayerTick branch conditions, ordering, movement and touch routines, and all other gameplay statements are unchanged. The existing no-op `VideoWriteText` sink and controlled board setup are also used.

Production calls the shared `zoo_e_player_tick` callback and attaches a test `zoo_sound_driver` that captures its output requests. It verifies the adapter arguments (`freq=110, len=1, clear=false` for play; `freqs=NULL, len=0, clear=false` for stop), then compares the normalized play/stop event sequence and captured game state with Pascal. This checks engine sound requests, not physical speaker waveform or hardware timing.

## Cases and result

| Route | Pascal request sequence | Movement result |
|---|---|---|
| `idle-walkable` | `Sound(110)`, then `NoSound` | Player moves onto Empty. |
| `idle-blocked` | `Sound(110)`, then `NoSound` | Player stays before Solid. |
| `already-playing` | No sound request | Player moves onto Empty while the existing sound remains active. |

The focused Turbo Pascal 5.5/DOSBox-X D/DP comparison passed: **3/3 routes and 66/66 numeric fields matched**. The runtime compatibility suite exited 0. The focused command was run twice while finalizing the staging scope; this report counts one unique probe and one differential, not duplicate coverage. The new probe and pinned output are part of the default Pascal clean manifest, but the full clean manifest has not yet been rerun.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -PlayerMoveSoundOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Source and toolchain

- Tested local source commit `37076e0af8ba1fd70e9a81dd20ced65996f740b4`, tree `cf4014034914d12fc8cab7a68ca6d56f8547f0f8`.
- Published mirror commit [`dde6fca`](https://github.com/kerryhigh/zzt-port/commit/dde6fcaa1269ef296fc3ae45a61490d1901e33ce), tree `cf4014034914d12fc8cab7a68ca6d56f8547f0f8`; verified through the connected GitHub integration.
- Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X file version `2022.09.0`; Node `v22.19.0`; Python `3.13.7`; Android NDK `27.2.12479018`, Clang `18.0.3`.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `PLAYERMS.OUT` | 354 | `9D7660C7BFCD7C624059652B84D43600FBA4ABA112D9D695BCEC33CC5F9CC426` |
| `oop_movement.wasm` production capture | 206,716 | `4556D6436032B82F789A76771DAB234375F975B7D25161F4A93D52289D92ACB4` |
| `PLAYERMS.PAS` | 2,665 | `17B1ED7694D8C70EB87B8C8D79610F7F67D5912BE0D8FA741778929D5F65BB58` |
| `compare-player-movement-sound.js` | 2,323 | `3FBF4C8861F8B1E42B18C0BC92AC3157925E7DBEB334FC8E497A5F8177B92F1D` |
| `oop_movement.c` test harness | 349,268 | `1CAEFBDD521590397B85D6A36805042044DF2B9B47DC568BDB8AC04631E3C630` |

The result classifies the source branch sites `ELEMENTS.PAS:1394`, `:1397`, and `:1401` as D+DP. It does not verify hardware sound output, close E2-04, or establish compatibility with the shipped `ZZT.EXE`.
