# E2-03 `AdvancePointer` source-to-production mapping

**Result:** source mapping completed by reusing existing direct compiled-Pascal and production differential evidence. This adds no probe run, acceptance ID, integrated fixture, or blocker closure.

## Source semantics

`GAME.PAS:147` defines `AdvancePointer` as `Ptr(Seg(address^), Ofs(address^) + count)`. `BoardClose` and `BoardOpen` call it while advancing through the board name, 60x25 RLE data, board-info record, stat records, and script bytes. The direct Pascal `BOARDENC.PAS` and `BRDALI.PAS` fixtures execute this helper inside those original routines; the evidence is for those captured paths, not every possible pointer value or increment.

## Shared production mapping

LibZoo does not reproduce Turbo Pascal segment:offset addresses. The corresponding file-buffer motion is handled by `zoo_io_mem_getc`, `zoo_io_mem_putc`, `zoo_io_mem_read`, `zoo_io_mem_write`, and `zoo_io_mem_skip` in `zoo_io.c`, called by the board serialization and parsing routines in `zoo_game_io.c`. Production bounds movement by the declared buffer length; host pointer values are not compared. This mapping is consistent with the Engine 2.0 nondeterminism contract.

## Reused D/DP evidence

- `2026-11-25-e2-02-pascal-boardclose-binary.md`: original Pascal `BoardClose`/`WorldSave` emitted a 289-byte `.BRD` payload and a 25,928-byte `.ZZT`; production matched the complete payload and world bytes.
- `2026-12-07-e2-02-forward-zero-alias.md`: original Pascal `BoardOpen` exercised the same cursor movement while reading controlled forward-alias records; the selected normalized state matched production.

The routine inventory classifies this as **D+DP+S**: direct compiled Pascal and direct production comparison are reused from the cited probes, and this record supplies the source-to-production mapping. The map is partial for captured serializer/parser paths. Segment:offset overflow, invalid pointer addresses, and other non-deterministic allocation histories remain governed by the existing checklist and do not create new release criteria here.

The mapping moves the source-routine audit from 186/223 to 187/223 mapped or scoped. E2-01 and E2-03 remain partial; the 59-case acceptance inventory and 10-fixture integrated corpus are unchanged.
