# E2-06 BoardChange shared-script cleanup differential

**Evidence class:** D+DP  
**Result:** passed after fixing a production current-board mutation  
**Acceptance relationship:** supplemental evidence for E2-06-AC001 and E2-06-AC002; no acceptance case is closed by this probe.

## Direct Pascal probe

`STATBRD.PAS` runs the original reconstructed `WorldCreate`, `BoardCreate`, `AddStat`, `BoardClose`, `BoardOpen`, `BoardChange`, and `WorldSave` routines. It prepares two boards, each with a player and two Object stats sharing one seven-byte script block. Each board uses distinct player coordinates, script bytes, stat data positions, and follower/leader links. It saves the complete world after each of two board switches and captures the reloaded stat state, alias relationship, script bytes, and saved file bytes.

The only probe substitutions are a quiet `VideoWriteText` callback, deterministic board/stat setup, and capture-file output. Reconstructed Pascal gameplay source was not modified. Two fresh DOSBox-X/Turbo Pascal 5.5 sessions emitted byte-identical 6,088-byte captures.

## Differential and defect found

The production harness executes the shared `zoo_board_change`, `zoo_board_close`, `zoo_board_open`, `zoo_stat_add`, and `zoo_world_save` routines. Before the fix, the first save-and-return checkpoint reported Pascal current board 0 but production current board 1. `zoo_resave_board` opened each board in a temporary state, copied its updated world structure back, and unintentionally left that temporary board ID in `world.info.current_board`. It now restores the caller's selected board after each resave. The current-board and all other captured state fields then matched.

The remaining raw saved-file differences were the four serialized bytes of each Turbo Pascal `TStat.Data` pointer. These allocator-specific numeric pointers are excluded by the Engine 2.0 nondeterminism contract. The comparator normalizes only those pointer bytes; it separately compares the shared-script alias relation and all seven script bytes through both stats. It still compares every other saved-file byte.

After the fix, both direct Pascal sessions matched production across two real board switches: **2,740/2,740** state, length, and normalized saved-file fields. Both checkpoints compared complete **1,327-byte** `.ZZT` saves; **2,654/2,654** saved bytes matched after normalizing 12 `Data` pointer fields across the two snapshots. The normalized save SHA-256 values were:

- Checkpoint 1: `8BA9B9DB8C9AEA2C5F518AE168FDD9E18803716D5055C48123059BF06013511E`
- Checkpoint 2: `6FD635F6E51A06CE651FCDE412232443BD2D072650675D5880DDB3A971130A6E`

The raw first-session Pascal capture is preserved in [`2026-12-02-e2-06-board-change.out`](2026-12-02-e2-06-board-change.out). The focused run's runtime compatibility suite exited 0. Windows Release x64 builds succeeded for `zzt_core`, `zzt_windows`, `zzt_renderer_test`, `zzt_sound_pcm_test`, and `zzt_windows_smoke`; CTest passed **3/3**. Android `assembleDebug --offline` passed for `arm64-v8a` and `x86_64`. No Android device or emulator was tested.

## Limits

This covers one controlled two-board shared-script history and one allocator setup. It does not verify alternate free histories, text-window allocation boundaries, all `#BIND` selectors, every `RemoveStat`/`MoveStat` route, board unload, the full editor workflow, or the complete E2-06 matrix. It adds no acceptance ID, E2-10 fixture, clean-suite credit, or blocker closure. E2-06 remains open.

The direct Pascal probe source and comparator are versioned in `tools/pascal-compat/STATBRD.PAS` and `tools/pascal-compat/compare-stat-board-change.js`; the production capture routine is in `tools/runtime-compat/oop_movement.c`. Exact commands, tool hashes, and source revisions are recorded in `tools/compatibility/latest_verification.json`. Turbo Pascal 5.5 and DOSBox-X are external verification dependencies and are not redistributed.
