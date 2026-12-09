#!/usr/bin/env python3
"""Check the frozen routine inventory against reconstructed Pascal declarations.

This is a source-inventory audit, not a gameplay compatibility test. It verifies
that every procedure/function declaration site in the listed Pascal units is
represented by a frozen source-inventory location and reports mapping gaps.
"""

from __future__ import annotations

import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCE_ROOT = ROOT / "third_party/reconstruction-of-zzt/SRC"
INVENTORY_PATH = ROOT / "tools/compatibility/acceptance_inventory.json"
SOURCE_UNITS = (
    "ZZT.PAS",
    "GAMEVARS.PAS",
    "GAME.PAS",
    "ELEMENTS.PAS",
    "OOP.PAS",
    "EDITOR.PAS",
    "INPUT.PAS",
    "KEYS.PAS",
    "SOUNDS.PAS",
    "TXTWIND.PAS",
    "VIDEO.PAS",
)
ROUTINE_RE = re.compile(r"^\s*(?:procedure|function)\s+([A-Za-z][A-Za-z0-9_]*)", re.I)
ROUTINE_LOCATION_RE = re.compile(r"^(.+):(\d+)(?:-(\d+))?$")


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def main() -> int:
    inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
    location_specs: list[tuple[str, int, int, str, str, str]] = []
    inventory_rows = inventory["source_inventory"]["routines"]
    for row in inventory_rows:
        locations = row.get("source_location", [])
        if isinstance(locations, str):
            locations = [locations]
        for location in locations:
            parsed = ROUTINE_LOCATION_RE.fullmatch(location)
            if not parsed:
                raise ValueError(f"Malformed routine source location in inventory: {location}")
            source_path, first_text, last_text = parsed.groups()
            first_line = int(first_text)
            last_line = int(last_text) if last_text is not None else first_line
            if last_line < first_line:
                raise ValueError(f"Reversed routine source span in inventory: {location}")
            symbol = row["symbol"]
            row_id = row.get("id", symbol)
            location_specs.append(
                (source_path.replace("\\", "/"), first_line, last_line, symbol, location, row_id)
            )

    actual: dict[tuple[str, int], str] = {}
    per_unit: dict[str, dict[str, int]] = {}
    hashes: dict[str, str] = {}
    for unit in SOURCE_UNITS:
        path = SOURCE_ROOT / unit
        raw = path.read_bytes()
        text = raw.decode("latin-1")
        source_path = path.relative_to(ROOT).as_posix()
        sites: list[tuple[int, str]] = []
        for line_number, line in enumerate(text.splitlines(), start=1):
            match = ROUTINE_RE.match(line)
            if match:
                sites.append((line_number, match.group(1)))
                actual[(source_path, line_number)] = match.group(1)
        per_unit[unit] = {
            "declaration_sites": len(sites),
            "unique_routine_symbols": len({symbol.lower() for _, symbol in sites}),
        }
        hashes[source_path] = sha256(raw)

    expected: dict[tuple[str, int], str] = {}
    expected_owner: dict[tuple[str, int], str] = {}
    stale_ranges = []
    redundant_locations = []
    for source_path, first_line, last_line, symbol, location, row_id in location_specs:
        matches = [
            line_number
            for (path, line_number), actual_symbol in actual.items()
            if path == source_path
            and first_line <= line_number <= last_line
            and actual_symbol.lower() == symbol.lower()
        ]
        if len(matches) != 1:
            stale_ranges.append(
                {
                    "path": source_path,
                    "start_line": first_line,
                    "end_line": last_line,
                    "symbol": symbol,
                    "matched_lines": matches,
                    "source_location": location,
                }
            )
            continue
        key = (source_path, matches[0])
        if key in expected:
            if expected[key].lower() != symbol.lower() or expected_owner[key] != row_id:
                raise ValueError(f"Duplicate routine source declaration in inventory: {location}")
            redundant_locations.append(
                {"id": row_id, "source_location": location, "declaration_line": matches[0]}
            )
            continue
        expected[key] = symbol
        expected_owner[key] = row_id

    for unit, counts in per_unit.items():
        source_path = (SOURCE_ROOT / unit).relative_to(ROOT).as_posix()
        counts["inventory_declaration_sites"] = sum(
            1 for inventory_path, _ in expected if inventory_path == source_path
        )

    missing = [
        {"path": path, "line": line, "symbol": symbol}
        for (path, line), symbol in actual.items()
        if expected.get((path, line), "").lower() != symbol.lower()
    ]
    stale = [
        {"path": path, "line": line, "symbol": symbol}
        for (path, line), symbol in expected.items()
        if actual.get((path, line), "").lower() != symbol.lower()
    ]
    stale.extend(stale_ranges)
    scope_status_counts = Counter(row.get("scope_status", "unclassified") for row in inventory_rows)
    video_adapter_rows = [
        row for row in inventory_rows
        if row.get("id", "").startswith("E2-08-ROUTINE-VIDEO-")
    ]
    video_adapter_errors = []
    for row in video_adapter_rows:
        evidence = row.get("exclusion_evidence", [])
        if (
            row.get("scope_status") != "excluded_presentation_adapter"
            or row.get("evidence_class") != "S"
            or not row.get("exclusion_reason")
            or not evidence
            or any(not (ROOT / path).is_file() for path in evidence)
        ):
            video_adapter_errors.append(row.get("id", row.get("symbol", "unknown")))
    startup_adapter_ids = {
        "E2-01-ROUTINE-ZZT-GAMECONFIGURE",
        "E2-01-ROUTINE-ZZT-PARSEARGUMENTS",
    }
    startup_adapter_rows = [
        row for row in inventory_rows if row.get("id") in startup_adapter_ids
    ]
    startup_adapter_errors = []
    if {row.get("id") for row in startup_adapter_rows} != startup_adapter_ids:
        startup_adapter_errors.append("expected the two frozen ZZT startup routine records")
    for row in startup_adapter_rows:
        row_id = row.get("id", row.get("symbol", "unknown"))
        evidence = row.get("exclusion_evidence", [])
        if (
            row.get("scope_status") != "excluded_platform_startup_adapter"
            or row.get("evidence_class") != "S"
            or row.get("verification_result") != "scope_excluded_source_review_only"
            or not row.get("exclusion_reason")
            or not evidence
            or any(not (ROOT / path).is_file() for path in evidence)
            or row.get("production_implementation")
            or row.get("test_fixture")
            or row.get("oracle_output") is not None
        ):
            startup_adapter_errors.append(row_id)
    input_rows = [
        row for row in inventory_rows
        if row.get("id", "").startswith(("E2-07-ROUTINE-INPUT-", "E2-07-ROUTINE-KEYS-"))
    ]
    input_adapter_rows = [row for row in input_rows if row.get("symbol") != "InputUpdate"]
    input_boundary_rows = [row for row in input_rows if row.get("symbol") == "InputUpdate"]
    input_scope_errors = []
    if len(input_rows) != 11 or len(input_adapter_rows) != 10 or len(input_boundary_rows) != 1:
        input_scope_errors.append("expected 10 adapter routines and one mixed InputUpdate boundary")
    for row in input_adapter_rows:
        evidence = row.get("exclusion_evidence", [])
        if (
            row.get("scope_status") != "excluded_platform_input_adapter"
            or row.get("evidence_class") != "S"
            or not row.get("exclusion_reason")
            or not evidence
            or any(not (ROOT / path).is_file() for path in evidence)
        ):
            input_scope_errors.append(row.get("id", row.get("symbol", "unknown")))
    for row in input_boundary_rows:
        required = {"D", "DP", "S"}
        classes = set((row.get("evidence_class") or "").split("+"))
        if (
            row.get("scope_status") != "shared_engine_mapping_verified_for_captured_path"
            or not required.issubset(classes)
            or not row.get("production_implementation")
            or not row.get("test_fixture")
            or not row.get("oracle_output")
        ):
            input_scope_errors.append(row.get("id", row.get("symbol", "unknown")))
        else:
            for implementation in row["production_implementation"]:
                if "::" not in implementation:
                    input_scope_errors.append(f"{row.get('id')}: malformed implementation {implementation}")
                    continue
                path, symbol = implementation.rsplit("::", 1)
                source_path = ROOT / path
                if not source_path.is_file() or symbol not in source_path.read_text(encoding="utf-8"):
                    input_scope_errors.append(f"{row.get('id')}: unresolved implementation {implementation}")
            for path in row["test_fixture"]:
                if not (ROOT / path).is_file():
                    input_scope_errors.append(f"{row.get('id')}: missing fixture {path}")

    # These are links between two frozen inventories, not new test results.
    # Verify the shared symbol and a fixture still resolve before counting a
    # source routine as mapped by an existing element-callback record.
    callback_rows = {
        row["id"]: row for row in inventory["source_inventory"]["element_callback_routines"]
    }
    callback_mapping_rows = [row for row in inventory_rows if row.get("callback_cross_reference")]
    callback_mapping_errors = []
    for row in callback_mapping_rows:
        row_id = row.get("id", row.get("symbol", "unknown"))
        callback = callback_rows.get(row["callback_cross_reference"])
        if not callback or callback.get("symbol") != row.get("symbol"):
            callback_mapping_errors.append(f"{row_id}: missing or mismatched callback record")
            continue
        if not set(row.get("source_location", [])).intersection(callback.get("source_location", [])):
            callback_mapping_errors.append(f"{row_id}: callback source location differs")
        if row.get("scope_status") != "shared_engine_mapping_verified_for_selected_callback_paths":
            callback_mapping_errors.append(f"{row_id}: unexpected mapping status")
        if (not {"D", "DP"}.issubset(set((row.get("evidence_class") or "").split("+")))
                or not {"D", "DP"}.issubset(set((callback.get("evidence_class") or "").split("+")))
                or not row.get("oracle_output") or not callback.get("oracle_output")):
            callback_mapping_errors.append(f"{row_id}: direct evidence class or oracle reference missing")
        implementation = row.get("callback_mapping_implementation", "")
        resolved_implementation = False
        if (implementation in row.get("production_implementation", [])
                and implementation in callback.get("production_implementation", [])
                and implementation.count("::") == 1):
            path, symbol = implementation.split("::")
            source_path = ROOT / path
            if (path.startswith("third_party/libzoo/") and source_path.is_file()
                    and re.fullmatch(r"[A-Za-z_]\w*", symbol)
                    and re.search(r"\b" + re.escape(symbol) + r"\s*\(",
                                  source_path.read_text(encoding="utf-8"))):
                resolved_implementation = True
        if not resolved_implementation:
            callback_mapping_errors.append(f"{row_id}: selected shared implementation does not resolve")
        fixture = row.get("callback_mapping_fixture", "")
        fixture_path = fixture.split("::")[0].split(" -")[0].split(" (")[0]
        if (fixture not in row.get("test_fixture", [])
                or fixture not in callback.get("test_fixture", [])
                or not (ROOT / fixture_path).is_file()):
            callback_mapping_errors.append(f"{row_id}: selected callback fixture does not resolve")
    report = {
        "audit": "reconstructed_pascal_routine_inventory",
        "result": "passed"
        if not missing and not stale and not video_adapter_errors and not startup_adapter_errors
        and not input_scope_errors and not callback_mapping_errors
        else "failed",
        "inventory_revision": inventory.get("inventory_revision"),
        "source_units": len(SOURCE_UNITS),
        "inventory_routine_records": len(inventory_rows),
        "pascal_declaration_sites": len(actual),
        "matched_declaration_sites": len(actual) - len(missing),
        "missing_inventory_declarations": missing,
        "stale_inventory_locations": stale,
        "redundant_source_location_references": redundant_locations,
        "scope_status_counts": dict(sorted(scope_status_counts.items())),
        "scope_mapping_still_required": scope_status_counts.get(
            "requires_shared_mapping_or_adapter_exclusion", 0
        ),
        "explicit_video_presentation_adapter_exclusions": len(video_adapter_rows)
        - len(video_adapter_errors),
        "video_presentation_adapter_exclusion_errors": video_adapter_errors,
        "explicit_platform_startup_adapter_exclusions": len(startup_adapter_rows)
        - len(startup_adapter_errors),
        "startup_adapter_exclusion_errors": startup_adapter_errors,
        "explicit_platform_input_adapter_exclusions": len(input_adapter_rows)
        - len(input_scope_errors),
        "captured_shared_input_update_boundaries": len(input_boundary_rows)
        - len(input_scope_errors),
        "input_boundary_scope_errors": input_scope_errors,
        "reused_element_callback_mappings": len(callback_mapping_rows),
        "element_callback_mapping_errors": callback_mapping_errors,
        "per_unit": per_unit,
        "source_sha256": hashes,
    }
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report["result"] == "passed" else 1


if __name__ == "__main__":
    sys.exit(main())
