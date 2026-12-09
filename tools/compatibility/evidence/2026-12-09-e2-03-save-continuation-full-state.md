# E2-03 save continuation full-state snapshots

## Scope

This is supplemental direct-Pascal and production differential evidence for E2-03-AC001 and E2-03-AC004. It extends the three typed-key player-save routes with full snapshots at the start, after the first logical cycle, and after the save prompt has returned and the second logical cycle has completed. It adds no acceptance ID, does not add an E2-10 integrated fixture, earns no E2-11 clean-suite credit, and does not close either acceptance case or blocker.

The routes are accepted name (`PLS`), accepted empty name, and Escape. The reconstructed `GamePlayLoop(false)`, `ElementPlayerTick`, `GameWorldSave`, `WorldSave`, `PromptString`, and `InputReadWaitKey` paths execute in the compiled Pascal reference. Production runs the same player-save interaction through the shared gameplay tick, UI and serializer path. The pre-existing accepted `.SAV` byte comparison remains enabled.

## Capture and comparison

`tools/pascal-compat/verify.ps1` adds the snapshot writer and deterministic hooks only to ignored staging copies used for this probe. It does not edit reconstructed Pascal gameplay semantics. The compiled reference writes nine snapshots to [`EDSTSTA.OUT`](../../pascal-compat/oracle-outputs/EDSTSTA.OUT):

| Route | Initial | After first cycle | After save route and second cycle |
|---|---|---|---|
| Accepted `PLS` | `P/9` | `C/91` | `F/9` |
| Accepted empty name | `P/10` | `C/101` | `F/10` |
| Escape | `P/11` | `C/111` | `F/11` |

Each snapshot contains 3,410 state fields: world and game values, all stat slots and script aliases/data, scheduler state, all 62×27 board cells, RNG words, sound state/buffer, and saved-name bytes. The pinned fixture is 64,686 bytes with SHA-256 `633C716FEC7603F0EA43A4B7B0C35BF712A4DEF204B8FB19D463F6C70DC0E620`. Two fresh DOSBox-X sessions produced byte-identical direct captures, and both matched the pinned rows after line-ending normalization. The pinned output uses LF line endings; DOSBox-X's session files use DOS line endings.

The production comparator reports the first different checkpoint and field with the field name and two neighboring fields on each side. This run had no divergence. Across nine snapshots, 30,690 values were present and 30,672 comparable values matched. The 18 process-seeded RNG words (low and high word for each snapshot) were excluded under the existing nondeterminism contract. Each of the nine `CurrentTick` values was compared as a modulo-420 delta from that route's own initial snapshot, rather than as an absolute process-dependent phase. No other state fields were skipped.

Both sides use a fixed 24-hundredth logical clock sample for this zero-speed save route. The direct probe sets the player-only board and zero-speed scheduler state, and its staged `InputUpdate` supplies normalized gameplay input; the real filename prompt still consumes prompt keystrokes through its original route. Sound setup matches the source (`enabled=false`, priority `-1`, duration counter `1`). The production harness uses the same clock sample and normalized `S`/`Q` gameplay tape, with filename input queued through the UI prompt path. The fixed clock and input tape are explicit environmental controls, not changes to game rules.

## Result

- **D:** two fresh Turbo Pascal 5.5 sessions repeated the full-state output byte-for-byte and matched the pinned oracle vector.
- **DP:** one focused production replay matched 9/9 snapshots and 30,672/30,672 comparable state fields. The retained route checks also matched 3/3 save outcomes, 48/48 selected final-state fields, 3/3 cycle deltas, and the accepted 835/835-byte `.SAV` output.
- **P:** the runtime compatibility suite and serializer compatibility suite each passed once in the focused verification.
- **S:** the staging writer samples the real gameplay-loop cycle boundary; source order increments `CurrentTick` before the `> 420` wrap check. The tested routes do not reach that wrap edge.
- **Unexplained mismatches:** 0.

The scope is still three player-only routes at `TickSpeed=0`. This does not test nonzero-speed save continuation, `CurrentTick` wrap, input-poll counts, the direct-Pascal-only trailing `Q`/quit outcome, continued gameplay beyond the second cycle, or the broader save/restore and title lifecycle matrix. Those remain under E2-03's existing acceptance criteria. No E2-10 fixture, clean-suite result, acceptance closure, or blocker closure is claimed.

## Reproduction

With Turbo Pascal 5.5 and DOSBox-X configured as described in the README:

```powershell
$dosbox = 'C:\path\to\dosbox-x.exe'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -EditorSaveChangedOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable $dosbox
```

The focused run uses Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X file version `2022.09.0` (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Android NDK `27.2.12479018` / Clang `18.0.3`, Node `v22.19.0`, Python `3.13.7`, and PowerShell `7.6.9`. The command exited 0.

Reference `GAME.PAS` and `ELEMENTS.PAS` remain untouched; their SHA-256 hashes are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256). The tested implementation and harness checkpoint is local commit `a0e8dc8b36020cb2d4725c78bed58ef15dad35ee`, tree `62b8078aa0428751cd208899176945990462e295`; the equivalent published commit is [`aa0b42b98f01c9d29712a4967e2159ca7311b9ba`](https://github.com/kerryhigh/zzt-port/commit/aa0b42b98f01c9d29712a4967e2159ca7311b9ba). The connector fetch confirmed the commit and read the pinned fixture from `main` byte-for-byte.
