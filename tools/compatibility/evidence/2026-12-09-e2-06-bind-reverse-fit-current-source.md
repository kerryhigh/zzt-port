# E2-06 current-source reverse free-order first-fit differential

## Result

The reverse-release-order fragmented `AddStat` trace passed against the current shared allocator. Two fresh direct Turbo Pascal 5.5 sessions emitted byte-identical 138-byte captures. Production matched all **51/51** compared stat, tile, allocation-identity, and script-byte fields. The shared runtime compatibility suite passed (exit code 0).

The controlled history allocates 24-, 12-, 48-, and 16-byte blocks, leaving both guards live so the free blocks remain separate. It frees the later 48-byte stat first and the earlier 24-byte stat second. A 20-byte request is then made before a 40-byte request. Pascal selects the lower-address 24-byte block despite its later release, and the 40-byte request takes the remaining 48-byte block. The comparison checks logical allocation identity and visible bytes through live stats; it does not compare numeric pointer values.

## Oracle and comparison

- Direct fixture: [`BINREV.PAS`](../../pascal-compat/BINREV.PAS), calling the original `AddStat` and `RemoveStat` routines.
- Captures: [`run 1`](2026-12-09-e2-06-bind-reverse-fit-1.out) and [`run 2`](2026-12-09-e2-06-bind-reverse-fit-2.out); both are 138 bytes with SHA-256 `E76BAB82D612B317F3AB0BD20EAB4DC2DA7EC56160E542000BA82430622402B1`.
- Comparator: [`compare-stat-bind-fit.js`](../../pascal-compat/compare-stat-bind-fit.js) in `--reverse` mode; 1/1 production comparison matched 51/51 fields.
- Production runtime compatibility suite: one run, exit code 0.
- `GAME.PAS` and `zoo_game.c` were unchanged by this probe. No engine behavior or Pascal reference semantics were modified.

## Reproduction and scope

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindFitOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The focused verifier also reruns the original 24-byte-then-48-byte release trace. Direct setup fixes the block sizes, guards, free order, and request order. `VideoWriteText` is replaced with a no-op capture hook; the actual Pascal allocation and stat operations execute unchanged. The frozen inventory remains at 58 cases. E2-06-AC001 through AC004 remain partial; this supplemental trace adds no acceptance ID, integrated fixture, clean-suite credit, or blocker closure. Other release histories, allocation boundaries, alias lifetimes, and cleanup paths remain open.
