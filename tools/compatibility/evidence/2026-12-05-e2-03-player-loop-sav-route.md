# E2-03 — In-game player-loop `.SAV` route

Date: 2026-12-05  
Evidence class: **D + DP for serialized `.SAV` bytes only**  
Acceptance cases: E2-03-AC001 and E2-03-AC004 remain **partial**

## Compiled Pascal route

The staged probe uses the same defined `WorldCreate` -> `BoardCreate` initialization as the paired direct-save fixture, then runs the original `GamePlayLoop(false)` for three deterministic prompt outcomes. Each route starts with `SavedGameFileName=OLDNAME`, reaches the original `ElementPlayerTick` `S` branch, and then exits through the existing end-play prompt:

```text
PLAYER-ACCEPT PLYSAVE ORIGINAL 1 1 1 100 30 12 2 1
PLAYER-EMPTY OLDNAME ORIGINAL 1 1 0 100 30 12 2 1
PLAYER-CANCEL OLDNAME ORIGINAL 1 1 0 100 30 12 2 1
```

The accepted `PLYSAVE` route calls `GameWorldSave` and `WorldSave` once and creates an 835-byte `.SAV`. An accepted empty name and Escape each call `GameWorldSave` once but do not call `WorldSave`; both preserve `OLDNAME` and create no file. All rows record the world name, save flag, health, player coordinates, two input updates, and accepted loop exit.

Two fresh DOSBox-X sessions produced identical three-route state output and byte-identical accepted `.SAV` files. The pinned raw capture [`EDSTICK.OUT`](../../pascal-compat/oracle-outputs/EDSTICK.OUT) is 155 bytes, SHA-256 `25D3CFDE74E73FD66DF0191EC4379694D193FA89ED952B060A9DF01F928F5FFE`. The accepted file [`EDSTICK.SAV`](../../pascal-compat/oracle-outputs/EDSTICK.SAV) is 835 bytes, SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`. Its accepted route is byte-identical to the paired direct `GameWorldSave` output.

`compare-game-save-gate.js` now compares this exact player-loop-produced file against the production `zoo_world_save` fixture; all **835/835 bytes** match. The focused verifier also compares the paired direct-save output through the same production serializer.

## Staging and source integrity

The verification script copies the reconstructed units into a disposable staging directory and restores every staged file in `finally`. The reference source files remain unchanged. Their recorded SHA-256 hashes are:

| Source | SHA-256 |
|---|---|
| `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| `ELEMENTS.PAS` | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| `INPUT.PAS` | `7B36FF4A6C3F607DB86BEF210A7ED8A924B25FAFA3ACB13C5553702CE933BCEA` |

The staged `InputUpdate` supplies only the deterministic `S`, then `Q` tape. The staged save prompt supplies `PLYSAVE`, an accepted empty name, or Escape; the end-play prompt accepts the return. The probe disables hardware-time dependence and sound output. Added variables and counters capture the route and count calls; they do not replace the player tick, save routines, serializer, or loop. The reference gameplay semantics were not edited.

The first probe setup omitted `BoardCreate`; it changed the first encoded RLE count at byte offset 514 (`0` versus `12`) and is excluded. The setup now matches the paired defined board initialization, and the repeatable capture matches the paired Pascal file and production serializer.

## Verification and limits

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`; exit code **0**.
- Direct toolchain: Borland Turbo Pascal 5.5 and DOSBox-X 2022.09.0. Proprietary compiler/runtime files are external and are not part of the repository.
- The focused command also ran `tools/runtime-compat/verify.ps1` and `tools/serializer-compat/verify.ps1`; exit code **0**. The player-loop output was passed directly to the production serializer comparator and matched 835/835 bytes.
- The production UI prompt regression covers accepted, empty, and Escape outcomes through shared `zoo_ui_save_world`; the production file differential is limited to the accepted serialized `.SAV` bytes (**835/835**). It does not compare production `GamePlayLoop` input dispatch, per-tick state, or frontend save-event timing against the Pascal loop. Those transitions remain part of the partial lifecycle matrix.
- An exploratory title-menu tape timed out before producing a valid oracle capture. It is excluded from this evidence and adds no pass or comparison.
- No acceptance case, integrated fixture, clean-suite credit, or blocker closure was added. The broader save/return transition matrix is still required.

### Published checkpoint provenance

The three-route probe and pinned oracle output are in local source commit `6892310e3b9cb1726910044a4918d8d10e6a2c55` (tree `1e71f154972fb3c9fb43cfacda933a108414c997`), published as [GitHub commit `68a11018c2ff4d927b9754fce151330b6d2c4e8d`](https://github.com/kerryhigh/zzt-port/commit/68a11018c2ff4d927b9754fce151330b6d2c4e8d) with the same tree and mapped parent `dfc9747a7976947f32821bc582bebe89c1d348c4`.
