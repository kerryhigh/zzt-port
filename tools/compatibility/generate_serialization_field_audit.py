#!/usr/bin/env python3
"""Build a source-backed map for every frozen Pascal record-field inventory row."""

from __future__ import annotations

import hashlib
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "tools/compatibility/acceptance_inventory.json"
FIXTURE_MANIFEST = ROOT / "tools/compatibility/serialization_fixture_manifest.json"
OUTPUT = ROOT / "tools/compatibility/serialization_field_audit.json"


RECORDS: dict[str, dict] = {
    "TCoord": {
        "serialization_class": "runtime_only",
        "source_route": "TransitionTable coordinates used by screen effects; no WorldSave, BoardClose, or HighScoresSave record write.",
        "production_route": "No file serializer route.",
        "evidence_class": "S",
        "fixture_formats": [],
        "acceptance_case_ids": [],
        "verification_result": "source_audited_not_serialized",
    },
    "TTile": {
        "serialization_class": "encoded_file_data",
        "source_route": "GAME.PAS BoardClose moves TRleTile records; each record contains Count and TTile. Only board cells x=1..60, y=1..25 are encoded.",
        "production_route": "zoo_board_close / zoo_editor_brd_serialize / zoo_io_world_write",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".BRD", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "valid_sample_file_bytes_match; per-field_boundary_matrix_pending",
    },
    "TElementDef": {
        "serialization_class": "runtime_only",
        "source_route": "Runtime element properties and procedure pointers initialized by ELEMENTS.PAS; no file writer copies this record.",
        "production_route": "Shared element definition table; no file serializer route.",
        "evidence_class": "S",
        "fixture_formats": [],
        "acceptance_case_ids": [],
        "verification_result": "source_audited_not_serialized",
    },
    "TStat": {
        "serialization_class": "raw_record_plus_script_payload",
        "source_route": "GAME.PAS BoardClose moves SizeOf(TStat) bytes for stats 0..StatCount, followed by script bytes when DataLen>0; negative DataLen encodes an earlier shared-script stat index.",
        "production_route": "zoo_board_close / zoo_board_open / zoo_world_save; Data alias graph is modeled separately from host pointers.",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".BRD", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "valid_sample_file_bytes_match; aliasing_has_direct_coverage; full_field_edge_matrix_pending",
        "nondeterminism_note": "TStat.Data, unk1, and unk2 contain copied pointer bytes in the original raw record. Compatibility compares pointer identity/alias semantics and only requires numeric Pascal pointer bytes when the controlled allocation history makes them stable.",
        "field_overrides": {
            "Data": {
                "serialization_note": "Raw Data pointer bytes remain in TStat; DataLen>0 appends script bytes and DataLen<0 encodes aliasing to an earlier stat.",
            },
            "unk1": {
                "serialization_note": "Opaque pointer-sized bytes are copied as part of raw TStat; their numeric values are environment-dependent.",
                "serialization_class": "raw_nondeterministic_pointer_bytes",
            },
            "unk2": {
                "serialization_note": "Opaque pointer-sized bytes are copied as part of raw TStat; their numeric values are environment-dependent.",
                "serialization_class": "raw_nondeterministic_pointer_bytes",
            },
        },
    },
    "TRleTile": {
        "serialization_class": "raw_rle_record",
        "source_route": "GAME.PAS BoardClose moves each TRleTile with Move; Count is capped at 255 and covers the 1500 interior cells in x-fast then y order.",
        "production_route": "zoo_board_close / zoo_board_open / zoo_editor_brd_serialize",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".BRD", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "valid_sample_and_run_boundary_bytes_match; complete_rle_edge_matrix_pending",
    },
    "TBoardInfo": {
        "serialization_class": "raw_record",
        "source_route": "GAME.PAS BoardClose moves the complete SizeOf(Board.Info) record, including the 16-byte unkPad tail.",
        "production_route": "zoo_board_close / zoo_board_open / zoo_editor_brd_serialize",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".BRD", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "valid_sample_bytes_match; boolean_and_reserved_byte_cases_match; complete_field_edge_matrix_pending",
    },
    "TWorldInfo": {
        "serialization_class": "raw_header_record",
        "source_route": "GAME.PAS WorldLoad and WorldSave move the complete World.Info record into/out of the fixed 512-byte file header, preserving raw strings, booleans, and unkPad.",
        "production_route": "zoo_io_world_read / zoo_world_save / zoo_io_world_write",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "valid_sample_and_selected_boundary_bytes_match; full_header_field_edge_matrix_pending",
    },
    "TEditorStatSetting": {
        "serialization_class": "runtime_only",
        "source_route": "Editor object defaults initialized in ELEMENTS.PAS and consumed by EDITOR.PAS; their resulting object stats are serialized, but this settings array is not written as a file record.",
        "production_route": "Editor defaults are shared runtime state; no file serializer route.",
        "evidence_class": "S",
        "fixture_formats": [],
        "acceptance_case_ids": [],
        "verification_result": "source_audited_not_serialized",
    },
    "TBoard": {
        "serialization_class": "field_specific_variable_record",
        "source_route": "GAME.PAS BoardClose writes Board.Name, RLE interior tiles, Board.Info, StatCount, and stats 0..StatCount in that order; this is not a raw TBoard dump.",
        "production_route": "zoo_board_close / zoo_board_open / zoo_editor_brd_serialize / zoo_io_world_write",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".BRD", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "complete_valid_sample_bytes_match; format_boundary_matrix_pending",
        "field_overrides": {
            "Tiles": {
                "serialization_note": "Only the 60x25 interior is serialized through RLE; allocated border cells are not included.",
            },
            "Stats": {
                "serialization_note": "Only indices 0..StatCount are serialized; record bytes and script payloads follow the source order.",
            },
        },
    },
    "TWorld": {
        "serialization_class": "field_specific_header_and_board_records",
        "source_route": "GAME.PAS WorldSave writes a fixed header (version, BoardCount, World.Info), then a two-byte BoardLen and BoardData pointee bytes per board.",
        "production_route": "zoo_world_save / zoo_io_world_write / zoo_io_world_read",
        "evidence_class": "D+DP",
        "fixture_formats": [".ZZT", ".SAV"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "complete_valid_sample_and_selected_boundary_bytes_match; full_world_header_and_board_matrix_pending",
        "field_overrides": {
            "BoardData": {
                "serialization_class": "runtime_only_pointer_to_serialized_payload",
                "serialization_note": "The pointer value is not written; WorldSave writes BoardData[i]^ payload bytes. Those payloads are mapped under TBoard fields.",
                "evidence_class": "S",
                "verification_result": "source_audited_pointer_not_serialized_payload_is_written",
                "fixture_formats": [],
                "acceptance_case_ids": [],
            },
            "BoardLen": {
                "serialization_note": "Each in-memory Pascal Integer becomes a two-byte little-endian record-length word before the board payload.",
            },
            "EditorStatSettings": {
                "serialization_class": "runtime_only",
                "serialization_note": "The defaults array is not written; values may later be copied into TStat fields, which are serialized through the board record.",
                "evidence_class": "S",
                "verification_result": "source_audited_not_serialized",
                "fixture_formats": [],
                "acceptance_case_ids": [],
            },
        },
    },
    "THighScoreEntry": {
        "serialization_class": "raw_fixed_record",
        "source_route": "EDITOR.PAS HighScoresSave writes THighScoreList as one typed-file record: 30 entries of TString50 plus Integer.",
        "production_route": "shared LibZoo high-score table save/load implementation",
        "evidence_class": "D+DP",
        "fixture_formats": [".HI"],
        "acceptance_case_ids": ["E2-02-AC001", "E2-02-AC004"],
        "verification_result": "complete_valid_table_bytes_match; malformed_and_field_edge_matrix_pending",
    },
}


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> None:
    inventory = json.loads(INVENTORY.read_text(encoding="utf-8"))
    fixture_manifest = json.loads(FIXTURE_MANIFEST.read_text(encoding="utf-8"))
    format_data = {item["format"]: item for item in fixture_manifest["formats"]}
    field_rows = inventory["source_inventory"]["serialized_fields"]
    field_ids = [row["id"] for row in field_rows]
    if len(field_ids) != len(set(field_ids)):
        raise ValueError("Frozen serialized-field IDs are not unique")

    unmapped = sorted({row["record"] for row in field_rows} - set(RECORDS))
    stale = sorted(set(RECORDS) - {row["record"] for row in field_rows})
    if unmapped or stale:
        raise ValueError(f"record mapping mismatch; unmapped={unmapped}; stale={stale}")

    acceptance_ids = {item["id"] for item in inventory["acceptance_cases"]}
    for record, spec in RECORDS.items():
        missing_cases = sorted(set(spec["acceptance_case_ids"]) - acceptance_ids)
        if missing_cases:
            raise ValueError(f"{record} refers to unknown acceptance cases: {missing_cases}")
        for fmt in spec["fixture_formats"]:
            fixture = format_data.get(fmt)
            if not fixture:
                raise ValueError(f"{record} refers to missing fixture format {fmt}")
            comparison = fixture.get("comparison", {})
            if comparison.get("exit_code") != 0 or comparison.get("bytes_matched") != comparison.get("bytes_total"):
                raise ValueError(f"{record}/{fmt} does not have a passing complete-sample byte comparison")

    output_rows = []
    for row in field_rows:
        spec = RECORDS[row["record"]]
        override = spec.get("field_overrides", {}).get(row["field"], {})
        fixture_formats = override.get("fixture_formats", spec["fixture_formats"])
        for fmt in fixture_formats:
            if fmt not in spec["fixture_formats"]:
                raise ValueError(f"{row['id']} refers to undeclared sample fixture format {fmt}")
        fixtures = []
        for fmt in fixture_formats:
            source = format_data[fmt]
            fixtures.append({
                "format": fmt,
                "source_probe": source["source_probe"],
                "source_operation": source["source_operation"],
                "oracle_output": source["staging_output"],
                "oracle_output_sha256": source["sha256"],
                "production_path": source["production_path"],
                "comparison": source["comparison"],
            })
        output_rows.append({
            "id": row["id"],
            "blocker": row["blocker"],
            "record": row["record"],
            "field": row["field"],
            "type": row["type"],
            "source_location": row["source_location"],
            "serialization_class": override.get("serialization_class", spec["serialization_class"]),
            "serialization_note": override.get("serialization_note", spec["source_route"]),
            "production_implementation": spec["production_route"],
            "evidence_class": override.get("evidence_class", spec["evidence_class"]),
            "acceptance_case_ids": override.get("acceptance_case_ids", spec["acceptance_case_ids"]),
            "test_fixtures": fixtures,
            "verification_result": override.get("verification_result", spec["verification_result"]),
            "nondeterminism_note": spec.get("nondeterminism_note"),
        })

    classes = Counter(row["serialization_class"] for row in output_rows)
    sample_mapped = sum(bool(row["test_fixtures"]) for row in output_rows)
    audit = {
        "schema_version": 1,
        "inventory_revision": inventory["inventory_revision"],
        "source_inventory_correction": inventory.get("source_inventory_correction", {}).get("revision"),
        "scope_note": "This is a source/fixture mapping aid, not an acceptance-test result. A sample byte match does not satisfy the checklist's field-boundary matrix or close an acceptance case.",
        "oracle_source_sha256": {
            name: sha256(ROOT / "third_party/reconstruction-of-zzt/SRC" / name)
            for name in ("GAME.PAS", "GAMEVARS.PAS", "EDITOR.PAS")
        },
        "summary": {
            "frozen_field_rows": len(output_rows),
            "rows_with_valid_sample_file_fixture": sample_mapped,
            "serialization_classes": dict(sorted(classes.items())),
            "acceptance_case_ids_added": [],
            "acceptance_cases_closed": [],
        },
        "fields": output_rows,
    }
    OUTPUT.write_text(json.dumps(audit, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(json.dumps(audit["summary"], indent=2))


if __name__ == "__main__":
    main()
