# E2-09: EditorEditBoardInfo row-1 title mutation

**Result:** two fresh Turbo Pascal 5.5 captures produced identical output. The shared LibZoo comparison matched 60/60 fields: the Pascal short-string length byte, all 50 title payload bytes, and nine preserved board/dirty fields. Shortening the title from 50 bytes to `N` leaves the previous 49 payload bytes in the tail. The standalone runtime suite and the full Pascal compatibility runner both exited 0. E2-09-AC002 remains partial; this route closes no acceptance case or blocker.

## Route and captured values

The staging copy enters the original nested `EditorEditBoardInfo` through `EditorLoop`, selects row 1, and supplies `N` to the original title prompt boundary. The starting title is `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwx` (50 bytes). The probe writes the returned `Board.Name` short string as its length byte followed by all 50 payload bytes, then captures the dirty flag and board information.

The pinned `EDBTITL.OUT` values are:

```text
1 78 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 1 37 1 1 2 3 0 1 321 1 0
```

The first 51 values are the Pascal short-string record: length `1`, byte `N` (`78`), then the prior bytes `B` through `Z` and `a` through `x`. The next nine values are `wasModified=1`, `MaxShots=37`, `IsDark=1`, neighbors `1,2,3,0`, re-entry `1`, and time limit `321`. The final two values assert one selected input step and no wrong dialog title. The production comparison covers the first 60 values; the harness assertions are pinned but are not production comparisons.

## Evidence and interventions

- **D — direct compiled Pascal:** `tools/pascal-compat/EDBINFO.PAS` was compiled with Turbo Pascal 5.5 and run in two independent DOSBox-X sessions. Both outputs matched byte-for-byte.
- **DP — direct production comparison:** `tools/pascal-compat/compare-editor-board-info.js` compared the Pascal short-string record and state against `zoo_editor_update_board_info` followed by `zoo_editor_get_board_name`: 60/60 values matched, including the unused Pascal string tail.
- **P — production regression:** `tools/runtime-compat/verify.ps1` exited 0 after the new oracle was pinned. The full `tools/pascal-compat/verify.ps1` runner also exited 0: 177 direct Pascal sessions, 89/89 configured Pascal/production comparison invocations, all ten existing integrated replay fixtures, and no unexplained comparable mismatch. This regression rerun is not the E2-11 fresh-staging final release gate.

The reconstructed reference gameplay sources on disk were not edited. Staging-only interventions were:

1. `TextWindowSelect` supplies Enter for row 1 and records that the intended dialog title was selected.
2. `PopupPromptString` supplies the deterministic title `N` at the input boundary instead of waiting for a keyboard.
3. `VideoWriteText` is captured by the probe's quiet output callback.
4. For this title-only state capture, the staging patch skips `PopupPromptString`'s background redraw. Its loop reaches `BoardDrawTile(64, ...)`, outside the reconstructed `Board.Tiles[0..61]` array, and this out-of-range display work timed out in the minimal probe setup. The display output is not part of the state comparison; the `EditorEditBoardInfo` mutation and Pascal string assignment remain compiled from the reconstructed source.

The C regression harness performs the same two assignments (50-byte title, then `N`), resets the editor dirty flag before the second call, and reads the Pascal short-string representation through the production board-name API. It does not use pointer equality or depend on allocator addresses.

Reference source hashes (the same clean reconstructed source used for the Pascal compile):

| Source | SHA-256 |
|---|---|
| `EDITOR.PAS` | `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1` |
| `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| `GAMEVARS.PAS` | `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0` |
| `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |

Probe source `EDBINFO.PAS`: SHA-256 `FEB07747A8D037A39B2461A28DF0A72F9B07F25B16547B1F0318FC6FC6134E57`. Pinned raw DOS output `EDBTITL.OUT`: 199 bytes, SHA-256 `FFAAF6F2D9C5CFC53CCCEE93FBE9EDC508AFA4B6A7BCA1FA2040E4BFA0313FF4`.

Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node 22.19.0; Python 3.13.7. The proprietary compiler and emulator are external dependencies and are not included in the repository.

## Reproduction and publication

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

Tested source checkpoint: local `7936c3d58f7c9c0247bc6a063fffbb236b3595ab`, tree `4b0f9901c2297be000981967f55840219b6b2659`; the connected GitHub integration published the same tree as [`62eb767f39520d1b0173dd225fba60d7353088c9`](https://github.com/kerryhigh/zzt-port/commit/62eb767f39520d1b0173dd225fba60d7353088c9), parented on the mapped prior progress checkpoint. The connector fetched back the pinned oracle and runtime capture at that commit.

## Limits

This verifies one board-title input and retained short-string tail. It does not cover cancellation, empty or maximum-length titles, malformed input, serialized world bytes, the rest of the board-info editor branches, or board/world reload behavior. The frozen acceptance inventory remains at 54 cases, E2-09-AC002 remains partial, and no integrated fixture was added for this selected route.
