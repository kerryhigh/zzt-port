# E2-05 OopPlaceTile direct differential

## Result

The direct compiled-Pascal comparison passed **261/261 cases and 2,088/2,088
fields**, with zero unexplained differences. It covers all 256 preexisting
destination color bytes for a Door, a nonzero incoming color that wraps through
Pascal's signed intermediate and byte assignment, the distinct Solid
choice-on-black color, same-element recoloring with zero and nonzero inherited
color, and the protected Player destination.

The comparison supplies D+DP+S evidence for frozen branch IDs
`E2-05-BR-OOP-0416`, `0419`, `0422`, and `0426`. It adds no acceptance ID or
integrated fixture. E2-05 remains open; dynamic element stat allocation at
`OopPlaceTile:430` remains unverified by this probe.

## Oracle and interventions

The probe invokes original `OopPlaceTile` directly for controlled target and
incoming `TTile` values. Since that routine is private to the Pascal unit, the
runner adds `OopPlaceTileProbe` as a public forwarding wrapper to the clean
verification staging copy of `OOP.PAS`. The wrapper calls the untouched routine
without changing its body or gameplay state. The root reconstruction source is
unchanged; its SHA-256 is
`d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`. The
instrumented staged `OOP.PAS` SHA-256 is
`3b7bfceedf2ead6abc062500ed0fa7933f375727b562db4085018183690995ef`.

`WorldCreate` initializes the element table. `BoardCreate` establishes a fresh
board for each row; each case then sets only the target tile and incoming tile.
`VideoWriteText` is replaced with a no-op capture stub because the routine's
screen write is outside this engine-state comparison. No reference gameplay,
color calculation, allocation, or output expectation was patched. The
source-defined expected color is checked independently before the production
comparison.

## Reproduction and evidence

The focused command exited 0 on 2026-12-01:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pascal-compat\verify.ps1 `
  -OopPlaceTileOnly `
  -PascalToolchain build\pascal-compat-run\Z `
  -DosboxExecutable <DOSBox-X 2026.10.01 executable>
```

The run used Turbo Pascal 5.5 (`TPC.EXE` in the locally staged toolchain) and
DOSBox-X 2026.10.01. The latter executable's SHA-256 was
`B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`. These
proprietary tools are external dependencies and are not included in the
repository. The command also ran `tools/runtime-compat/verify.ps1`; its full
production runtime suite exited 0.

Retained direct Pascal output:
[`2026-12-01-e2-05-oop-place-tile.out`](2026-12-01-e2-05-oop-place-tile.out)
(5,682 bytes, SHA-256
`14f45ff4c47aa1ff639134c43f81f9db9aeaa7a79427c6bde8f82e20f97658d7`). The
production differential capture was rebuilt from the shared LibZoo source and
stored in the ignored `build/runtime-compatibility/oop_label.wasm` file (68,270
bytes, SHA-256
`3e976c0b6379044f48f22a4333ef4a0c84439123e52575b986e5b3817cc9e9ec`). The
comparator checks every field in both the compiled-Pascal and production rows
against the source-defined expected matrix.

The probe directly exercises `OopPlaceTile`, not `OopExecute`'s `#PUT` parser,
blocked-destination push route, or dynamic-stat insertion. It therefore does
not replace the existing `#PUT` command and integrated gameplay requirements.
