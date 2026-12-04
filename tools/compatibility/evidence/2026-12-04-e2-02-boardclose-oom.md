# E2-02-AC006 — BoardClose allocation failure during WorldSave

**Status: complete for the frozen acceptance case. E2-02 remains open.** The evidence-backed inventory correction adds one case, bringing the frozen total to 55. This case adds no integrated replay or clean-suite credit.

## Original Pascal behavior

`GAME.PAS` is unchanged from the preserved reconstructed source (SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`). `WorldSave` enters `BoardClose` before opening or rewriting the destination file (`GAME.PAS:763,772`). `BoardClose` serializes to `IoTmpBuf`, frees the previous board buffer, assigns the new board length, then calls `GetMem` (`GAME.PAS:210-213`). Turbo Pascal reports runtime error 203 and halts if that allocation fails.

`EDAPPOOM.PAS` is an explicit direct-probe program; it does not alter the gameplay units. It uses `{$M 16384,1,20400}`, calls the unchanged `WorldCreate` and `EditorLoop`, records heap availability, and reserves all but 256 available bytes before it calls the real `WorldSave`. Its source SHA-256 is `b71e3c2c17205440269346412d5ae3be1f1cc929793d7a6626aa811efaee91e3b`. `EDITOR.PAS` remains unchanged (SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`).

Two separately compiled Turbo Pascal 5.5 programs ran in fresh DOSBox-X sessions using the checked-in [verify-editor-append-oom.ps1](../../pascal-compat/verify-editor-append-oom.ps1) runner. Both produced `OOMPRE.OUT` with `BEFORE 417` and `BEFORE SAVE 256`, completed the same 67-byte editor-append capture (`EDAPPEND.OUT`, SHA-256 `18ffb7c9fc73bc827f9249580d38f4437d07d68b0033f16e459346341aa081db`), and then stopped at runtime error 203 during `WorldSave`. The error's segment:offset is deliberately not compared. The existing destination file remained byte-identical in both sessions (1,154 bytes; SHA-256 `7583aed4b8e35c33f8b9ad84525d8be7f3267366d51c6b4ed33e5c021fc1028f`).

## Production-only allocation injection

The shared regression in [board_close_oom.c](../../runtime-compat/board_close_oom.c) calls the actual `zoo_world_save` and `zoo_board_close` implementation. It supplies an existing board descriptor, fails the next allocation, and directs save output into a seeded memory handle. The runtime smoke requires:

- `zoo_world_save` returns `ZOO_ERROR_NOMEM` (`-1`) from the actual board serialization allocation.
- The existing descriptor is freed and cleared; the prior board length remains 123.
- The failed allocation requested 4,797 bytes, and the active board remains board 1.
- The memory handle position stays at zero and its seeded bytes remain unchanged.

The focused production suite passed twice with this regression. This is **P** evidence, not a Pascal differential.

## Compatibility finding and acceptance result

At the failed BoardClose allocation, production now records terminal_error=ZOO_ERROR_NOMEM in the shared game state. The zoo_state_terminal_error accessor exposes that state. Stateful entry points refuse to continue using that state: repeated saves and world-play requests return the terminal error; zoo_tick stops before advancing the cycle or game state; and zoo_game_start refuses to restart the session. World close remains available for cleanup. A fresh game state can be created only through state initialization.

The checked-in production regression fails the real serialization allocation requested by zoo_world_save, which is 4,797 bytes. It confirms the old descriptor is cleared, its prior length remains 123, no bytes are written, and the terminal latch blocks subsequent save and gameplay operations. Two runtime compatibility suite invocations passed these checks. The additional real-loop harness in oop_movement.c uses production zoo_game_io.c, zoo_game.c, and zoo.c paths; it exercises the real game loop, not a separate behavioral model.

- **D:** Two fresh compiled Turbo Pascal 5.5 sessions halt with runtime error 203 at GetMem and preserve the destination bytes.
- **S:** The preserved Pascal source establishes the allocation and halt order; the gameplay units were not modified for the probe.
- **P:** Two repeated production runtime-suite runs pass the injected allocation failure and terminal-latch assertions.
- **DP:** None. Pascal halts at the failure, so there is no post-failure return state to compare. No post-halt values are inferred.
- **I:** No E2-10 fixture credit. The real-loop regression checks this one OOM path and does not expand the frozen ten-fixture replay corpus.
- **Unexplained mismatches:** Zero for this case.

The engine-level acceptance criterion is satisfied: this shared state cannot continue gameplay or saving after the allocation failure. The original DOS process halts entirely; the shared library does not terminate its host process. A platform caller must treat the terminal state as fatal and stop or exit. This documented caller boundary is not an unexplained engine mismatch. The E2-02-AC006 case is complete; E2-02 and the overall milestone remain open.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-editor-append-oom.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

Toolchain used: Turbo Pascal 5.5; the local DOSBox-X executable reports file metadata version `2022.09.0`; Android NDK directory `30.0.16248370` with Clang `21.0.0`; Node `v22.19.0`. The proprietary compiler and emulator binaries are not part of the repository.
