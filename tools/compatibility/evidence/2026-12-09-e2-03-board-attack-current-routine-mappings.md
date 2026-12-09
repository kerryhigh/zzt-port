# E2-03 current source mapping: BoardAttack and BoardDamageTile

## Result

The focused current-checkout Pascal/production comparison passed all **6/6 Bear callback routes** and **86/86 captured integers** (80 behavior fields plus six case identifiers), with zero unexplained differences. The production runtime compatibility suite passed. This supports partial shared-path mappings for `GAME.PAS::BoardAttack` and `GAME.PAS::BoardDamageTile`; it does not close `E2-04-AC003`, any E2-03 acceptance case, an integrated fixture, or a release blocker.

The tested attack routes are horizontal-first chase, aligned vertical chase, range stop, solid blocker, nonlethal player attack, and Breakable attack. The latter two execute the original `BoardAttack` path; the Breakable case also reaches `BoardDamageTile` and verifies removal, retained target color, stat ordering, and sound priority.

## Current-source verification

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BearTickOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Exit code: **0**. It compiled the reconstructed Pascal engine, ran `BEARPROBE.PAS` under DOSBox-X, ran the production runtime compatibility suite, and completed `compare-bear-tick.js` against the current production WASM module.

| Evidence | Result |
|---|---:|
| Turbo Pascal/DOSBox-X sessions | 2/2 passed |
| Pascal-to-production differential invocations | 1/1 passed |
| Bear callback routes | 6/6 matched |
| Captured integers | 86/86 matched |
| Production runtime suite | 1/1 passed |
| Unexplained mismatches | 0 |

The exact 213-byte direct Pascal output is preserved in [`2026-12-09-e2-03-board-attack-current.out`](2026-12-09-e2-03-board-attack-current.out), SHA-256 `71c26a7df8c80237be52aeb887c23397d3508d7e3364144ce3b1c6bf91846a1c`. The current production capture module was 288,917 bytes, SHA-256 `9e11ccdf1b7fa82f34add8c41b4f79ec155190804e4f7bbf5073f42a2d8804c0`.

## Mapping and remaining limits

| Pascal routine | Shared production path | Verified portion |
|---|---|---|
| `BoardAttack` (`GAME.PAS:1224`) | `zoo_game.c::zoo_board_attack_tile` | Selected Bear nonlethal Player and Breakable attack routes, reached through the real Bear callback |
| `BoardDamageTile` (`GAME.PAS:1211`) | `zoo_game.c::zoo_board_damage_tile` | Selected Breakable damage/removal route, reached from the real `BoardAttack` path |

This is not an exhaustive routine differential. Other attacker classes, player-energy and energizer conditions, board-edge accesses, target element classes, attack failure routes, and standalone call contexts remain unverified. The existing ten-fixture integrated replay still has to include its required gameplay coverage; this run earns no fixture credit. An authentic shipped DOS executable comparison is also still outstanding.

## Oracle controls and provenance

The reconstructed gameplay sources were compiled unchanged. The probe creates deterministic fresh worlds and boards, sets the Bear/Player stats, target tile and color, health, tick state, and logical sound-queue state, and suppresses only screen text through the existing test callback. Hardware sound is disabled for stable logical queue capture. It does not modify `BoardAttack`, `BoardDamageTile`, `ElementBearTick`, or any other Pascal gameplay routine; no expected output was adjusted to match production.

Reference source hashes: `GAME.PAS` `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `ELEMENTS.PAS` `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`; `GAMEVARS.PAS` `95f0f75261840f15297465e23a40f7c7df592292c810a53a4faa144ac318e1e0`; `SOUNDS.PAS` `9a24453f13ea86cf832719f204bef135b41a0fd6fed4c1d80657551516406378`. Current `zoo_game.c` SHA-256: `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node.js 22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3. Proprietary toolchain binaries are external and are not included in the repository.

The tested local source revision was `0b538824eb28e64d9c4d1ecf8a8189bb6ab23d63`, tree `da58a3c0585b81dee761185942734790b213932d`. Its production-source checkpoint is publicly available at [`407d49110603f14407cc214f3f4641a525aff560`](https://github.com/kerryhigh/zzt-port/commit/407d49110603f14407cc214f3f4641a525aff560), with the same tree. This mapping record and raw rerun output are added in the following evidence checkpoint.
