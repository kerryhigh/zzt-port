# E2-04 `ElementPlayerTick` key normalization

**Result:** supplemental direct Turbo Pascal and production comparison for the `UpCase(InputKeyPressed)` selector at `ELEMENTS.PAS:1407`. The selector's normalization matches across all 256 byte inputs. E2-04-AC001 remains partial.

## Capture and comparison

`KEYUPC.PAS` calls Turbo Pascal 5.5's built-in `UpCase(Chr(value))` for every input value from 0 through 255 and records each ordinal result. The production capture calls the exact `zoo_toupper` macro used by `zoo_e_player_tick` for the same values. The comparator checks input order and every returned byte.

- Direct Turbo Pascal sessions: **3/3 passed**.
- Production differential invocations: **3/3 passed**.
- Mappings compared per run: **256/256**.
- Aggregate mappings compared: **768/768**.
- Direct Pascal captures: **2,061 bytes**, repeated byte-identically; SHA-256 `ec19ad25f1cf102a36d6e90fc5a32c0ae44bdaa348e0a140b92d76f9d074a608`.
- Focused runtime suite: **3/3 passed** through `-PlayerBranchesOnly`.

The pinned capture is [`KEYUPC.OUT`](../../pascal-compat/oracle-outputs/KEYUPC.OUT). The command was run with Turbo Pascal 5.5 from `build/pascal-compat-run/Z` and DOSBox-X `2022.09.0`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PlayerBranchesOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

## Evidence boundary

This is **D+DP+S** for the byte-normalization operation and its source mapping. It does not invoke the full Pascal `ElementPlayerTick` for all keys and does not verify each dispatch arm. Existing direct evidence covers the P/B, T, S-save, and Q/Escape prompt/loop routes. H/F text-window actions, the `?` debug prompt, and key-slot interactions remain unresolved at the shared-engine/UI boundary. This adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure; the frozen branch row and E2-04-AC001 remain partial.

No Pascal gameplay source or production engine logic was changed. The only new production-side code is a test capture that applies the existing `zoo_toupper` macro to the same 256 byte inputs.
