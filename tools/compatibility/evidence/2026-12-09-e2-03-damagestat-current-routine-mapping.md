# E2-03 GAME.PAS DamageStat current-source routine mapping

## Result

The current reconstructed Pascal source and current shared production implementation passed the focused DamageStat differential. All **6/6 selected DamageStat routes and 139/139 compared fields** matched. The accompanying existing ElementDamagingTouch comparison passed **1/1 route and 20/20 fields**. This rerun adds source mapping evidence only; it creates no new acceptance case or unique route and closes no blocker.

The six DamageStat routes cover nonlethal player damage, lethal player damage, re-entry, and non-player damage where the target stat contains Bullet, Object, or another element. Compared state includes health, player and struck-tile attributes, message text and length, stat count and message timer, sound priority and ordered bytes, and touch deltas where applicable. The reference output retains the original priority and sound-queue outcomes.

## Reproduction and output

Command:

powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DamagingTouchOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe

The command exited 0. It compiled the reconstructed Pascal engine and DAMAGE probe, ran the production runtime compatibility suite, then invoked both Pascal/production comparators. Two DOSBox-X sessions passed (engine compile and probe compile/run); one fresh direct Pascal capture was produced. The runtime suite passed 1/1. There were zero unexplained mismatches.

The fresh DOS capture was 925 bytes with CRLF line endings and SHA-256 99fc90bc108b05473937dd70b59b36477cefa4ba31e75d2babd434766797260d. Converting CRLF to LF only yields the exact pinned 917-byte oracle file, SHA-256 cb5d7767b3e3a4f5f09b8e6de66649ed569a737d975cc9c8e1a84d6eb54090d7; its Git blob is recorded in the machine evidence. The checked-in oracle output was not changed.

## Mapping

| Pascal routine | Shared production path | Verified portion |
|---|---|---|
| DamageStat (GAME.PAS:1163) | zoo_game.c::zoo_board_damage_stat (zoo_game.c:816) | Six selected damage/sound routes and their captured fields |

This is a focused routine check. It does not verify all callers, every stat or board condition, complete game-loop sound producer ordering, queue/timer interactions, or integrated gameplay behavior. E2-03-AC001 and E2-08-AC003 remain partial; no acceptance, integrated-fixture, clean-suite, or blocker-closure credit is given.

## Oracle controls and provenance

The reconstructed GAME.PAS gameplay routine is compiled unchanged. DAMAGE.PAS establishes explicit player, board, stat, health, re-entry, and sound-queue state before calling DamageStat. Its existing VideoWriteText test callback suppresses screen output. The production comparator invokes the shared routine through the real runtime compatibility harness. No Pascal gameplay semantics or expected output was changed, and host pointer values are not part of this comparison.

GAME.PAS SHA-256: 38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596. Production zoo_game.c SHA-256: 7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9. The production capture module was 288,917 bytes, SHA-256 9e11ccdf1b7fa82f34add8c41b4f79ec155190804e4f7bbf5073f42a2d8804c0.

The tested local source revision was bde84dc4d3a2052ce411c674cbfc3b6bcc3a93c0, tree d0cd40eed599b35307180849f052a1e1fe96c347; its source tree is already available through the verified public checkpoint 0ea04b6b4bd22b18f62a8ce0eadfdc64a154044c. Toolchain versions and output hashes are also recorded in the companion JSON. Borland Turbo Pascal and DOSBox-X are external verification dependencies and are not redistributed.
