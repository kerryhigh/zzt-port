# E2-02/E2-03: zero-length missing-board open under controlled heap histories

**Date:** 2026-11-28 (America/Chicago)  
**Evidence:** the controlled heap observation below is direct compiled Pascal (**D**) only; a separate narrow control-flow comparison adds supplemental **D/DP** evidence. Neither is a clean-suite pass gate or integrated-fixture credit.  
**Inventory:** existing E2-02-AC001/AC003 and E2-03-AC001/AC004 only. The frozen inventory remains at 54 cases; no acceptance ID or fixture was added or closed.  
**Diagnostic source:** [`MISSOPEN.PAS`](../../pascal-compat/MISSOPEN.PAS); runner: [`inspect-missing-board-open.ps1`](../../pascal-compat/inspect-missing-board-open.ps1).  
**Reference source:** reconstructed `GAME.PAS` is unchanged (SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`); all recorded oracle source hashes remain in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).  
**Input fixture:** `FULLFILE.ZZT`, 1,649 bytes, SHA-256 `82a6352e96c1cbe5f09f1f23bdc5696b9e63445191fb38159240b57e6ae22cdf`; it declares 15 boards and contains only valid board 0.

## Procedure and result

The probe initializes `WorldCreate`, sets boards 1 through `MAX_BOARD` to `nil`/zero length, loads `FULLFILE.ZZT` through original `WorldLoad`, then calls original `BoardOpen(1)`. Before the call it records the loaded board count, current board, missing board length, and whether `GetMem(0)` returned a non-`nil` pointer. After the call it records `CurrentBoard`, `StatCount`, one tile, stat 0 coordinates, and `TimeLimitSec`. `VideoWriteText` is replaced by a no-op capture boundary only; the original load and board-open routines are unchanged.

The runner compiled the probe in a separate Turbo Pascal 5.5 session, then executed it in five fresh DOSBox-X 2026.10.01 sessions. It retained and filled a heap block before world initialization using these sizes and byte patterns: 0/unused, 64/`A`, 256/`B`, 1,024/`Z`, and 4,096/`Q`. Each run reported:

```text
pre 15 0 0 1
opened 1 0 0 0 0 0 0
```

Thus `BoardOpen(1)` returned and set `World.Info.CurrentBoard` to 1 in all five measured histories. Its sampled fields were zero in all five. These five runs are **not** a direct differential and do not prove that other DOS heaps or the complete title/gameplay startup path produce the same bytes.

## Compatibility interpretation

Original `BoardOpen` reads from `World.BoardData[1]` without checking `World.BoardLen[1]`; the record has length zero. Those sampled values come from memory outside the serialized record and are not portable compatibility values. Production must keep empty-record handling defined and must not read host memory outside a buffer to imitate accidental Pascal heap contents. Pointer identity and those out-of-record bytes receive no equality credit. The bounded test narrows the existing question but does not close E2-02 or E2-03 and does not change their acceptance criteria.

The five-run output is available in the ignored build directory at `build/missing-board-open-diagnostic/results.json` (2,944 bytes; SHA-256 `3eebfcc541f9da2d80e7fd048f65245c624280c5e8880531de0604e4e7e207fb`). It records the exact probe and fixture hashes, DOSBox-X version and executable hash, heap-fill cases, and per-session snapshots. The DOSBox-X executable SHA-256 was `b8d6a5d0fb7c6c3bb4ce18bb3e306eed77f0865b898e262322ac94c7d11971d3`. Turbo Pascal and DOSBox-X are external and are not redistributed.

Reproduce after the clean verifier has generated `FULLFILE.ZZT`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/inspect-missing-board-open.ps1 `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -FixturePath 'build/pascal-compat-verification/FULLFILE.ZZT' `
  -DosboxExecutable '<DOSBox-X 2026.10.01 executable>'
```

## Supplemental direct production control comparison

The serializer harness now optionally consumes a completed Pascal `MISSOPEN.PAS` output record and the exact `FULLFILE.ZZT` fixture:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1 `
  -PascalMissingTrailingOpenOutput 'build/pascal-compat-run/Z/D205201.DON' `
  -PascalMissingTrailingOpenFixture 'build/pascal-compat-verification/FULLFILE.ZZT'
```

This focused invocation passed on 2026-11-28 (exit code 0). The direct Pascal record confirms that the `BoardOpen(1)` procedure returned and set `CurrentBoard=1`; production `zoo_board_open(1)` returned success (`0`) and also set `CurrentBoard=1`. The comparator checks only those two deterministic control outcomes. It does not compare the Pascal procedure to a Pascal return code, and it reads no production tile, stat, or timer bytes from the zero-length record. The captured heap samples above remain D-only; this narrow comparison is supplemental D/DP, receives no clean-suite differential count, does not close any acceptance case, and does not cover the full `GameTitleLoop`/`BoardChange` transition path.
