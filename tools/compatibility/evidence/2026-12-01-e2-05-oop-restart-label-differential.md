# E2-05 targeted `RESTART` label differential

## Result

The focused compiled Turbo Pascal and production comparison passed **2/2 cases
and 12/12 fields**, with no unexplained differences. The sender uses a targeted
`VILLAIN:RESTART` message while the target object contains no `RESTART` label.
The unlocked target's script cursor resets to byte zero. A locked target is
still found by `OopFindLabel`, but `OopSend` leaves its cursor at byte 17.
This establishes the true `objectMessage = 'RESTART'` route at
`OOP.PAS:289`, including the existing target lock guard.

This maps one existing E2-05 source branch row. It adds no acceptance case,
integrated fixture, or release-blocker closure. Other label search and
`OopExecute` restart paths remain governed by their existing inventory rows.

## Oracle setup and intervention

The probe calls the public reconstructed-Pascal `OopSend` routine directly.
It uses `WorldCreate`, installs two controlled stat scripts, sets the target's
starting data position to 17, and runs the same send once with `P2=0` and once
with `P2=1`. It adds no hook to `OOP.PAS`; no gameplay semantics, reference
code, or expected oracle output were changed. The original reconstructed
`OOP.PAS` remains at SHA-256
`d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.

The production capture calls the shared implementation's real `zoo_oop_send`
and checks the same two resulting state rows. It does not substitute a model
for the source special case.

## Reproduction and pinned evidence

The focused command exited 0 on 2026-12-01 at local source commit
`25956ffa005152d464d66220fb0920ece069b4be`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pascal-compat\verify.ps1 `
  -OopRestartLabelOnly `
  -PascalToolchain build\pascal-compat-run\Z `
  -DosboxExecutable <DOSBox-X 2026.10.01 executable>
```

Turbo Pascal 5.5 compiled and ran the probe under DOSBox-X 2026.10.01. The
command also ran `tools/runtime-compat/verify.ps1`, which exited 0. The tools
are external dependencies and are not redistributed.

The retained 29-byte direct Pascal output is
[`2026-12-01-e2-05-oop-restart-label.out`](2026-12-01-e2-05-oop-restart-label.out),
SHA-256 `90d21743c356872493ff39e28957af77e0af7af01024ebcbce98031baf657f99`.
The non-redistributed production capture was
`build/runtime-compatibility/oop_label.wasm` (68,960 bytes, SHA-256
`77c55cf0ef152220f669b33613e730245c842d84c3cdda5bd22afe37d110d456`). The
comparator checks both captured rows against the direct Pascal bytes and the
expected source-defined lock outcomes.

This focused routine probe does not establish full `OopFindLabel` string
boundary behavior, duplicate-target iteration, parser behavior, or an
integrated gameplay fixture. It is not a clean-suite or E2-10 rerun.
