# E2-02 Pascal serialized-field source map

**Result:** source-backed mapping complete for the frozen field rows; compatibility coverage remains partial  
**Evidence:** S for the source classification, D/DP references for the existing valid-file samples  
**Acceptance change:** none; no acceptance case was added, removed, or closed

## Scope and method

The frozen source inventory has 87 stable Pascal record-field rows. An audit of the untouched `GAME.PAS`, `GAMEVARS.PAS`, and `EDITOR.PAS` save/load routines now maps every row to either a file representation or an explicit runtime-only classification. The generated, field-level mapping is [`serialization_field_audit.json`](../serialization_field_audit.json); regenerate it with `python tools/compatibility/generate_serialization_field_audit.py`.

The mapping is based on the concrete write operations in `BoardClose`, `WorldSave`, and `HighScoresSave`:

- `BoardClose` emits the fixed board name, RLE-encoded interior tiles, the raw `TBoardInfo`, the stat count, and raw stat records plus any script payload bytes.
- `WorldSave` emits the fixed header containing version, board count, and raw `TWorldInfo`, followed by each two-byte board length and its board payload.
- `HighScoresSave` writes the complete fixed `THighScoreList` record.
- `TCoord`, `TElementDef`, and `TEditorStatSetting` are runtime structures, not serialized records. `TWorld.BoardData` is a runtime pointer; its pointee bytes are written, but the pointer value is not.

The field IDs and acceptance inventory revision are unchanged. The mapping accounts for **87/87** field rows: **55** rows are represented in existing compiled-Pascal sample files and direct byte comparisons, **31** rows are explicitly runtime-only, and one `BoardData` row is a runtime pointer container whose pointee is serialized. The 55 rows link to the existing `.ZZT`, `.SAV`, `.BRD`, and `.HI` sample outputs and their checksums in the fixture manifest. These are whole-file or whole-record sample matches, not 55 independent boundary tests.

## Compatibility limits captured

The map records that `TBoard.Tiles` serializes only the 60×25 interior through RLE, and that `TBoard.Stats` serializes indices 0 through `StatCount` in order. `TWorld.BoardLen` is emitted as the two-byte per-board length word. These are encodings, not raw dumps of the containing `TBoard` or `TWorld` records.

`TStat.Data`, `unk1`, and `unk2` are physically copied as part of the raw Pascal `TStat` record. Script bytes follow the record for positive `DataLen`; a negative `DataLen` stores a shared-script reference to an earlier stat. The numeric pointer bytes for `Data`, `unk1`, and `unk2` depend on the DOS allocation history. Comparisons must preserve alias identity and script contents while following the checklist's nondeterminism contract for numeric host pointers.

## Status

Every persisted field row has a link to at least one valid source-produced sample and its direct production comparison. The broader field-boundary and malformed-file matrices required by E2-02-AC001 through AC005 remain incomplete. This map improves traceability only; it does not grant field-edge coverage, clean-suite credit, or blocker closure.

Reference source hashes used by the generated audit are recorded in its `oracle_source_sha256` object. No gameplay semantics or reconstructed Pascal source was modified for this audit.
