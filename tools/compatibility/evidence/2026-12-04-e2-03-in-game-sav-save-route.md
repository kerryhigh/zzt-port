# E2-03 in-game `.SAV` save route

Date: 2026-12-04  
Evidence class: **D + DP**, with the prompt intervention described below  
Acceptance cases: E2-03-AC001 and E2-03-AC004 remain **partial**

## Direct compiled-Pascal route

`EDSAVE.PAS` calls the reconstructed `GameWorldSave('Save game:', SavedGameFileName, '.SAV')` routine with `IsSave=true` and an initial filename of `OLDNAME`. The staged `SidebarPromptString` supplies the accepted filename `SAVED`; the original `GameWorldSave` and `WorldSave` bodies run. The captured state is `SAVED ORIGINAL 1 1 1`: the name changed to `SAVED`, the world title stayed `ORIGINAL`, save mode stayed true, and each original save routine was entered once.

The Pascal source was copied into the verification staging area. The only behavior hook for this route supplies deterministic prompt text; call counters and output capture are instrumentation. No Pascal save or gameplay semantics were changed. Two fresh DOSBox-X sessions produced identical `.SAV` bytes and identical state output.

The reference source is the checked-in reconstructed Pascal baseline. `GAME.PAS` SHA-256 is `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`, as recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

- Saved-game file: 835 bytes, SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`.
- State output: `SAVED ORIGINAL 1 1 1`, SHA-256 `1050106E607F6F2F3201AEBBD2C184A4E4AACBA1CCB225877284702714B6D437`.
- The raw `.SAV` capture is pinned at [`EDSAVESAV.SAV`](../../pascal-compat/oracle-outputs/EDSAVESAV.SAV), and the verifier now rejects a changed direct-Pascal output.

## Production comparison

The production serializer harness builds the corresponding world through shared LibZoo APIs and writes it with `zoo_world_save`. The comparison matched **835/835 bytes**. The test setup preserves the same Pascal short-string assignment history: an initial 20-character title is assigned before the shorter `ORIGINAL` title, retaining the original stale tail. An early harness comparison differed at byte 38 because that setup history was missing; correcting the fixture made the direct comparison pass without changing oracle bytes or engine behavior.

The focused `tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly` run exited 0. Its production runtime suite and standalone serializer compatibility suite also exited 0. This is one save route, not full lifecycle coverage or E2-11 clean-suite credit.

## Toolchain and limits

- Borland Turbo Pascal 5.5 (`TPC.EXE` and `TURBO.TPL`, external and not redistributed).
- DOSBox-X 2022.09.0; two fresh direct-Pascal sessions.
- Node.js v22.19.0 and Python 3.13.7.
- The in-game filename prompt is controlled. This route does not verify the title-screen save/restore menu, surrounding gameplay timing, cancellation, or file-system failure branches.
- It adds no acceptance ID, integrated replay fixture, clean E2-11 run, or blocker closure. E2-03-AC001 and E2-03-AC004 remain partial.
