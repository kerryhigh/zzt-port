# E2-02 consecutive `.SAV` body-prefix shards

**Result:** passed for prefixes 512–9135 in twenty-one consecutive shards; the complete body-prefix matrix remains open  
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

The next adjacent **1040–1055** shard passed with source revision `c55e8df840d3635fcbf15a2c6cb1ef3c82d3cb4e`. All **16/16** prefixes matched across **54,160/54,160** comparable state fields and **16,760** source-prefix bytes, with zero unexplained differences. Its two fresh-session Pascal captures were byte-identical (SHA-256 `776c71e5d99a8b8483f57a49c5b36252979dd3c0a895757715a8ceb66ffef796`); the run used three DOSBox-X sessions.

The next adjacent **1056–1071** shard passed at source revision `dd32cd1f394b3808a55f03435e4a809ecfc38b0d`. All **16/16** prefixes matched across **54,160/54,160** comparable state fields and **17,016** source-prefix bytes, with zero unexplained differences. The two fresh-session Pascal captures were byte-identical (SHA-256 `776c71e5d99a8b8483f57a49c5b36252979dd3c0a895757715a8ceb66ffef796`); the run used three DOSBox-X sessions.

The fifth adjacent shard covered **1072–1199** at source revision `d2b40335899207b1005871c331c8877ccb6deab6`. All **128/128** prefixes matched across **433,280/433,280** comparable state fields and **145,344** source-prefix bytes. The two Pascal captures were byte-identical (SHA-256 `fc4644b660b0be3f832e63b34303bca1a9caf14767ec1f779838de554059e63f`), with zero unexplained differences, across **17** DOSBox-X sessions.

The sixth adjacent shard covered **1200–1455** at source revision `d346b797632fe29b2b9507071a5d2918d31c28ca`. All **256/256** prefixes matched across **866,560/866,560** comparable state fields and **339,840** source-prefix bytes. The two Pascal captures were byte-identical (SHA-256 `b741f670932f88c4f9e57928ed4f6adfcd2d067821ae0c389c4063a844532717`), with zero unexplained differences, across **33** DOSBox-X sessions.

The seventh adjacent shard covered **1456–1967** at source revision `9eaccd94d4ed62730f4bd03c423f720fc5c3163c`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **876,288** source-prefix bytes. The two Pascal captures were byte-identical (SHA-256 `adf554541d5380eb323d4240b8f68224f6cfdccc8916a89065de13641dc5a721`), with zero unexplained differences, across **65** DOSBox-X sessions.

The eighth adjacent shard covered **1968–2479** at source revision `34bf8ca94d4579b9318c8fe3b3a28ec3c5ffb727`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **1,138,432** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `fb35e3f195efab4cdd6a6a8b562b7267eb71ea1d5d601dc51ecde49a5732dcfb`), with zero unexplained differences, across **65** DOSBox-X sessions.

The ninth adjacent shard covered **2480–2991** at source revision `aaea651711e3b9be65ace1318e1bb3af7ff1aec3`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **1,400,576** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The tenth adjacent shard covered **2992–3503** at source revision `6c61a637bc43100db04ab6ab9369e23aeee7d93b`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **1,662,720** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The eleventh adjacent shard covered **3504–4015** at source revision `a366ffc007cf9a9c69e58d32ef06f28a835158b7`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **1,924,864** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twelfth adjacent shard covered **4016–4527** at source revision `485269b5b52879ff1c0246bc74b8ee996511f3fc`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **2,187,008** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The thirteenth adjacent shard covered **4528–5039** at source revision `aaae194b48eaf68f77321b6028643636bd6d8ce3`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **2,449,152** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The fourteenth adjacent shard covered **5040–5551** at source revision `3deadd610c12e6a2eb6704c24be344408f942cda`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **2,711,296** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The fifteenth adjacent shard covered **5552–6063** at source revision `cd94c1a1244613f672d0b2b27c8899121a4bd0e7`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **2,973,440** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The sixteenth adjacent shard covered **6064–6575** at source revision `25dab72a1e26d31bdacfd40ca5c149409ff8ea73`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **3,235,584** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The seventeenth adjacent shard covered **6576–7087** at source revision `3c6131eeadf4db976eb5e5f9ed60d29f8213fe3f`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **3,497,728** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The eighteenth adjacent shard covered **7088–7599** at source revision `49269e19e0cb51fcd2d77f35b42a2220081874c4`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **3,759,872** source-prefix bytes. Its fresh-session Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The nineteenth adjacent shard covered **7600–8111** at source revision `777f4e869e828273a499aab24767d1c68686815b`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **4,022,016** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twentieth adjacent shard covered **8112–8623** at the same source revision. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **4,284,160** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-first adjacent shard covered **8624–9135** at source revision `8f179a0f0176cc57b7fee0a502b88b5196ab754f`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **4,546,304** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-second adjacent shard covered **9136–9647** at source revision `8b1448518affc27e90f034f285dcb1d5eb889b1a`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **4,808,448** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-third adjacent shard covered **9648–10159** at source revision `f4260c734cc79695064b2a283ba9430915a52e28`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **5,070,592** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-fourth adjacent shard covered **10160–10671** at source revision `c3e8236c0684d56706a7b4efc4e22399c9b6927f`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **5,332,736** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-fifth adjacent shard covered **10672–11183** at source revision `8f9e708cf6ea07a32c00d49621443090b579eada`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **5,594,880** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-sixth adjacent shard covered **11184–11695** at source revision `aaca25a34a3eb81602365f006a3f6262ef2c13e9`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **5,857,024** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-seventh adjacent shard covered **11696–12207** at source revision `fc8e5e13b18719ce7f3c6e5af63a0fe1445f2722`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **6,119,168** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

The twenty-eighth adjacent shard covered **12208–12719** at source revision `e6f8f9dbb19a875db759114dab08d24532162977`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **6,381,312** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the twenty-eight adjacent shards, **12,208/12,208** prefixes (512–12719) matched, covering **41,324,080/41,324,080** comparable state fields and **80,762,024** prefix bytes over **1,554** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The twenty-ninth adjacent shard covered **12720–13231** at source revision `adb0152f1993752b67c3c5c331414589321099b0`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **6,643,456** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the twenty-nine adjacent shards, **12,720/12,720** prefixes (512–13231) matched, covering **43,057,200/43,057,200** comparable state fields and **87,405,480** prefix bytes over **1,619** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirtieth adjacent shard covered **13232–13743** at source revision `907eed620c01c0c4f14cd1abf9025b8bb010c589`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **6,905,600** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty adjacent shards, **13,232/13,232** prefixes (512–13743) matched, covering **44,790,320/44,790,320** comparable state fields and **94,311,080** prefix bytes over **1,684** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirty-first adjacent shard covered **13744–14255** at source revision `c3d20db5828bffa4e21c4d897de1a68d1481f0aa`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **7,167,744** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty-one adjacent shards, **13,744/13,744** prefixes (512–14255) matched, covering **46,523,440/46,523,440** comparable state fields and **101,478,824** prefix bytes over **1,749** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirty-second adjacent shard covered **14256–14767** at source revision `a1e2160de8d059b74241f025d77981f214e34ad9`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **7,429,888** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty-two adjacent shards, **14,256/14,256** prefixes (512–14767) matched, covering **48,256,560/48,256,560** comparable state fields and **108,908,712** prefix bytes over **1,814** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirty-third adjacent shard covered **14768–15279** at source revision `c4796e19b3c7439f469d567dd64578cc72bac963`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **7,692,032** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty-three adjacent shards, **14,768/14,768** prefixes (512–15279) matched, covering **49,989,680/49,989,680** comparable state fields and **116,600,744** prefix bytes over **1,879** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirty-fourth adjacent shard covered **15280–15791** at source revision `9966efbdad92b7a621b7bfc452b8045d87f533ab`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **7,954,176** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty-four adjacent shards, **15,280/15,280** prefixes (512–15791) matched, covering **51,722,800/51,722,800** comparable state fields and **124,554,920** prefix bytes over **1,944** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirty-fifth adjacent shard covered **15792–16303** at source revision `c13bc11d21cbd778a4e763f8b4963b115a21fccf`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **8,216,320** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty-five adjacent shards, **15,792/15,792** prefixes (512–16303) matched, covering **53,455,920/53,455,920** comparable state fields and **132,771,240** prefix bytes over **2,009** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The thirty-sixth adjacent shard covered **16304–16815** at source revision `e8db15c1d86107cc4dfaba6ebdd8cdc10e4fc1df`. All **512/512** prefixes matched across **1,733,120/1,733,120** comparable state fields and **8,478,464** source-prefix bytes. Its Pascal captures were byte-identical (SHA-256 `c78e2b4cffe3834dbbc486dc434f141ef92f7c4942fcc75b0ee439a13327ca46`), with zero unexplained differences, across **65** DOSBox-X sessions.

Across the thirty-six adjacent shards, **16,304/16,304** prefixes (512–16815) matched, covering **55,189,040/55,189,040** comparable state fields and **141,249,704** prefix bytes over **2,074** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

Shard 55 covered **26032-26464** at source revision `9e791258e9c78f6f723869f472787d246bd72e2e`. All **433/433** prefixes matched across **1,465,705/1,465,705** comparable state fields and **11,365,384** source-prefix bytes. Its Pascal captures were byte-identical across two fresh capture passes (SHA-256 `1cb35a6a0cd736650b9697618bc0d4476f22066e05fe3fbc80019ac88fa375c`), with zero unexplained differences, across **57** DOSBox-X sessions.

Across all **55** adjacent shards, **25,953/25,953** prefixes (512-26464) matched, covering **87,850,905/87,850,905** comparable state fields and **350,054,064** prefix bytes over **3,301** DOSBox-X sessions. Each shard's individual toolchain hashes, staged source hash manifest, and capture digest are recorded in the manifest.

The 512-1023 shard used Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`), DOSBox-X 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`), and the committed production WebAssembly harness (SHA-256 `4bd2164a38d1277d8de24efe9b0ba276a73dd1c6dcbc5c31d9ed538351e1f383a`). Its 65 DOSBox-X sessions include source compile/generation and two fresh Pascal capture passes over 32 batches each. The two smaller consecutive shards used the same toolchain hashes recorded above.

## Oracle interventions

The verifier patches only the staged `GAME.PAS` DisplayIOError modal acknowledgement so an unattended malformed-file probe can return. `SAVBODY.PAS` seeds the eight `Board.Stats[0]` fields left uninitialized by `BoardCreate` to zero to match the production harness's controlled allocation. `WorldLoad`, `WorldUnload`, `BlockRead`, `BoardOpen`, and all serializer semantics are compiled from the untouched reconstructed Pascal source.

The first marker-only attempt captured all 16 rows in its Pascal-A pass but never reached the end marker because DOS command flow returned from a nested batch invocation without `CALL`; it produced no Pascal-B capture or production comparison. The runner now invokes each batch with `CALL`, waits for the end marker, and checks the completed row count after the batch. The passing result above was rerun with that correction and the source hashes recorded in the manifest.

A later attempt of the **1968–2479** shard at local revision `5e13cf26a63f0d06ede22f7336ec265166507ced` stopped partway through the B capture pass because DOSBox-X exited between the process-state check and `Stop-Process`. It produced no complete shard summary or production differential and is not counted. The cleanup race was fixed in `34bf8ca94d4579b9318c8fe3b3a28ec3c5ffb727`, and the full shard was rerun successfully from the beginning.

Two concurrent attempts for **7600–8111** and **8112–8623** collided on the timestamp-only staging directory name. One failed while applying the staged `GAME.PAS` acknowledgement hook; the other was stopped without producing a differential. Neither attempt is counted. The verifier now adds a GUID to each stage name and creates its root exclusively; both ranges were then rerun sequentially and passed.

## Remaining work

The source fixture contains **25,953** strict prefixes from byte length 512 through 26,464; this supplemental sweep verified all **25,953**, leaving **0** prefixes in this matrix. The checked-in verifier can reproduce the sweep. Full-world `.ZZT` truncation, remaining malformed/trailing-data classes, and the four-format serialized-field fixture matrix remain open. This result adds no clean-suite, integrated-replay, acceptance-case, or blocker-closure credit; E2-02 remains open.
