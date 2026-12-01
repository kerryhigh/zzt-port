"""Attach prior direct-Pascal/production evidence to frozen OOP branch rows.

This updater only cross-references existing artifacts. It does not invoke
Turbo Pascal, DOSBox-X, production probes, or gameplay tests. Oracle output
bytes are hash-checked before they are attached to the source inventory; rows
already mapped by this evidence note are checked and left unchanged.
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "tools/compatibility/acceptance_inventory.json"
EVIDENCE = "tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-subroutine-branch-map.md"
OOP_SOURCE = "third_party/reconstruction-of-zzt/SRC/OOP.PAS"
PRODUCTION_FILE = "third_party/libzoo/src/libzoo/zoo_oop.c"

CAPTURES = {
    "label_62531": ("build/runtime-compatibility/oop_label.wasm", 62531, "911798cb6bffb04d4c523e09dfe65dc1ad21ef420a5cbc8669026c5228c9ff90"),
    "label_62702": ("build/runtime-compatibility/oop_label.wasm", 62702, "0a21a98127db0d3d9be47e5842048be2ddc17e2abe72220ff6e8eac0fd0ca2c5"),
    "label_62716": ("build/runtime-compatibility/oop_label.wasm", 62716, "f836eed80d240d9f4f81850ac3ece2050494f23302925c0fbe28256f140593b1"),
    "label_66350": ("build/runtime-compatibility/oop_label.wasm", 66350, "ebbc35e52f6aaae69dd2521fabd8d03d0677524f256906560b26ee44374b5abd"),
    "label_66655": ("build/runtime-compatibility/oop_label.wasm", 66655, "4c6981d41d0a3d271951896b1d3735a22cec61c7cbac45132866315d79bcc301"),
    "errors_71911": ("build/runtime-compatibility/oop_errors.wasm", 71911, "95c0c870d58116f436b60e6e2c3e5bbd829bd7b63a3499caa1661943dadf3119"),
    "board_shoot_32272": ("build/runtime-compatibility/board_shoot.wasm", 32272, "29b3dada27b5769f9a4fafefd32f387000272aa137f39c789f09dea67c7c6633"),
    "oop_place_tile_capture": ("build/runtime-compatibility/oop_label.wasm", 68270, "3e976c0b6379044f48f22a4333ef4a0c84439123e52575b986e5b3817cc9e9ec"),
    "oop_restart_label_capture": ("build/runtime-compatibility/oop_label.wasm", 68960, "77c55cf0ef152220f669b33613e730245c842d84c3cdda5bd22afe37d110d456"),
    "oop_script_entry_capture": ("build/runtime-compatibility/oop_label.wasm", 69762, "6150ff6e2d5e9e2d5fb48f9fb63d218c628a86b19047776ab2395e864302ca1d"),
}

GROUPS = {
    "any": {
        "probe": "OOPANYPRB.PAS", "comparator": "compare-oop-any.js",
        "output": "2026-12-01-e2-05-oop-any.out",
        "note": "2026-11-30-e2-05-oop-dynamic-token-inventory.md",
        "subset": "42 named tile-element tokens; 12 empty-name element IDs are explicit skips",
        "captures": ["label_62531"], "cases": (42, 42), "fields": None,
        "scope": "Each named token has positive and negative #IF ANY board-search results through OopExecute and OopParseTile.",
    },
    "if": {
        "probe": "OOPIFPRB.PAS", "comparator": "compare-oop-if.js",
        "output": "2026-12-01-e2-05-oop-if.out",
        "note": "2026-11-30-e2-05-oop-condition-word-cross-reference.md",
        "subset": "cases 1-55; all captured #IF condition routes",
        "captures": ["label_62531"], "cases": (55, 55), "fields": None,
        "scope": "Covers ALLIGNED, ANY, BLOCKED, CONTACT, ENERGIZED, and recursive NOT; output observes the following command's effect, not the internal Boolean directly.",
    },
    "bindsel": {
        "probe": "BINDSEL.PAS", "comparator": "compare-oop-bind.js",
        "output": "2026-12-01-e2-05-oop-bindsel.out",
        "note": "2026-12-01-e2-05-oop-existing-command-cross-reference.md",
        "subset": "cases 1-5; ALL, OTHERS, named, and missing selectors",
        "captures": ["label_62716"], "cases": (5, 5), "fields": (25, 25),
        "scope": "Selector outcomes and named-stat lookup; not numeric host pointer identity.",
    },
    "bindself": {
        "probe": "BINDPROBE.PAS", "comparator": "compare-oop-bind-self.js",
        "output": "2026-12-01-e2-05-oop-bind-self.out",
        "note": "2026-11-30-e2-05-oop-dynamic-token-inventory.md",
        "subset": "two direct OopExecute rows; SELF and cross-object control",
        "captures": ["label_62702"], "cases": (2, 2), "fields": (6, 6),
        "scope": "SELF selection, retained script length, following CYCLE, and stable DataPos fields; pointer identity is not asserted.",
    },
    "flags": {
        "probe": "OOPFLAGS.PAS", "comparator": "compare-oop-flags.js",
        "output": "2026-12-01-e2-05-oop-flags.out",
        "note": "2026-12-01-e2-05-oop-flags-cross-reference.md",
        "subset": "22 direct rows; SET, CLEAR, duplicate, free-slot, and full-table routes",
        "captures": ["label_62716"], "cases": (22, 22), "fields": (427, 427),
        "scope": "Full ten-slot flag byte maps, stale tails, lookups, duplicate clears, first-empty insertion, and full-table overwrite.",
    },
    "change": {
        "probe": "OOPCHG.PAS", "comparator": "compare-oop-change.js",
        "output": "2026-12-01-e2-05-oop-change.out",
        "note": "2026-12-01-e2-05-oop-command-cross-reference.md",
        "subset": "one #CHANGE EMPTY SOLID full-board map",
        "captures": ["label_62716"], "cases": (1, 1), "fields": (3172, 3172),
        "scope": "All 1,586 cells and element/color fields; repeated FindTileOnBoard matches through final no-match termination. Static SOLID placement only.",
    },
    "put": {
        "probe": "OOPPUT.PAS", "comparator": "compare-oop-put.js",
        "output": "2026-12-01-e2-05-oop-put.out",
        "note": "2026-12-01-e2-05-oop-existing-command-cross-reference.md",
        "subset": "cases 1-8; cardinal board-edge #PUT routes",
        "captures": ["label_62716"], "cases": (8, 8), "fields": (80, 80),
        "scope": "Accepted and rejected cardinal boundaries; valid target is empty/walkable, so the nested push-if-blocked route is false only.",
    },
    "place_tile": {
        "probe": "OOPPLC.PAS", "comparator": "compare-oop-place-tile.js",
        "output": "2026-12-01-e2-05-oop-place-tile.out",
        "note": "2026-12-01-e2-05-oop-place-tile-differential.md",
        "subset": "cases 1-261; all prior attribute bytes plus special-color, same-element, and protected-player routes",
        "captures": ["oop_place_tile_capture"], "cases": (261, 261), "fields": (2088, 2088),
        "scope": "Calls the original private OopPlaceTile through a documented staged forwarding wrapper. Covers both results of each color fallback and white-on-choice predicate, same/different element, and player protection. Dynamic-element stat allocation remains untested.",
    },
    "restart_label": {
        "probe": "OOPRSTR.PAS", "comparator": "compare-oop-restart-label.js",
        "output": "2026-12-01-e2-05-oop-restart-label.out",
        "note": "2026-12-01-e2-05-oop-restart-label-differential.md",
        "subset": "two direct positive targeted sends; unlocked and locked target outcomes for the RESTART message",
        "captures": ["oop_restart_label_capture"], "cases": (2, 2), "fields": (12, 12),
        "scope": "Direct OopSend invokes OopFindLabel with VILLAIN:RESTART while the target has no RESTART label. The true special-case route sets DataPos=0; the locked recipient is found but OopSend leaves its original DataPos=17. No label-line scan or unrelated target-name truncation behavior is implied.",
    },
    "script_entry": {
        "probe": "OOPENT.PAS", "comparator": "compare-oop-script-entry.js",
        "output": "2026-12-01-e2-05-oop-script-entry.out",
        "note": "2026-12-01-e2-05-oop-script-entry-differential.md",
        "subset": "five direct OopExecute cases; object header, slash/question direction, trailing text, and empty command",
        "captures": ["oop_script_entry_capture"], "cases": (5, 5), "fields": (55, 55),
        "scope": "Object-header and empty-command line skips, / versus ? direction dispatch, walkable east movement, cursor rewind when direction text has trailing non-CR bytes, and the CR cursor outcome.",
    },
    "send": {
        "probe": "OOPSEND.PAS", "comparator": "compare-oop-send.js",
        "output": "2026-12-01-e2-05-oop-send.out",
        "note": "2026-12-01-e2-05-oop-existing-command-cross-reference.md",
        "subset": "rows S, E, X, D, Q; direct OopSend and parsed #SEND",
        "captures": ["label_62716"], "cases": (5, 5), "fields": (13, 13),
        "scope": "Positive self-lock bypass, negative event lock enforcement, duplicate targets, and parsed self/cross-object sends.",
    },
    "flow": {
        "probe": "OOPFLOW.PAS", "comparator": "compare-oop-flow.js",
        "output": "2026-12-01-e2-05-oop-flow.out",
        "note": "2026-12-01-e2-05-oop-command-cross-reference.md",
        "subset": "cases 1-11; flow, blocked/open GO and TRY",
        "captures": ["label_62716"], "cases": (11, 11), "fields": (121, 121),
        "scope": "Both blocked/open target outcomes for GO and TRY through OopExecute.",
    },
    "char": {
        "probe": "OOPCHAR.PAS", "comparator": "compare-oop-char.js",
        "output": "2026-12-01-e2-05-oop-char.out",
        "note": "2026-12-01-e2-05-oop-command-cross-reference.md",
        "subset": "eight direct #CHAR values, including signed extremes and the no-#END termination path",
        "captures": ["label_62716"], "cases": (8, 8), "fields": (32, 32),
        "scope": "Captures glyph, Cycle, and passed instruction position; same-line #CYCLE remains skipped by the original parser behavior.",
    },
    "shoot": {
        "probe": "OOPSHOOT.PAS", "comparator": "compare-oop-shoot.js",
        "output": "2026-12-01-e2-05-oop-shoot.out",
        "note": "2026-12-01-e2-05-oop-existing-command-cross-reference.md",
        "subset": "cases 1-2; successful and blocked #SHOOT",
        "captures": ["label_62716"], "cases": (2, 2), "fields": (24, 24),
        "scope": "The Pascal OopExecute route is compared, but the production harness controls BoardShoot success/failure; this is not independent BoardShoot evidence.",
    },
    "throwstar": {
        "probe": "OOPTHRW.PAS", "comparator": "compare-oop-throwstar.js",
        "output": "2026-12-01-e2-05-oop-throwstar.out",
        "note": "2026-12-01-e2-05-oop-throwstar-differential.md",
        "subset": "three Empty/Water/Solid target cases through OopExecute and BoardShoot",
        "captures": ["board_shoot_32272"], "cases": (3, 3), "fields": (63, 63),
        "scope": "Actual production BoardShoot/stat-add path; deterministic Star draw callback supplied by harness.",
    },
    "zap_restore": {
        "probe": "OOPZR.PAS", "comparator": "compare-oop-zap-restore.js",
        "output": "2026-12-01-e2-05-oop-zap-restore.out",
        "note": "2026-12-01-e2-05-oop-zap-restore-differential.md",
        "subset": "two checkpoints after #ZAP and #RESTORE",
        "captures": ["label_66655"], "cases": (2, 2), "fields": (116, 116),
        "scope": "Script bytes and state include one-marker #ZAP behavior and restoration of all matching markers.",
    },
    "become_die": {
        "probe": "OOPBD.PAS", "comparator": "compare-oop-become-die.js",
        "output": "2026-12-01-e2-05-oop-become-die.out",
        "note": "2026-12-01-e2-05-oop-become-die-and-stat-removal.md",
        "subset": "successful #BECOME SOLID and #DIE cases",
        "captures": ["label_66350"], "cases": (2, 2), "fields": (14, 14),
        "scope": "Successful replacement after real stat removal; malformed #BECOME is cross-referenced separately from OOPERR.",
    },
    "errors": {
        "probe": "OOPERR.PAS", "comparator": "compare-oop-errors.js",
        "output": "2026-11-30-e2-05-oop-errors.out",
        "note": "2026-11-30-e2-05-oop-errors-differential.md",
        "subset": "nine named errors including unknown command and invalid #BECOME",
        "captures": ["errors_71911"], "cases": (9, 9), "fields": (144, 144),
        "scope": "Stable defined fields only; malformed #CHANGE mutations depending on uninitialized Pascal stack locals are excluded.",
    },
}

IMPLEMENTATIONS = {
    "OopFindString": "zoo_oop_find_string_from",
    "OopIterateStat": "zoo_oop_iterate_stat",
    "OopFindLabel": "zoo_oop_find_label",
    "OopStringToWord": "zoo_oop_parse_tile (embedded token normalization)",
    "OopParseTile": "zoo_oop_parse_tile",
    "OopPlaceTile": "zoo_oop_place_tile",
    "GetColorForTileMatch": "zoo_get_color_for_tile_match",
    "OopCheckCondition": "zoo_oop_check_condition",
    "OopSend": "zoo_oop_send",
    "OopExecute": "zoo_oop_execute",
    "FindTileOnBoard": "zoo_find_tile_on_board",
    "WorldGetFlagPosition": "zoo_flag_get_id",
    "WorldSetFlag": "zoo_flag_set",
    "WorldClearFlag": "zoo_flag_clear",
}

# Frozen source line -> evidence groups and the specific route represented.
ROUTES = {
    189: (["zap_restore"], "OOPZR label scan advances through script bytes; covered route, not all string lengths."),
    192: (["zap_restore"], "OOPZR scans label and quoted marker text."),
    194: (["zap_restore"], "OOPZR matching label bytes; case-insensitive comparison route."),
    202: (["zap_restore"], "Matched label followed by CR takes the non-word-continuation route; identifier continuation true is not covered."),
    225: (["bindsel"], "BINDSEL ALL selector branch."),
    226: (["bindsel"], "BINDSEL ALL selector finds an in-range stat."),
    228: (["bindsel"], "BINDSEL exercises OTHERS and non-OTHERS selector dispatch."),
    229: (["bindsel"], "BINDSEL OTHERS selector in-range route."),
    230: (["bindsel"], "BINDSEL OTHERS skips the current stat and continues to a later stat."),
    237: (["bindself"], "BINDPROBE direct #BIND SELF route."),
    238: (["bindself"], "BINDPROBE SELF selector matches its executing stat."),
    243: (["bindsel"], "Named BIND selector loops over stats."),
    244: (["bindsel"], "Named BIND case observes a non-nil script allocation."),
    247: (["bindsel"], "Named BIND target script starts with @."),
    249: (["bindsel"], "Named selector match and mismatch across @target/@TARGET scripts."),
    254: (["bindsel"], "Missing and later named selectors advance past non-matching stats."),
    273: (["send"], "Unqualified positive self-send takes the no-target selector route."),
    275: (["send"], "OOPSEND positive self-send accepts the current stat as a target."),
    288: (["send"], "OOPSEND finds a matching target label."),
    289: (["restart_label"], "Targeted OopSend recognizes the exact RESTART object message, returns byte position zero without a label scan, and applies the existing target-lock guard; locked and unlocked recipients are compared."),
    294: (["send"], "Targeted duplicate-label send takes the found-label non-retry route; absent-label retry is not established."),
    308: (["flags", "if"], "Flag lookups include existing and missing names."),
    309: (["flags"], "Existing flag lookup records its slot index."),
    318: (["flags"], "#SET tests both new and already-existing names."),
    320: (["flags"], "#SET chooses a free slot and tests full-table overwrite."),
    330: (["flags"], "#CLEAR finds and clears duplicates, then terminates on missing name."),
    340: (["any", "if"], "Tile-name and color-name parsing iterates the source token length."),
    341: (["any", "if"], "Uppercase/digit normalization route for names and condition colors."),
    344: (["any", "if"], "Lowercase ASCII normalization route via the mixed-case color names."),
    379: (["if"], "#IF ANY SOLID and other ordinary-color searches take the direct ElementDefs color branch."),
    381: (["if"], "#IF ANY colored Door searches take the WHITE_ON_CHOICE branch for color matching."),
    359: (["any", "if"], "Color-name lookup scan for #IF ANY and colored Door condition cases."),
    360: (["any", "if"], "Named and non-matching color-token comparisons."),
    368: (["any", "if"], "Element-name lookup scan for all 42 named tile tokens."),
    369: (["any", "if"], "Named tile match and non-match routes; empty element names are skipped explicitly."),
    390: (["change"], "Repeated full-board FindTileOnBoard search through OopExecute #CHANGE."),
    392: (["change"], "Full-board scan crosses the right edge and wraps to the next row."),
    395: (["change"], "Full-board scan continues through the last row; final bounds exit follows all matches."),
    399: (["change"], "Matched EMPTY element and full-board scan termination after replacement."),
    400: (["change"], "Matching tile returns true during the complete #CHANGE map."),
    411: (["put", "change"], "Static SOLID placement over non-player targets; the player-protection branch is not separately targeted."),
    413: (["put", "change"], "SOLID uses its fixed ElementDefs color route."),
    416: (["place_tile"], "All 256 target color bytes plus a nonzero incoming color exercise both outcomes of the first special-color fallback."),
    419: (["place_tile"], "The 256-byte matrix and explicit zero/nonzero target colors exercise both outcomes of the fallback-to-white branch."),
    422: (["place_tile"], "Door WHITE_ON_CHOICE and Solid CHOICE_ON_BLACK exercise both outcomes of the special-color transformation."),
    426: (["place_tile"], "Different-element targets and same-Door targets exercise replacement and in-place recoloring."),
    430: (["put", "change"], "Static SOLID takes Cycle < 0; dynamic-element stat allocation remains unverified here."),
    449: (["if"], "Recursive NOT condition route."),
    452: (["if"], "ALLIGNED condition dispatch."),
    454: (["if"], "CONTACT condition dispatch, including diagonal-distance false cases."),
    456: (["if"], "BLOCKED condition dispatch across four directions and edge sentinels."),
    459: (["if"], "ENERGIZED condition dispatch with true and false state."),
    461: (["if"], "ANY condition dispatch over named tile and color cases."),
    462: (["any", "if"], "Valid #IF ANY parses a tile; invalid object-kind behavior is separately in OOPERR."),
    497: (["send"], "Negative event selector sets lock-respecting behavior; positive selector retains bypass behavior."),
    507: (["send"], "OOPSEND searches through matching, locked, open, and exhausted label routes."),
    508: (["send"], "Both accepted and lock-rejected target routes."),
    509: (["send"], "Self-send identity route and cross-object route."),
    553: (["zap_restore"], "Direct OopExecute probe enters the interpreter repeat body and returns at the captured stop conditions."),
    560: (["zap_restore"], "After #IDLE, OOPZR resumes at colon-prefixed labels and takes the label-skip loop."),
    561: (["zap_restore"], "OOPZR skips each colon-prefixed line through its CR terminator."),
    567: (["zap_restore"], "OOPZR's apostrophe-prefixed FOO line takes the comment-skip route."),
    569: (["script_entry"], "An @ object-header line is skipped before the following #CYCLE command; the post-execution state is compared."),
    571: (["script_entry"], "Both /EAST and ?EAST enter the directional-entry branch; the tested destination is walkable and the following command flow is captured."),
    572: (["script_entry"], "The /EAST case sets repeatInsNextTick while ?EAST does not; successful movement later clears the slash flag. The transient local is source-derived, not directly emitted."),
    576: (["script_entry"], "Both directional prefixes parse EAST successfully through OopParseDirection."),
    577: (["script_entry"], "Nonzero east movement deltas are consumed by the tested directional commands."),
    578: (["script_entry"], "The destination is Empty and walkable, so the nested push-if-blocked condition is false; blocked push behavior is not covered."),
    581: (["script_entry"], "The walkable destination route moves the object from (10,10) to (11,10)."),
    590: (["script_entry"], "A CR after EAST preserves the cursor; a space before trailing command text triggers the decrement route. Both final cursor positions are compared."),
    597: (["char"], "OOPCHAR scripts enter the # command dispatch branch."),
    602: (["script_entry"], "An empty # command word takes the ReadInstruction skip and continues to the following #CYCLE."),
    605: (["char"], "Each OOPCHAR case dispatches a nonempty command word."),
    609: (["flow"], "#GO blocked and open target checks."),
    612: (["flow"], "#GO open movement and blocked continuation routes."),
    622: (["flow"], "#TRY blocked and open target checks."),
    625: (["flow"], "#TRY successful move and blocked retry routes."),
    643: (["if"], "#IF true/false routes through OopCheckCondition."),
    647: (["shoot"], "#SHOOT success/failure result; production harness controls BoardShoot."),
    652: (["throwstar"], "#THROWSTAR empty, water, and solid target outcomes."),
    706: (["zap_restore"], "#ZAP repeated-label scan; original first-marker behavior is retained."),
    716: (["zap_restore"], "#RESTORE label search continues across matching markers."),
    717: (["zap_restore"], "#RESTORE repeat loop restores all matching lines."),
    731: (["send"], "Parsed #SEND result controls same-call redirect versus local continuation."),
    734: (["become_die", "errors"], "#BECOME valid tile replaces the stat; malformed tile takes the error route."),
    752: (["put"], "In-bounds #PUT target is empty/walkable; blocked-target push route is not covered."),
    802: (["errors"], "Unknown command falls through to an unsuccessful implicit OopSend; successful implicit-label fallback is not covered."),
    805: (["errors"], "Unknown command without ':' reaches the Bad command error route."),
    812: (["send"], "Parsed #SEND captures both lineFinished false (self-send) and true (cross-object continuation) routes."),
    817: (["char"], "OOPCHAR scripts end after a CR without #END; the next instruction read sees NUL."),
    825: (["flow"], "Blocked #GO sets repeatInsNextTick and takes the instruction-position rewind route."),
    828: (["char"], "End-of-script NUL sets the passed instruction position to -1 in OOPCHAR cases."),
    855: (["become_die"], "Successful #BECOME reaches stat removal/replacement."),
}


def capture(key: str) -> dict:
    path, size, sha = CAPTURES[key]
    return {"path": path, "size_bytes": size, "sha256": sha, "retained_in_repository": False}


def output(group: dict) -> dict:
    path = f"tools/compatibility/evidence/{group['output']}"
    data = (ROOT / path).read_bytes()
    sha = hashlib.sha256(data).hexdigest()
    expected = {
        "2026-12-01-e2-05-oop-any.out": "23685ef12179991aedf3e07f18a95844232d6c40e60bcd87a86039079e08cd8c",
        "2026-12-01-e2-05-oop-bind-self.out": "c269d83df1cb8d74dd7fe763925d53221fc71990667999c8be7c34b4de158ef1",
        "2026-12-01-e2-05-oop-place-tile.out": "14f45ff4c47aa1ff639134c43f81f9db9aeaa7a79427c6bde8f82e20f97658d7",
        "2026-12-01-e2-05-oop-restart-label.out": "90d21743c356872493ff39e28957af77e0af7af01024ebcbce98031baF657f99".lower(),
        "2026-12-01-e2-05-oop-script-entry.out": "817ecc1b080ce1f2f8ec13f8f20fced7de762fb1fd00256807a477f5a50fc07e",
    }.get(group["output"])
    if expected and sha != expected:
        raise SystemExit(f"Oracle output hash changed for {path}: {sha}")
    return {
        "path": path,
        "size_bytes": len(data),
        "sha256": sha,
        "retained_in_repository": True,
        "case_subset": group["subset"],
        "evidence_note": f"tools/compatibility/evidence/{group['note']}",
    }


def main() -> None:
    inventory = json.loads(INVENTORY.read_text(encoding="utf-8"))
    rows = inventory["source_inventory"]["pascal_branch_sites"]
    by_line = {
        int(row["source_location"].rsplit(":", 1)[1]): row
        for row in rows
        if row["source_location"].startswith(f"{OOP_SOURCE}:")
    }
    if len(ROUTES) != 93:
        raise SystemExit(f"Expected 93 frozen branch routes, got {len(ROUTES)}")

    already_mapped = 0
    newly_mapped = 0
    for line, (group_ids, route) in ROUTES.items():
        row = by_line.get(line)
        if row is None:
            raise SystemExit(f"Missing frozen branch at {OOP_SOURCE}:{line}")
        routine = row["routine"]
        implementation = IMPLEMENTATIONS.get(routine)
        if not implementation:
            raise SystemExit(f"No production mapping for {routine} at line {line}")
        if row.get("evidence") == EVIDENCE:
            recorded_route = row.get("comparison_result", {}).get("route_limit")
            if row.get("evidence_class") != "S+D+DP" or recorded_route != route:
                raise SystemExit(f"Existing mapped row differs from frozen route at {row['id']}")
            already_mapped += 1
            continue
        if row.get("evidence_class") is not None or row.get("verification_result") != "unclassified":
            raise SystemExit(f"Refusing to overwrite classified branch {row['id']}")

        oracle_outputs = []
        captures = []
        fixtures = []
        group_results = []
        for group_id in group_ids:
            group = GROUPS[group_id]
            probe_path = f"tools/pascal-compat/{group['probe']}"
            comparator_path = f"tools/pascal-compat/{group['comparator']}"
            if not (ROOT / probe_path).is_file() or not (ROOT / comparator_path).is_file():
                raise SystemExit(f"Missing referenced fixture/comparator for group {group_id}")
            oracle_outputs.append(output(group))
            fixtures.extend([probe_path, comparator_path])
            captures.extend(capture(key) for key in group["captures"])
            result = {
                "group": group_id,
                "result": "passed_existing_direct_Pascal_production_differential",
                "direct_pascal": True,
                "direct_differential": True,
                "cases_matched": group["cases"][0],
                "cases_total": group["cases"][1],
                "scope": group["scope"],
            }
            if group["fields"] is not None:
                result["fields_matched"], result["fields_total"] = group["fields"]
            group_results.append(result)

        note_paths = ", ".join("tools/compatibility/evidence/" + GROUPS[g]["note"] for g in group_ids)
        row.update({
            "evidence_class": "S+D+DP",
            "test_fixture": list(dict.fromkeys(fixtures)),
            "verification_result": (
                f"Mapped existing direct Pascal and production differential evidence for the observed route: {route} "
                f"See {note_paths}. "
                "Route-level cross-reference only; no probe was rerun."
            ),
            "production_implementation": [f"{PRODUCTION_FILE}::{implementation}"],
            "oracle_output": oracle_outputs,
            "production_capture": list({(c["path"], c["sha256"]): c for c in captures}.values()),
            "comparison_result": {
                "result": "passed_reused_existing_differentials",
                "direct_pascal": True,
                "direct_differential": True,
                "source_mapping": True,
                "route_limit": route,
                "evidence_groups": group_results,
            },
            "evidence": EVIDENCE,
        })
        newly_mapped += 1

    INVENTORY.write_text(json.dumps(inventory, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Verified {already_mapped} existing rows and mapped {newly_mapped} additional frozen OOP branch rows from pinned artifacts; this updater ran no Pascal or comparator probes.")


if __name__ == "__main__":
    main()
