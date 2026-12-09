# E2-06 current-source fragmented first-fit allocation differential

## Result

The fragmented `AddStat` free-block trace passed against the current shared allocator. Two fresh direct Pascal sessions emitted byte-identical captures, and the production comparison matched **51/51 stat, tile, reuse-identity, and script-byte fields**. The full production runtime compatibility suite passed with exit code 0.

The controlled history allocates 24-, 12-, 48-, and 16-byte script blocks. The 12- and 16-byte guards keep the free blocks separate. It removes the 24-byte stat and then the shifted 48-byte stat; a 40-byte request must skip the undersized block and reuse the 48-byte block, while a later 20-byte request must reuse the 24-byte block. The probe compares logical allocation identities and bytes through live aliases, not numeric pointer values.

## Oracle and comparison

- Direct fixture: `tools/pascal-compat/BINFIT.PAS`, using the real Pascal `AddStat` and `RemoveStat` routines.
- Both fresh Pascal captures are 138 bytes and match the pinned [`2026-12-02-e2-06-bind-fit.out`](2026-12-02-e2-06-bind-fit.out) exactly, SHA-256 `A3BD5EBE834F87CCF1BEE0217FFAFE848D9BB4AA0F7A27785EDA059D2A2EC3D9`.
- The direct comparator uses `tools/pascal-compat/compare-stat-bind-fit.js` and the current production `zoo_stat_add`/stat heap implementation. It matched all 51 configured fields.
- Production-only runtime suite: one run, exit code 0.
- Oracle setup controls the initial allocation graph and tile colors; the reconstructed Pascal gameplay and allocator routines were not modified. No host or DOS pointer address is compared.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindFitOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: 0. Current local source commit `72d790983a234e6e9124ac9db43c66771c4dd342`, tree `1632589a9a77907dec1d7844b043156607669ce5`. `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `BINFIT.PAS` `C16C64C6E0DFDD8D5EEA35006F9EA64726B0E2018BF8A6F8600D3749A59E98AB`; `compare-stat-bind-fit.js` `BDDB7ED42C7234E8C2CAE1C4F00EC6BEE288473B5061E826BD4B243446392A49`; `zoo.c` `F0C9386219231DC27ED08A5769D3CED44F9CF8B9FE1E3C235E930C5A9EC55442`; `zoo_game.c` `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`.

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7. The production WASM capture `build/runtime-compatibility/oop_movement.wasm` was 288,917 bytes, SHA-256 `9E11CCDF1B7FA82F34ADD8C41B4F79EC155190804E4F7BBF5073F42A2D8804C0`.

This is one controlled free-block order only. It adds no acceptance case, integrated fixture, E2-11 clean-suite credit, or blocker closure. Other allocator sizes/histories and cleanup routes remain mandatory for E2-06.
