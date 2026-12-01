# E2-08 Pusher/Duplicator complete sound-queue capture

## Result

The focused compiled-Pascal/production run passed with **12/12 Pusher and Duplicator routes** and **828/828 compared fields**, with zero differences. The capture now compares all 16 sound-buffer positions for each route. The earlier probe captured only eight positions, which omitted the fifth frequency/duration pair in the ten-byte Duplicator melody.

The 12 rows contain 60 active queue bytes total. Five Duplicator routes produce the ten-byte melody, one blocked Duplicator route produces a four-byte cue, and three Pusher routes produce a two-byte cue. Empty positions retain the oracle's `-1` sentinel. The new rows preserve the previous 61 fields exactly and append sound bytes 9 through 16; no gameplay code or acceptance IDs changed.

This is supplemental D/DP evidence for E2-08-AC003 and a re-capture of the existing E2-04 Pusher/Duplicator callback matrix. Both acceptance cases remain in their existing states. The run earns no clean-suite, integrated-fixture, or blocker-closure credit. Pusher/Duplicator interactions in full integrated gameplay and the remaining gameplay-wide sound producer ordering/timer boundaries remain open.

## Reproduction and provenance

Command (the local DOSBox-X executable path is intentionally redacted):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PusherDuplicatorTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

Exit code: **0**. The command compiled the unmodified reconstructed Pascal engine units, ran the direct `PUSHDUP.PAS` probe, rebuilt and ran the LibZoo runtime compatibility suite (exit 0), compared Pascal with the production callbacks, and matched the pinned oracle output. Direct probe count: **1**; direct D/DP differential invocations: **1**; routes: **12/12**; fields: **828/828**; active queue bytes: **60/60**.

The Pascal-side probe sets deterministic board state, calls the original `ElementDuplicatorTick` / `ElementPusherTick` callbacks, and prints state plus `SoundCurrentPriority`, `SoundIsPlaying`, queue length, and `SoundByte(1..16)`. `SoundByte` returns `-1` beyond `Length(SoundBuffer)`. The only oracle change was extending this output loop from 8 to 16 bytes. No reference gameplay routine was modified or substituted. The output is pinned at [`PUSHDUP-TICK.EXPECTED`](../../pascal-compat/PUSHDUP-TICK.EXPECTED).

The tested root revision before the probe-only changes was `1f63c5baaf21daee399c1479f7a9ccda695c6047` (tree `68f7529f67277c733e70926ddc7b4aba796a7984`). The LibZoo production callback source was unchanged. Reference source identity is also recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

| Component | Version / identity |
| --- | --- |
| Turbo Pascal | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | 2026.10.01; executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262AC94C7D11971D3` |
| Node.js | v22.19.0 |
| Python | 3.13.7 |
| Android NDK Clang | NDK 27.2.12479018 / Clang 18.0.3 |
| Oracle Pascal probe | `PUSHDUP.PAS`; SHA-256 `C51490BB2206AF6E7774FF8AFEB93AE0331847EA0AD2D8007B1A82995C59BD82` |
| Production comparator | `compare-pusher-duplicator-tick.js`; SHA-256 `B4110E86B1BF8A61704B7C90328C75ECB0FB46EF74231DFF961EB4F20630F8BC` |
| Production capture source | `oop_movement.c`; SHA-256 `0D1D29218C7BB9423CB3B5D4AD07F8C393BC14BC2B2D1779AA4F96CCBDD07C05` |
| Production capture WASM | `oop_movement.wasm`; 226,994 bytes; SHA-256 `AF86AF36F64426CA7C7EE3ECA2A46148FCEE265F4F3DF60CF1A9A2A99EE1BE76` |
| Pinned direct Pascal output | 2,348 bytes, 12 DOS CRLF rows; SHA-256 `411689A6C362285B179A0E46097E6B3CC8AE09CB33BB7975B570CCDF91AD25AB` |
| Reconstructed Pascal callbacks | `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `SOUNDS.PAS` SHA-256 `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378` |

Toolchain executables remain external and are not part of the repository.
