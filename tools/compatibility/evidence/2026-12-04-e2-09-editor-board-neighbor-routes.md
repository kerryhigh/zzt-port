# E2-09: EditorEditBoardInfo neighbor selector routes

**Result:** one focused Turbo Pascal 5.5 capture and one direct shared-engine differential passed. North, South, West, and East selection leave the expected neighbor IDs `1, 2, 3, 0`; the production comparison also matched the dirty flag, for 5/5 fields. The six other fields in the pinned Pascal record verify the controlled board count, current board, selector step count, and title checks. E2-09-AC002 remains partial; this does not close an acceptance case or blocker.

## What was exercised

The staging harness prepared four available board entries and an initial neighbor value of `3` in each direction. It supplied the original selector order: North, South, West, East, then Escape. `EditorEditBoardInfo` returns after each selection, so the four directions are exercised by entering that original routine once per selection. The oracle checked the selector's CP437 arrow titles and confirmed that the board count and current board remained unchanged.

The direct compiled-Pascal output is:

```text
1 2 3 0 1 3 0 5 4 0 0
```

The first four values are `NeighborBoards[0..3]`; value five is `wasModified`. The remaining values record `World.BoardCount`, `World.Info.CurrentBoard`, the number of board-info selections, the number of neighbor-selector selections, and two wrong-title flags. The direct differential compares only the first five fields against production. The checker also requires the entire 11-value Pascal tape to equal the pinned route, but the six harness fields are not production comparisons.

## Evidence and interventions

- **D — direct compiled Pascal:** one Turbo Pascal 5.5 program run under DOSBox-X captured `EDBNEI.OUT`. The probe uses `{$M 49152,163840,655360}`, matching the directive in the untouched `ZZT.PAS`. `EDITOR.PAS`, `GAME.PAS`, `GAMEVARS.PAS`, and `TXTWIND.PAS` in the reconstructed source tree are unmodified.
- **DP — direct differential:** `tools/pascal-compat/compare-editor-board-info.js` compared the four neighbor IDs and dirty flag from the direct capture against `zoo_editor_update_board_info`: 5/5 fields matched. The test harness validates the exact four-direction tape before passing its first four expected neighbor IDs to the production helper.
- **P — production-only regression:** the full `tools/runtime-compat/verify.ps1` suite exited 0. This is a separate regression-suite result; it does not replace or increase the direct differential count.
- **S — source-derived:** the board-info routine returns from the selected neighbor route, requiring a fresh invocation for each direction. The branch order and CP437 selector titles are checked in the compiled-Pascal capture.

The staging hook controls only board/world initialization and selector input, captures routine output, and accelerates this DOSBox-X session. It allocates short-string board names in `World.BoardData[1..3]`, resets the menu input deltas for each direction, and injects Escape after the four selections. It does not replace or edit gameplay semantics in the reference source. The test program's memory directive matches the original ZZT program's stack/heap limits.

Reference source SHA-256 values:

| Source | SHA-256 |
|---|---|
| `EDITOR.PAS` | `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1` |
| `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| `GAMEVARS.PAS` | `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0` |
| `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |

Pinned output: `tools/pascal-compat/oracle-outputs/EDBNEI.OUT`, 23 bytes, SHA-256 `36B34A9DB1073465CF8A426A3B56DF84D00992B7066E426F5BD719E5F26FA636`. Probe source `tools/pascal-compat/EDBINFO.PAS`, SHA-256 `FEB07747A8D037A39B2461A28DF0A72F9B07F25B16547B1F0318FC6FC6134E57`.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node 22.19.0; Python 3.13.7.

## Reproduction

The default Pascal verifier stages and runs the direct `EDBINFO` probe, pins `EDBNEI.OUT`, and invokes the shared-engine comparator. The runtime suite builds and checks the shared production helpers:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

Tested source checkpoint: local `a774c94b99e551d968d99d0495a53d7ea6976433`, tree `745cdb45c9076c4ae1cd4d065bd3282fe9c482de`; the connected GitHub integration published the same tree as [`79479910598e24833c011cab392a096453063f8d`](https://github.com/kerryhigh/zzt-port/commit/79479910598e24833c011cab392a096453063f8d), parented on the mapped prior checkpoint. The integration fetched back `EDBINFO.PAS` and `EDBNEI.OUT`. The full runtime suite exited 0 after this probe was added. This focused differential is separate from the latest full Pascal clean-suite record documented in `COMPATIBILITY_PROGRESS.md` and adds no additional clean-suite totals.

## Limits

The test checks the four board-neighbor selector routes and `wasModified`. It does not compare serialized board/world bytes, other board-info fields, numeric limits, cancellation/edit edge cases, malformed values, or all editor mutation branches. The finite inventory is unchanged, E2-09-AC002 is still partial, and no integrated-replay or blocker-closure credit is claimed.
