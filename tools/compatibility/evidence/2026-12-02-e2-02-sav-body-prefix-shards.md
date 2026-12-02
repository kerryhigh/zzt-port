# E2-02 consecutive `.SAV` body-prefix shards

**Result:** passed for prefixes 512–1039 in two consecutive shards; the complete body-prefix matrix remains open  
**Evidence class:** D+DP  
**Acceptance change:** none; no E2-02 acceptance case is closed

## Run

The committed verifier was run as:

```powershell
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -EveryBodyPrefix -FirstPrefix 512 -LastPrefix 1023
```

For each prefix, the harness loads the source-generated 26,465-byte `HDSAVE.SAV` truncated to that exact length, captures the reconstructed Pascal `WorldLoad` state, and compares it with the shared production `zoo_world_load` path. Prefix lengths 512 through 1023 are consecutive and cover the beginning of the board-record body after the 512-byte header.

The direct Pascal result and production state matched for **512/512** prefixes. The run compared **1,733,120/1,733,120** state fields (3,385 comparable fields per prefix) and **392,960** source-prefix bytes. It excluded only `World.BoardLen[0]`, an internal buffer-length value that can differ when a malformed record is absent. There were **zero unexplained differences**. Two aggregate Pascal captures repeated byte-identically; their SHA-256 is `11e01e880f6b91a87ffd6432720dbee0dd4d99c46a3ea37ec4891f8ffec6b5dd`.

The source-generated save SHA-256 is `956ffd4165a10113f2b1c9fb9a396018bfa1eb59c566dffb612285f93eb41f37`. The Pascal source revision is `7328d468c239ea1020057ab6e139744704938623`. The recorded verifier, comparator, and `SAVBODY.PAS` hashes are in the machine-readable `body_prefix_sweep.verified_shards` record in [`serialization_fixture_manifest.json`](../serialization_fixture_manifest.json).

The adjacent **1024–1039** shard was then run with source revision `3528dc4b1e6e2739ad523e18e521333f05ebf37c`. All **16/16** prefixes matched across **54,160/54,160** comparable state fields and **16,504** source-prefix bytes, again with zero unexplained differences. The two fresh-session Pascal captures were byte-identical (SHA-256 `776c71e5d99a8b8483f57a49c5b36252979dd3c0a895757715a8ceb66ffef796`). This shard used three DOSBox-X sessions for source compile/generation and the two capture passes.

Across both adjacent shards, **528/528** prefixes (512–1039) matched, covering **1,787,280/1,787,280** comparable state fields and **409,464** prefix bytes over **68** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The run used Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`), DOSBox-X 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`), and the committed production WebAssembly harness (SHA-256 `4bd2164a38d1277d8de24efe9b0ba276a73dd1c6dcbc5c31d9ed538351e1f383a`). The 65 DOSBox-X sessions include source compile/generation and two fresh Pascal capture passes over 32 batches each.

## Oracle interventions

The verifier patches only the staged `GAME.PAS` DisplayIOError modal acknowledgement so an unattended malformed-file probe can return. `SAVBODY.PAS` seeds the eight `Board.Stats[0]` fields left uninitialized by `BoardCreate` to zero to match the production harness's controlled allocation. `WorldLoad`, `WorldUnload`, `BlockRead`, `BoardOpen`, and all serializer semantics are compiled from the untouched reconstructed Pascal source.

The first marker-only attempt captured all 16 rows in its Pascal-A pass but never reached the end marker because DOS command flow returned from a nested batch invocation without `CALL`; it produced no Pascal-B capture or production comparison. The runner now invokes each batch with `CALL`, waits for the end marker, and checks the completed row count after the batch. The passing result above was rerun with that correction and the source hashes recorded in the manifest.

## Remaining work

The source fixture contains **25,953** strict prefixes from byte length 512 through 26,464. These shards verify 528 of them; **25,425** remain. The checked-in verifier can generate a full sweep or additional non-overlapping shards. Full-world `.ZZT` truncation, the remaining malformed/trailing-data classes, and the four-format serialized-field fixture matrix also remain open. This result adds no clean-suite, integrated-replay, acceptance-case, or blocker-closure credit.
