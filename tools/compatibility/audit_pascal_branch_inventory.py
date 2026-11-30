"""Check frozen Pascal branch sites against executable source tokens."""

from __future__ import annotations

import json
import argparse
import re
import sys
from pathlib import Path

from pascal_lexer import mask_pascal_comments_and_strings, pascal_lexical_kinds

ROOT = Path(__file__).resolve().parents[2]
SOURCE_ROOT = ROOT / "third_party/reconstruction-of-zzt/SRC"
INVENTORY = ROOT / "tools/compatibility/acceptance_inventory.json"
SOURCE_UNITS = (
    "ZZT.PAS", "GAMEVARS.PAS", "GAME.PAS", "ELEMENTS.PAS", "OOP.PAS",
    "EDITOR.PAS", "INPUT.PAS", "KEYS.PAS", "SOUNDS.PAS", "TXTWIND.PAS",
    "VIDEO.PAS",
)
BRANCH_RE = re.compile(r"\b(if|case|while|repeat|for)\b", re.IGNORECASE)
EVIDENCE_PATH = "tools/compatibility/evidence/2026-11-30-e2-01-pascal-branch-source-audit.md"


def main(apply_exclusions: bool = False) -> int:
    inventory = json.loads(INVENTORY.read_text(encoding="utf-8"))
    actual_sites: set[str] = set()
    non_code_site_kinds: dict[str, str] = {}
    for unit in SOURCE_UNITS:
        path = SOURCE_ROOT / unit
        source = path.read_text(encoding="latin-1")
        masked_lines = mask_pascal_comments_and_strings(source).splitlines()
        relative = path.relative_to(ROOT).as_posix()
        char_kinds = pascal_lexical_kinds(source)
        actual_sites.update(
            f"{relative}:{line_number}"
            for line_number, line in enumerate(masked_lines, 1)
            if BRANCH_RE.search(line)
        )
        for match in BRANCH_RE.finditer(source):
            line_number = source.count("\n", 0, match.start()) + 1
            location = f"{relative}:{line_number}"
            match_kinds = set(char_kinds[match.start():match.end()])
            if "code" not in match_kinds and match_kinds:
                non_code_site_kinds[location] = "comment" if match_kinds == {"comment"} else "string_literal" if match_kinds == {"string"} else "mixed_comment_and_string"

    inventory_sites: set[str] = set()
    excluded_sites: set[str] = set()
    entries_by_location: dict[str, list[dict]] = {}
    for entry in inventory["source_inventory"]["pascal_branch_sites"]:
        location = entry["source_location"]
        entries_by_location.setdefault(location, []).append(entry)
        is_non_executable = entry.get("scope_status", "").startswith("excluded_non_executable_")
        destination = excluded_sites if is_non_executable else inventory_sites
        destination.add(location)

    duplicate_sites = sorted(
        location for location, entries in entries_by_location.items() if len(entries) > 1
    )
    false_sites = sorted(inventory_sites - actual_sites)
    missing_sites = sorted(actual_sites - inventory_sites)
    stale_exclusions = sorted(excluded_sites & actual_sites)
    unverified_exclusions = sorted(excluded_sites - set(non_code_site_kinds))
    non_code_records = excluded_sites | set(false_sites)
    comment_count = sum(1 for location in non_code_records if non_code_site_kinds.get(location) == "comment")
    string_count = sum(1 for location in non_code_records if non_code_site_kinds.get(location) == "string_literal")
    mixed_count = sum(1 for location in non_code_records if non_code_site_kinds.get(location) == "mixed_comment_and_string")

    print(f"Executable Pascal branch lines: {len(actual_sites)}")
    print(f"Frozen branch records: {len(inventory_sites) + len(excluded_sites)}")
    print(f"Explicit non-executable exclusions: {len(excluded_sites)}")
    print(f"Comment-only branch records: {comment_count}")
    print(f"String-literal-only branch records: {string_count}")
    print(f"Mixed comment/string branch records: {mixed_count}")
    print(f"Unclassified non-code records: {len(false_sites)}")
    print(f"Executable branches missing from inventory: {len(missing_sites)}")
    print(f"Incorrect exclusions of executable branches: {len(stale_exclusions)}")
    print(f"Excluded records without a comment/string token: {len(unverified_exclusions)}")
    print(f"Duplicate inventory source locations: {len(duplicate_sites)}")
    for value in false_sites:
        source_text = entries_by_location[value][0].get("source_text", "")
        print(f"unclassified_non_code: {value}: {source_text}")
    for label, values in (
        ("missing_executable", missing_sites),
        ("incorrect_exclusion", stale_exclusions),
        ("unverified_exclusion", unverified_exclusions),
        ("duplicate", duplicate_sites),
    ):
        for value in values:
            print(f"{label}: {value}")

    audit_failed = bool(missing_sites or stale_exclusions or unverified_exclusions or mixed_count or duplicate_sites)
    if apply_exclusions and not audit_failed:
        by_location = {
            entry["source_location"]: entry
            for entry in inventory["source_inventory"]["pascal_branch_sites"]
        }
        for location in false_sites:
            entry = by_location[location]
            entry["evidence_class"] = "S"
            entry["scope_status"] = "excluded_non_executable_text"
            entry["scope_resolution"] = (
                "The recorded branch keyword occurs only inside a Pascal comment or "
                "string literal; lexical masking leaves no executable branch token "
                "at this source line. This source-only exclusion makes no runtime "
                "compatibility claim."
            )
            entry["test_fixture"] = ["tools/compatibility/audit_pascal_branch_inventory.py", EVIDENCE_PATH]
            entry["verification_result"] = (
                "Explicitly excluded as non-executable comment/string text by the "
                "position-preserving Pascal lexical audit; no behavioral test credit."
            )
        for location in excluded_sites | set(false_sites):
            if location in non_code_site_kinds:
                by_location[location]["non_executable_text_kind"] = non_code_site_kinds[location]
        branch_entries = inventory["source_inventory"]["pascal_branch_sites"]
        inventory["summary"]["branch_sites_executable"] = len(actual_sites)
        inventory["summary"]["branch_sites_non_executable_excluded"] = sum(
            1 for entry in branch_entries
            if entry.get("scope_status") == "excluded_non_executable_text"
        )
        inventory["summary"]["branch_comment_text_exclusions"] = sum(
            1 for entry in branch_entries
            if entry.get("scope_status") == "excluded_non_executable_text"
            and entry.get("non_executable_text_kind") == "comment"
        )
        inventory["summary"]["branch_string_text_exclusions"] = sum(
            1 for entry in branch_entries
            if entry.get("scope_status") == "excluded_non_executable_text"
            and entry.get("non_executable_text_kind") == "string_literal"
        )
        INVENTORY.write_text(json.dumps(inventory, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        if false_sites:
            print(f"Applied explicit source-only exclusions: {len(false_sites)}")
        else:
            print("No new non-executable branch records; refreshed the audit metadata.")
    elif apply_exclusions and audit_failed:
        print("Refusing to apply exclusions while executable coverage, stale exclusions, or uniqueness checks fail.")

    return int(audit_failed or (bool(false_sites) and not apply_exclusions))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply-confirmed-exclusions",
        action="store_true",
        help="classify only frozen records proven non-executable by the lexical audit",
    )
    args = parser.parse_args()
    sys.exit(main(apply_exclusions=args.apply_confirmed_exclusions))
