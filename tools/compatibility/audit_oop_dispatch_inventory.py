"""Audit and, once, correct the finite source-driven E2-05 OOP inventory."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from oop_source_inventory import (
    ROOT,
    dynamic_oop_word_records,
    parser_error_records,
    static_oop_alias_records,
    static_oop_word_records,
)


INVENTORY_PATH = ROOT / "tools/compatibility/acceptance_inventory.json"
EVIDENCE_PATH = "tools/compatibility/evidence/2026-11-30-e2-05-oop-dynamic-token-inventory.md"
CURRENT_REVISION = "engine-2.0-initial-freeze-correction-1"
SOURCE_BASE_REVISION = "engine-2.0-initial-freeze"
CLEAN_RUN = "2026-11-29-c785d2a-clean-suite"
SOURCE_REVISION = "c785d2a46b359879cbfacc6fda45af4d128beb6d"
SOURCE_TREE = "721abc67c9a72ab61b63a7417ff33090bd38416f"

OOPANY = {
    "path": "build/pascal-compat-verification/OOPANY.OUT",
    "bytes": 738,
    "sha256": "23685ef12179991aedf3e07f18a95844232d6c40e60bcd87a86039079e08cd8c",
}
OOPIF = {
    "path": "build/pascal-compat-verification/OOPIF.OUT",
    "bytes": 321,
    "sha256": "d752ee7b54ed2194d4490703879ad90aabd8606ffc155ff4adeee4cc92dda5e4",
}
BINDSEL = {
    "path": "build/pascal-compat-verification/BINDSEL.OUT",
    "bytes": 61,
    "sha256": "ab8298aebc840856a2e71783af301f262b8f8a88cdfc08ce059d3b5d95ba7b02",
}
BINDPROB = {
    "path": "build/pascal-compat-verification/BINDPROB.OUT",
    "bytes": 16,
    "sha256": "c269d83df1cb8d74dd7fe763925d53221fc71990667999c8be7c34b4de158ef1",
}
PRODUCTION = {
    "path": "build/runtime-compatibility/oop_label.wasm",
    "bytes": 62531,
    "sha256": "911798cb6bffb04d4c523e09dfe65dc1ad21ef420a5cbc8669026c5228c9ff90",
}


def _id_map(items: list[dict]) -> dict[str, dict]:
    result = {item["id"]: item for item in items}
    if len(result) != len(items):
        raise ValueError("Duplicate source inventory IDs")
    return result


def _decorate_token_evidence(record: dict) -> None:
    kind = record["kind"]
    if kind == "oop_tile_element_token":
        record.update({
            "production_implementation": [
                "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_parse_tile",
                "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_check_condition (#IF ANY dispatch)",
            ],
            "test_fixture": [
                "tools/pascal-compat/OOPANYPRB.PAS (element IDs 0..53)",
                "tools/pascal-compat/compare-oop-any.js",
            ],
            "oracle_output": {
                **OOPANY,
                "clean_run": CLEAN_RUN,
                "source_revision": SOURCE_REVISION,
                "source_tree_sha": SOURCE_TREE,
                "retained_in_repository": False,
            },
            "production_capture": PRODUCTION.copy(),
            "comparison_result": {
                "result": "passed",
                "source_element_ids_checked": 54,
                "named_tokens_matched": 42,
                "named_tokens_total": 42,
                "empty_name_skips_matched": 12,
                "direct_pascal": True,
                "direct_differential": True,
                "current_comparison_invocation": "2026-11-30 compare-oop-any.js; exit 0",
            },
            "evidence_class": "S+D+DP",
            "verification_result": (
                "All 54 source element IDs are represented; the 42 normalized nonempty names matched positive and "
                "negative OOPANY outcomes, and all 12 empty names were skipped by the direct Pascal probe."
            ),
            "evidence": EVIDENCE_PATH,
        })
        return

    if kind == "oop_tile_color_token":
        color = record["word"]
        case_ids = {
            "BLUE": [13, 14],
            "GREEN": [15, 16],
            "CYAN": [17, 18],
            "RED": [19, 20],
            "PURPLE": [21, 22],
            "YELLOW": [23, 24],
            "WHITE": [25, 26],
        }[color]
        record.update({
            "production_implementation": [
                "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_parse_tile",
                "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_check_condition (#IF ANY dispatch)",
            ],
            "test_fixture": [
                f"tools/pascal-compat/OOPIFPRB.PAS#cases {case_ids}",
                "tools/runtime-compat/oop_label.c::run_oop_if_condition_checks",
                "tools/pascal-compat/compare-oop-if.js",
            ],
            "case_ids": case_ids,
            "oracle_output": {
                **OOPIF,
                "clean_run": CLEAN_RUN,
                "source_revision": SOURCE_REVISION,
                "source_tree_sha": SOURCE_TREE,
                "retained_in_repository": False,
            },
            "production_capture": PRODUCTION.copy(),
            "comparison_result": {
                "result": "passed",
                "matched_cases": len(case_ids),
                "configured_cases": len(case_ids),
                "full_probe_cases_matched": 55,
                "full_probe_cases_total": 55,
                "direct_pascal": True,
                "direct_differential": True,
                "current_comparison_invocation": "2026-11-30 compare-oop-if.js; exit 0",
            },
            "evidence_class": "S+D+DP",
            "verification_result": (
                f"The {color.title()} ColorNames tile modifier matched its positive and negative door-color cases; "
                "the complete 55-case #IF differential passed."
            ),
            "evidence": EVIDENCE_PATH,
        })
        return

    if kind == "oop_bind_selector":
        selector = record["word"]
        record["production_implementation"] = [
            "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_iterate_stat",
            "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute (#BIND dispatch)",
        ]
        if selector in ("ALL", "OTHERS"):
            case_ids = {"ALL": [2], "OTHERS": [1, 5]}[selector]
            record.update({
                "test_fixture": [
                    f"tools/pascal-compat/BINDSEL.PAS#cases {case_ids}",
                    "tools/runtime-compat/oop_label.c::run_oop_bind_selector_checks",
                    "tools/pascal-compat/compare-oop-bind.js",
                ],
                "case_ids": case_ids,
                "oracle_output": {
                    **BINDSEL,
                    "clean_run": CLEAN_RUN,
                    "source_revision": SOURCE_REVISION,
                    "source_tree_sha": SOURCE_TREE,
                    "retained_in_repository": False,
                },
                "production_capture": PRODUCTION.copy(),
                "comparison_result": {
                    "result": "passed",
                    "selector_cases_matched": len(case_ids),
                    "selector_cases_total": len(case_ids),
                    "full_probe_cases_matched": 5,
                    "full_probe_cases_total": 5,
                    "numeric_fields_matched": 25,
                    "numeric_fields_total": 25,
                    "direct_pascal": True,
                    "direct_differential": True,
                    "current_comparison_invocation": "2026-11-30 compare-oop-bind.js; exit 0",
                },
                "evidence_class": "S+D+DP",
                "verification_result": f"The #BIND {selector} selector matched its direct Pascal case(s); all five BINDSEL scenarios and 25 fields passed.",
                "evidence": EVIDENCE_PATH,
            })
        else:
            record.update({
                "test_fixture": [
                    "tools/pascal-compat/BINDPROBE.PAS#BIND SELF (first BINDPROB.OUT row)",
                    "tools/runtime-compat/oop_label.c::run_oop_bind_self_checks",
                    "tools/runtime-compat/run.js::run_oop_bind_self_checks",
                ],
                "oracle_output": {
                    **BINDPROB,
                    "clean_run": CLEAN_RUN,
                    "source_revision": SOURCE_REVISION,
                    "source_tree_sha": SOURCE_TREE,
                    "retained_in_repository": False,
                },
                "production_capture": PRODUCTION.copy(),
                "production_regression_result": {
                    "result": "passed_production_only_assertion",
                    "checks": [
                        "self-bound script pointer and length retained",
                        "following #CYCLE 7 executed",
                        "no self-buffer free recorded",
                    ],
                },
                "evidence_class": "S+D+P",
                "verification_result": (
                    "Direct Pascal BINDPROBE and the production-only runtime assertion agree on self-binding; "
                    "there is no direct Pascal-to-production differential for the SELF selector yet."
                ),
                "evidence": EVIDENCE_PATH,
            })
        return

    raise ValueError(f"No evidence mapping for dynamic OOP inventory kind {kind}")


def _decorate_dynamic(records: list[dict]) -> list[dict]:
    for record in records:
        if record["kind"] == "oop_tile_element_token":
            _decorate_token_evidence(record)
        elif record["kind"] == "oop_tile_color_token":
            _decorate_token_evidence(record)
        elif record["kind"] == "oop_bind_selector":
            _decorate_token_evidence(record)
        else:
            raise ValueError(f"Unexpected dynamic OOP source inventory kind: {record['kind']}")
    return records


def _source_facts_match(actual: dict, expected: dict) -> bool:
    keys = (
        "id", "kind", "word", "words", "element_id", "name", "color_index",
        "source_occurrences", "source_location", "source_text", "routine", "error_message_prefix",
        "production_implementation",
    )
    return all(actual.get(key) == expected.get(key) for key in keys if key in expected)


def audit(inventory: dict) -> list[str]:
    errors: list[str] = []
    source = inventory["source_inventory"]
    word_rows = source.get("oop_words_aliases_and_parser_tokens", [])
    error_rows = source.get("oop_parser_error_paths", [])

    expected_static = _id_map(static_oop_word_records())
    expected_aliases = _id_map(static_oop_alias_records())
    expected_dynamic = _id_map(dynamic_oop_word_records())
    expected_errors = _id_map(parser_error_records())
    actual_words = _id_map(word_rows)
    actual_errors = _id_map(error_rows)

    expected_word_ids = set(expected_static) | set(expected_dynamic)
    if set(actual_words) != expected_word_ids:
        errors.append(
            "OOP token inventory IDs differ from source: "
            f"missing={sorted(expected_word_ids - set(actual_words))}; "
            f"stale={sorted(set(actual_words) - expected_word_ids)}"
        )
    for item_id, expected in {**expected_static, **expected_dynamic}.items():
        actual = actual_words.get(item_id)
        if actual and not _source_facts_match(actual, expected):
            errors.append(f"Source facts differ for {item_id}")

    if set(actual_errors) != set(expected_errors):
        errors.append(
            "OopError inventory IDs differ from source: "
            f"missing={sorted(set(expected_errors) - set(actual_errors))}; "
            f"stale={sorted(set(actual_errors) - set(expected_errors))}"
        )
    for item_id, expected in expected_errors.items():
        actual = actual_errors.get(item_id)
        if actual and not _source_facts_match(actual, expected):
            errors.append(f"Source facts differ for {item_id}")

    actual_aliases = _id_map(source.get("oop_alias_groups", []))
    if set(actual_aliases) != set(expected_aliases):
        errors.append(
            "OOP alias-group IDs differ from source: "
            f"missing={sorted(set(expected_aliases) - set(actual_aliases))}; "
            f"stale={sorted(set(actual_aliases) - set(expected_aliases))}"
        )
    for item_id, expected in expected_aliases.items():
        actual = actual_aliases.get(item_id)
        if actual and not _source_facts_match(actual, expected):
            errors.append(f"Source facts differ for {item_id}")

    # AC001 requires a new source token/error/alias to gain an oracle row, not
    # merely a new inventory ID. Keep this check tied to the frozen source
    # groups so additions cannot silently enter with source-only evidence.
    for group_name, records in (
        ("OOP token", word_rows),
        ("OOP alias", source.get("oop_alias_groups", [])),
        ("OOP parser error", error_rows),
    ):
        for record in records:
            item_id = record.get("id", "<missing id>")
            evidence_classes = set((record.get("evidence_class") or "").split("+"))
            missing_classes = {"S", "D", "DP"} - evidence_classes
            if missing_classes:
                errors.append(
                    f"{group_name} {item_id} lacks required evidence classes: "
                    f"{', '.join(sorted(missing_classes))}"
                )
            for field in ("test_fixture", "oracle_output", "evidence"):
                if not record.get(field):
                    errors.append(f"{group_name} {item_id} lacks {field} mapping")
            evidence_value = record.get("evidence")
            evidence_paths = (
                evidence_value
                if isinstance(evidence_value, list)
                else [part.strip() for part in evidence_value.split(";")]
                if isinstance(evidence_value, str)
                else []
            )
            for evidence_path in evidence_paths:
                if evidence_path and not (ROOT / evidence_path).is_file():
                    errors.append(f"{group_name} {item_id} references missing evidence: {evidence_path}")

    # AC005's finite route-coverage gate is closed only when every executable
    # OOP branch site has direct Pascal/production evidence. Compound-condition
    # truth tables and surrounding interactions remain AC002 work.
    oop_rows = [
        record for record in source.get("pascal_branch_sites", [])
        if "OOP.PAS:" in record.get("source_location", "")
    ]
    oop_excluded = [
        record for record in oop_rows
        if record.get("scope_status") == "excluded_non_executable_text"
    ]
    oop_executable = [record for record in oop_rows if record not in oop_excluded]
    if len(oop_rows) != 185:
        errors.append(f"Frozen OOP branch row count changed: expected 185, found {len(oop_rows)}")
    if len(oop_excluded) != 7:
        errors.append(f"Frozen OOP non-executable exclusion count changed: expected 7, found {len(oop_excluded)}")
    if len(oop_executable) != 178:
        errors.append(f"Frozen OOP executable branch count changed: expected 178, found {len(oop_executable)}")

    for record in oop_executable:
        evidence_classes = set((record.get("evidence_class") or "").split("+"))
        missing_classes = {"D", "DP"} - evidence_classes
        if missing_classes:
            errors.append(
                f"AC005 OOP branch {record.get('id', '<missing id>')} lacks direct route evidence: "
                f"{', '.join(sorted(missing_classes))}"
            )

    # Every D+DP claim, including malformed rows, must retain a fixture, oracle
    # output, and checked-in evidence note.
    for record in oop_rows:
        evidence_classes = set((record.get("evidence_class") or "").split("+"))
        if not {"D", "DP"}.issubset(evidence_classes):
            continue
        item_id = record.get("id", "<missing id>")
        for field in ("test_fixture", "oracle_output", "evidence"):
            if not record.get(field):
                errors.append(f"OOP branch {item_id} claims D+DP without {field} mapping")
        evidence_value = record.get("evidence")
        evidence_paths = (
            evidence_value
            if isinstance(evidence_value, list)
            else [part.strip() for part in evidence_value.split(";")]
            if isinstance(evidence_value, str)
            else []
        )
        for evidence_path in evidence_paths:
            if evidence_path and not (ROOT / evidence_path).is_file():
                errors.append(f"OOP branch {item_id} references missing evidence: {evidence_path}")

    duplicate_ids = (
        len(actual_words) != len(word_rows)
        or len(actual_errors) != len(error_rows)
        or len(actual_aliases) != len(source.get("oop_alias_groups", []))
    )
    if duplicate_ids:
        errors.append("Duplicate OOP word or parser-error inventory IDs")
    return errors


def apply_source_correction(inventory: dict) -> None:
    if inventory.get("inventory_revision") != SOURCE_BASE_REVISION:
        raise ValueError("One-time correction only applies to the initial frozen inventory revision")
    source = inventory["source_inventory"]
    existing = _id_map(source["oop_words_aliases_and_parser_tokens"])
    expected_static = _id_map(static_oop_word_records())
    if set(existing) != set(expected_static):
        raise ValueError("Initial static OOP literal inventory changed; inspect before applying correction")
    for item_id, expected in expected_static.items():
        if not _source_facts_match(existing[item_id], expected):
            raise ValueError(f"Initial OOP literal row no longer matches source: {item_id}")

    dynamic = _decorate_dynamic(dynamic_oop_word_records())
    if any(item["id"] in existing for item in dynamic):
        raise ValueError("Dynamic token IDs already exist; refusing to overwrite frozen rows")
    source["oop_words_aliases_and_parser_tokens"].extend(dynamic)
    source["oop_parser_error_paths"] = parser_error_records()
    for error in source["oop_parser_error_paths"]:
        error["evidence_class"] = "S"
        error["verification_result"] = (
            "Source-enumerated path and trigger only; direct compiled-Pascal output and production differential remain pending."
        )

    inventory["inventory_revision"] = CURRENT_REVISION
    inventory["summary"]["oop_words"] = len(source["oop_words_aliases_and_parser_tokens"])
    inventory["summary"]["oop_tile_element_tokens"] = sum(
        item["kind"] == "oop_tile_element_token" for item in dynamic
    )
    inventory["summary"]["oop_tile_color_tokens"] = sum(
        item["kind"] == "oop_tile_color_token" for item in dynamic
    )
    inventory["summary"]["oop_bind_selectors"] = sum(
        item["kind"] == "oop_bind_selector" for item in dynamic
    )
    inventory["summary"]["oop_parser_error_paths"] = len(source["oop_parser_error_paths"])
    inventory["source_inventory_correction"] = {
        "revision": CURRENT_REVISION,
        "date": "2026-11-30",
        "reason": (
            "The original finite source inventory omitted table-driven OopParseTile tokens, OopIterateStat's "
            "special #BIND selectors, and the OopError call sites, although E2-05-AC001 already requires them. "
            "This records existing checklist scope and adds no acceptance case or blocker."
        ),
        "added_oop_word_records": len(dynamic),
        "added_parser_error_records": len(source["oop_parser_error_paths"]),
        "acceptance_case_ids_changed": [],
        "evidence_note": EVIDENCE_PATH,
    }
    inventory["change_policy"] = (
        "Frozen finite acceptance scope. Correction 1 completes the source inventory required by existing "
        "E2-05-AC001; it adds no acceptance case or release blocker. Further mandatory additions require "
        "evidence of a material compatibility defect."
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply-source-correction",
        action="store_true",
        help="append only the omitted source-derived OOP rows to the known initial frozen inventory",
    )
    args = parser.parse_args()
    inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
    if args.apply_source_correction and inventory.get("inventory_revision") == SOURCE_BASE_REVISION:
        apply_source_correction(inventory)
        failures = audit(inventory)
        if failures:
            raise SystemExit("Refusing to write invalid correction:\n- " + "\n- ".join(failures))
        INVENTORY_PATH.write_text(json.dumps(inventory, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print("Applied one-time source inventory correction; acceptance-case IDs and release blockers unchanged.")

    failures = audit(inventory)
    if failures:
        for failure in failures:
            print(f"FAIL: {failure}")
        return 1

    source = inventory["source_inventory"]
    words = source["oop_words_aliases_and_parser_tokens"]
    dynamic = [item for item in words if item["kind"] != "oop_command_condition_direction_or_tile_word"]
    errors = source.get("oop_parser_error_paths", [])
    oop_branch_rows = [
        row for row in source.get("pascal_branch_sites", [])
        if "OOP.PAS:" in row.get("source_location", "")
    ]
    oop_excluded = [
        row for row in oop_branch_rows
        if row.get("scope_status") == "excluded_non_executable_text"
    ]
    oop_executable = [row for row in oop_branch_rows if row not in oop_excluded]
    print(f"Static OopWord literals: {sum(item['kind'] == 'oop_command_condition_direction_or_tile_word' for item in words)}")
    print(f"Literal alias groups: {len(source['oop_alias_groups'])}")
    print(f"Dynamic source tokens/selectors: {len(dynamic)}")
    print(f"  Element IDs: {sum(item['kind'] == 'oop_tile_element_token' for item in dynamic)} (42 names, 12 empty)")
    print(f"  ColorNames: {sum(item['kind'] == 'oop_tile_color_token' for item in dynamic)}")
    print(f"  #BIND selectors: {sum(item['kind'] == 'oop_bind_selector' for item in dynamic)}")
    print(f"OopError call sites: {len(errors)}")
    print(f"Top-level acceptance cases: {len(inventory['acceptance_cases'])} (unchanged)")
    print(
        f"OOP executable branch routes: {len(oop_executable)}/{len(oop_executable)} D+DP; "
        f"explicit non-executable exclusions: {len(oop_excluded)}"
    )
    print("OOP source inventory audit: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
