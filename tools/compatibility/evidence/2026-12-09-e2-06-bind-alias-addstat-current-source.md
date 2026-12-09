# E2-06 current-source `#BIND` alias and `AddStat` reuse

## Result

The controlled alias/reuse trace passed against the current shared engine after later Pascal pointer-alias and stat-operation changes. Two fresh Turbo Pascal 5.5 captures were byte-identical and each direct Pascal/production comparison matched **172/172 fields**; combined, **2/2 traces and 344/344 fields matched**. The full production runtime compatibility suite passed with exit code 0.

The trace binds a source object to a follower that shares its script allocation, then reuses that allocation through `AddStat`. It compares stat count/order/fields, five logical alias relationships, the new tile element/color, and the 27 script bytes exposed through each of four stats. It compares alias identity and exposed contents, not numeric pointer values. The follower executes the replacement script and reaches cycle 7.

## Direct Pascal and production evidence

- Direct fixture: `tools/pascal-compat/BINDREUS.PAS`; actual routines: `OOP.PAS::OopExecute` / `#BIND` and `GAME.PAS::AddStat`.
- Direct Pascal outputs: each fresh session produced the pinned 513-byte capture, SHA-256 `699FB61629BD3B4632707F47D497E00682790846BA740DAE402779EBB904A1C4`. Both captures repeated byte-identically.
- Production comparison: `tools/pascal-compat/compare-oop-bind-reuse.js` calls the shared `zoo_oop_execute` and `zoo_stat_add` implementations. Each of the two traces matched 172/172 fields.
- Production-only runtime suite: one run, exit code 0.
- Oracle setup: the probe zeros seeded `TStat` records, then uses its recorded `New(IoTmpBuf)` and `GetMem` sequence. It captures the real Pascal calls without changing reconstructed gameplay semantics. No numeric DOS/host address is compared.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindReuseOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: 0. The current local source commit was `943862eb4c8c41939ec7dd10024b685a20e90221`, tree `b147c70d298046db04f0065dd975e1598d9e88eb`. Source hashes: `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `OOP.PAS` `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `BINDREUS.PAS` `27463F1CA395F639D8242E51ED0B22BA291EE113292AD33CE027D545A686D33B`; `zoo.c` `F0C9386219231DC27ED08A5769D3CED44F9CF8B9FE1E3C235E930C5A9EC55442`; `zoo_oop.c` `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`; `zoo_game.c` `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`.

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7. The production WASM capture `build/runtime-compatibility/oop_movement.wasm` was 288,917 bytes, SHA-256 `9E11CCDF1B7FA82F34ADD8C41B4F79EC155190804E4F7BBF5073F42A2D8804C0`.

This refresh supports E2-06-AC003/AC004 for this one controlled history only. E2-06 remains open: other allocation sizes and free histories, repeated binds, source/recipient removal, and board-change cleanup still require evidence. No new acceptance case, integrated fixture, E2-11 clean-suite, or blocker closure is claimed.
