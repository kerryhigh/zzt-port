# E2-03 BoardCreate and BoardOpen routine mappings

**Result:** partial source-to-production mappings with current-source BoardCreate recheck. E2-01-AC003, E2-03-AC001, and E2-03-AC004 remain partial; the frozen inventory remains 58 acceptance cases.

## BoardCreate: current-source direct comparison

`GAME.PAS::BoardCreate` initializes the board title and descriptor, board-info defaults, edge and border tiles, empty interior tiles, player tile, and stat 0. Shared production implements this in `zoo_board_create`; the real `zoo_editor_append_board` caller reaches the same function when the original `EditorLoop` appends a board.

The older `EDAPPEND` differential predated the current `zoo_board_create` terminal-error guard and zero-length alias metadata updates, so it was not reused as current-source evidence. The focused command below recompiled the untouched Pascal gameplay sources and compared the current shared production build against the Pascal output:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorAppendOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

The command exited 0. Its direct `EditorLoop` append route matched **28/28** state fields; the `MAX_BOARD` no-op route matched **58/58** before/after fields. The same run compared both generated `.ZZT` files byte-for-byte with their Pascal references: **1,154/1,154** bytes for `EDAPPSAV.ZZT` and **1,154/1,154** bytes for `EDAPTASV.ZZT`. Three direct allocator-history captures repeated the pinned bytes. The shared runtime suite and serializer compatibility suite also passed.

Oracle interventions were limited to the existing documented setup: staged `EDITOR.PAS` supplies an empty title then `NEW`, exits after the original append routine, installs a no-op `VideoWriteText`, initializes `IoTmpBuf`/`RandSeed`/transition table, and zeroes the fixture world arrays. The gameplay `GAME.PAS::BoardCreate` source is compiled untouched. The 28/58-field mutation comparator uses a deterministic successful `zoo_board_close` stub; the two complete `.ZZT` comparisons use the real shared `zoo_editor_append_board`, `zoo_world_save`, `zoo_board_close`, `zoo_board_open`, and world writer without those close/save stubs. The older probe documents the exact staging hooks and their limits in [EditorAppendBoard evidence](2026-12-03-e2-01-shared-editor-append-board.md).

The production function body SHA-256 at the tested source revision is `5e4aa678fc3c93258644fe719730b96edd5fc6edbfb4efbe7a1f35c8afc1be7c`. Direct evidence covers the automatic-append path and selected defaults, title bytes, player placement, map cells, and board-info fields. It does not prove every BoardCreate field, all caller orderings, or allocation-failure behavior.

## BoardOpen: reuse current-source WorldLoad evidence

`GAME.PAS::BoardOpen` parses the stored board name, RLE tiles, board info, stats, and stat data, then sets `World.Info.CurrentBoard`. Shared production performs this through `zoo_board_open` and `zoo_io_board_read_internal` in `zoo_game_io.c`.

The existing 2026-12-09 `BUNML`/`BUNMA` recheck exercised BoardOpen through real `WorldLoad` and subsequent board changes. Four fresh Pascal sessions repeated their pinned outputs; the production differentials matched **69/69** active-board and **42/42** inactive-board fields. The production source file SHA-256 (`78d059e98a03ab98eb56509537d871a1aa8e534723603500fbaeb9f0e9680644`) and BoardOpen body SHA-256 (`c33f623ba1bcc09b3ceebb45294251e6aa20c617ae55d0411bf6b5869985599a`) still match the rechecked source. This reuses the existing result without adding its sessions or comparisons a second time.

BoardOpen coverage remains partial: this does not exhaust malformed and truncated records, every allocator history, external-board inputs, or every caller/error route. See the [current WorldLoad/WorldUnload evidence](2026-12-09-e2-03-world-lifecycle-routine-mappings.md), which also documents the allocator-dependent values excluded from equality.

## Evidence and toolchain

- Direct Pascal source: `GAME.PAS` SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; the source was staged without gameplay edits.
- Current production sources: `zoo_game.c` SHA-256 `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`; `zoo_game_io.c` SHA-256 `78d059e98a03ab98eb56509537d871a1aa8e534723603500fbaeb9f0e9680644`.
- `EDAPPEND.OUT`: 67 bytes, SHA-256 `18ffb7c9fc73bc827f9249580d38f4437d07d68b0033f16e459346341aa081db`; `EDAPPMX.OUT`: 142 bytes, SHA-256 `38a84d9168a9bd64d5cab20b930011b899d210c74a099c79d35ff37fb96a26ca`.
- `EDAPPSAV.ZZT`: 1,154 bytes, SHA-256 `7583aed4b8e35c33f8b9ad84525d8be7f3267366d51c6b4ed33e5c021fc1028f`; `EDAPTASV.ZZT`: 1,154 bytes, SHA-256 `5b3900b0a2f1dd1d0b7ce477a3699679ad919e4283462a9309d1ad5578785ffd`.
- Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), DOSBox-X 2022.09.0, Node.js v22.19.0, Python 3.13.7, and Android NDK 27.2.12479018/Clang 18.0.3 for the shared WASM runtime harness.
- The current-source BoardCreate rerun used local source commit `63dff0cd5a70498bf909a9b60bb1108cacb555cf` (tree `df34300665b8b15351cb00cbb361fde04be80e03`).

No acceptance case, integrated fixture, clean-suite gate, or release blocker is closed by these routine mappings.
