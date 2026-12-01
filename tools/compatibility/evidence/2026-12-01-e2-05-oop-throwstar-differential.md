# E2-05 `#THROWSTAR` direct differential

This focused probe closes the remaining direct compiled-Pascal/production
comparison gap for the frozen OOP token `THROWSTAR`. It does not close E2-05,
an acceptance case, or an integrated replay fixture.

## Compared behavior

Turbo Pascal 5.5 ran the reconstructed `OopExecute` with `#THROWSTAR FLOW`
followed by `#CYCLE 9`. The probe compared three deterministic target tiles:

| Target before command | Pascal and production result |
| --- | --- |
| Empty, color `0x2A` | Star stat at `(9,11)`, source `1`, vector `(-1,1)`, lifetime `100`; under-tile Empty/color preserved. |
| Water, color `0x17` | Star stat at `(9,11)` with Water/color `0x17` retained under it. |
| Solid, color `0x0F` | No Star stat; Solid tile is unchanged. |

All three cases keep the object Cycle at `3` and the script cursor at `16`, so
the following `#CYCLE 9` is not executed in the same instruction run. The
Star draw callback increments its color during the actual `BoardShoot` draw;
the captured final Star tile color is `9` for both successful cases. No sound
bytes are queued.

## Evidence

- Evidence class: `D+DP+S+P`.
- Direct compiled Pascal: 1 Turbo Pascal 5.5 compile/run session; output is
  pinned at [`2026-12-01-e2-05-oop-throwstar.out`](2026-12-01-e2-05-oop-throwstar.out).
- Differential: 3/3 target cases and 63/63 compared state fields match; zero
  differences.
- Production path: `zoo_oop_execute` dispatches the command into the real
  `zoo_board_shoot` and `zoo_stat_add` implementations. The small harness
  supplies the deterministic Star draw callback with the same color increment
  and wrap behavior as `zoo_e_star_draw`; Star draw compatibility is separately
  covered by E2-04 evidence.
- Runtime suite: `powershell -NoProfile -ExecutionPolicy Bypass -File
  tools/runtime-compat/verify.ps1`; exit code 0. This focused run is not the
  E2-11 clean suite and receives no E2-10 fixture credit.
- Focused command:
  `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopThrowstarOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<DOSBox-X 2026.10.01 executable>'`; exit code 0.
- Differential command:
  `node tools/pascal-compat/compare-oop-throwstar.js tools/compatibility/evidence/2026-12-01-e2-05-oop-throwstar.out build/runtime-compatibility/board_shoot.wasm`; exit code 0.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256
  `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`);
  DOSBox-X 2026.10.01 (SHA-256
  `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`);
  Node.js v22.19.0; Python 3.13.7; Android NDK Clang 18.0.3.
- Oracle output: 165 bytes, SHA-256
  `b9b2d2307f59a037a52a3b8b304ae4b686b68568ef7f03219e22978afba9b3e0`.
- Production WASM: `build/runtime-compatibility/board_shoot.wasm`, 32,272
  bytes, SHA-256
  `29b3dada27b5769f9a4fafefd32f387000272aa137f39c789f09dea67c7c6633`.
- Source hashes: reconstructed `OOP.PAS`
  `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`;
  `OOPTHRW.PAS`
  `6dcef564059819d0a145cec8d9707752ec4e30fa3fceb5a02527766a8b0f5396`;
  comparator `269c010bf96d16f3dc0c64be3be832cf4872f92c8821ff5b52d46ab412bc942d`;
  harness `board_shoot.c`
  `da01512dcdeb0c16563f90f814d76a0a00a392ec87c21573a2f848fc59f66240`;
  production `zoo_oop.c`
  `5e07c22a48227ad17c743112667bf3767b5cf8caf04c06ff382836eb64e507b1`;
  production `zoo_game.c`
  `17757078359757b6de4335da04758d66bd36760e5f4f52e1d82df33cc91275a6`.

The Pascal staging copy only adds a quiet display writer and deterministic
setup/output around the original routines. The reference gameplay source was
not modified. Earlier failed attempts were harness-only failures (missing
string comparison support, then an uninitialized Pascal element table); those
attempts produced no passing evidence and are superseded by the successful
run recorded here.

E2-05 remains open for the wider parser and command interaction requirements,
and E2-10 integrated gameplay remains a separate release blocker.
