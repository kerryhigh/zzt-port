# E2-02 consecutive `.ZZT` file-prefix shards

**Status:** supplemental D/DP evidence only; E2-02 remains open at 0/5 acceptance cases. No acceptance IDs were added, no clean-suite credit was claimed, and no integrated-replay credit was claimed.

**Engine source revision:** `dc482a2e409b511509e7136a502529b27e0da820`  
**Verification harness revision:** `7d98bcfe7960e9c0259c6ffc7ef04db6d38d5c3d`  
**Source fixture:** compiled Pascal `WorldLoad('DEMO', '.ZZT', false)` followed by original `WorldSave('HDWORLD', '.ZZT')`; 26,465 bytes, SHA-256 `b54610b5a52b125fa3083f38f6beec1cf2178655575fc0d60e999e2659253831`.

## Shard 1: prefixes 0-511

The compiled reconstructed Pascal `WorldLoad` and shared production `zoo_world_load` were each run against every strict file prefix from the empty file through byte 511. The Pascal capture recorded the Boolean load result and the resulting world, board, stat, and tile state. The production differential compared the load success/refusal result and all corresponding state fields. `World.BoardLen[0]`, a private in-memory buffer length, was excluded from field equality.

All **512/512** prefixes matched in two fresh DOSBox-X captures. All **1,733,120/1,733,120** comparable state fields matched, covering **130,816** total input-prefix bytes; the captures were byte-identical (SHA-256 `91a005b9a747d5aeeeb88e340b4bf1a2dfa8b9c405b3e5bb517181a1100b09cc`). There were zero unexplained differences across **66** successful DOSBox-X sessions. For malformed headers, the comparison establishes the same load success/refusal outcome and resulting defined state; the Pascal API returns a Boolean, so it does not expose a matching numeric production error code.

The only oracle source intervention was the existing staged `GAME.PAS` DisplayIOError acknowledgement hook, which allows unattended malformed-file probes to return. The original `WorldLoad`, `WorldUnload`, `BlockRead`, and serialization semantics were compiled from the untouched reconstructed source. The probe seeded the same source-uninitialized `Board.Stats[0]` fields used by the production harness; this setup is recorded in the run summary.

## Reproduction and toolchain

```powershell
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 0 -LastPrefix 511
python tools\compatibility\record_zzt_file_prefix_shard.py build\pascal-zzt-body-boundaries-20261202-155956-625-cee6a33ed2884031898f73d9c2e320ca\zzt-body-boundaries-summary.json
python tools\compatibility\generate_progress.py
```

Turbo Pascal 5.5 compiler SHA-256: `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; runtime SHA-256: `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`. DOSBox-X executable SHA-256: `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`. Production WebAssembly harness SHA-256: `4bd2164a38d1277d8de24efe9b0ba276a73dd1c6dcbc5c31d9ed538351e1f383a`. The per-run verifier, comparator, probe, reference source hashes, and session records are captured in `serialization_fixture_manifest.json`.

## Remaining work

This generated fixture has **26,465** strict prefixes, from 0 through 26,464. This first shard verifies **512/26,465**; **25,953** remain for the `.ZZT` file-prefix sweep. Full E2-02 still requires the frozen four-format serialized-field and malformed/error-boundary coverage. This supplemental matrix does not close E2-02.
