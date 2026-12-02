# E2-06 live `#BIND` alias across `WorldUnload` and reload

**Evidence class:** direct compiled Pascal (**D**) and direct Pascal/production differential (**DP**). Supplemental evidence for E2-06-AC001 through AC004. The acceptance cases remain partial.

## Probe and result

`BUNLD.PAS` calls the reconstructed Pascal `WorldCreate`, `WorldSave`, two `AddStat` operations, and the original `OopExecute` to create a live source/target script alias through actual `#BIND` dispatch. It then calls the original `WorldLoad` on the generated world file. `WorldLoad` itself invokes `WorldUnload` before it reads and opens the replacement world. The probe captures the alias, stat, tile, `DataLen`/`DataPos`, and indexed script-byte fields before unload, followed by the reloaded world/board state.

Two fresh Turbo Pascal 5.5 sessions produced identical **109-byte** DOS-CRLF captures (`BUNLD.OUT`, one row). The Pascal-generated 833-byte `UNLD.ZZT` fixture was also byte-identical in both sessions. The production capture consumes that exact fixture and invokes shared `zoo_world_create`, `zoo_stat_add`, `zoo_oop_execute`, and `zoo_world_load`/`zoo_world_close`. The differential matched **42/42 fields**: 16 live alias/stat/tile fields and 26 fields from the successfully reloaded board. No numeric pointer values are compared; alias identity is an in-process equality predicate. The direct capture is preserved in [`2026-12-02-e2-06-bind-world-unload.out`](2026-12-02-e2-06-bind-world-unload.out).

The test does not inspect or dereference script pointers after Pascal `WorldUnload` frees them. It checks the valid replacement board after the original load path has completed. This keeps freed-memory contents outside the comparison while verifying the in-scope unload/reload behavior.

## Instrumentation and reproduction

The only oracle interventions are a no-op `VideoWriteText`, controlled world/stat/script setup, output capture, and the generated `UNLD.ZZT` file. The original Pascal gameplay routines were not changed. The production capture calls the real shared routines; it does not substitute a behavioral model.

Run the focused direct Pascal, runtime, and differential suite with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWorldUnloadOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The command exited **0**. The shared runtime compatibility suite also exited **0**. The generated fixture and comparator are recreated by the command; no generated `.ZZT` is required in the repository.

## Provenance

- Untouched reconstructed Pascal manifest: `tools/compatibility/reference_source_hashes.sha256`, SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`.
- `BUNLD.OUT`: 109 bytes, DOS CRLF, SHA-256 `869BBBE62AECD4BFF383EEF121A90712D78B7146A55A599636340017BB9F4995`; two fresh sessions were byte-identical.
- Generated `UNLD.ZZT`: 833 bytes, SHA-256 `2C56BA79FEB1B17F9AFF6ED35804E1F2C9A22F10D3D0A068E0115CA83D1D3215`; two fresh sessions were byte-identical.
- Production WASM: `build/runtime-compatibility/oop_movement.wasm`, 260,855 bytes, SHA-256 `59A1F18EF0DE7BFD5DC4E5270FA4E84E1F6FFDC1C3CE2D59CF6C07462B56E18C`.
- Turbo Pascal: Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`.
- DOSBox-X: file version 2022.09.0; executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7.
- Tested local implementation/test commit: `35dca8f885df35eb5082dcb7e81f4a0e29154ac9`, tree `793063f2fda30c1790807d3193db3cb654fba2da`.
- Published checkpoint on [kerryhigh/zzt-port](https://github.com/kerryhigh/zzt-port/commit/f273faf6c8b38d9f23556b55c4967573f1e9235f), with the identical tree.

This is one controlled one-board alias/unload/reload history. It adds no acceptance ID, changes no status, and earns no full clean-suite or E2-10 fixture credit. Windows and Android builds were not rerun for this test-harness-only checkpoint. E2-06 and the Engine 2.0 milestone remain open.
