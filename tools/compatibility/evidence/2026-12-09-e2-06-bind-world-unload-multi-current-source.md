# E2-06 current-source two-board `WorldUnload` alias replay

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**), direct Pascal/production comparisons (**DP**), and production runtime compatibility suite (**P**). Supplemental to E2-06-AC001 through AC004; no acceptance status changes.

## Result

The existing active- and inactive-board shared-script alias routes were rerun on the current engine after the later alias and allocator work. The active-board `#BIND`/`WorldUnload` route matched 69/69 fields; the inactive-board route matched 42/42 fields. Two fresh direct Pascal sessions for each route repeated both their capture and Pascal-generated `.ZZT` fixture byte-for-byte. Concatenating the active capture followed by the inactive capture gives 303 raw bytes with SHA-256 `925c74ebdd67dbd13b567633851e7f89158e3162f6f2ddb85e9ed55d75425278`. Production runtime compatibility suite passed (exit 0). No unexplained mismatch was observed.

The current captures and worlds are byte-identical to the already checked-in oracle artifacts, so this record reuses those files instead of duplicating them:

- Active-board capture [`2026-12-02-e2-06-bind-world-unload-multi.out`](2026-12-02-e2-06-bind-world-unload-multi.out): 186 raw bytes, SHA-256 `66759ebf1d8d8afc2e49e627105645d9a27c6d4b1aa0e6031ab40155306d5e75`; fixture [`2026-12-02-e2-06-bind-world-unload-multi.zzt`](2026-12-02-e2-06-bind-world-unload-multi.zzt): 1,166 bytes, SHA-256 `ca0ba203ba8fe4c37d677e18947787de283afd08d28d23418394522f8388eb18`.
- Inactive-board capture [`2026-12-02-e2-06-bind-world-unload-inactive.out`](2026-12-02-e2-06-bind-world-unload-inactive.out): 117 raw bytes, SHA-256 `773222f6fc0f141b3619917db843fa53a23ab5b793d21b3c695787e7ed4726e4`; fixture [`2026-12-02-e2-06-bind-world-unload-inactive.zzt`](2026-12-02-e2-06-bind-world-unload-inactive.zzt): 1,268 bytes, SHA-256 `6ea5f9ab42f4163ec002f5ee3746660c1438c18a725eba4967dd296a87f068aa`.

## Reproduction and provenance

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWorldUnloadMultiOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

- Local source revision: `d4dca834ba2b07f991ae3d49aaab9ccf9e72947b`; tree `48b01c15ce669beb4ab9f6407c3a9f3c9a4eccfc`.
- Direct sessions control world/board/stat setup, `RandSeed := 0`, and `VideoWriteText`; the active route uses original `OopExecute` to establish an alias before reloading the two-board world. `WorldLoad` reaches original `WorldUnload`, then board changes reopen both records. The inactive route keeps board 1 active while board 0's record is unloaded/reloaded. No Pascal gameplay routines were modified; numeric pointer equality is excluded.
- Reconstructed `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; source hashes remain pinned in `tools/compatibility/reference_source_hashes.sha256`.
- Probes `BUNML.PAS`/`BUNMA.PAS` SHA-256 `7AA37B8D3E6BA0ECAC2B40FC5EE71B0A648EB3B1494E807E2F1D48D024DEF474` / `5383366A094CD6EC53088F77D1F8C7CA5570ECDFD52E52699595CFDC7B78FDFB`; comparators `compare-bind-world-unload-multi.js`/`compare-bind-world-unload-inactive.js` SHA-256 `10E1A8EC939ED5083ECC1F77E001F0690E5F605891E8E0E724ECFD70003344A9` / `84077EC178D611C22B307CBF6B59047037E4D3B5345A909F2005F0E8EBF58027`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 288,917 bytes, SHA-256 `9E11CCDF1B7FA82F34ADD8C41B4F79EC155190804E4F7BBF5073F42A2D8804C0` (ignored generated artifact).
- Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`; Python `3.13.7`.

This is a focused D/DP/P refresh, not the complete board-cleanup/allocation matrix. It adds no acceptance case, E2-10 fixture credit, E2-11 clean-suite credit, or blocker closure. Other board-cleanup and allocator histories remain open.
