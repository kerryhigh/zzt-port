# E2-06 current-source two-source FIFO `#BIND` reuse trace

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**), direct Pascal/production comparison (**DP**), and production runtime compatibility suite (**P**). Supplemental to E2-06-AC001 through AC004; all remain partial and E2-06 remains open.

## Result

The existing two-source FIFO bind/reuse history was rerun after the shared allocator's first-fit correction. Two fresh direct Pascal sessions emitted byte-identical 875-byte captures. The production comparator matched both captures across all 301 stat, tile, logical-alias, and script-byte fields (602/602 total). The runtime compatibility suite passed (exit 0), with no unexplained mismatch. This confirms the tested FIFO reuse order still matches the Pascal oracle on the current source; it does not establish the other allocator histories or close an acceptance case.

## Reproduction and capture

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindOrderOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The direct Pascal session 1 artifact is [`2026-12-09-e2-06-bind-order-current-source.out`](2026-12-09-e2-06-bind-order-current-source.out), 875 raw bytes, SHA-256 `99ba09a6bbc3d2e746926499de6fb91dd177f2f9624dd8b3c55c74b5356fc27a`. The runner checked session 2 byte-for-byte against session 1. The repository stores text artifacts using canonical LF line endings; the raw DOS capture was CRLF.

## Setup, source, and tools

- Local source revision: `2c600235e8dfbd7a638639199c208f0697face9f`; tree `ebcb4a2cb3cf9dc3abb3611892447dc5bceae469`.
- The probe controls world/board/stat setup, script allocation order, and a quiet `VideoWriteText` callback. Original Pascal `OopExecute` and `AddStat` execute unchanged. Two source objects bind the same target; a live alias observes the old target storage after ordered reuse. The captured followers execute the expected cycles 7 and 8. Comparisons use logical aliases, never numeric pointer addresses.
- Reconstructed `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `OOP.PAS` SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; see `tools/compatibility/reference_source_hashes.sha256`.
- Probe `BINDORDR.PAS` SHA-256 `318E72931AC8988A86B24458126E6443CE3E4191231714E9250464C6A6E4B8FA`; comparator `compare-oop-bind-order.js` SHA-256 `B309329170C3620E77D518A9E1ABD142F21F9B6E9E3C18B01E8E9D2727FE46E1`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 288,917 bytes, SHA-256 `9E11CCDF1B7FA82F34ADD8C41B4F79EC155190804E4F7BBF5073F42A2D8804C0` (ignored generated artifact). `zoo.c` SHA-256 `F0C9386219231DC27ED08A5769D3CED44F9CF8B9FE1E3C235E930C5A9EC55442`; `zoo_game.c` SHA-256 `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`; Python `3.13.7`.

This is one controlled FIFO history, not the full AC002 matrix. It adds no acceptance case, E2-10 fixture credit, or E2-11 clean-suite credit. Alternate free orders, malformed data lengths, exact exhaustion, and remaining cleanup histories stay open.
