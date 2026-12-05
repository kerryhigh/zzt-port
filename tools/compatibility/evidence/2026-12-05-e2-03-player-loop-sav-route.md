# E2-03 — In-game player-loop `.SAV` route

Date: 2026-12-05  
Evidence class: **D + DP for serialized `.SAV` bytes only**  
Acceptance cases: E2-03-AC001 and E2-03-AC004 remain **partial**

## Compiled Pascal route

The staged probe uses the same defined `WorldCreate` -> `BoardCreate` initialization as the paired direct-save fixture, then runs the original `GamePlayLoop(false)`. Its first controlled input reaches the original `ElementPlayerTick` `S` branch, which calls `GameWorldSave` and `WorldSave`; the next input exits through the existing end-play prompt. The captured state is:

```text
PLAYER PLYSAVE ORIGINAL 1 1 1 100 30 12 2 1
```

This records the saved filename, world name, save flag, one `GameWorldSave` call, one `WorldSave` call, health, player coordinates, two input updates, and the accepted loop exit. The resulting `.SAV` is 835 bytes.

Two fresh DOSBox-X sessions produced identical state output and byte-identical `.SAV` files. The pinned raw captures are [`EDSTICK.OUT`](../../pascal-compat/oracle-outputs/EDSTICK.OUT), SHA-256 `5182B839980836955A79DBFD130DA17AB208947442CDF524D854D785E8E44A66`, and [`EDSTICK.SAV`](../../pascal-compat/oracle-outputs/EDSTICK.SAV), 835 bytes, SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`. The player-loop output is byte-identical to the paired direct `GameWorldSave` output.

`compare-game-save-gate.js` now compares this exact player-loop-produced file against the production `zoo_world_save` fixture; all **835/835 bytes** match. The focused verifier also compares the paired direct-save output through the same production serializer.

## Staging and source integrity

The verification script copies the reconstructed units into a disposable staging directory and restores every staged file in `finally`. The reference source files remain unchanged. Their recorded SHA-256 hashes are:

| Source | SHA-256 |
|---|---|
| `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| `ELEMENTS.PAS` | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| `INPUT.PAS` | `7B36FF4A6C3F607DB86BEF210A7ED8A924B25FAFA3ACB13C5553702CE933BCEA` |

The staged `InputUpdate` supplies only the deterministic `S`, then `Q` tape. The staged prompt supplies `PLYSAVE` and the affirmative end-play response. The probe disables hardware-time dependence and sound output. Added variables and counters capture the route and count calls; they do not replace the player tick, save routines, serializer, or loop. The reference gameplay semantics were not edited.

The first probe setup omitted `BoardCreate`; it changed the first encoded RLE count at byte offset 514 (`0` versus `12`) and is excluded. The setup now matches the paired defined board initialization, and the repeatable capture matches the paired Pascal file and production serializer.

## Verification and limits

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`; exit code **0**.
- Direct toolchain: Borland Turbo Pascal 5.5 and DOSBox-X 2022.09.0. Proprietary compiler/runtime files are external and are not part of the repository.
- The focused command also ran `tools/runtime-compat/verify.ps1` and `tools/serializer-compat/verify.ps1`; exit code **0**. The player-loop output was passed directly to the production serializer comparator and matched 835/835 bytes.
- **The production differential is limited to the serialized file bytes.** It does not compare production `GamePlayLoop` input dispatch, per-tick state, or the frontend's save-event timing against the Pascal loop. These cases remain part of the partial lifecycle matrix.
- An exploratory title-menu tape timed out before producing a valid oracle capture. It is excluded from this evidence and adds no pass or comparison.
- No acceptance case, integrated fixture, clean-suite credit, or blocker closure was added. The broader save/return transition matrix is still required.
