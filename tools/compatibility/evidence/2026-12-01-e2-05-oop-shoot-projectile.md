# E2-05 OOP `#SHOOT` projectile state differential

**Result:** four direct compiled-Pascal `OopExecute` cases matched the production dispatcher and real `BoardShoot` implementation across **248/248 fields**. The existing AC002/AC003 inventories and frozen `E2-05-BR-OOP-0645` / `E2-05-BR-OOP-0647` rows gain deeper state evidence; no acceptance ID or integrated fixture was added, and E2-05 remains open.

## Cases and captured state

The direct probe exercises the original command against four adjacent target elements:

1. `#SHOOT EAST` into Empty creates a Bullet and queues the shot cue.
2. `#SHOOT FLOW` into Water uses the object's eastward step, creates a Bullet with Water as its under-tile, and queues the shot cue.
3. `#SHOOT EAST` into Solid leaves the target blocked and queues no sound.
4. `#SHOOT EAST` into Breakable damages the target without creating a Bullet stat; the final priority-2 shot pattern replaces the equal-priority damage cue in the sound queue.

Every script continues with `#CYCLE 7`; all four snapshots retain the object's cycle at 3, verifying that `#SHOOT` stops the current instruction before the following command. Each 62-field row records the instruction cursor, object `DataPos`, cycle and control flow, origin/target tiles and colors, both relevant stats, sound priority/state/position/duration/length/bytes, and video-write count. The exact direct Pascal output is retained in [`2026-12-01-e2-05-oop-shoot-projectile.out`](2026-12-01-e2-05-oop-shoot-projectile.out), SHA-256 `47B23EF0ACBAA3448115435E62A0D84531C7C73DA9EE2C6F54F99D81E616E6E2`.

## Oracle and production paths

Turbo Pascal 5.5 freshly compiled the untouched reconstructed Pascal engine and `OOPBUL.PAS` in the isolated DOSBox-X staging directory. The only probe hook replaces `VideoWriteText` with a counter so the capture can record draw-call count; it does not change gameplay semantics or any expected result. `InitElementsGame` loads the original Pascal element definitions.

The production harness runs real LibZoo `zoo_oop_execute`, `zoo_board_shoot`, stat creation, damage, and sound queue code. `board_shoot.c` compiles the original `zoo_sound.c` queue under a private symbol and wraps it only to capture queue calls before delegating to that same implementation. The direct comparison therefore checks the actual resulting priority, playback flag, buffer cursor, duration, length, and sound bytes; it does not stub projectile success or state mutations. [`compare-oop-shoot-projectile.js`](../../pascal-compat/compare-oop-shoot-projectile.js) matched 4/4 cases and 248/248 fields. The full production runtime compatibility suite exited 0.

Reproduction:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopShootBoardOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

Exit code: **0**. The run compiled the Pascal engine and probe with Borland Turbo Pascal 5.5, executed four snapshots under DOSBox-X, rebuilt and passed the full runtime compatibility suite, and ran the D/DP comparator. TPC.EXE SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`. DOSBox-X 2026.10.01 executable SHA-256: `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`. Node `v22.19.0`; Python `3.13.7`; the production harness uses Android NDK Clang 18.0.3 from NDK 27.2.12479018.

## Provenance and limits

- Untouched reference files: `OOP.PAS` SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Production capture: `build/runtime-compatibility/board_shoot.wasm`, 36,765 bytes, SHA-256 `9EB4A6F86708F0FB9F125B1622FB574AEBC183FBF6F88C9C44A4BAC34708112C`; generated and not retained.
- Baseline local source commit `918dc3251b33c863ed200b62a5a72d82b5ef5f66`, tree `8b8133efc99334e43a158931fc6c074984a12a0a`. Probe and harness changes were working-tree additions at the time of execution and are pinned by their hashes in `latest_verification.json`.
- No source-defined gameplay behavior or oracle output was changed. The probe covers the selected four `#SHOOT` targets and EAST/FLOW directions; it does not claim the complete E2-05 command cursor/state matrix or compound interaction coverage. No clean-suite, E2-10 fixture, acceptance-case closure, or blocker-closure credit is claimed.
