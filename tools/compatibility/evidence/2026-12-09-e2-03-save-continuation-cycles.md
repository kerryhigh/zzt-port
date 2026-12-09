# E2-03 save continuation cycles

## Scope

This is supplemental evidence for E2-03-AC001 and E2-03-AC004. It checks that the typed-key player-save routes return to the real gameplay loop and advance the same number of logical cycles in compiled Pascal and the shared production engine. It does not close either acceptance case, add an acceptance ID, count toward E2-10's integrated fixture corpus, or grant E2-11 clean-suite credit.

The direct probe enters the reconstructed `GamePlayLoop(false)` and exercises the actual `ElementPlayerTick` S-key branch, `GameWorldSave`, `WorldSave`, `PromptString`, and `InputReadWaitKey` routes. The accepted route saves `PLS.SAV`; accepted-empty and Escape routes do not save. The existing direct `.SAV` byte comparison and 16-field final-state checks are retained.

## Cycle capture

`tools/pascal-compat/verify.ps1` applies the capture hooks to ignored verification staging copies only. The hooks record `CurrentTick` after the original `Random(100)` initialization and increment a probe counter at the existing `CurrentStatTicked := 0` logical-cycle boundary. The reconstructed Pascal gameplay routines remain untouched. The probe initializes the player-only board and sets `TickSpeed`, `TickTimeCounter`, `SoundTimeCheckCounter`, and `TimerTicks` to zero with `UseSystemTimeForElapsed=false`.

The direct capture is 88 raw DOS text bytes and repeated identically in two fresh DOSBox-X sessions (SHA-256 `8B041BF7ADE2ADF457DF6290874D8563AF0D124D856ED65AF1FFE2AB7CE23056`). The checked-in [`EDSTCYC.OUT`](../../pascal-compat/oracle-outputs/EDSTCYC.OUT) vector uses LF line endings. The focused verifier compares normalized text, and compares the two raw direct captures byte-for-byte.

| Route | Pascal start → end `CurrentTick` | Pascal cycles | Production cycles |
|---|---:|---:|---:|
| Accepted typed name | 9 → 11 | 2 | 2 |
| Accepted empty name | 37 → 39 | 2 | 2 |
| Escape cancellation | 98 → 100 | 2 | 2 |

The initial phase differs by route, so the differential compares the relative `CurrentTick` advance modulo 420 and the cycle count, not absolute phase equality. Each route checks both that Pascal's tick delta equals its captured boundary count and that production completes that same number of cycles: 6/6 interval/count assertions over 3/3 routes in each replay. No actor other than the player is present in these route fixtures. The wrap branch is not reached by these three samples.

Production runs the real shared tick/UI/gameplay path. Its normalized gameplay input tape supplies `S` and the later `Q` at gameplay update boundaries. Prompt keystrokes are delivered through the production UI/input queue while the save prompt is active, so the filename editor consumes its own keys. This preserves the original save prompt handling without letting prompt characters leak into the gameplay tape. The separate production-only torch-resume assertion remains outside the direct differential.

## Result and limits

- D: two fresh compiled Turbo Pascal 5.5 captures repeat the same 88-byte output; two further fresh sessions match the pinned vector.
- DP: two production replay invocations each match all 3 routes and 6/6 logical-cycle interval/count assertions. The previously established `.SAV` and selected final-state comparisons continue to pass.
- P: the shared runtime compatibility suite and serializer suite pass in both focused invocations.
- S: source order places `CurrentTick := CurrentTick + 1` before the `CurrentTick > 420` wrap-to-1 check; this sample directly verifies the ordinary two-cycle path, not the wrap edge.
- Unexplained mismatches: 0. No acceptance status, integrated fixture count, clean-suite status, or blocker closure changes.

The comparison does not capture every field at each of the two boundaries, input polling counts, or the direct Pascal-only trailing `Q`/quit result. Those remain part of the broader E2-03 lifecycle matrix and integrated replay requirements. This is a focused continuation check, not a replacement for full per-cycle state snapshots.

## Reproduction

With the external Turbo Pascal 5.5 and DOSBox-X tools configured as described in the repository README, set `$dosbox` to the DOSBox-X 2022.09.0 executable and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -EditorSaveChangedOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable $dosbox
```

The focused command runs two fresh direct-Pascal sessions, checks the pinned `EDSTCYC.OUT`, runs the runtime and serializer suites, and passes the Pascal cycle fixture to the production replay comparator. Turbo Pascal 5.5 is proprietary and is not redistributed. DOSBox-X 2022.09.0 and the test toolchains are external dependencies.

Relevant untouched reference source: `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. The reference checkout and hashes remain recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).
