# E2-03 GAME.PAS BoardPassageTeleport current-source mapping

## Result

The current compiled Pascal passage-touch probe and production comparison passed for **1/1 route and 47/47 fields**. The direct capture is byte-identical to the retained 181-byte Passage output (SHA-256 8508b27f6f2086311489d3594e12c30de551001d7617e75058a9bf7666bcfc82). The production runtime suite also passed.

The probe enters the original ElementPassageTouch callback, which calls GAME.PAS BoardPassageTeleport. Its controlled destination board has two same-color passages; the source loop's last matching passage wins, placing the player at (22,17). Compared fields include current board, player/start coordinates, previous spawn tile, destination passage tiles, pause/time state, movement deltas, and the complete transition sound queue.

## Mapping and evidence limits

| Reconstructed routine | Shared production path | Verified portion |
|---|---|---|
| GAME.PAS BoardPassageTeleport (line 1321) | zoo_elements.c::zoo_e_passage_touch -> zoo_game.c::zoo_board_passage_teleport (line 970) | One matching-color, last-match destination through the real callback |

The direct rerun is D/DP/P evidence; source review supplies the mapping. Existing E2-10-F05 evidence covers a longer passage transition through GamePlayLoop at its recorded historical source revision, but that integrated replay was not rerun here and receives no new fixture credit. E2-03-AC001 and E2-04-AC002 remain partial. This focused test adds no acceptance case or unique route and closes no blocker.

Other color arrangements, no-match behavior, boundary/destination cases, and broader integrated interactions remain open.

## Reproduction and provenance

Command:

powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PassageTouchOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe

The command exited 0. It compiled the reconstructed Pascal engine and PASSAGE.PAS in two DOSBox-X sessions (engine compilation and probe compilation/run), generated one direct 181-byte capture, ran the production runtime suite, and invoked compare-passage-touch.js. The current output exactly equals the pinned capture with no normalization.

GAME.PAS SHA-256: 38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596. ELEMENTS.PAS SHA-256: 9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71. Production zoo_game.c SHA-256: 7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9. Production zoo_elements.c SHA-256: 09d754012504974ab46ca6349b94454ee3a8220d31c4b45a838b95c7268711e8. The production capture module was 288,917 bytes, SHA-256 9e11ccdf1b7fa82f34add8c41b4f79ec155190804e4f7bbf5073f42a2d8804c0.

The tested local source revision was e95c9bea217c75e60d8b05ac7177265e6fcd8be3, tree 0b76e33c8945c2af8a9e32521db5f9aaa56625da; the same source tree was published as 8f2f10e5a6a5f316714bbfd49ba013381b3bfdaa. Turbo Pascal 5.5 and DOSBox-X are external verification dependencies and are not redistributed.
