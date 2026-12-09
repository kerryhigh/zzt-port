# E2-02 `TBoardInfo` byte-boundary fixtures

**Date:** 2026-12-09  
**Result:** D+DP passed for selected `TBoardInfo` serialized fields. This supplements the frozen E2-02-AC001/AC002 work; it closes no acceptance case or blocker.

## Oracle and controlled setup

The reconstructed Pascal reference remains untouched and pinned by `tools/compatibility/reference_source_hashes.sha256`; `GAME.PAS` has SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. `tools/pascal-compat/SYNTHFIX.PAS` calls the original `WorldCreate`, `BoardClose`, and `WorldSave`. Existing deterministic setup suppresses only `VideoWriteText`, sets `TickSpeed=4`, allocates `IoTmpBuf`, and initializes reserved/stat pointer bytes.

Four `BoardClose` records vary `MaxShots`, both raw Boolean bytes, all four `NeighborBoards` entries, start coordinates, `TimeLimitSec`, the embedded message prefix, and all 16 reserved bytes. Boolean encodings are copied with `Move` to retain the raw values `0`, `1`, `2`, and `255`. Neighbor IDs include `0`, `1`, `MAX_BOARD-1`, and `MAX_BOARD`, plus an out-of-range `255`; the source defines `MAX_BOARD=100` at `GAMEVARS.PAS:32`. Start-coordinate values include `0`, `1`, the playfield maximum, and `255`. The signed time values in this set are `-32768`, `-1`, `0`, and `1`; the existing `BOARDENC.PAS` matrix independently includes `32767`.

The message prefix contains bytes `00 80 82 FF` (embedded NUL and CP437 values). The comparator decodes the 86-byte `TBoardInfo` record after the 1,500-cell RLE stream, checks the intended values, and then compares complete `.BRD` payloads or complete `.ZZT`/`.SAV` files. `BINFO3.ZZT` and `BINFO3.SAV` differ only at the expected `IsSave` byte 264.

The first comparator draft expected neighbor IDs `14` and `15`. Direct source inspection showed that `MAX_BOARD=100`; that test expectation was corrected to `99` and `100` before the passing captures. No oracle output or production behavior was altered to conceal a mismatch.

## Direct Pascal and production results

`tools/pascal-compat/verify-synthetic-fixtures.ps1 -UpdateFixtures` compiled the original Pascal engine and probe with Turbo Pascal 5.5, then ran two fresh DOSBox-X 2022.09.0 sessions. All 12 source outputs were byte-identical across sessions. The comparator passed 15 routes: four baseline synthetic routes, four tile-boundary routes, and seven `TBoardInfo` routes. A subsequent no-update run repeated both Pascal sessions and verified the checked-in outputs. The complete production serializer compatibility suite exited 0.

| Format | Source-produced file | Size | SHA-256 | Production route |
| --- | --- | ---: | --- | --- |
| `.BRD` | `BINFO0.BRD` | 4,674 | `06d1f6e294e3cbbb61fe0be81e3e76c0d486588fde9892c4b356f2f613219ee2` | 4,672/4,672 payload bytes |
| `.BRD` | `BINFO1.BRD` | 4,674 | `bbb5c703448572e70c794cc6dd547c4d8119638f57a8201ff97b75b2272dead2` | 4,672/4,672 payload bytes |
| `.BRD` | `BINFO2.BRD` | 4,674 | `f30cf2252c4c09d5d6a817e6ef65d277ef53a33f4e1dac8502318c06b95fd0b8` | 4,672/4,672 payload bytes |
| `.BRD` | `BINFO3.BRD` | 4,674 | `03df86c9ebdbb8e432b7ac3a8a2c02a9fd59f6b9551753c8a21a0580ef2ecf69` | 4,672/4,672 payload bytes |
| `.ZZT` | `BINFO3.ZZT` | 5,186 | `b5ce1ed398d25329ea6a4fbc3a8747a91e9f3fc9fc786dc5ef238de0f363fa99` | 5,186/5,186 load/open/close/write bytes |
| `.SAV` | `BINFO3.SAV` | 5,186 | `35eea66136dccb9b4f3f061807339e4894a8e1970821cd650a1ca25b830ec138` | 5,186/5,186 load/open/close/write bytes and 5,186/5,186 game-save bytes |

The production harness was `build/serializer-compatibility/world_roundtrip.wasm`, SHA-256 `36f8010103ec2c98b6f0a8bf9d53cd2006fc414ed853239eabfa2a6f2388d5bc`. The production routes exercise `.BRD` import/parse/serialize and `.ZZT`/`.SAV` world load, board open/close, world write, and game save.

## Reproduction and limits

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-synthetic-fixtures.ps1
```

This focused run used Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`), Node.js v22.19.0, Python 3.13.7, and Android NDK 27.2.12479018 for the serializer harness. Proprietary Turbo Pascal files are external verification dependencies and are not included in the repository.

These are selected source-produced field fixtures. They do not complete all serialized fields, all `.ZZT`/`.SAV` boundary combinations, malformed-file classes, or the E2-11 clean suite. No acceptance IDs, E2-10 fixture credit, clean-suite credit, or blocker closure are claimed.
