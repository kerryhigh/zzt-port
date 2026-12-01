# E2-08 `GAME.PAS::DamageStat` sound producer differential

## Result

The focused compiled-Pascal/production comparison matched all **6/6 DamageStat routes** and **139/139 compared fields**, with zero differences. The existing ElementDamagingTouch comparator also passed its 1/1 route and 20/20 fields during the same command. The latter is a rerun of already-recorded coverage and adds no unique route credit.

The six newly compared routes cover player damage with nonlethal health, lethal health, and re-entry enabled, plus non-player damage when the struck stat tile contains Bullet, Object, or another element (Slime/default route). The capture compares health, player and struck-tile attributes, message text/length, stat count and message timer, sound priority and ordered bytes, and touch deltas where applicable. The full direct Pascal output is preserved in [`2026-12-01-e2-08-damage-stat-sound.out`](2026-12-01-e2-08-damage-stat-sound.out).

Representative original behavior confirmed by the oracle includes the priority-5 death melody, two priority-4 queues in the re-entry case, the Bullet-specific priority-3 cue, Object's no-sound path, and the default priority-3 cue. The re-entry setup intentionally uses the same start and current coordinates; its captured tile state is retained as observed rather than normalized.

This is supplemental D/DP/P evidence for E2-08-AC003. It does not close that acceptance case, add an acceptance ID, earn integrated replay or clean-suite credit, or close a release blocker. Sound producer order across the full game loop and remaining queue/timer interactions remain open.

## Reproduction and provenance

Command (the DOSBox-X executable path is machine-specific and intentionally redacted):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DamagingTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

The command exited 0. It compiled the reconstructed Pascal engine and `DAMAGE.PAS` probe with Borland Turbo Pascal 5.5, ran the production runtime compatibility suite (exit 0), and invoked both direct Pascal/production comparators. The new DamageStat comparator matched 6/6 cases and 139/139 dynamic semantic fields. The earlier ElementDamagingTouch comparator matched 1/1 and 20/20 fields.

The source snapshot was local root commit `7f5619bad4bccd9b056e2472a02dfe026ccadbe7`, tree `80f5dd28c52bea0c717af904d1f60984399ed157`. The reconstructed reference `GAME.PAS` remained unmodified (SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`). The probe only establishes controlled state, calls the original compiled `DamageStat`, suppresses screen output through the existing `VideoWriteText` test callback, and prints captured state. No Pascal gameplay routine was instrumented or replaced.

The production side calls shared `zoo_board_damage_stat` from the runtime compatibility harness. Runtime suite UI callbacks are controlled test services; the game and sound queue routines under comparison execute normally.

| Component | Version / identity |
| --- | --- |
| Turbo Pascal | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | 2026.10.01; executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262AC94C7D11971D3` |
| Node.js | v22.19.0 |
| Python | 3.13.7 |
| Android NDK Clang | 27.2.12479018 / Clang 18.0.3 |
| Compiled production capture | `build/runtime-compatibility/oop_movement.wasm`; 226,994 bytes; SHA-256 `0524C9D9CD241B183839C4C1FD11354141A500E7568649BC3EC047A7E3405F5D` |

The original DOS output was 925 bytes with DOS CRLF line endings (SHA-256 `99FC90BC108B05473937DD70B59B36477CEFA4BA31E75D2BABD434766797260D`). Git stores the text output LF-normalized as 917 bytes (SHA-256 `CB5D7767B3E3A4F5F09B8E6DE66649ED569A737D975CC9C8E1A84D6EB54090D7`). Toolchain executables are external and are not included in the repository.
