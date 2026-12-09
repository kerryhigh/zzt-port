# E2-06 current-source `#BIND` tail-split allocation matrix

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**), direct Pascal/production comparison (**DP**), and the production runtime compatibility suite (**P**). This is supplemental evidence for E2-06-AC002 and related AC001/AC003/AC004. All four cases remain partial; E2-06 remains open.

## Result

The current shared engine matched all 49 fixed allocation scenarios in each of two fresh direct Pascal sessions: the zero-size `AddStat`/one-byte follow-up case and request sizes 0, 1, 26–70, and 255 under the existing tail-split block history. Both Pascal sessions produced byte-identical outputs. The direct differential compared 98 scenario runs and 294 allocator relationship/zero-size follow-up fields; all matched. The full production runtime compatibility suite passed (exit 0). No numeric pointer equality was required, no unexplained mismatch was found, no acceptance case was added or closed, and no E2-10 integrated fixture or E2-11 clean-suite credit is claimed.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindTailOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The source-run direct Pascal session 1 output was 537 bytes of ASCII with CRLF row endings, SHA-256 `d20119ffccce204e85364bec600ae39505faa72529d3cdfed4a0386a04acb400`. Its tracked artifact is [`2026-12-09-e2-06-bind-tail-current-source.out`](2026-12-09-e2-06-bind-tail-current-source.out), stored with canonical LF line endings by the repository's `text=auto,eol=lf` attributes (488 bytes, blob SHA-256 `bad5d2ae4ae6b11563952651df8cbaeeb2b9cba7a5f12063ed7686c740e2547f`). The verifier checked each of the 49 raw session 2 rows byte-for-byte against session 1 before Git normalization.

## Source, interventions, and tools

- Local source revision: `7cc168225507d5111159ed8ba9f9f08fe0bb1206`; tree `a22ccf4269920b49bebb4421b6a82d36f6d4880f`.
- Reconstructed oracle `GAME.PAS`: SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`. The source hash manifest remains `tools/compatibility/reference_source_hashes.sha256`; gameplay source was not instrumented or edited.
- Probe `BINDTAIL.PAS`: SHA-256 `E92091AEEC712B0F036039641E86F80B30596F7EC9E0C23D949265E4CC857520`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 288,917 bytes, SHA-256 `9E11CCDF1B7FA82F34ADD8C41B4F79EC155190804E4F7BBF5073F42A2D8804C0` (ignored generated artifact).
- Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`; Python `3.13.7`.
- Controlled Pascal setup calls `New(IoTmpBuf)`, `WorldCreate`, and `BoardCreate`, seeds two source script blocks and live aliases, sets `VideoWriteText` to a no-op, and invokes original `OopExecute`/`AddStat`. The production comparison observes reuse relations and visible values only. No timing, RNG, hardware output, or pointer addresses are compared.

The focused run included the production runtime suite, but was not a clean staging verification or an Android/Windows platform build. Other allocation histories, malformed data lengths, exact exhaustion, cross-board cleanup, and the remaining E2-06 acceptance matrix remain open.
