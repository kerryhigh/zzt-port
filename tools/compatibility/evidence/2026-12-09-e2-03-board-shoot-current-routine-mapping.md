# E2-03 current source mapping: BoardShoot

## Result

The focused current-checkout Pascal/production comparison passed all **4/4 `#SHOOT` target cases** and **248/248 captured fields**. The production runtime compatibility suite passed. This supports a partial shared-path mapping for `GAME.PAS::BoardShoot`; it does not close an E2-03 or E2-05 acceptance case, earn integrated-fixture or clean-suite credit, or close a release blocker.

The four cases target Empty, Water, Solid, and Breakable. They verify projectile creation and its under-tile, blocked shooting, Breakable damage without a projectile stat, sound queue outcomes, and the command cursor stopping before the following `#CYCLE 7` instruction.

## Current-source verification

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopShootBoardOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Exit code: **0**. The command freshly compiled the reconstructed Pascal engine and direct `OOPBUL.PAS` probe, ran the four cases under DOSBox-X, rebuilt and passed the production runtime suite, and compared the output with `compare-oop-shoot-projectile.js` against the current production `board_shoot.wasm` capture.

| Evidence | Result |
|---|---:|
| Turbo Pascal/DOSBox-X sessions | 2/2 passed |
| Pascal-to-production differential invocations | 1/1 passed |
| Target cases | 4/4 matched |
| Captured fields | 248/248 matched |
| Production runtime suite | 1/1 passed |
| Unexplained mismatches | 0 |

The current raw Pascal output was **645 bytes** with DOS CRLF line endings, SHA-256 `47b23ef0acbaa3448115435e62a0d84531c7c73da9ee2c6f54f99d81e616e6e2`. It is byte-identical to the previously pinned [`2026-12-01-e2-05-oop-shoot-projectile.out`](2026-12-01-e2-05-oop-shoot-projectile.out) after the repository's intentional CRLF-to-LF text normalization: the checked-in file is 641 bytes, SHA-256 `a0d022f1be7d43e86b6b04341b1b86b4b1ff7fb66aef2174024db15fc07cbea0`. The current generated production capture was 37,744 bytes, SHA-256 `92acce3839a49725dc5fe41b5859b81fd500147f4faaa7e7b0c26de83f5f5c65`.

## Mapping and remaining limits

| Pascal routine | Shared production path | Verified portion |
|---|---|---|
| `BoardShoot` (`GAME.PAS:1246`) | `zoo_game.c::zoo_board_shoot` | Four `OopExecute` `#SHOOT` routes against Empty, Water, Solid, and Breakable using EAST/FLOW direction cases |

The probe reaches the actual shared `zoo_board_shoot` implementation through `zoo_oop_execute`; it does not stub projectile success, stat mutation, damage, or sound-queue state. This mapping remains partial: other directions, source/parameter combinations, board-edge behavior, remaining target elements, and non-OOP callers are not exhaustive. The full command/input interaction and integrated gameplay matrix remain open. E2-05 AC002/AC003 remain partial.

## Oracle controls and provenance

The reconstructed `GAME.PAS` and `OOP.PAS` gameplay routines are compiled unchanged. The only probe callback replaces `VideoWriteText` with a counter for deterministic output capture. `InitElementsGame` loads the original Pascal element definitions. The production harness executes real `zoo_oop_execute`, `zoo_board_shoot`, stat creation, damage, and sound-queue code. No source-defined gameplay behavior or expected output was modified.

Reference source hashes: `GAME.PAS` `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `OOP.PAS` `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`. Current production hashes: `zoo_game.c` `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`; `zoo_oop.c` `25c4ea0b5865ed67d6b8a78032a47cde138d932c623bd5fdd6efb0c35971211f`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node.js 22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3. Proprietary toolchain binaries are external and are not included in the repository.

The tested local source revision was `7010f0c29d600408640a35ace62b616a190138fe`, tree `a979aac07ab6f4e9a6bf3bf2fee21d0bd1ce6976`. Its production-source checkpoint is publicly available at [`5997b8e0af260e2b54ccbe3882da90df34e0b8bb`](https://github.com/kerryhigh/zzt-port/commit/5997b8e0af260e2b54ccbe3882da90df34e0b8bb), with the same tree. This mapping record follows that checkpoint.
