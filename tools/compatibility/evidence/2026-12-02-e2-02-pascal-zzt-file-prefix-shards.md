# E2-02 consecutive `.ZZT` file-prefix shards

**Status:** supplemental D/DP evidence only; E2-02 remains open at 1/6 acceptance cases. No acceptance IDs were added by these shards, no clean-suite credit was claimed, and no integrated-replay credit was claimed. The separately documented BoardClose allocation-failure case E2-02-AC006 is complete.

**Source fixture:** original Pascal `WorldLoad('DEMO', '.ZZT', false)` followed by original `WorldSave('HDWORLD', '.ZZT')`; 26,465 bytes, SHA-256 `b54610b5a52b125fa3083f38f6beec1cf2178655575fc0d60e999e2659253831`. Per-shard engine-source and verification-harness revisions and file hashes are in `serialization_fixture_manifest.json`.

## Shard 1: prefixes 0-511

The compiled reconstructed Pascal `WorldLoad` and shared production `zoo_world_load` were each run against every strict file prefix from the empty file through byte 511. The Pascal capture recorded the Boolean load result and resulting world, board, stat, and tile state. The production differential compared load success/refusal and all corresponding state fields. `World.BoardLen[0]`, a private in-memory buffer length, was excluded from field equality.

All **512/512** prefixes matched in two fresh DOSBox-X captures. All **1,733,120/1,733,120** comparable state fields matched, covering **130,816** input-prefix bytes. The captures were byte-identical (SHA-256 `91a005b9a747d5aeeeb88e340b4bf1a2dfa8b9c405b3e5bb517181a1100b09cc`); there were zero unexplained differences across **66** successful DOSBox-X sessions.

## Shard 2: prefixes 512-1023

The same compiled-Pascal and production `WorldLoad` paths were run on the next consecutive 512 strict prefixes, covering the first serialized board-record bytes. All **512/512** prefixes matched in two fresh DOSBox-X captures. All **1,733,120/1,733,120** comparable state fields matched, covering **392,960** input-prefix bytes. The captures were byte-identical (SHA-256 `97af105f63ba145d5467b3458a317adf8925bfd24186c0a47fe198cd77e2eb89`); there were zero unexplained differences across **66** successful DOSBox-X sessions.

## Shard 3: prefixes 1024-1535

The third consecutive 512 prefixes also matched through the original Pascal and shared production `WorldLoad` paths. All **512/512** prefixes and **1,733,120/1,733,120** comparable state fields matched, covering **655,104** input-prefix bytes. The two fresh DOSBox-X captures were byte-identical (SHA-256 `5005432d02ef97b02c65b61c931139d288133e2e8d0bcd23c4834e69e0662a6c`), with zero unexplained differences across **66** successful sessions.

## Shard 4: prefixes 1536-2047

The fourth consecutive 512 prefixes matched through the same original Pascal and shared production paths: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **917,248** input-prefix bytes. The fresh captures were byte-identical (SHA-256 `54fe9e5a08249638222fae769000db87a3a9472a2bd51c4565376b947447d002`), with zero unexplained differences across **66** successful DOSBox-X sessions.

## Shard 5: prefixes 2048-2559

The fifth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **1,179,392** input-prefix bytes. The captures were byte-identical (SHA-256 `11973aa0af00d391bea7b26edc632aaf4c59592e7a514dd8d03c80c7ec16e8b7`), with zero unexplained differences across **66** successful sessions.

## Shard 6: prefixes 2560-3071

The sixth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **1,441,536** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions.

For malformed headers, this comparison establishes the same load success/refusal outcome and resulting defined state. The original Pascal API returns a Boolean, so it does not expose a matching numeric production error code.

## Shard 7: prefixes 3072-3583

The seventh consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **1,703,680** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `fe74d2dea834b9871edbc2a466c6d418fb7cfa78`.

## Shard 8: prefixes 3584-4095

The eighth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **1,965,824** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `1ef1f14fb4c8670d88b93d5f56d34ab606f2f156`; the production harness was rebuilt from that checkout before comparison.

## Shard 9: prefixes 4096-4607

The ninth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **2,227,968** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `81940a0bd06f7234078872a56c19dd05b404ceec`.

## Shard 10: prefixes 4608-5119

The tenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **2,490,112** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `ebb3445cb1f228bc9b32860fb3e3d69ba48f4c10`.

## Shard 11: prefixes 5120-5631

The eleventh consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **2,752,256** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `65640d6940b3b2dc2c0e847ce8a7d5922b19cfe4`.

## Shard 12: prefixes 5632-6143

The twelfth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **3,014,400** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `db26f343b94d98c5fdc8941ed9a5d0b1566e56ea`.

## Shard 13: prefixes 6144-6655

The thirteenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **3,276,544** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `d1663253f0dce2c295079aab07b57e096f417016`.

## Shard 14: prefixes 6656-7167

The fourteenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **3,538,688** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `d2a54c3374566cfd3b87c88c1ba7560bfaf27876`.

## Shard 15: prefixes 7168-7679

The fifteenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **3,800,832** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `5a2ec70b3ee95ad6196cf4e53b6fcb56de4232d5`.

## Shard 16: prefixes 7680-8191

The sixteenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **4,062,976** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `b380e17421ed32dd651a36c70a55f5a1f5f97665`.

## Shard 17: prefixes 8192-8703

The seventeenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **4,325,120** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `83eb6a7c496b7c3514f4c770de8fe8a2fcdfa18e`.

## Shard 18: prefixes 8704-9215

The eighteenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **4,587,264** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `9f05374c31266cd0b0906e3ed569f332331394ba`.

## Shard 19: prefixes 9216-9727

The nineteenth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **4,849,408** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `ffa390af0e8aeb62cedbbf2238745f0f0661477a`.

## Shard 20: prefixes 9728-10239

The twentieth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **5,111,552** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `b58b434518ed31e82231ba180204309fdd76947b`.

## Shard 21: prefixes 10240-10751

The twenty-first consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **5,373,696** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `e6babbe83299e7267d2477491b2736b327d3ba05`.

## Shard 22: prefixes 10752-11263

The twenty-second consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **5,635,840** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `81c2d18a43a279a9d46b77b7c3324682408d6a02`.

## Shard 23: prefixes 11264-11775

The twenty-third consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **5,897,984** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `ca7de76bfb25549f022e2858cd069f8f09e377ed`.

## Shard 24: prefixes 11776-12287

The twenty-fourth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **6,160,128** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `4de038ce96e3ad1631f637c00c7e4ecbf5f336e9`.

## Shard 25: prefixes 12288-12799

The twenty-fifth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **6,422,272** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `7a0ff07dc208f81698cdf926b517b32f6b90be85`.

## Shard 26: prefixes 12800-13311

The twenty-sixth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **6,684,416** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `00de1f855ecb123a5f4efb9c128c98c0d43acea4`.

## Shard 27: prefixes 13312-13823

The twenty-seventh consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **6,946,560** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `cc1fe3660338d85327cd2e111a09df549044dbfe`.

## Shard 28: prefixes 13824-14335

The twenty-eighth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **7,208,704** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `c3b86a11be0237de5de4dba7583af198021339e6`.

## Shard 29: prefixes 14336-14847

The twenty-ninth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **7,470,848** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. Source and harness revision: `328efa40840425f4238b13892d01ded466a672d6`.

## Shard 30: prefixes 14848-15359

The thirtieth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **7,732,992** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `35b5450bb18c86b6023b719ab09fd877496374e1a5107c1796e8c12548f6c4b6`. Production WASM harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; local source and harness revision: `cbd526c0bf3a0251f51c6abcb6bcb9479c195d18`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 31: prefixes 15360-15871

The thirty-first consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **7,995,136** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `2c424c40abc5df2154a0f9bcf857b4ffa2f144b242cbee8d94ac9a83f13d68d4`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `360186fb138cfae18760b628e37bb2bb20e98cc9`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 32: prefixes 15872-16383

The thirty-second consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **8,257,280** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `262a511a2c830fd77d9e42dcce0ecbb572f7023100613215b65fe29354cf8304`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `354e605a7cb7d983ae50d4cd6d5081ffe191f0fa`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 33: prefixes 16384-16895

The thirty-third consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **8,519,424** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `54969a8c70752fa955a332b700c08305cf39f9f9587a9a4025f3f07f2a21450f`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `d574c0e5d2b0046c60e1f5dba17aa275a34efe0b`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 34: prefixes 16896-17407

The thirty-fourth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **8,781,568** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `2d8a8211eae0872489e5340631ce4156961d4551d2b5573845237cc9daae53e8`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `96c8daf1e82e763396d30f278ec32cbce3d6fdd0`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 35: prefixes 17408-17919

The thirty-fifth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **9,043,712** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `90a1850635df3d1f8592d2bd5a35091818c398a3259cfdd7d21f35d059f5dc6e`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `c2c1bd3d0c7aea3ce867585d964cf1465397b441`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 36: prefixes 17920-18431

The thirty-sixth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **9,305,856** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `ae1ba511c566e6460503db20d2931d1b685a5438beef99b533c8ae8efc705bd3`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `431574b0f39975ce3f1693ea0feef1899778c7dc`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 37: prefixes 18432-18943

The thirty-seventh consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **9,568,000** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `27a4be6a543903d9acf0fcb2c32c2ca54d11308ce9119cc5f524c5527b128474`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `20bb30a4d1313c54085d0ba4455ccc728069b7d9`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 38: prefixes 18944-19455

The thirty-eighth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **9,830,144** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `1211a36f9414183914c767be49936bac1a5779dab5f166bde58578930ae3554c`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `399217e2481413e3b4f12a45ce2db205a5928bde`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 39: prefixes 19456-19967

The thirty-ninth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **10,092,288** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `1dbf4892f0613ffdd4a1e996ad936e1e5e0341dbcf21af6a79b8cc5636f7c85c`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `4a41dad72f2cffa2895bd6d8b8d5469b2d35f8f3`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 40: prefixes 19968-20479

The fortieth consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **10,354,432** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `f5e0fe77b17df40e6870e7f33bd24e1cd6763f52ca09124d3d9d0ea83a301ffb`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `1e810bfceb817fcfefae2ea53f5f32e09259dd18`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 41: prefixes 20480-20991

The forty-first consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **10,616,576** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `8018bbfa38607f06c9647f63ea11f108635dae8652f64ef083d45c215f56d471`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `b3ac9d6757bd4b965457f0791028fefc578520e8`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Shard 42: prefixes 20992-21503

The forty-second consecutive 512 prefixes matched in two fresh DOSBox-X captures: **512/512** prefixes and **1,733,120/1,733,120** comparable state fields, covering **10,878,720** input-prefix bytes. The captures were byte-identical (SHA-256 `80dcce0bf085f8cd80d056cdbe3a5cc692791b2b99e430c14fc8b6a7d74d40db`), with zero unexplained differences across **66** successful sessions. The generated fixture-hash list is `1906864fa2ed8d3a3622e7ac773b99eee3605f43514bb70e104e13946c855139`. Production WebAssembly harness SHA-256: `6C3B084CC76E9EA0683D2852F7DEE50992BC52C57A636F76B3E5EFFDAAAB13DF`; source and harness revision: `6244f90a4b35638d331eec13dd77a9fb3787a609`. This remains supplemental D/DP evidence with no acceptance-case, blocker, clean-suite, or integrated-replay credit.

## Oracle and environment controls

The only oracle source intervention was the existing staged `GAME.PAS` DisplayIOError acknowledgement hook, which lets unattended malformed-file probes return. `WorldLoad`, `WorldUnload`, `BlockRead`, and serialization semantics were compiled from the untouched reconstructed source. The probe seeded the eight `Board.Stats[0]` fields left uninitialized by `BoardCreate` to match the production harness's controlled allocation. Numeric pointers and out-of-record allocator contents are not compared.

Turbo Pascal 5.5 compiler SHA-256: `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; runtime SHA-256: `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`. DOSBox-X executable SHA-256: `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`. The production WebAssembly harness SHA-256 was `4bd2164a38d1277d8de24efe9b0ba276a73dd1c6dcbc5c31d9ed538351e1f383a` for shards 1-7. It was rebuilt from the shared engine at revision `1ef1f14fb4c8670d88b93d5f56d34ab606f2f156` before shard 8; shards 8-26 used SHA-256 `dc71d6bc0563509ba66149e3e5d6fed5dedd66c2838333da256593e3804b28a8`. Shards 27–29 used the rebuilt serializer harness with SHA-256 `970ecc6bbda9ac920e45883cedb5ab0a37955653af1ac26974d6c208ae491c4b`. Each per-shard manifest entry records its exact harness hash. The per-run verifier, comparator, probe, reference-source hashes, and session records are captured in the manifest.

## Reproduction

```powershell
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 0 -LastPrefix 511
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 512 -LastPrefix 1023
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 15360 -LastPrefix 15871
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 15872 -LastPrefix 16383
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 16384 -LastPrefix 16895
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 16896 -LastPrefix 17407
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 17408 -LastPrefix 17919
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 17920 -LastPrefix 18431
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 18432 -LastPrefix 18943
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 18944 -LastPrefix 19455
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 19456 -LastPrefix 19967
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 19968 -LastPrefix 20479
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 20480 -LastPrefix 20991
.\tools\pascal-compat\verify-sav-body-boundaries.ps1 -Format ZZT -EveryFilePrefix -FirstPrefix 20992 -LastPrefix 21503
python tools\compatibility\record_zzt_file_prefix_shard.py <summary.json>
python tools\compatibility\generate_progress.py
```

## Remaining work

The fixture has **26,465** strict file prefixes, from byte length 0 through 26,464. The first forty-two shards verify **21,504/26,465**; **4,961** remain. The full E2-02 requirement still includes the frozen four-format serialized-field and malformed/error-boundary coverage. These supplemental results do not close E2-02.
