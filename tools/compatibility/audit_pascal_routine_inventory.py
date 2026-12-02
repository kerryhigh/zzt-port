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


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def main() -> int:
    inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
    expected: dict[tuple[str, int], str] = {}
    inventory_rows = inventory["source_inventory"]["routines"]
    for row in inventory_rows:
        locations = row.get("source_location", [])
        if isinstance(locations, str):
            locations = [locations]
        for location in locations:
            source_path, line_text = location.rsplit(":", 1)
            key = (source_path.replace("\\", "/"), int(line_text))
            symbol = row["symbol"]
            if key in expected:
                raise ValueError(f"Duplicate routine source location in inventory: {location}")
            expected[key] = symbol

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
            "inventory_declaration_sites": sum(
                1 for inventory_path, _ in expected if inventory_path == source_path
            ),
        }
        hashes[source_path] = sha256(raw)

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
    report = {
        "audit": "reconstructed_pascal_routine_inventory",
        "result": "passed"
        if not missing and not stale and not video_adapter_errors and not input_scope_errors
        else "failed",
        "inventory_revision": inventory.get("inventory_revision"),
        "source_units": len(SOURCE_UNITS),
        "inventory_routine_records": len(inventory_rows),
        "pascal_declaration_sites": len(actual),
        "matched_declaration_sites": len(actual) - len(missing),
        "missing_inventory_declarations": missing,
        "stale_inventory_locations": stale,
        "scope_status_counts": dict(sorted(scope_status_counts.items())),
        "scope_mapping_still_required": scope_status_counts.get(
            "requires_shared_mapping_or_adapter_exclusion", 0
        ),
        "explicit_video_presentation_adapter_exclusions": len(video_adapter_rows)
        - len(video_adapter_errors),
        "video_presentation_adapter_exclusion_errors": video_adapter_errors,
        "explicit_platform_input_adapter_exclusions": len(input_adapter_rows)
        - len(input_scope_errors),
        "captured_shared_input_update_boundaries": len(input_boundary_rows)
        - len(input_scope_errors),
        "input_boundary_scope_errors": input_scope_errors,
        "per_unit": per_unit,
        "source_sha256": hashes,
    }
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report["result"] == "passed" else 1


if __name__ == "__main__":
    sys.exit(main())
