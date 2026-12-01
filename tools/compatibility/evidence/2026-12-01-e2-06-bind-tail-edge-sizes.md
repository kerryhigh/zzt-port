# E2-06 `#BIND` allocation edge sizes — 2026-12-01

**Evidence:** direct compiled Pascal (**D**) and direct Pascal/production comparison (**DP**). E2-06-AC002, AC003, and AC004 remain partial.

## Result

The existing `BINDTAIL.PAS` probe now runs request sizes **0, 1, 26–70, and 255** in two fresh Turbo Pascal 5.5/DOSBox-X sessions. Each session produced 48 DOS-CRLF rows and the captures were byte-identical. Each direct trace was compared with a separate fresh production WASM execution through `zoo_oop_execute` and `zoo_stat_add`: **48/48 sizes per run and 288/288 relationship fields total** matched.

The new edge rows are:

```text
T0 1 1 0
T1 1 1 0
T255 0 0 0
```

The fields are scenario, whether the first `AddStat` reused the freed small source block, whether the second allocation landed at the first allocation's requested tail position, and whether it reused the original large source block. No numeric pointer or segment values are compared. In this controlled history, size zero aliases the freed small block without consuming it: the following 63-byte allocation returns the same logical address. Size one reuses the small block and the follow-up begins one byte later. Size 255 reuses neither captured source block.

The first differential exposed a production mismatch at size zero: Pascal reported small-block reuse (`1`) while production reported (`0`). The shared engine had rejected zero-size heap requests and fallen back to `malloc(0)`. The production heap now returns the oldest eligible freed-block address for a zero-size request without consuming that block, and `AddStat` tracks the resulting heap alias. The full focused rerun then matched all fields. The reconstructed Pascal gameplay source was not modified.

This establishes size-zero behavior only for the tested controlled free-block history. The zero-size fallback when no reusable block exists, other free/allocation histories, alias-byte effects, repeated binds, source/recipient removal, and board cleanup/change remain unverified.

The retained direct output is [`2026-12-01-e2-06-bind-tail-edge-sizes.out`](2026-12-01-e2-06-bind-tail-edge-sizes.out): **527 bytes**, 48 DOS-CRLF rows, SHA-256 `C010858F1A352CA86FDD6A551A30B444167B5FEED2B8605C21DBDDB0C8F4D3B0`.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindTailOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused verifier exited 0. Its runtime compatibility suite also exited 0. The runner compiled the reconstructed Pascal engine, ran the 48-case direct matrix twice in fresh DOSBox-X sessions, and invoked the direct differential comparator twice with a fresh production instance per run. The shared LibZoo and test-capture WASM were rebuilt from the tested worktree.

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X file version `2022.09.0`, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`; Python `3.13.7`. The rebuilt production capture WASM was 231,281 bytes, SHA-256 `64270EC815EF5D7E72EEC921096517FF8319D59BC8A8653F817BFBBE476DF7B7`.

## Scope and remaining work

This adds no acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure. It verifies one repeated `#BIND`/`AddStat` allocation history for the listed sizes. AC002 still requires the remaining script/text-window boundaries, alternative free histories, repeated binds, and removal/board cleanup paths. AC003 still requires complete stat and alias-byte observations, and AC004 still requires the remaining allocator traces to be repeated.
