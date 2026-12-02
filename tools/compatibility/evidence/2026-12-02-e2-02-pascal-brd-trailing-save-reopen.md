# E2-02: `.BRD` trailing data and `.ZZT` save/reopen differential

**Date:** 2026-12-02  
**Evidence class:** D+DP  
**Acceptance cases:** E2-02-AC003, E2-02-AC004  
**Status effect:** supplemental subcase evidence; both acceptance cases and E2-02 remain partial. No acceptance ID was added.

## Question and observed discrepancy

The `.BRD` importer must use the record's two-byte declared length and ignore bytes beyond that record. A new fixture appended `DE AD 00 FF` to the 291-byte source-produced `BOARDENC.BRD` (289-byte declared body), making a 295-byte input.

The first direct comparison exposed a production state mismatch: reconstructed Pascal left `World.BoardLen[0] = 289` and `World.BoardData[0]` held the exact 291-byte declared record, while production retained the previously closed board buffer and its length (321). This state is observable before the next board close/save, even though the decoded live board matched.

`zoo_editor_brd_transfer` now retains a copy of exactly the declared body in `world.board_data`, stores the Pascal signed length, marks it external, and clears stale zero-length stat-alias metadata. The suffix is ignored. The allocation-failure path frees the decoded replacement and returns the existing out-of-memory error.

## Direct Pascal operation and interventions

The existing `BRDXFER.PAS` probe executes original `EditorLoop -> EditorTransferBoard`. The comparator captures board state and raw `World.BoardData` before `BoardClose`, then compares `BoardClose` bytes. For the valid trailing-data case, the probe additionally calls the original `WorldSave` and `WorldLoad` routines and captures the reopened state, raw board record, and post-reopen `BoardClose` bytes.

The only reference-source interventions are the existing prompt selection/input capture and replacement of the modal error acknowledgement with its post-acknowledgement state. No reference gameplay, transfer, board, save, or load routine was changed. The save/reopen subcase sets `World.BoardCount := 0` in both Pascal and production after the import, so the saved file contains one defined board and does not depend on an absent board's allocator state. The source checksum manifest passed for all 11 checked Pascal files.

## Results

| Route | Cases | Defined fields | Serialized/raw bytes | Differences |
|---|---:|---:|---:|---:|
| Every strict prefix of the 291-byte `.BRD` fixture | 289/289 | 2,312/2,312 | 92,191/92,191 `BoardClose` body bytes | 0 |
| Valid record plus `DE AD 00 FF` | 1/1 | 8/8 | 289/289 `BoardClose` bytes; 291/291 raw `World.BoardData` bytes | 0 |
| `.ZZT` save then reload after transfer | 1/1 | 8/8 | 291/291 reopened raw bytes; 289/289 `BoardClose` bytes; 289/289 saved first-board record bytes | 0 |

For the trailing-data case, the direct-Pascal raw-buffer SHA-256 and production raw-buffer SHA-256 both equal the original 291-byte record hash `e97bfa7b3c33355f54bd04e8574bf5eb3e4d14ad834918d021e590ad04a7dddd`. For the save/reopen case, the first board record in the direct and production `.ZZT` outputs is byte-identical; its 289-byte SHA-256 is `1d1c38b9ddb9ebf38dde6c85306abc4e608f0db1daed7e50c42dee68e8fe3fdf`. Both saved files are 803 bytes. The remaining world-header bytes are not compared by this focused subcase.

All source and production captures were compared in two fresh DOSBox-X sessions, and the Pascal captures repeated byte-for-byte. The direct compiler was Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`). DOSBox-X was 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`). The production WASM harness SHA-256 was `1dede494e7521835d8e7cc0939a708406e379cbbc2216d9344d180a3ac5b84d3`.

The rerun used local source commit `d243cbf40b094714a34c510780b7004c6a6d21a5` (tree `c1b4eaca9bf21cf5cd523c29549cf47020394477`). The exact tree is published in [`kerryhigh/zzt-port` commit `7de45613a4427aefd8270d1203206045e4c77843`](https://github.com/kerryhigh/zzt-port/commit/7de45613a4427aefd8270d1203206045e4c77843); the connected GitHub integration confirmed the commit and fetched the updated engine source file.

## Scope limits

This resolves the observed stale `World.BoardData`/length mismatch for one valid source-produced `.BRD` with appended bytes. It does not complete the `.ZZT`/`.SAV`/`.BRD`/`.HI` malformed-input matrix, test other record field values, compare the entire saved-world header in this subcase, add E2-10 fixture credit, count as a clean-suite run, or close E2-02.

## Reproduction

Run from the repository root with Turbo Pascal 5.5 and DOSBox-X available:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-brd-truncation.ps1 `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The runner creates ignored staging files under `build/`, compiles in a fresh staged source copy, runs the 289-prefix, trailing-data, and save/reopen comparisons in two fresh DOSBox-X sessions, and exits nonzero on any mismatch.
