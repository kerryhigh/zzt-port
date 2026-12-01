"""Attach existing direct/differential evidence to the frozen OOP branch rows.

This is a one-time, source-reviewed cross-reference. It runs no Pascal or
production probes and refuses to overwrite an already-classified branch row.
Oracle output bytes and hashes are read from the current Git tree so CRLF
evidence remains canonical on Windows.
"""

from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "tools/compatibility/acceptance_inventory.json"
EVIDENCE = "tools/compatibility/evidence/2026-12-01-e2-05-oop-dispatch-branch-map.md"
EVIDENCE_DIR = "tools/compatibility/evidence/"

CAPTURES = {
    "label_62716": ("build/runtime-compatibility/oop_label.wasm", 62716, "f836eed80d240d9f4f81850ac3ece2050494f23302925c0fbe28256f140593b1"),
    "label_63327": ("build/runtime-compatibility/oop_label.wasm", 63327, "2b38827bce91a246c10ee9333acd9e0a7d16cb0312f840093403bcb29285b86d"),
    "label_66350": ("build/runtime-compatibility/oop_label.wasm", 66350, "ebbc35e52f6aaae69dd2521fabd8d03d0677524f256906560b26ee44374b5abd"),
    "label_66655": ("build/runtime-compatibility/oop_label.wasm", 66655, "4c6981d41d0a3d271951896b1d3735a22cec61c7cbac45132866315d79bcc301"),
    "directions": ("build/runtime-compatibility/oop_directions.wasm", 73563, "e21b91336f80cad11af321f94e5ac81a807a018de49b13a58deddc14da4e6575"),
    "errors": ("build/runtime-compatibility/oop_errors.wasm", 71911, "95c0c870d58116f436b60e6e2c3e5bbd829bd7b63a3499caa1661943dadf3119"),
    "board_shoot": ("build/runtime-compatibility/board_shoot.wasm", 32272, "29b3dada27b5769f9a4fafefd32f387000272aa137f39c789f09dea67c7c6633"),
}


def capture(key: str) -> dict:
    path, size, sha = CAPTURES[key]
    return {"path": path, "size_bytes": size, "sha256": sha, "retained_in_repository": False}


def output(path: str, note: str, subset: str) -> dict:
    content = subprocess.check_output(["git", "show", f"HEAD:{path}"], cwd=ROOT)
    return {
        "path": path,
        "size_bytes": len(content),
        "sha256": hashlib.sha256(content).hexdigest(),
        "retained_in_repository": True,
        "case_subset": subset,
        "evidence_note": note,
    }


def fixtures(probe: str, comparator: str) -> list[str]:
    return [f"tools/pascal-compat/{probe}", f"tools/pascal-compat/{comparator}"]


def group(probe: str, comparator: str, out: str, note: str, subset: str,
          capture_keys: list[str], cases: tuple[int, int], fields: tuple[int, int] | None,
          scope: str) -> dict:
    return {
        "fixtures": fixtures(probe, comparator),
        "oracle": (f"tools/compatibility/evidence/{out}", f"{EVIDENCE_DIR}{note}", subset),
        "captures": capture_keys,
        "cases": cases,
        "fields": fields,
        "scope": scope,
    }


GROUPS = {
    "then": group("OOPTHEN.PAS", "compare-oop-then.js", "2026-12-01-e2-05-oop-then.out", "2026-12-01-e2-05-oop-then-and-production-command-cross-reference.md", "cases 1-2; true and false literal #IF ... THEN", ["label_63327"], (2, 2), (14, 14), "Both literal-THEN separator outcomes."),
    "flow": group("OOPFLOW.PAS", "compare-oop-flow.js", "2026-12-01-e2-05-oop-flow.out", "2026-12-01-e2-05-oop-command-cross-reference.md", "cases 1-11; OOPFLOW command matrix", ["label_62716"], (11, 11), (121, 121), "Snapshots include IDLE, END, ENDGAME, LOCK/UNLOCK, RESTART, blocked/open GO, and blocked/open TRY."),
    "directions": group("OOPDIR.PAS", "compare-oop-directions.js", "2026-11-30-e2-05-oop-directions.out", "2026-11-30-e2-05-oop-directions.md", "28 #WALK cases; all 19 direction words", ["directions"], (28, 28), (420, 420), "All direction words and captured nested modifiers execute through #WALK."),
    "random_walk": group("OOPRND.PAS", "compare-oop-random-walk.js", "2026-12-01-e2-05-oop-random-walk.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "cases 1-6; controlled random-walk routes", ["directions"], (6, 6), (66, 66), "Controlled random-walk routes; not general RNG call-site coverage."),
    "flags": group("OOPFLAGS.PAS", "compare-oop-flags.js", "2026-12-01-e2-05-oop-flags.out", "2026-12-01-e2-05-oop-flags-cross-reference.md", "22 rows; SET, CLEAR and END routes", ["label_62716"], (22, 22), (427, 427), "Duplicate clear, insertion, case-insensitive duplicate, full-table overwrite, and END routes."),
    "if": group("OOPIFPRB.PAS", "compare-oop-if.js", "2026-12-01-e2-05-oop-if.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "cases 1-55; #IF outcomes", ["label_62716"], (55, 55), None, "All 55 captured #IF outcomes matched."),
    "shoot": group("OOPSHOOT.PAS", "compare-oop-shoot.js", "2026-12-01-e2-05-oop-shoot.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "cases 1-2; successful and blocked shot", ["label_62716"], (2, 2), (24, 24), "OOP #SHOOT state and sound queue; harness deterministically controls BoardShoot success."),
    "throwstar": group("OOPTHRW.PAS", "compare-oop-throwstar.js", "2026-12-01-e2-05-oop-throwstar.out", "2026-12-01-e2-05-oop-throwstar-differential.md", "three Empty/Water/Solid target cases", ["board_shoot"], (3, 3), (63, 63), "Actual production BoardShoot and stat-add path; deterministic Star draw callback supplied by harness."),
    "counter": group("OOPGIV.PAS", "compare-oop-counter.js", "2026-12-01-e2-05-oop-give-take.out", "2026-12-01-e2-05-oop-give-take-counter-cross-reference.md", "cases 1-24; six counters x GIVE/TAKE boundary values", ["label_62716"], (24, 24), (72, 72), "Both GIVE and TAKE; six counters; positive values; subtraction choices and both nonnegative-result outcomes."),
    "errors": group("OOPERR.PAS", "compare-oop-errors.js", "2026-11-30-e2-05-oop-errors.out", "2026-11-30-e2-05-oop-errors-differential.md", "nine named OopError routes; PUT zero/invalid tile, BECOME invalid tile, and CHANGE invalid source/destination", ["errors"], (9, 9), (144, 144), "Nine error routes and stable fields; malformed CHANGE board mutations depending on Pascal local residue are excluded."),
    "zap_restore": group("OOPZR.PAS", "compare-oop-zap-restore.js", "2026-12-01-e2-05-oop-zap-restore.out", "2026-12-01-e2-05-oop-zap-restore-differential.md", "two checkpoints after ZAP and RESTORE", ["label_66655"], (2, 2), (116, 116), "Both checkpoints and every object-code byte; one ZAP marker then all RESTORE markers."),
    "send": group("OOPSEND.PAS", "compare-oop-send.js", "2026-12-01-e2-05-oop-send.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "five send outcomes", ["label_62716"], (5, 5), (13, 13), "Five captured SEND selector/outcome rows."),
    "become_die": group("OOPBD.PAS", "compare-oop-become-die.js", "2026-12-01-e2-05-oop-become-die.out", "2026-12-01-e2-05-oop-become-die-and-stat-removal.md", "successful BECOME SOLID and DIE cases", ["label_66350"], (2, 2), (14, 14), "Successful replacements after actual stat removal; malformed BECOME is separately covered by OOPERR."),
    "put": group("OOPPUT.PAS", "compare-oop-put.js", "2026-12-01-e2-05-oop-put.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "eight cardinal board-edge cases", ["label_62716"], (8, 8), (80, 80), "Target cells on accepted and rejected cardinal board boundaries."),
    "change": group("OOPCHG.PAS", "compare-oop-change.js", "2026-12-01-e2-05-oop-change.out", "2026-12-01-e2-05-oop-command-cross-reference.md", "valid EMPTY to SOLID full-board map and END", ["label_62716"], (1, 1), (3172, 3172), "1,586 board cells and both element/color fields; includes default color and scan termination."),
    "play": group("OOPPLAY.PAS", "compare-oop-play.js", "2026-12-01-e2-05-oop-play.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "five sound-queue cases, including empty and nonempty text", ["label_62716"], (5, 5), (72, 72), "Stable sound state and queue fields; PIT playback cursor/duration is environment dependent."),
    "cycle": group("OOPGIV.PAS", "compare-oop-counter.js", "2026-12-01-e2-05-oop-give-take.out", "2026-12-01-e2-05-oop-give-take-counter-cross-reference.md", "each of 24 scripts continues into positive #CYCLE 5", ["label_62716"], (24, 24), (72, 72), "Positive #CYCLE route only; no zero/negative value route."),
    "char": group("OOPCHAR.PAS", "compare-oop-char.js", "2026-12-01-e2-05-oop-char.out", "2026-12-01-e2-05-oop-command-cross-reference.md", "values -32768,-1,0,1,127,255,256,32767", ["label_62716"], (8, 8), (32, 32), "Valid and invalid character values."),
    "bind": group("BINDSEL.PAS", "compare-oop-bind.js", "2026-12-01-e2-05-oop-bindsel.out", "2026-12-01-e2-05-oop-existing-command-cross-reference.md", "five matching and missing selector cases", ["label_62716"], (5, 5), (25, 25), "Successful and unsuccessful OopIterateStat routes; pointer identity is not compared."),
}

# Each frozen source line maps to one existing probe group and a precise route.
ROUTES = {
    600: ("then", "OOPTHEN cases 1-2"), 606: ("flow", "OOPFLOW cases 8-9"), 619: ("flow", "OOPFLOW cases 10-11"),
    631: ("directions", "OOPDIR cases 1-28; OOPRND cases 1-6"), 635: ("flags", "OOPFLAGS SET routes"), 638: ("flags", "OOPFLAGS CLEAR routes"), 641: ("if", "OOPIFPRB cases 1-55"),
    645: ("shoot", "OOPSHOOT cases 1-2; BoardShoot outcome is harness controlled"), 650: ("throwstar", "OOPTHRW cases 1-3"), 655: ("counter", "OOPGIV cases 1-24"),
    656: ("counter", "GIVE and TAKE routes across all six counters"), 662: ("counter", "HEALTH: OOPGIV cases 1-4"), 664: ("counter", "AMMO: OOPGIV cases 5-8"),
    666: ("counter", "GEMS: OOPGIV cases 9-12"), 668: ("counter", "TORCHES: OOPGIV cases 13-16"), 670: ("counter", "SCORE: OOPGIV cases 17-20"), 672: ("counter", "TIME: OOPGIV cases 21-24"),
    677: ("counter", "Valid names only; unknown-counter nil route is not covered"), 679: ("counter", "OopValue=1 only; nonpositive route is not covered"), 680: ("counter", "Both TAKE subtraction and GIVE addition"), 683: ("counter", "Both nonnegative and negative-result routes"),
    692: ("flags", "OOPFLAGS END route; also appears as terminator in other fixtures"), 695: ("flow", "OOPFLOW case 4"), 697: ("flow", "OOPFLOW cases 1-2"), 699: ("flow", "OOPFLOW case 7"),
    702: ("zap_restore", "Checkpoint after #ZAP"), 712: ("zap_restore", "Checkpoint after #RESTORE"), 725: ("flow", "OOPFLOW case 5"), 727: ("flow", "OOPFLOW case 6"), 729: ("send", "OOPSEND cases 1-5"),
    733: ("become_die", "Successful OOPBD #BECOME; malformed BECOME from OOPERR"), 741: ("put", "OOPPUT cases 1-8 plus OOPERR error routes"), 743: ("errors", "OOPERR zero-direction #PUT case"), 745: ("errors", "OOPERR invalid-tile #PUT case"), 747: ("put", "OOPPUT cases 1-8; accepted and rejected edge coordinates"),
    757: ("change", "OOPCHG full-board case plus OOPERR malformed-tile routes"), 758: ("errors", "OOPERR invalid source-tile #CHANGE; undefined-residue mutation excluded"), 760: ("errors", "OOPERR invalid destination-tile #CHANGE; undefined-residue mutation excluded"),
    765: ("change", "OOPCHG EMPTY to SOLID default-color route"), 770: ("change", "OOPCHG full-board FindTileOnBoard scan to termination"),
    772: ("play", "OOPPLAY cases 1-5"), 774: ("play", "OOPPLAY empty and nonempty text routes"), 777: ("cycle", "#CYCLE dispatch in all 24 OOPGIV scripts"), 779: ("cycle", "Positive value route only; false outcome is untested"),
    781: ("char", "OOPCHAR cases 1-8"), 783: ("char", "Valid and invalid values in OOPCHAR cases 1-8"), 787: ("become_die", "OOPBD successful #DIE replacement"), 791: ("bind", "BINDSEL cases 1-5"), 794: ("bind", "OopIterateStat match and no-match routes"),
}

EXTRA_GROUPS = {733: ["errors"], 741: ["errors"], 757: ["errors"]}


def main() -> None:
    inventory = json.loads(INVENTORY.read_text(encoding="utf-8"))
    rows = inventory["source_inventory"]["pascal_branch_sites"]
    by_line = {int(row["source_location"].rsplit(":", 1)[1]): row for row in rows
               if row["source_location"].startswith("third_party/reconstruction-of-zzt/SRC/OOP.PAS:")}
    if len(ROUTES) != 49:
        raise SystemExit(f"Expected 49 frozen OOP branch mappings, found {len(ROUTES)}")
    for line, (group_id, subset) in ROUTES.items():
        row = by_line.get(line)
        if row is None:
            raise SystemExit(f"Missing frozen branch at OOP.PAS:{line}")
        if row.get("evidence_class") not in (None, "S+D+DP"):
            raise SystemExit(f"Refusing to overwrite prior evidence at {row['id']}")
        group_ids = list(dict.fromkeys([group_id, *EXTRA_GROUPS.get(line, [])]))
        outputs, captures, fixtures_list, results, evidence_notes = [], [], [], [], []
        for current_group in group_ids:
            item = GROUPS[current_group]
            path, note, artifact_subset = item["oracle"]
            outputs.append(output(path, note, f"{artifact_subset}; branch route: {subset}"))
            captures.extend(capture(key) for key in item["captures"])
            fixtures_list.extend(item["fixtures"])
            evidence_notes.append(note)
            group_result = {
                "group": current_group,
                "result": "passed_existing_direct_Pascal_production_differential",
                "direct_pascal": True,
                "direct_differential": True,
                "cases_matched": item["cases"][0],
                "cases_total": item["cases"][1],
                "scope": item["scope"],
            }
            if item["fields"] is not None:
                group_result.update({"fields_matched": item["fields"][0], "fields_total": item["fields"][1]})
            results.append(group_result)
        row.update({
            "evidence_class": "S+D+DP",
            "test_fixture": list(dict.fromkeys(fixtures_list)),
            "verification_result": (
                f"Mapped from existing direct Pascal and production differential evidence ({subset}); route-level coverage only. "
                f"See {'; '.join(dict.fromkeys(evidence_notes))}. No probe was rerun for this cross-reference."
            ),
            "production_implementation": ["third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute"],
            "oracle_output": outputs,
            "production_capture": list({(c["path"], c["sha256"]): c for c in captures}.values()),
            "comparison_result": {
                "result": "passed_reused_existing_differentials",
                "direct_pascal": True,
                "direct_differential": True,
                "source_mapping": True,
                "evidence_groups": results,
            },
            "evidence": EVIDENCE,
        })
    INVENTORY.write_text(json.dumps(inventory, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Mapped {len(ROUTES)} frozen OOP branch rows; no Pascal or differential invocation added.")


if __name__ == "__main__":
    main()
