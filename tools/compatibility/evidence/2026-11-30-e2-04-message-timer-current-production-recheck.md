# E2-04 MessageTimer current production D/DP recheck

## Result

The current production capture matches the seven existing compiled-Pascal MessageTimer cases and ordered row-write output: 966/966 callback state fields, 157/157 cell events, and 642/642 event fields. The Pascal outputs are reused from the 2026-11-29 clean suite. This reruns one production comparator only; there is no new Pascal session, runtime-suite rerun, clean-suite credit, integrated fixture, acceptance completion, or blocker closure.

## Differential

Command: node tools/pascal-compat/compare-message-timer.js build/pascal-compat-verification/MSGTIK.OUT build/pascal-compat-verification/MSGCEL.OUT build/runtime-compatibility/oop_movement.wasm

Exit code: 0. The comparator reports matching state and final row across seven cases and matching ordered y=24 writes, including attributes and CP437 bytes. The current production capture uses zoo_e_message_timer_tick and zoo_board_draw_border. The runtime suite had already passed on this same production build during 2026-11-30-e2-04-pusher-step-y-predicate; it was not rerun here.

## Source-mapped branch outcomes

The branch booleans are not instrumented. S maps the controlled X/P2 setups and captured outputs through the Pascal source order. P2 is a byte: the timer decrements it before testing P2 <= 0. Underflow is observable: initial zero becomes 255; initial -1 is stored as 255 and decrements to 254.

| Frozen inventory ID | Pascal condition | True route(s) | False route(s) | Not reached |
| --- | --- | --- | --- | --- |
| E2-04-BR-ELEMENTS-0065 | case X of 0 | hold, expire-current, expire-before, byte-wrap, zero-x-side-y, zero-wrap | nonzero-x | none |
| E2-04-BR-ELEMENTS-0069 | decremented P2 <= 0 | expire-current, expire-before | hold, byte-wrap, zero-x-side-y, zero-wrap | nonzero-x |

Case IDs are stable in MSGTIK.PAS / the comparator: 1 hold; 2 expire-current; 3 expire-before; 4 nonzero-x; 5 byte-wrap; 6 zero-x-side-y; 7 zero-wrap. Case 4 bypasses the nested P2 test because X is nonzero. Cases 5 and 7 verify byte wrap remains positive after decrement, while cases 2 and 3 expire.

## Reproducibility

- Reused Pascal outputs: MSGTIK.OUT, 2,491 bytes, SHA-256 2d27f0a4446267df0c4b5ab9a3fb2a12ed2fd6a7dc4bc4f088e2e2e1f341a4e8; MSGCEL.OUT, 2,095 bytes, SHA-256 b31cd7a34a39c92cf6afce1f62bdc0b67a6b451ee932c96ccf58e243a53a8c63.
- Current production capture: build/runtime-compatibility/oop_movement.wasm, 220,899 bytes, SHA-256 7bdb4c2b6e9c6d71c6375cf7ad2c55fe7a54d452b1f3d2692879ff3b301a8e87.
- Tested shared-engine source commit/tree: local ff2ecef7663d84cee403f4d29b021734ef1ab6a0 / 4e64111ffea8955d254ccf5d062990dc911ec011; published source mirror 45848243232bb9daba6bf2a97f9ce8ae91d7c9a1 has the same tree.
- Reconstructed ELEMENTS.PAS SHA-256 9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71; production zoo_elements.c SHA-256 4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747; zoo_game.c SHA-256 17757078359757b6de4335da04758d66bd36760e5f4f52e1d82df33cc91275a6.
- Probe MSGTIK.PAS SHA-256 46dff8d49ee0f5d1adc21ff16f44a7c496cb416d902575e85d1e4ee0b1134d43; comparator SHA-256 65660ede36af797d26f467eda0eb15dbb3ce918d7645ad09552cbb3749eaba99; runtime harness SHA-256 da62137748ff118c9ea2feea2569027301635be0d4efe905c180b60c75013607.
- Comparator toolchain: Node v22.19.0. Pascal and DOSBox-X were not invoked because the direct outputs were reused.

Other message/sidebar contexts, complete integrated gameplay, and comparison with the authentic shipped ZZT.EXE remain open. No Engine 2.0 acceptance ID or blocker is closed by this evidence.
