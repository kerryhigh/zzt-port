# E2-06 `TextWindowFree` / `AddStat` allocation lifetime — 2026-12-02

**Evidence:** direct compiled Pascal (**D**) and direct Pascal/production differential (**DP**). Supplemental evidence for E2-06-AC002, AC003, and AC004. Those acceptance cases remain partial.

## Result

Two fresh Turbo Pascal 5.5 sessions produced byte-identical 262-byte DOS-CRLF captures. The fixture covers 50-byte and 51-byte source blocks, a live `#BIND` alias, three 50-character TextWindow records, `TextWindowFree`'s descending `Dispose` sequence, and a following `AddStat` clone from the surviving alias. After the shared heap allocator fix, the direct Pascal/production comparison matched **98/98 fields** across both cases, including only boolean pointer-identity relations (never host pointer values), visible bytes, stat fields, and tile-under fields.

The first production comparison before the fix matched **95/98 fields**. In the 51-byte case, Pascal reused the first (lowest-address) adequate free record for `AddStat`; the then-current production allocator reused the older-released line-2 block instead. The three differences were exactly the clone/source and clone/line-1/line-2 identity booleans. The shared allocator now selects the first adequate free segment in address order for positive-size requests. Re-running the direct differential matches 98/98 fields. The separate zero-size allocation path is unchanged.

Seven existing allocator-sensitive D/DP comparators were rerun against the rebuilt shared-engine WASM and all passed, reusing their preserved byte-identical direct-Pascal captures:

- `#BIND` two-source reuse order: 2 traces, 602/602 fields.
- Fragmented `AddStat` first-fit: 51/51 fields.
- `#BIND` tail split and reuse matrix: 294/294 fields.
- Repeated `#BIND` target changes: 269/269 fields.
- Bound-stat removal: 78/78 fields.
- Bound alias and `AddStat`: 2 traces, 344/344 fields.
- Existing 50/51-byte TextWindow boundary: 14/14 fields.

The seven supplemental comparisons total **1,652/1,652 fields**. These production reruns do not create new direct Pascal sessions or acceptance cases. The focused shared runtime compatibility suite exited **0**. This is not the complete clean verification suite, an integrated replay, or a platform build.

## Controlled probe

`BINDWLF.PAS` compiles against the untouched reconstructed Pascal units in a fresh verification staging directory. It calls original `WorldCreate`, `BoardCreate`, `OopExecute`, `TextWindowInitState`, three `TextWindowAppend` operations, `TextWindowFree`, and `AddStat`. It sets a deterministic board/stat/script allocation history, supplies a no-op `VideoWriteText` callback, and captures numeric state and alias predicates. No reference gameplay routine is patched.

The production capture calls the shared `zoo_oop_execute`, `zoo_window_append_pascal`, `zoo_window_close`, and `zoo_stat_add` paths. The WASM test host uses the bounded allocator already used by the Pascal compatibility harness. The probe compares allocation identity only within each process and never compares numeric addresses.

Run the complete focused D/DP probe and runtime suite with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWindowLifetimeOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The command exited **0**. The resulting runtime capture was 256,876 bytes, SHA-256 `835F1D93EDF3B83E4382A4F463A3D8A6CDD6E1DDE966B246E37D80CFA39E5604`.

## Provenance and scope

- Untouched Pascal source manifest: `tools/compatibility/reference_source_hashes.sha256`, SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`.
- Local tested code/test commit: `58addb2e2eb00936aa2db9b8f4153d0eebe87601`, tree `373c6fe9faa743aa3896bb90a68b711dfffdcdec`.
- Published checkpoint: [`86004c8c3f82cd9c488637309233e0b555bf7430`](https://github.com/kerryhigh/zzt-port/commit/86004c8c3f82cd9c488637309233e0b555bf7430), with the same tree.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`.
- DOSBox-X 2022.09.0 file SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.

The 54 frozen acceptance cases, their denominators, integrated-fixture credit, clean-suite credit, and blocker count are unchanged. This probe closes no acceptance case and does not change the 2/11 Engine 2.0 blocker count. Other allocator histories, script alias patterns, and board cleanup/change paths remain open under E2-06.
