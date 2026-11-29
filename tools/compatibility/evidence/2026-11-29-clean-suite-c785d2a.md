# Clean full compatibility suite: 2026-11-29

## Run identity

- Result: **passed**, full runner exit code `0`.
- Tested local source revision: `c785d2a46b359879cbfacc6fda45af4d128beb6d`.
- Tested source tree: `721abc67c9a72ab61b63a7417ff33090bd38416f`.
- Published mirror of the tested source revision: `acb8863cbaad4f96151f04c69424553b1a64b1b5` in `kerryhigh/zzt-port`.
- Staging directory: `build/pascal-compat-verification` (generated and ignored).
- Command:

  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
  ```

  The actual DOSBox-X executable path is local to the machine and is intentionally omitted.

## Toolchain

- Borland Turbo Pascal 5.5 (`TPC.EXE` / `TURBO.TPL`), proprietary and excluded from the repository. `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2026.10.01, external and not redistributed. Executable SHA-256: `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.
- Node.js `v22.19.0`.
- Python `3.13.7`.

## Results

- Direct Pascal compile/run sessions: **167 passed** (64 standard probes and 103 standalone/fixture sessions).
- Pinned direct Pascal output files: **81/81 passed**.
- Configured direct Pascal-to-production comparisons: **87/87 passed**, zero failures. Focused child stages were run as part of the verification and are not double-counted in this configured invocation total.
- High-score comparisons: **1,606 direct comparison cases** passed, including **1,590/1,590** truncation lengths from 0 through 1,589, covering 2,528,100 bytes; the serialized high-score byte comparison had 1,590 matched bytes and zero differences.
- Serializer checks covered all 65,536 signed words and all 256 packed signed bytes; the clean run passed.
- The `Randomize` time-seed comparator passed **10/10** observed-time cases with six distinct seeds.
- Integrated E2-10 replay: **10/10** required fixtures, 238 checkpoints, 824,821 state-field comparisons, zero state-field differences, and 169 logical-cycle checkpoints covering 587,560 cycle-state fields.
- The injected-ammo negative control correctly reported its expected first divergence; the Pascal oracle output hash was unchanged.

### Integrated fixture counts

| Fixture | Checkpoints | State fields compared | Result |
|---|---:|---:|---|
| E2-10-F01 | 12 | 41,604 | Passed |
| E2-10-F02 | 12 | 42,414 | Passed |
| E2-10-F03 | 12 | 41,158 | Passed |
| E2-10-F04 | 12 | 41,940 | Passed |
| E2-10-F05 | 15 | 51,562 | Passed |
| E2-10-F06 | 126 | 438,702 | Passed |
| E2-10-F07 | 13 | 44,226 | Passed |
| E2-10-F08 | 17 | 58,328 | Passed |
| E2-10-F09 | 12 | 40,872 | Passed |
| E2-10-F10 | 7 | 24,015 | Passed |
| **Total** | **238** | **824,821** | **10/10 passed** |

The runner also exercised focused callback, title/abort lifecycle, and synthetic replay routes. Those runs do not increase the required ten-fixture completion count.

## Environment-dependent observations

DOSBox-X `SetTime` readback drifted by more than 0.50 seconds in six of the ten `Randomize` cases. The comparator now checks each direct Pascal result against the actual captured `GetTime` values before and after the call, while retaining the elapsed-time and distinct-seed assertions. This adjusts only the environmental oracle comparison; the reconstructed Pascal gameplay source and expected engine semantics were not changed.

The missing-current-board title route also exposed a stale 12-byte `Title screen` board-name buffer in Pascal when the serialized current-board record is absent. This is already documented as allocator-derived state in `2026-11-28-e2-02-missing-current-board-title-route.md`; it is excluded from defined-field equality and is not counted as a new unexplained comparable mismatch.

## Milestone effect

- Unexplained comparable mismatches: **0**.
- Acceptance inventory status changes: **0**.
- Release blockers closed by this run: **0**. Engine 2.0 remains **2/11** blockers closed; this successful clean run is not the final E2-11 release gate.
- The complete structured run record is in `tools/compatibility/latest_verification.json`; `COMPATIBILITY_PROGRESS.md` is regenerated from that record and the frozen acceptance inventory.
