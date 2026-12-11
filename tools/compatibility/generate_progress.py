#!/usr/bin/env python3
"""Generate COMPATIBILITY_PROGRESS.md from frozen acceptance data and run record."""

from __future__ import annotations

import hashlib
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "tools/compatibility/acceptance_inventory.json"
RUN = ROOT / "tools/compatibility/latest_verification.json"
SERIALIZATION_MANIFEST = ROOT / "tools/compatibility/serialization_fixture_manifest.json"
SERIALIZATION_FIELD_AUDIT = ROOT / "tools/compatibility/serialization_field_audit.json"
INTEGRATED_FIXTURE_MANIFEST = ROOT / "tools/compatibility/integrated_replay_fixture_manifest.json"
SUPPLEMENTAL_RUNS = ROOT / "tools/compatibility/supplemental_verification_records.json"
SOUND_PRODUCER_INVENTORY = ROOT / "tools/compatibility/e2_08_sound_producer_inventory.json"
CELL_PRODUCER_INVENTORY = ROOT / "tools/compatibility/e2_08_cell_producer_inventory.json"
OUT = ROOT / "COMPATIBILITY_PROGRESS.md"

# Later source review clarified that OopReadValue accepts digits only; preserve
# append-only run records and normalize these two presentation strings here.
RECENT_PROGRESS_SUMMARY_OVERRIDES = {
    "2026-12-08-e2-05-oop-flow-nonpositive-cycle": (
        "Supplemental E2-05 AC002: `#CYCLE 0` and sign-prefixed `#CYCLE -5` false routes passed D+DP; `OopReadValue` treats `-5` as no digits and sets `OopValue=-1`. Final committed-source run 1/1, 17/17 snapshots and 459/459 fields, with 3/3 focused runtime suites green overall. The frozen 58-case inventory is unchanged and AC002 remains partial."
    ),
    "2026-12-08-e2-05-oop-flow-nonpositive-cycle-same-line": (
        "Supplemental E2-05 AC002 same-line `#CYCLE 0`/sign-prefixed `#CYCLE -5` suffix routes passed D+DP+P: the minus sign is unsupported by `OopReadValue`, so `-5` yields the no-digits sentinel `OopValue=-1`. Two 19-case captures matched 513/513 fields per run; two runtime suites passed. Direct Pascal shows same-line #GIVE leaves Score at 0; the initial guessed comparator assertion was corrected. No frozen acceptance case or blocker closed."
    ),
}
FOCUSED_DIFFERENTIAL_ROUTINE_OVERRIDES = {
    "2026-12-08-e2-05-oop-flow-nonpositive-cycle":
        "OopExecute #CYCLE zero/no-digits false route; input -5 yields OopValue=-1 (OOP.PAS:777-780)",
    "2026-12-08-e2-05-oop-flow-nonpositive-cycle-same-line":
        "OopExecute #CYCLE 0 and sign-prefixed -5 input with same-line #GIVE suffix (OOP.PAS:777-780)",
}


def main() -> None:
    inv = json.loads(INVENTORY.read_text(encoding="utf-8"))
    run = json.loads(RUN.read_text(encoding="utf-8")) if RUN.exists() else {}
    supplemental_run_manifest = (
        json.loads(SUPPLEMENTAL_RUNS.read_text(encoding="utf-8"))
        if SUPPLEMENTAL_RUNS.exists()
        else {"records": []}
    )
    supplemental_runs = supplemental_run_manifest.get("records", [])
    serialization_manifest = (
        json.loads(SERIALIZATION_MANIFEST.read_text(encoding="utf-8"))
        if SERIALIZATION_MANIFEST.exists()
        else {}
    )
    serialization_field_audit = (
        json.loads(SERIALIZATION_FIELD_AUDIT.read_text(encoding="utf-8"))
        if SERIALIZATION_FIELD_AUDIT.exists()
        else {"summary": {}}
    )
    integrated_fixture_manifest = (
        json.loads(INTEGRATED_FIXTURE_MANIFEST.read_text(encoding="utf-8"))
        if INTEGRATED_FIXTURE_MANIFEST.exists()
        else {"required_fixture_count": 0, "fixtures": []}
    )
    sound_producer_inventory = (
        json.loads(SOUND_PRODUCER_INVENTORY.read_text(encoding="utf-8"))
        if SOUND_PRODUCER_INVENTORY.exists()
        else {}
    )
    cell_producer_inventory = (
        json.loads(CELL_PRODUCER_INVENTORY.read_text(encoding="utf-8"))
        if CELL_PRODUCER_INVENTORY.exists()
        else {}
    )
    integrated_fixtures = integrated_fixture_manifest.get("fixtures", [])
    required_fixture_count = integrated_fixture_manifest.get("required_fixture_count", 0)
    runner = run.get("verification", {})
    source_routine_rows = inv.get("source_inventory", {}).get("routines", [])
    source_routine_pending = sum(
        1 for item in source_routine_rows
        if item.get("scope_status") == "requires_shared_mapping_or_adapter_exclusion"
    )
    source_routine_partial = sum(
        1 for item in source_routine_rows
        if (
            ("shared_engine_mapping_verified" in item.get("scope_status", "")
             or "shared_mapping_present" in item.get("scope_status", ""))
            and "partial" in item.get("scope_status", "").lower()
        )
    )
    routine_audit = runner.get("e2_01_routine_inventory_audit_latest", {})
    development_attempt = runner.get("current_development_attempt", {})
    oom_attempt = runner.get("e2_02_boardclose_oom", {})
    integrated = runner.get("integrated_replay", {})
    current_fixture_results = {
        item.get("fixture_id"): item
        for item in integrated.get("per_cycle_results", [])
        if item.get("fixture_id")
    }
    fixture_ids = [item.get("id") for item in integrated_fixtures]
    if len(integrated_fixtures) != required_fixture_count or len(set(fixture_ids)) != len(fixture_ids):
        raise ValueError("The frozen integrated replay manifest must contain exactly its declared number of unique fixture IDs")

    def fixture_has_completion_evidence(item: dict) -> bool:
        result = current_fixture_results.get(item.get("id"), {})
        return (
            item.get("status") == "complete"
            and {"D", "DP", "I"}.issubset(set(result.get("evidence_class", "").split("+")))
            and result.get("result") == "passed"
            and result.get("state_field_differences") == 0
            and result.get("cell_write_differences") == 0
            and result.get("stable_save_byte_differences") == 0
            and result.get("roundtrip_stable_byte_differences") == 0
        )

    def failed_load_state_suffix(result: dict) -> str:
        state = result.get("failed_world_load_state")
        if not state:
            return ""
        excluded = ", ".join(state.get("excluded_fields", [])) or "none"
        return (
            f"; malformed-load post-failure state {state.get('matched_fields', 'not recorded')}"
            f"/{state.get('comparable_fields', 'not recorded')} comparable fields matched"
            f" ({state.get('differences', 'not recorded')} differences; excluded: {excluded})"
        )

    def boundary_matrix_summary(item: dict) -> str:
        comparison = item.get("comparison", {})
        if item.get("format") == ".SAV" and comparison.get("matrix_scope") == "all_board_record_boundaries_and_selected_payload_interiors":
            capture = item.get("pascal_capture", {})
            repeatability_note = capture.get("repeatability_note", "")
            repeatability = f" {repeatability_note}" if repeatability_note else ""
            return (
                f"- Supplemental serialization matrix `{item.get('matrix', item.get('probe', 'unnamed'))}`: "
                f"**{comparison.get('cases_matched', 'not recorded')}/{comparison.get('cases_total', 'not recorded')}** "
                f"prefix cuts covering every board-record boundary and sampled payload interiors across "
                f"{item.get('fixture', {}).get('board_record_count', 'not recorded')} source-generated board records; "
                f"{comparison.get('prefix_bytes_verified', 'not recorded')} prefix bytes and "
                f"{comparison.get('state_fields_matched', 'not recorded')}/{comparison.get('state_fields_total', 'not recorded')} "
                f"comparable state fields matched, excluding {comparison.get('excluded_fields_per_case', 'not recorded')} "
                f"private internal field per case; {comparison.get('unexplained_differences', 'not recorded')} unexplained differences. "
                f"Two aggregate Pascal captures repeated {'identically' if capture.get('identical_across_fresh_sessions') else 'not yet verified'} "
                f"across {capture.get('fresh_dosbox_x_sessions', 'not recorded')} fresh DOSBox-X sessions "
                f"({capture.get('sessions_per_capture_pass', 'not recorded')} per capture pass, "
                f"at most {capture.get('cases_per_session', 'not recorded')} cuts per session).{repeatability} "
                f"Every-body-prefix and remaining malformed `.SAV` classes remain pending; this supplemental result "
                f"adds no acceptance-case or blocker-closure credit. See [evidence]({item.get('evidence', 'not recorded')})."
            )
        if item.get("format") == ".SAV" and comparison.get("matrix_scope") == "selected_body_record_boundaries":
            capture = item.get("pascal_capture", {})
            cut_lengths = ", ".join(map(str, comparison.get("cut_lengths", []))) or "not recorded"
            return (
                f"- Supplemental serialization matrix `{item.get('matrix', item.get('probe', 'unnamed'))}`: "
                f"**{comparison.get('cases_matched', 'not recorded')}/{comparison.get('cases_total', 'not recorded')}** "
                f"selected `.SAV` body-prefix lengths ({cut_lengths}); "
                f"{comparison.get('prefix_bytes_verified', 'not recorded')} prefix bytes and "
                f"{comparison.get('state_fields_matched', 'not recorded')}/{comparison.get('state_fields_total', 'not recorded')} "
                f"comparable state fields matched, excluding {comparison.get('excluded_fields_per_case', 'not recorded')} "
                f"private internal field per case; {comparison.get('unexplained_differences', 'not recorded')} unexplained differences. "
                f"Pascal captures repeated {'identically' if capture.get('identical_across_fresh_sessions') else 'not yet verified'} "
                f"across {capture.get('fresh_dosbox_x_sessions', 'not recorded')} fresh DOSBox-X sessions. "
                f"This is selected boundary coverage only; the complete `.SAV` body-prefix matrix remains pending and no acceptance case or blocker is closed. "
                f"See [evidence]({item.get('evidence', 'not recorded')})."
            )
        if item.get("format") == ".SAV" and "prefix_bytes_verified" in comparison:
            capture = item.get("pascal_capture", {})
            published_revision = item.get("published_revision", item.get("published_source_commit"))
            published = (
                f" Probe code is published in [`{published_revision}`](https://github.com/kerryhigh/zzt-port/commit/{published_revision})."
                if published_revision
                else ""
            )
            return (
                f"- Supplemental serialization matrix `{item.get('matrix', item.get('probe', 'unnamed'))}`: "
                f"**{comparison.get('cases_matched', 'not recorded')}/{comparison.get('cases_total', 'not recorded')}** "
                f"strict header prefixes (lengths {item.get('fixture', {}).get('prefix_length_minimum', 'not recorded')}–"
                f"{item.get('fixture', {}).get('prefix_length_maximum', 'not recorded')}; "
                f"{comparison.get('prefix_bytes_verified', 'not recorded')} bytes); "
                f"{comparison.get('state_fields_matched', 'not recorded')}/{comparison.get('state_fields_total', 'not recorded')} "
                f"comparable state fields matched, excluding {comparison.get('excluded_fields_per_case', 'not recorded')} "
                f"private internal field per case; production returned `{comparison.get('production_error_class', 'not recorded')}`; "
                f"{comparison.get('unexplained_differences', 'not recorded')} unexplained differences. Pascal captures repeated "
                f"{'identically' if capture.get('identical_across_fresh_sessions') else 'not yet verified'} across "
                f"{capture.get('fresh_dosbox_x_sessions', 'not recorded')} fresh DOSBox-X sessions. This supplemental result "
                f"adds no acceptance-case or blocker-closure credit. See [evidence]({item.get('evidence', 'not recorded')}).{published}"
            )
        return (
            f"- Supplemental serialization matrix `{item.get('matrix', item.get('probe', 'unnamed'))}`: "
            f"**{comparison.get('cases_matched', 'not recorded')}/{comparison.get('cases_total', 'not recorded')}** direct cases; "
            f"{comparison.get('state_fields_matched', 'not recorded')}/{comparison.get('state_fields_total', 'not recorded')} state fields; "
            f"{comparison.get('serialized_board_bytes_matched', 'not recorded')}/{comparison.get('serialized_board_bytes_total', 'not recorded')} serialized bytes; "
            f"{comparison.get('unexplained_differences', 'not recorded')} unexplained differences ({item.get('evidence_class', 'unclassified')}). "
            f"Pascal captures repeated {'identically' if item.get('pascal_capture', {}).get('identical_across_fresh_sessions') else 'not yet verified'} "
            f"across {item.get('pascal_capture', {}).get('fresh_dosbox_x_sessions', 'not recorded')} fresh DOSBox-X sessions. "
            f"This supplemental result adds no acceptance-case or blocker-closure credit. See [evidence]({item.get('evidence', 'not recorded')})."
        )

    completed_integrated_fixtures = [
        item for item in integrated_fixtures if fixture_has_completion_evidence(item)
    ]
    pending_integrated_fixtures = [
        item for item in integrated_fixtures if item not in completed_integrated_fixtures
    ]
    serialization_formats = serialization_manifest.get("formats", [])
    serialization_samples_matched = sum(
        1
        for item in serialization_formats
        if item.get("comparison", {}).get("exit_code") == 0
        and item.get("comparison", {}).get("bytes_matched")
        == item.get("comparison", {}).get("bytes_total")
    )
    checked_in_serialization_fixtures = []
    checked_in_serialization_fixture_errors = []
    checked_in_serialization_fixture_details = []
    checked_in_serialization_comparison_routes = 0
    checked_in_serialization_comparison_routes_passed = 0
    for item in serialization_formats:
        fixture = item.get("checked_in_fixture")
        if not isinstance(fixture, dict):
            continue
        relative_path = fixture.get("path")
        fixture_path = ROOT / relative_path if isinstance(relative_path, str) else None
        if fixture_path is None or not fixture_path.is_file():
            checked_in_serialization_fixture_errors.append(
                f"{item.get('format', 'unknown')}: missing fixture"
            )
            continue
        fixture_bytes = fixture_path.read_bytes()
        if (
            len(fixture_bytes) != fixture.get("size_bytes")
            or hashlib.sha256(fixture_bytes).hexdigest()
            != str(fixture.get("sha256", "")).lower()
        ):
            checked_in_serialization_fixture_errors.append(
                f"{item.get('format', 'unknown')}: size/hash mismatch"
            )
            continue
        checked_in_serialization_fixtures.append(item.get("format", "unknown"))
        comparison = fixture.get("current_production_comparison", {})
        comparison_is_complete = (
            comparison.get("exit_code") == 0
            and comparison.get("bytes_matched") is not None
            and comparison.get("bytes_matched") == comparison.get("bytes_total")
        )
        if comparison.get("bytes_matched") is not None:
            checked_in_serialization_comparison_routes += 1
            checked_in_serialization_comparison_routes_passed += int(comparison_is_complete)
        game_save_bytes = comparison.get("game_save_route_bytes_matched")
        if game_save_bytes is not None:
            checked_in_serialization_comparison_routes += 1
            game_save_passed = comparison_is_complete and game_save_bytes == fixture.get("size_bytes")
            checked_in_serialization_comparison_routes_passed += int(game_save_passed)
        checked_in_serialization_fixture_details.append(
            {
                "format": item.get("format", "unknown"),
                "path": relative_path,
                "fixture": fixture,
                "comparison": comparison,
                "comparison_is_complete": comparison_is_complete,
                "game_save_bytes": game_save_bytes,
            }
        )
    tile_boundary_groups = serialization_manifest.get("boundary_fixtures", [])
    tile_boundary_files_total = sum(
        len(group.get("files", [])) for group in tile_boundary_groups
    )
    tile_boundary_files_passed = 0
    tile_boundary_fixture_errors = []
    tile_boundary_routes_total = 0
    tile_boundary_routes_passed = 0
    tile_boundary_details = []

    def decode_tile_byte_coverage(data: bytes, format_name: str) -> tuple[set[int], set[int]]:
        if format_name == ".BRD":
            if len(data) < 2 or int.from_bytes(data[:2], "little") != len(data) - 2:
                raise ValueError("invalid .BRD length word")
            record = data[2:]
        elif format_name in (".ZZT", ".SAV"):
            if len(data) < 514:
                raise ValueError("truncated world header")
            length = int.from_bytes(data[512:514], "little")
            if 514 + length > len(data):
                raise ValueError("first board record exceeds file length")
            record = data[514 : 514 + length]
        else:
            raise ValueError(f"unsupported tile-boundary format {format_name}")
        offset = 51
        cells = 0
        elements: set[int] = set()
        colors: set[int] = set()
        while cells < 1500:
            if offset + 3 > len(record):
                raise ValueError(f"truncated tile RLE at cell {cells}")
            count, element, color = record[offset : offset + 3]
            if count == 0:
                raise ValueError(f"zero-length tile RLE at cell {cells}")
            used = min(count, 1500 - cells)
            cells += used
            elements.add(element)
            colors.add(color)
            offset += 3
        return elements, colors

    for group in tile_boundary_groups:
        if group.get("repeated_outputs_identical") is not True:
            tile_boundary_fixture_errors.append(f"{group.get('id', 'unknown')}: repeated captures not verified")
        for fixture in group.get("files", []):
            relative_path = fixture.get("path")
            fixture_path = ROOT / relative_path if isinstance(relative_path, str) else None
            file_valid = fixture_path is not None and fixture_path.is_file()
            if not file_valid:
                tile_boundary_fixture_errors.append(f"{relative_path or 'unknown'}: missing fixture")
            else:
                fixture_bytes = fixture_path.read_bytes()
                file_valid = (
                    len(fixture_bytes) == fixture.get("size_bytes")
                    and hashlib.sha256(fixture_bytes).hexdigest()
                    == str(fixture.get("sha256", "")).lower()
                )
                if not file_valid:
                    tile_boundary_fixture_errors.append(f"{relative_path}: size/hash mismatch")
                else:
                    try:
                        elements, colors = decode_tile_byte_coverage(
                            fixture_bytes, fixture.get("format", "")
                        )
                        declared = fixture.get("coverage", {})
                        element_min = declared.get("element_min", 0)
                        element_max = declared.get("element_max", -1)
                        color_min = declared.get("color_min", 0)
                        color_max = declared.get("color_max", -1)
                        expected_elements = set(range(element_min, element_max + 1))
                        expected_colors = set(range(color_min, color_max + 1))
                        if elements != expected_elements or colors != expected_colors:
                            file_valid = False
                            tile_boundary_fixture_errors.append(
                                f"{relative_path}: decoded coverage does not match manifest"
                            )
                    except (TypeError, ValueError) as error:
                        file_valid = False
                        tile_boundary_fixture_errors.append(f"{relative_path}: {error}")
            tile_boundary_files_passed += int(file_valid)
            routes = fixture.get("production_routes", [])
            route_passes = 0
            for route in routes:
                tile_boundary_routes_total += 1
                route_passed = (
                    route.get("exit_code") == 0
                    and route.get("bytes_matched") is not None
                    and route.get("bytes_matched") == route.get("bytes_total")
                )
                tile_boundary_routes_passed += int(route_passed)
                route_passes += int(route_passed)
            coverage = fixture.get("coverage", {})
            tile_boundary_details.append(
                f"{fixture.get('format', 'unknown')} Element {coverage.get('element_values_present', 'not recorded')}/"
                f"{coverage.get('element_max', 'not recorded') - coverage.get('element_min', 0) + 1 if isinstance(coverage.get('element_max'), int) else 'not recorded'}; "
                f"Color {coverage.get('color_values_present', 'not recorded')}/"
                f"{coverage.get('color_max', 'not recorded') - coverage.get('color_min', 0) + 1 if isinstance(coverage.get('color_max'), int) else 'not recorded'}"
            )
    board_info_groups = serialization_manifest.get("board_info_boundary_fixtures", [])
    board_info_files_total = sum(len(group.get("files", [])) for group in board_info_groups)
    board_info_files_passed = 0
    board_info_routes_total = 0
    board_info_routes_passed = 0
    board_info_fixture_errors = []

    def decode_board_info(data: bytes, format_name: str) -> dict:
        if format_name == ".BRD":
            if len(data) < 2 or int.from_bytes(data[:2], "little") != len(data) - 2:
                raise ValueError("invalid .BRD length word")
            record = data[2:]
        elif format_name in (".ZZT", ".SAV"):
            if len(data) < 514:
                raise ValueError("truncated world header")
            length = int.from_bytes(data[512:514], "little")
            if 514 + length > len(data):
                raise ValueError("first board record exceeds file length")
            record = data[514 : 514 + length]
        else:
            raise ValueError(f"unsupported Board.Info format {format_name}")
        offset = 51
        cells = 0
        while cells < 1500:
            if offset + 3 > len(record):
                raise ValueError(f"truncated tile RLE at cell {cells}")
            count = record[offset]
            if count == 0:
                raise ValueError(f"zero-length tile RLE at cell {cells}")
            cells += min(count, 1500 - cells)
            offset += 3
        if offset + 86 > len(record):
            raise ValueError("truncated 86-byte Board.Info record")
        info = record[offset : offset + 86]
        return {
            "max_shots": info[0],
            "is_dark_raw": info[1],
            "neighbor_boards": list(info[2:6]),
            "reenter_when_zapped_raw": info[6],
            "message_length": info[7],
            "message_prefix_hex": info[8:12].hex(),
            "start_player_x": info[66],
            "start_player_y": info[67],
            "time_limit_sec": int.from_bytes(info[68:70], "little", signed=True),
            "reserved_hex": info[70:86].hex(),
        }

    for group in board_info_groups:
        if group.get("repeated_outputs_identical") is not True:
            board_info_fixture_errors.append(f"{group.get('id', 'unknown')}: repeated captures not verified")
        for fixture in group.get("files", []):
            relative_path = fixture.get("path")
            fixture_path = ROOT / relative_path if isinstance(relative_path, str) else None
            file_valid = fixture_path is not None and fixture_path.is_file()
            if not file_valid:
                board_info_fixture_errors.append(f"{relative_path or 'unknown'}: missing fixture")
            else:
                fixture_bytes = fixture_path.read_bytes()
                file_valid = (
                    len(fixture_bytes) == fixture.get("size_bytes")
                    and hashlib.sha256(fixture_bytes).hexdigest()
                    == str(fixture.get("sha256", "")).lower()
                )
                if not file_valid:
                    board_info_fixture_errors.append(f"{relative_path}: size/hash mismatch")
                else:
                    try:
                        actual = decode_board_info(fixture_bytes, fixture.get("format", ""))
                        if actual != fixture.get("expected_board_info"):
                            file_valid = False
                            board_info_fixture_errors.append(f"{relative_path}: decoded Board.Info differs from manifest")
                    except (TypeError, ValueError) as error:
                        file_valid = False
                        board_info_fixture_errors.append(f"{relative_path}: {error}")
            board_info_files_passed += int(file_valid)
            for route in fixture.get("production_routes", []):
                board_info_routes_total += 1
                route_passed = (
                    route.get("exit_code") == 0
                    and route.get("bytes_matched") is not None
                    and route.get("bytes_matched") == route.get("bytes_total")
                )
                board_info_routes_passed += int(route_passed)

    world_header_groups = serialization_manifest.get("world_header_boundary_fixtures", [])
    world_header_files_total = sum(len(group.get("files", [])) for group in world_header_groups)
    world_header_files_passed = 0
    world_header_routes_total = 0
    world_header_routes_passed = 0
    world_header_fixture_errors = []
    world_signed_values = [-32768, -1, 0, 1, 32767]
    world_byte_values = [0, 1, 2, 255]
    world_string_lengths = [0, 1, 19, 20, 127, 255]
    world_text_bytes = [0, 0x80, 0x82, 0xFF]
    world_signed_fields = {
        "Ammo": 0, "Gems": 2, "Health": 11, "Torches": 15,
        "TorchTicks": 17, "EnergizerTicks": 19, "unk1": 21, "Score": 23,
        "BoardTimeSec": 256, "BoardTimeHsec": 258,
    }

    def expected_world_short_string(tag: int, field_id: int) -> bytes:
        content = bytes(
            world_text_bytes[(tag + field_id + index) % len(world_text_bytes)]
            for index in range(1, 21)
        )
        return bytes([world_string_lengths[(tag + field_id) % len(world_string_lengths)]]) + content

    def decode_world_info(data: bytes, label: str) -> dict:
        if len(data) < 512:
            raise ValueError("truncated 512-byte world header")
        if int.from_bytes(data[0:2], "little", signed=True) != -1:
            raise ValueError("unexpected version word")
        if int.from_bytes(data[2:4], "little", signed=True) != 1:
            raise ValueError("expected one neighboring board")
        info = data[4:279]
        if len(info) != 275:
            raise ValueError("TWorldInfo is not 275 bytes")
        return {
            "signed_fields": {
                name: int.from_bytes(info[offset : offset + 2], "little", signed=True)
                for name, offset in world_signed_fields.items()
            },
            "current_board": int.from_bytes(info[13:15], "little", signed=True),
            "keys_raw": list(info[4:11]),
            "name_hex": info[25:46].hex(),
            "flags_hex": [info[46 + index * 21 : 46 + (index + 1) * 21].hex() for index in range(10)],
            "is_save_raw": info[260],
            "unk_pad_hex": info[261:275].hex(),
        }

    def expected_world_info(tag: int, format_name: str) -> dict:
        return {
            "signed_fields": {
                name: world_signed_values[(tag + index) % len(world_signed_values)]
                for index, name in enumerate(world_signed_fields)
            },
            "current_board": tag % 2,
            "keys_raw": [world_byte_values[(tag + key) % len(world_byte_values)] for key in range(1, 8)],
            "name_hex": expected_world_short_string(tag, 0).hex(),
            "flags_hex": [expected_world_short_string(tag, flag).hex() for flag in range(1, 11)],
            "is_save_raw": world_byte_values[tag % len(world_byte_values)] if format_name == ".ZZT" else 1,
            "unk_pad_hex": bytes(
                world_byte_values[(tag + index) % len(world_byte_values)] for index in range(14)
            ).hex(),
        }

    for group in world_header_groups:
        if group.get("repeated_outputs_identical") is not True:
            world_header_fixture_errors.append(f"{group.get('id', 'unknown')}: repeated captures not verified")
        group_routes_total = 0
        for fixture in group.get("files", []):
            relative_path = fixture.get("path")
            fixture_path = ROOT / relative_path if isinstance(relative_path, str) else None
            file_valid = fixture_path is not None and fixture_path.is_file()
            if not file_valid:
                world_header_fixture_errors.append(f"{relative_path or 'unknown'}: missing fixture")
            else:
                fixture_bytes = fixture_path.read_bytes()
                file_valid = (
                    len(fixture_bytes) == fixture.get("size_bytes")
                    and hashlib.sha256(fixture_bytes).hexdigest() == str(fixture.get("sha256", "")).lower()
                )
                if not file_valid:
                    world_header_fixture_errors.append(f"{relative_path}: size/hash mismatch")
                else:
                    try:
                        tag = fixture.get("tag")
                        format_name = fixture.get("format")
                        if not isinstance(tag, int) or tag < 0 or tag > 5:
                            raise ValueError("invalid header-boundary tag")
                        if format_name not in (".ZZT", ".SAV"):
                            raise ValueError("unsupported world-header format")
                        actual = decode_world_info(fixture_bytes, relative_path)
                        if actual != expected_world_info(tag, format_name):
                            file_valid = False
                            world_header_fixture_errors.append(f"{relative_path}: decoded TWorldInfo differs from matrix")
                    except (TypeError, ValueError) as error:
                        file_valid = False
                        world_header_fixture_errors.append(f"{relative_path}: {error}")
            world_header_files_passed += int(file_valid)
            for route in fixture.get("production_routes", []):
                world_header_routes_total += 1
                group_routes_total += 1
                route_passed = (
                    route.get("exit_code") == 0
                    and route.get("bytes_matched") is not None
                    and route.get("bytes_matched") == route.get("bytes_total")
                )
                world_header_routes_passed += int(route_passed)
        if group_routes_total != group.get("routes_total", group_routes_total):
            world_header_fixture_errors.append(f"{group.get('id', 'unknown')}: route count differs from manifest")

    serialization_boundary_matrices = [
        item
        for item in serialization_manifest.get("verified_boundary_subcases", [])
        if isinstance(item.get("comparison"), dict)
        and item.get("comparison", {}).get("cases_total") is not None
    ]
    body_prefix_sweep = serialization_manifest.get("body_prefix_sweep", {})
    body_prefix_shards = body_prefix_sweep.get("verified_shards", [])
    passing_body_prefix_shards = []
    covered_body_prefixes: set[int] = set()
    for shard in body_prefix_shards:
        prefix_range = shard.get("prefix_range", {})
        first = prefix_range.get("first_bytes")
        last = prefix_range.get("last_bytes")
        count = shard.get("cases_total", 0)
        complete = (
            shard.get("result") == "passed"
            and shard.get("evidence_class") == "D+DP"
            and isinstance(first, int)
            and isinstance(last, int)
            and last >= first
            and count == last - first + 1
            and shard.get("cases_matched") == count
            and shard.get("comparable_fields_matched") == shard.get("comparable_fields_total")
            and shard.get("pascal_captures_identical_across_fresh_sessions") is True
            and shard.get("unexplained_differences") == 0
        )
        if not complete:
            continue
        current_range = set(range(first, last + 1))
        if covered_body_prefixes.intersection(current_range):
            raise ValueError(f"Overlapping completed .SAV body-prefix shard at {first}..{last}")
        covered_body_prefixes.update(current_range)
        passing_body_prefix_shards.append(shard)
    body_prefix_cases_required = body_prefix_sweep.get("required_prefix_count", 0)
    body_prefix_cases_verified = len(covered_body_prefixes)
    body_prefix_fields_matched = sum(item.get("comparable_fields_matched", 0) for item in passing_body_prefix_shards)
    body_prefix_fields_total = sum(item.get("comparable_fields_total", 0) for item in passing_body_prefix_shards)
    body_prefix_ranges_display = ", ".join(
        f"{item['prefix_range']['first_bytes']}–{item['prefix_range']['last_bytes']}"
        for item in passing_body_prefix_shards
    ) or "none"
    body_prefix_sessions = sum(item.get("dosbox_x_sessions", 0) for item in passing_body_prefix_shards)
    body_prefix_unexplained = sum(item.get("unexplained_differences", 0) for item in passing_body_prefix_shards)
    zzt_file_prefix_sweep = serialization_manifest.get("zzt_file_prefix_sweep", {})
    zzt_prefix_shards = zzt_file_prefix_sweep.get("verified_shards", [])
    passing_zzt_prefix_shards = []
    covered_zzt_prefixes: set[int] = set()
    for shard in zzt_prefix_shards:
        prefix_range = shard.get("prefix_range", {})
        first = prefix_range.get("first_bytes")
        last = prefix_range.get("last_bytes")
        count = shard.get("cases_total", 0)
        complete = (
            shard.get("result") == "passed"
            and shard.get("evidence_class") == "D+DP"
            and isinstance(first, int)
            and isinstance(last, int)
            and first >= 0
            and last >= first
            and count == last - first + 1
            and shard.get("cases_matched") == count
            and shard.get("comparable_fields_matched") == shard.get("comparable_fields_total")
            and shard.get("pascal_captures_identical_across_fresh_sessions") is True
            and shard.get("unexplained_differences") == 0
        )
        if not complete:
            continue
        current_range = set(range(first, last + 1))
        if covered_zzt_prefixes.intersection(current_range):
            raise ValueError(f"Overlapping completed .ZZT file-prefix shard at {first}..{last}")
        covered_zzt_prefixes.update(current_range)
        passing_zzt_prefix_shards.append(shard)
    zzt_prefix_cases_required = zzt_file_prefix_sweep.get("required_prefix_count", 0)
    zzt_prefix_cases_verified = len(covered_zzt_prefixes)
    zzt_prefix_fields_matched = sum(item.get("comparable_fields_matched", 0) for item in passing_zzt_prefix_shards)
    zzt_prefix_fields_total = sum(item.get("comparable_fields_total", 0) for item in passing_zzt_prefix_shards)
    zzt_prefix_ranges_display = ", ".join(
        f"{item['prefix_range']['first_bytes']}–{item['prefix_range']['last_bytes']}"
        for item in passing_zzt_prefix_shards
    ) or "none"
    zzt_prefix_sessions = sum(item.get("dosbox_x_sessions", 0) for item in passing_zzt_prefix_shards)
    zzt_prefix_unexplained = sum(item.get("unexplained_differences", 0) for item in passing_zzt_prefix_shards)
    by_blocker: defaultdict[str, list[dict]] = defaultdict(list)
    acceptance_status_by_id = {
        item["id"]: item["status"] for item in inv["acceptance_cases"]
    }
    acceptance_counts = Counter(item["status"] for item in inv["acceptance_cases"])
    field_audit_summary = serialization_field_audit.get("summary", {})
    field_audit_classes = field_audit_summary.get("serialization_classes", {})
    unclassified_acceptance = [item for item in inv["acceptance_cases"] if not item.get("evidence_class")]
    evidence_class_names = set(inv["evidence_classes"])
    required_class_counts: Counter[str] = Counter()
    unmapped_required_classes = []
    for item in inv["acceptance_cases"]:
        by_blocker[item["blocker"]].append(item)
        required = item.get("required_evidence_classes", [])
        if not required or not set(required).issubset(evidence_class_names):
            unmapped_required_classes.append(item["id"])
        required_class_counts.update(required)
    closed_set = set(run.get("closed_blockers", []))
    closed = 0
    table = []
    for n in range(1, 12):
        key = f"E2-{n:02d}"
        items = by_blocker[key]
        counts = Counter(item["status"] for item in items)
        total = len(items)
        done = counts["complete"]
        percent = f"{100 * done / total:.1f}%" if total else "not established"
        if key in closed_set and total and counts["complete"] == total and counts["partial"] == 0 and counts["pending"] == 0:
            closed += 1
        # A frozen checklist marker is necessary, but final closure also needs its evidence gate.
        status = "closed" if key in closed_set and counts["complete"] == total else ("partial" if counts["complete"] or counts["partial"] else "open")
        table.append(f"| {key} | {status} | {done}/{total} | {counts['partial']} | {counts['pending']} | {percent} |")

    # Count direct production comparisons from the actual runner command list.
    verify_script = ROOT / "tools/pascal-compat/verify.ps1"
    script_text = verify_script.read_text(encoding="utf-8")
    compare_calls = re.findall(r"&\s*node\s+'(?:tools/[^']*/)?(compare-[^']+\.js)'", script_text)
    runner = run.get("verification", {})
    probes = runner.get("direct_pascal", {})
    differential = runner.get("direct_differential_comparisons", {})
    self_nonnil_alias = runner.get("e2_02_self_nonnull_alias", {})
    forward_nonnil_alias = runner.get("e2_02_forward_nonnull_alias", {})
    focused_runs = runner.get("focused_differentials", [])
    latest_focused_run = focused_runs[-1] if focused_runs else {}
    # focused_differentials is append-ordered within a date. A branch-map
    # cross-reference should replace that run only when it is from a later day;
    # otherwise a same-day map can mask the newer differential at the end.
    star_draw_run = runner.get("star_draw_branch_cross_reference", {})
    if star_draw_run and star_draw_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": star_draw_run.get("date"),
            "routine": "ElementStarDraw color-wrap branch (current production matrix recheck)",
            "source_revision": star_draw_run.get("production_capture", {}).get("recheck_source_revision"),
        }
    door_touch_run = runner.get("e2_04_door_touch_branch_cross_reference", {})
    if door_touch_run and door_touch_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": door_touch_run.get("date"),
            "routine": "ElementDoorTouch key-presence branch (current production recheck)",
            "source_revision": door_touch_run.get("production_capture", {}).get("recheck_source_revision"),
        }
    slime_tick_run = runner.get("slime_tick_branch_cross_reference", {})
    if slime_tick_run and slime_tick_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": slime_tick_run.get("date"),
            "routine": "ElementSlimeTick five-branch source map (current production recheck)",
            "source_revision": slime_tick_run.get("production_capture", {}).get("recheck_source_revision"),
        }
    scroll_tick_run = runner.get("scroll_tick_branch_cross_reference", {})
    if scroll_tick_run and scroll_tick_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": scroll_tick_run.get("date"),
            "routine": "ElementScrollTick byte-wrap branch (current production recheck)",
            "source_revision": scroll_tick_run.get("production_capture", {}).get("recheck_source_revision"),
        }
    board_edge_run = runner.get("board_edge_branch_cross_reference", {})
    if board_edge_run and board_edge_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": board_edge_run.get("date"),
            "routine": "ElementBoardEdgeTouch branch and transition cross-reference",
            "source_revision": board_edge_run.get("recheck_source_revision"),
        }
    board_edge_no_neighbor_run = runner.get("board_edge_no_neighbor_branch_cross_reference", {})
    if board_edge_no_neighbor_run and board_edge_no_neighbor_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": board_edge_no_neighbor_run.get("date"),
            "routine": "ElementBoardEdgeTouch zero-neighbor direct-Pascal differential",
            "source_revision": board_edge_no_neighbor_run.get("recheck_source_revision"),
        }
    monitor_tick_run = runner.get("monitor_tick_branch_cross_reference", {})
    if monitor_tick_run and monitor_tick_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": monitor_tick_run.get("date"),
            "routine": "ElementMonitorTick source branch cross-reference (reused D/DP output)",
            "source_revision": monitor_tick_run.get("source_revision"),
        }
    sav_header_prefix_run = runner.get("sav_header_prefix_differential", {})
    if sav_header_prefix_run and sav_header_prefix_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": sav_header_prefix_run.get("date"),
            "routine": ".SAV fixed-header strict-prefix WorldLoad differential",
            "source_revision": sav_header_prefix_run.get("source_revision"),
        }
    sav_body_boundary_run = runner.get("sav_body_boundary_differential", {})
    if sav_body_boundary_run and sav_body_boundary_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": sav_body_boundary_run.get("date"),
            "routine": ".SAV body-boundary WorldLoad direct-Pascal differential",
            "source_revision": sav_body_boundary_run.get("source_revision"),
        }
    body_prefix_shards = serialization_manifest.get("body_prefix_sweep", {}).get("verified_shards", [])
    if body_prefix_shards:
        latest_body_prefix_shard = max(
            body_prefix_shards,
            key=lambda item: (
                item.get("date", ""),
                item.get("prefix_range", {}).get("last_bytes", -1),
            ),
        )
        if latest_body_prefix_shard.get("date", "") > latest_focused_run.get("date", ""):
            prefix_range = latest_body_prefix_shard.get("prefix_range", {})
            latest_focused_run = {
                "date": latest_body_prefix_shard.get("date"),
                "routine": (
                    ".SAV body-prefix WorldLoad direct-Pascal differential "
                    f"({prefix_range.get('first_bytes', '?')}–{prefix_range.get('last_bytes', '?')})"
                ),
                "source_revision": latest_body_prefix_shard.get("source_revision"),
            }
    zzt_file_prefix_shards = serialization_manifest.get("zzt_file_prefix_sweep", {}).get("verified_shards", [])
    if zzt_file_prefix_shards:
        latest_zzt_prefix_shard = max(
            zzt_file_prefix_shards,
            key=lambda item: (
                item.get("date", ""),
                item.get("prefix_range", {}).get("last_bytes", -1),
            ),
        )
        if latest_zzt_prefix_shard.get("date", "") > latest_focused_run.get("date", ""):
            prefix_range = latest_zzt_prefix_shard.get("prefix_range", {})
            latest_focused_run = {
                "date": latest_zzt_prefix_shard.get("date"),
                "routine": (
                    ".ZZT file-prefix WorldLoad direct-Pascal differential "
                    f"({prefix_range.get('first_bytes', '?')}–{prefix_range.get('last_bytes', '?')})"
                ),
                "source_revision": latest_zzt_prefix_shard.get("source_revision"),
            }
    clean_runs = runner.get("clean_verification_runs", [])
    latest_clean_run = clean_runs[-1] if clean_runs else {}
    player_draw = runner.get("player_tick_draw_differential", {})
    missing_board_open = runner.get("missing_board_open_heap_diagnostic", {})
    missing_board_open_control = runner.get("missing_board_open_control_differential", {})
    missing_trailing_title_route = runner.get("missing_trailing_title_world_select_play", {})
    missing_current_board_title_route = runner.get("missing_current_board_title_world_select_play", {})
    integrated = runner.get("integrated_replay", {})
    published_revision = runner.get("published_revision")
    published_revision_display = (
        f"[`{published_revision}`](https://github.com/kerryhigh/zzt-port/commit/{published_revision})"
        if published_revision
        else "not yet published"
    )
    completed_fixture_results = [
        item for item in integrated.get("per_cycle_results", [])
        if item.get("result") == "passed"
    ]
    logical_cycle_results = [
        checkpoint
        for item in integrated.get("per_cycle_results", [])
        for checkpoint in item.get("checkpoint_results", [])
        if checkpoint.get("checkpoint", "").startswith("C")
    ]
    logical_cycle_matches = sum(1 for item in logical_cycle_results if item.get("result") == "matched")
    logical_cycle_fields = sum(item.get("fields_compared", 0) for item in logical_cycle_results)
    if completed_fixture_results:
        latest_fixture = completed_fixture_results[-1]
        latest_integrated = {
            "fixture_id": latest_fixture.get("fixture_id"),
            "state_fields_compared": latest_fixture.get("field_comparisons"),
            "sound_events": latest_fixture.get("logical_sound_events"),
            "cell_writes": latest_fixture.get("ordered_cell_writes"),
            "generated_save_stable_bytes_matched": latest_fixture.get("stable_save_bytes_matched"),
            "generated_save_stable_bytes_total": (
                latest_fixture.get("stable_save_bytes_matched", 0)
                + latest_fixture.get("stable_save_byte_differences", 0)
            ),
            "roundtrip_stable_bytes_matched": latest_fixture.get("roundtrip_stable_bytes_matched"),
            "roundtrip_stable_bytes_total": (
                latest_fixture.get("roundtrip_stable_bytes_matched", 0)
                + latest_fixture.get("roundtrip_stable_byte_differences", 0)
            ),
        }
    else:
        latest_integrated = runner.get("latest_attempt", {}).get("integrated_replay_summary", {})
    integrated_diagnostic = integrated.get("diagnostic_negative_control", {})
    integrated_save = integrated.get("generated_save_comparison", {})
    integrated_roundtrip = integrated.get("generated_roundtrip_comparison", {})
    evidence = runner.get("evidence_case_counts", {})
    misc = runner.get("other_suites", {})
    platform_builds = runner.get("current_shared_engine_builds", {})
    platform_revision = platform_builds.get("source_revision", "not recorded")
    platform_evidence = platform_builds.get("evidence")
    platform_evidence_link = (
        f" [evidence]({platform_evidence})" if platform_evidence else ""
    )
    android_build = platform_builds.get("android", {})
    windows_build = platform_builds.get("windows", {})
    if android_build:
        android_abis = ", ".join(android_build.get("native_abis", [])) or "not recorded"
        android_tasks = android_build.get("tasks", ["assembleDebug", "assembleDebugAndroidTest"])
        android_task_summary = " and ".join(android_tasks) or "not recorded"
        ran_android_test_task = any("androidtest" in task.lower() for task in android_tasks)
        android_test_artifact = android_build.get("android_test_artifact_bytes")
        android_test_summary = (
            f"androidTest APK {android_test_artifact if android_test_artifact is not None else 'size not recorded'} bytes"
            if ran_android_test_task else "androidTest APK task not run"
        )
        android_build_summary = (
            f"Checkout `{platform_revision}`: {android_task_summary} exit "
            f"{android_build.get('exit_code', 'not recorded')}; native ABIs {android_abis}; "
            f"debug APK {android_build.get('artifact_bytes', 'not recorded')} bytes; {android_test_summary}; "
            f"device tested: {'yes' if android_build.get('device_tested') else 'no'}."
            f"{platform_evidence_link}"
        )
    else:
        android_build_summary = misc.get("android_build", "not recorded").rstrip().rstrip(".") + "."
    if windows_build:
        windows_build_summary = (
            f"Checkout `{windows_build.get('source_revision', platform_revision)}`: "
            f"{windows_build.get('configuration', 'configuration not recorded')}; build exit "
            f"{windows_build.get('exit_code', 'not recorded')}; CTest "
            f"{windows_build.get('ctest_passed', 'not recorded')}/"
            f"{windows_build.get('ctest_total', 'not recorded')} passed; "
            f"executable {windows_build.get('artifact_bytes', 'not recorded')} bytes."
            f"{platform_evidence_link}"
        )
    else:
        windows_build_summary = misc.get("windows_ctest", "not recorded").rstrip().rstrip(".") + "."
    source = inv["source_inventory"]
    oop_token_rows = source.get("oop_words_aliases_and_parser_tokens", [])
    oop_parser_errors = source.get("oop_parser_error_paths", [])
    oop_alias_groups = source.get("oop_alias_groups", [])
    oop_branch_rows = [
        item for item in source.get("pascal_branch_sites", [])
        if "OOP.PAS:" in item.get("source_location", "")
    ]
    oop_branch_excluded = sum(
        1 for item in oop_branch_rows
        if item.get("scope_status") == "excluded_non_executable_text"
    )
    oop_branch_executable = len(oop_branch_rows) - oop_branch_excluded
    oop_branch_direct_dp = sum(
        1 for item in oop_branch_rows
        if item.get("scope_status") != "excluded_non_executable_text"
        and {"D", "DP"}.issubset(set((item.get("evidence_class") or "").split("+")))
    )
    oop_branch_without_direct_dp = oop_branch_executable - oop_branch_direct_dp
    oop_token_direct_dp = sum(
        1 for item in oop_token_rows
        if {"D", "DP"}.issubset(set((item.get("evidence_class") or "").split("+")))
    )
    oop_token_source_mapped = sum(
        1 for item in oop_token_rows
        if "S" in (item.get("evidence_class") or "").split("+")
    )
    oop_token_production_only = sum(
        1 for item in oop_token_rows
        if "P" in (item.get("evidence_class") or "").split("+")
    )
    oop_alias_direct_dp = sum(
        1 for item in oop_alias_groups
        if {"D", "DP"}.issubset(set((item.get("evidence_class") or "").split("+")))
    )
    oop_empty_elements = sum(
        1 for item in oop_token_rows
        if item.get("kind") == "oop_tile_element_token"
        and item.get("scope_status") == "excluded_empty_normalized_element_name"
    )
    oop_named_elements = sum(
        1 for item in oop_token_rows
        if item.get("kind") == "oop_tile_element_token" and item.get("word")
    )
    oop_colors = sum(1 for item in oop_token_rows if item.get("kind") == "oop_tile_color_token")
    oop_selectors = [item for item in oop_token_rows if item.get("kind") == "oop_bind_selector"]
    oop_error_dp_pending = sum(
        1 for item in oop_parser_errors
        if not {"D", "DP"}.issubset(set((item.get("evidence_class") or "").split("+")))
    )
    oop_self_selector = next((item for item in oop_selectors if item.get("word") == "SELF"), {})
    oop_self_comparison = oop_self_selector.get("comparison_result", {})
    oop_self_e2_06 = runner.get("e2_06_oop_bind_self", {})
    if oop_self_comparison.get("result") == "passed" and oop_self_comparison.get("direct_differential"):
        oop_self_dp_summary = (
            "historical selector-row differential passed "
            f"({oop_self_comparison.get('self_cases_matched', 'not recorded')}/"
            f"{oop_self_comparison.get('self_cases_total', 'not recorded')} SELF cases, "
            f"{oop_self_comparison.get('self_fields_matched', 'not recorded')}/"
            f"{oop_self_comparison.get('self_fields_total', 'not recorded')} fields)"
        )
    else:
        oop_self_dp_summary = "direct differential pending"
    if oop_self_e2_06.get("status", "").startswith("passed_focused_differential"):
        oop_self_dp_summary += (
            "; latest expanded E2-06 capture passed "
            f"{oop_self_e2_06.get('rows_matched', 'not recorded')}/"
            f"{oop_self_e2_06.get('rows_total', 'not recorded')} rows and "
            f"{oop_self_e2_06.get('fields_matched', 'not recorded')}/"
            f"{oop_self_e2_06.get('fields_total', 'not recorded')} fields"
        )
    inventory_correction_dates = ", ".join(sorted({
        correction.get("date")
        for key, correction in inv.items()
        if (
            key == "source_inventory_correction"
            or key.startswith("source_inventory_mapping_correction")
        )
        and isinstance(correction, dict)
        and correction.get("date")
    }))
    location_correction_date = inv.get("source_location_correction", {}).get("date")
    branch_audit = runner.get("pascal_branch_inventory_audit", {})
    source_entries = [item for group in source.values() for item in group]
    routine_rows = source.get("routines", [])
    routine_scope_pending = sum(
        1 for item in routine_rows
        if item.get("scope_status", "requires_shared_mapping_or_adapter_exclusion")
        == "requires_shared_mapping_or_adapter_exclusion"
    )
    video_adapter_exclusions = sum(
        1 for item in routine_rows
        if item.get("id", "").startswith("E2-08-ROUTINE-VIDEO-")
        and item.get("scope_status") == "excluded_presentation_adapter"
    )
    input_routine_rows = [
        item for item in routine_rows
        if item.get("id", "").startswith(("E2-07-ROUTINE-INPUT-", "E2-07-ROUTINE-KEYS-"))
    ]
    input_adapter_exclusions = sum(
        1 for item in input_routine_rows
        if item.get("symbol") != "InputUpdate"
        and item.get("scope_status") == "excluded_platform_input_adapter"
    )
    input_update_mapped = sum(
        1 for item in input_routine_rows
        if item.get("symbol") == "InputUpdate"
        and item.get("scope_status") == "shared_engine_mapping_verified_for_captured_path"
    )
    explicitly_excluded = sum(1 for item in source_entries if item.get("scope_status", "").startswith("excluded_"))
    unclassified = sum(
        1 for item in source_entries
        if not item.get("evidence_class") and not item.get("scope_status", "").startswith("excluded_")
    )
    high_score = runner.get("high_score_differential", {})
    input_buffer = runner.get("input_buffer_differential", {})
    input_order = input_buffer.get("action_order_matrix", {})
    player_action = runner.get("player_action_differential", {})
    rng_sites = source.get("rng_call_sites", [])
    rng_direct_sites = [
        item for item in rng_sites
        if {"D", "DP"}.issubset(set((item.get("evidence_class") or "").split("+")))
    ]
    rng_source_sites = [
        item for item in rng_sites
        if "S" in (item.get("evidence_class") or "").split("+")
    ]
    rng_integrated_only_sites = [
        item for item in rng_sites
        if "I" in (item.get("evidence_class") or "").split("+")
        and not {"D", "DP"}.issubset(set((item.get("evidence_class") or "").split("+")))
    ]
    rng_pending_sites = [item for item in rng_sites if item not in rng_direct_sites]
    rng_vector = runner.get("rng_seed_vector_differential", {})
    input_matrix_output = next(
        (item for item in input_buffer.get("oracle_outputs", []) if item.get("path", "").endswith("INPUTMAT.OUT")),
        {},
    )

    known_mismatches = runner.get("known_unexplained_mismatches", [])
    discrepancies = runner.get("known_discrepancies", [])
    sidebar_capture_scope = runner.get("sidebar_capture_scope_diagnostic", {})
    limitations = runner.get("non_blocking_limitations", [])
    if any(
        item.get("id") == "2026-12-11-e2-06-truncated-resource-header"
        and item.get("scope_classification") == "optional_nonblocking_investigation"
        for item in supplemental_runs
    ):
        limitations = [
            (
                "One-byte truncated ZZT.DAT header fallback was directly compared (D/DP, 15/15 bytes) and passed the focused runtime regression (P); this is a non-blocking investigation with no frozen acceptance ID. Other header lengths, invalid resource offsets, and matched but unreadable embedded payloads competing with same-name external files remain optional and untested. Valid duplicate, forced-external, and unmatched-fallback routes are directly verified."
                if "Malformed/truncated ZZT.DAT headers, invalid resource offsets" in item
                else item
            )
            for item in limitations
        ]
    remaining = runner.get("remaining_mandatory_work", [])
    pascal_boardclose = runner.get("latest_attempt", {}).get("pascal_boardclose_brd", {})
    pascal_boardclose_worldsave = runner.get("latest_attempt", {}).get("pascal_boardclose_worldsave", {})
    pascal_boardclose_strings = runner.get("brd_short_string_differential", {})
    pascal_boardclose_booleans = runner.get("brd_boolean_reserved_differential", {})
    pascal_worldsave_booleans = runner.get("sav_boolean_reserved_differential", {})
    pascal_world_raw_booleans = runner.get("zzt_boolean_reserved_differential", {})
    pascal_world_cp437 = runner.get("world_cp437_string_differential", {})
    pascal_world_cp437_hashes = ", ".join(
        f"{name} `{sha}`" for name, sha in pascal_world_cp437.get("sha256_by_file", {}).items()
    ) or "not recorded"
    pascal_worldsave_stale_tails = runner.get("sav_stale_string_tail_differential", {})
    pascal_world_stale_tails = runner.get("zzt_stale_string_tail_differential", {})
    pascal_boardclose_alias = runner.get("brd_datalen_alias_differential", {})
    pascal_boardclose_stat_counts = runner.get("brd_stat_count_differential", {})
    pascal_world_board_counts = runner.get("world_board_count_differential", {})
    pascal_board_rle = runner.get("board_rle_differential", {})
    fixture_summary_lines = []
    for fixture in integrated_fixtures:
        result = current_fixture_results.get(fixture.get("id"))
        if result:
            save_matched = result.get("stable_save_bytes_matched", "not recorded")
            save_differences = result.get("stable_save_byte_differences", "not recorded")
            roundtrip_matched = result.get("roundtrip_stable_bytes_matched", "not recorded")
            roundtrip_differences = result.get("roundtrip_stable_byte_differences", "not recorded")
            save_total = save_matched + save_differences if isinstance(save_matched, int) and isinstance(save_differences, int) else "not recorded"
            roundtrip_total = roundtrip_matched + roundtrip_differences if isinstance(roundtrip_matched, int) and isinstance(roundtrip_differences, int) else "not recorded"
            fixture_summary_lines.append(
                f"- `{fixture['id']}` {fixture['scenario']}: **{result.get('result', 'unclassified')}** in the latest run; {result.get('checkpoints', 'not recorded')} checkpoints / {result.get('field_comparisons', 'not recorded')} state fields; {result.get('state_field_differences', 'not recorded')} state differences; {result.get('logical_sound_events', 'not recorded')} sound events; {result.get('ordered_cell_writes', 'not recorded')} cell writes; {save_matched}/{save_total} stable generated-save bytes and {roundtrip_matched}/{roundtrip_total} round-trip bytes matched{failed_load_state_suffix(result)}."
            )
        else:
            fixture_summary_lines.append(f"- `{fixture['id']}` {fixture['scenario']}: no result in the latest verification record.")

    editor_append_board_run = runner.get("e2_01_editor_append_board", {})
    if editor_append_board_run and editor_append_board_run.get("date", "") > latest_focused_run.get("date", ""):
        append_evidence_classes = set(editor_append_board_run.get("evidence_class", "").split("+"))
        append_evidence_label = (
            "D/DP focused differential"
            if {"D", "DP"}.issubset(append_evidence_classes)
            else "production-only regression"
        )
        latest_focused_run = {
            "date": editor_append_board_run.get("date"),
            "routine": f"EditorAppendBoard append and full .ZZT save ({append_evidence_label})",
            "source_revision": editor_append_board_run.get("tested_source_revision"),
        }

    editor_append_history_run = runner.get("e2_01_editor_append_history", {})
    if editor_append_history_run and editor_append_history_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": editor_append_history_run.get("date"),
            "routine": "EditorAppendBoard saved-game allocator history (D-only)",
            "source_revision": editor_append_history_run.get("tested_source_revision"),
        }

    editor_board_info_run = runner.get("e2_09_editor_board_info", {})
    if editor_board_info_run and editor_board_info_run.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": editor_board_info_run.get("date"),
            "routine": "EditorEditBoardInfo row-2 numeric update plus row-3/row-8 board-info toggles (focused D/DP differential)",
            "source_revision": editor_board_info_run.get("source_revision"),
            "worktree_changes_included_in_checkpoint": editor_board_info_run.get("worktree_changes_included_in_checkpoint", False),
        }

    editor_board_info_neighbors = editor_board_info_run.get("neighbor_routes", {})
    if editor_board_info_neighbors and editor_board_info_neighbors.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": editor_board_info_neighbors.get("date"),
            "routine": "EditorEditBoardInfo North/South/West/East selector routes (focused D/DP differential)",
            "source_revision": editor_board_info_neighbors.get("source_revision"),
            "worktree_changes_included_in_checkpoint": True,
        }

    editor_board_info_title = editor_board_info_run.get("title_route", {})
    if editor_board_info_title and editor_board_info_title.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": editor_board_info_title.get("date"),
            "routine": "EditorEditBoardInfo row-1 title mutation and Pascal short-string tail (focused D/DP differential)",
            "source_revision": editor_board_info_title.get("source_revision"),
            "worktree_changes_included_in_checkpoint": False,
        }

    f08_followup = runner.get("latest_full_runner_attempt", {}).get("focused_followup", {})
    if f08_followup and f08_followup.get("date", "") > latest_focused_run.get("date", ""):
        latest_focused_run = {
            "date": f08_followup.get("date"),
            "routine": "E2-10-F08 SAV/ZZT restore replay after caller-order harness correction (focused D/DP)",
            "source_revision": f08_followup.get("source_revision", "current source plus recorded replay-harness correction"),
        }

    editor_stat_board_run = runner.get("e2_09_editor_stat_board", {})
    if editor_stat_board_run and editor_stat_board_run.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": editor_stat_board_run.get("date"),
            "routine": "EditorEditStatSettings Passage P3 existing-board selection (focused D/DP)",
            "source_revision": editor_stat_board_run.get("source_revision"),
        }

    editor_stat_text_run = runner.get("e2_09_editor_stat_text", {})
    if editor_stat_text_run and editor_stat_text_run.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": editor_stat_text_run.get("date"),
            "routine": "EditorLoop Scroll program-text replacement (focused D/DP)",
            "source_revision": editor_stat_text_run.get("source_revision"),
        }

    engine_attempt = runner.get("latest_focused_engine_attempt", {})
    engine_attempt_date = str(engine_attempt.get("date", ""))[:10]
    focused_run_date = str(latest_focused_run.get("date", ""))[:10]
    # The append-ordered differential list records order within a day. The
    # broader attempt summary wins only when it is from a later calendar day.
    if engine_attempt and engine_attempt_date and engine_attempt_date > focused_run_date:
        evidence_classes = engine_attempt.get("evidence_class", "D+DP")
        latest_focused_run = dict(engine_attempt)
        latest_focused_run["routine"] = f"{engine_attempt.get('routine', 'engine behavior')} (focused {evidence_classes})"

    editor_board_info_overflow = runner.get("e2_09_editor_board_info", {}).get("overflow_route", {})
    if editor_board_info_overflow and editor_board_info_overflow.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": editor_board_info_overflow.get("date"),
            "routine": "EditorEditBoardInfo MaxShots/TimeLimitSec declared-width overflow (focused D/DP differential)",
            "source_revision": editor_board_info_overflow.get("source_revision"),
        }

    editor_append_title_retry = runner.get("e2_09_editor_append_title_retry", {})
    if editor_append_title_retry and editor_append_title_retry.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": editor_append_title_retry.get("date"),
            "routine": "EditorAppendBoard empty-title retry through the original repeat loop (focused D/DP)",
            "source_revision": editor_append_title_retry.get("source_revision"),
        }

    e2_06_text_window_open_file = runner.get("e2_06_text_window_open_file", {})
    if e2_06_text_window_open_file and e2_06_text_window_open_file.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        missing_file = e2_06_text_window_open_file.get("missing_file_outcome", {})
        latest_focused_run = {
            "date": e2_06_text_window_open_file.get("date"),
            "routine": "TextWindowOpenFile missing-file IOResult (focused D/DP/P; AC002 remains partial)",
            "source_revision": e2_06_text_window_open_file.get("source_revision"),
            "evidence": e2_06_text_window_open_file.get("evidence"),
            "detail": (
                f"Pascal lines {missing_file.get('pascal_line_count', 'not recorded')}, IOResult={missing_file.get('pascal_ioresult', 'not recorded')}; "
                f"production lines {missing_file.get('production_line_count', 'not recorded')}, IOResult={missing_file.get('production_ioresult', 'not recorded')}, "
                f"next read IOResult={missing_file.get('production_next_ioresult', 'not recorded')}; "
                f"D {e2_06_text_window_open_file.get('direct_pascal_sessions_passed', 'not recorded')}/{e2_06_text_window_open_file.get('direct_pascal_sessions', 'not recorded')} sessions, "
                f"DP {e2_06_text_window_open_file.get('differential_comparisons_passed', 'not recorded')}/{e2_06_text_window_open_file.get('direct_differential_comparisons', 'not recorded')} comparison, "
                f"P {e2_06_text_window_open_file.get('runtime_suite_runs_passed', 'not recorded')}/{e2_06_text_window_open_file.get('runtime_suite_runs', 'not recorded')} runtime suite; "
                f"unexplained mismatches {e2_06_text_window_open_file.get('unexplained_mismatches', 'not recorded')}"
            ),
        }

    e2_06_resource_precedence = runner.get("e2_06_text_window_resource_precedence", {})
    if e2_06_resource_precedence and e2_06_resource_precedence.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": e2_06_resource_precedence.get("date"),
            "routine": "TextWindowOpenFile resource duplicate, forced-external, and unmatched-fallback routes (focused D/DP/P)",
            "source_revision": e2_06_resource_precedence.get("source_revision"),
            "evidence": e2_06_resource_precedence.get("evidence"),
            "detail": (
                f"{e2_06_resource_precedence.get('route_cases_matched', 'not recorded')}/{e2_06_resource_precedence.get('route_cases_total', 'not recorded')} routes, "
                f"{e2_06_resource_precedence.get('capture_bytes_matched', 'not recorded')}/{e2_06_resource_precedence.get('capture_bytes_total', 'not recorded')} capture bytes; "
                f"D {e2_06_resource_precedence.get('direct_pascal_sessions_passed', 'not recorded')}/{e2_06_resource_precedence.get('direct_pascal_sessions', 'not recorded')} sessions; "
                f"DP {e2_06_resource_precedence.get('differential_comparisons_passed', 'not recorded')}/{e2_06_resource_precedence.get('direct_differential_comparisons', 'not recorded')} comparison; "
                f"P {e2_06_resource_precedence.get('runtime_suite_runs_passed', 'not recorded')}/{e2_06_resource_precedence.get('runtime_suite_runs', 'not recorded')} runtime suite; "
                f"unexplained mismatches {e2_06_resource_precedence.get('unexplained_mismatches', 'not recorded')}; no acceptance-case or clean-suite credit"
            ),
        }

    e2_06_bind_self = runner.get("e2_06_oop_bind_self", {})
    if e2_06_bind_self and e2_06_bind_self.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": e2_06_bind_self.get("date"),
            "routine": "OOP #BIND SELF logical alias and visible script-byte behavior (focused D/DP/P)",
            "source_revision": e2_06_bind_self.get("source_revision"),
            "evidence": e2_06_bind_self.get("evidence"),
            "detail": (
                f"D {e2_06_bind_self.get('direct_pascal_sessions_passed', 'not recorded')}/{e2_06_bind_self.get('direct_pascal_sessions', 'not recorded')} fresh sessions, "
                f"DP {e2_06_bind_self.get('rows_matched', 'not recorded')}/{e2_06_bind_self.get('rows_total', 'not recorded')} rows and "
                f"{e2_06_bind_self.get('fields_matched', 'not recorded')}/{e2_06_bind_self.get('fields_total', 'not recorded')} fields, "
                f"including pointer identity and complete visible script bytes; P runtime suite passed; "
                f"AC003 remains partial and no clean-suite credit is claimed"
            ),
        }

    e2_06_bind_selectors = runner.get("e2_06_bind_selector_alias", {})
    if e2_06_bind_selectors and e2_06_bind_selectors.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": e2_06_bind_selectors.get("date"),
            "routine": "OOP #BIND selector alias, stat metadata, and visible script bytes (focused D/DP/P)",
            "source_revision": e2_06_bind_selectors.get("source_revision"),
            "evidence": e2_06_bind_selectors.get("evidence"),
            "detail": (
                f"D {e2_06_bind_selectors.get('direct_pascal_sessions_passed', 'not recorded')}/{e2_06_bind_selectors.get('direct_pascal_sessions', 'not recorded')} fresh sessions; "
                f"DP {e2_06_bind_selectors.get('direct_differential_comparisons_passed', 'not recorded')}/{e2_06_bind_selectors.get('direct_differential_comparisons', 'not recorded')} comparisons, "
                f"{e2_06_bind_selectors.get('rows_matched', 'not recorded')}/{e2_06_bind_selectors.get('rows_total', 'not recorded')} routes and "
                f"{e2_06_bind_selectors.get('fields_matched', 'not recorded')}/{e2_06_bind_selectors.get('fields_total', 'not recorded')} fields per comparison; "
                f"P runtime suite exit {e2_06_bind_selectors.get('runtime_suite_exit_code', 'not recorded')}; "
                f"AC001–AC004 remain partial; no acceptance case or clean-suite credit"
            ),
        }

    e2_03_in_game_save = runner.get("e2_03_in_game_save_route", {})
    # Focused differential rows are append-ordered within a date. Keep an
    # equal-date row at the end of that list as the latest run.
    if e2_03_in_game_save and e2_03_in_game_save.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": e2_03_in_game_save.get("date"),
            "routine": f"GameWorldSave → WorldSave in-game .SAV route (focused {str(e2_03_in_game_save.get('evidence_class', 'D+DP')).replace('+', '/')})",
            "source_revision": e2_03_in_game_save.get("source_revision"),
            "worktree_changes_included_in_checkpoint": e2_03_in_game_save.get("worktree_changes_included_in_checkpoint", False),
            "evidence": e2_03_in_game_save.get("evidence"),
            "detail": (
                f"D {e2_03_in_game_save.get('direct_pascal_sessions_passed', 'not recorded')}/{e2_03_in_game_save.get('direct_pascal_sessions', 'not recorded')} fresh sessions; "
                f"DP {e2_03_in_game_save.get('serialized_bytes_matched', 'not recorded')}/{e2_03_in_game_save.get('serialized_bytes_total', 'not recorded')} SAV bytes and "
                f"{e2_03_in_game_save.get('save_prompt_routes_matched', 'not recorded')}/{e2_03_in_game_save.get('save_prompt_routes_total', 'not recorded')} prompt outcomes; "
                f"runtime suite {e2_03_in_game_save.get('runtime_suite_runs_passed', 'not recorded')}/{e2_03_in_game_save.get('runtime_suite_runs', 'not recorded')}; serializer suite {e2_03_in_game_save.get('serializer_suite_runs_passed', 'not recorded')}/{e2_03_in_game_save.get('serializer_suite_runs', 'not recorded')}; AC001 and AC004 remain partial; no clean-suite credit"
            ),
        }

    e2_03_player_save_action = runner.get("e2_03_player_save_action_runtime", {})
    if e2_03_player_save_action and e2_03_player_save_action.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": e2_03_player_save_action.get("date"),
            "routine": "Integrated PlayerTick S-key → shared InputUpdate → UI save route (focused P)",
            "source_revision": e2_03_player_save_action.get("source_revision"),
            "published_source_commit": e2_03_player_save_action.get("published_source_commit"),
            "evidence": e2_03_player_save_action.get("evidence"),
            "detail": (
                f"P runtime suite {e2_03_player_save_action.get('runtime_suite_runs_passed', 'not recorded')}/{e2_03_player_save_action.get('runtime_suite_runs', 'not recorded')} passed (exit {e2_03_player_save_action.get('runtime_suite_exit_code', 'not recorded')}); "
                f"production replay covers S → typed PLY → Left → S → Enter saving PLS.SAV, plus empty and Escape no-file routes; player continuation resumes once and prompt keys are consumed; "
                f"toolchain NDK {e2_03_player_save_action.get('toolchain', {}).get('ndk', 'not recorded')}, Node {e2_03_player_save_action.get('toolchain', {}).get('node', 'not recorded')}; "
                f"Windows CTest {e2_03_player_save_action.get('current_source_builds', {}).get('windows', {}).get('ctest_passed', 'not recorded')}/{e2_03_player_save_action.get('current_source_builds', {}).get('windows', {}).get('ctest_total', 'not recorded')} and Android build {e2_03_player_save_action.get('current_source_builds', {}).get('android', {}).get('status', 'not recorded')}; no live frontend/device smoke; "
                f"same-key-tape Pascal differential pending; existing D/DP outputs remain separate; no E2-10 fixture or clean-suite credit, acceptance closure, or blocker closure; AC001/AC004 remain partial"
            ),
        }

    e2_03_keyboard_save_tape = runner.get("e2_03_keyboard_save_tape_differential", {})
    if e2_03_keyboard_save_tape and e2_03_keyboard_save_tape.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": e2_03_keyboard_save_tape.get("date"),
            "routine": "GamePlayLoop S-key → original PromptString accepted/empty/Escape tapes → .SAV (focused D/DP/P)",
            "source_revision": e2_03_keyboard_save_tape.get("source_revision"),
            "published_source_commit": e2_03_keyboard_save_tape.get("published_source_commit"),
            "evidence": e2_03_keyboard_save_tape.get("evidence"),
            "detail": (
                f"D {e2_03_keyboard_save_tape.get('repeatability_sessions_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('repeatability_sessions', 'not recorded')} fresh sessions repeated the pinned Pascal output; "
                f"DP {e2_03_keyboard_save_tape.get('canonical_differential_bytes_matched', 'not recorded')}/{e2_03_keyboard_save_tape.get('canonical_differential_bytes_total', 'not recorded')} `.SAV` bytes in {e2_03_keyboard_save_tape.get('differential_replays_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('differential_replays', 'not recorded')} replays; "
                f"same-tape prompt outcomes {e2_03_keyboard_save_tape.get('state_routes_matched', 'not recorded')}/{e2_03_keyboard_save_tape.get('state_routes_total', 'not recorded')} and selected state {e2_03_keyboard_save_tape.get('state_fields_matched', 'not recorded')}/{e2_03_keyboard_save_tape.get('state_fields_total', 'not recorded')} fields per replay in {e2_03_keyboard_save_tape.get('state_differential_replays_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('state_differential_replays', 'not recorded')} replays; "
                f"P runtime suite {e2_03_keyboard_save_tape.get('runtime_suite_runs_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('runtime_suite_runs', 'not recorded')}; serializer suite {e2_03_keyboard_save_tape.get('serializer_suite_runs_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('serializer_suite_runs', 'not recorded')}; "
                f"{e2_03_keyboard_save_tape.get('excluded_pre_alignment_attempts', 0) + e2_03_keyboard_save_tape.get('excluded_clock_extension_attempts', 0)} exploratory non-equivalent harness comparisons excluded; zero unexplained compatibility mismatches; AC001/AC004 remain partial with no E2-10 or clean-suite credit"
            ),
        }

    editor_board_append = runner.get("e2_09_editor_board_info", {}).get("append_route", {})
    if editor_board_append and editor_board_append.get("date", "")[:10] > latest_focused_run.get("date", "")[:10]:
        latest_focused_run = {
            "date": editor_board_append.get("date"),
            "routine": "EditorEditBoardInfo North -> Add new board -> EditorAppendBoard (focused D/DP/P)",
            "source_revision": editor_board_append.get("source_revision"),
            "published_source_commit": editor_board_append.get("published_source_commit"),
            "evidence": editor_board_append.get("evidence"),
            "detail": (
                f"D {editor_board_append.get('direct_pascal_sessions_passed', 'not recorded')}/{editor_board_append.get('direct_pascal_sessions', 'not recorded')} fresh Pascal sessions repeated the raw capture; "
                f"DP {editor_board_append.get('differential_comparisons_passed', 'not recorded')}/{editor_board_append.get('direct_differential_comparisons', 'not recorded')} comparison matched {editor_board_append.get('fields_matched', 'not recorded')}/{editor_board_append.get('fields_total', 'not recorded')} shared state fields plus {editor_board_append.get('controlled_oracle_assertions_matched', 'not recorded')}/{editor_board_append.get('controlled_oracle_assertions_total', 'not recorded')} title/input assertions; "
                f"P runtime suite {editor_board_append.get('runtime_suite_runs_passed', 'not recorded')}/{editor_board_append.get('runtime_suite_runs', 'not recorded')} passed; AC002 remains partial with no acceptance, integrated-fixture, clean-suite, or blocker-closure credit"
            ),
        }

    # The append-ordered differential list is authoritative within a day;
    # its final record replaces an older same-day attempt summary.
    focused_record_date = None
    if focused_runs:
        last_focused_record = focused_runs[-1]
        if str(last_focused_record.get("date", ""))[:10] >= str(latest_focused_run.get("date", ""))[:10]:
            latest_focused_run = last_focused_record
            focused_record_date = str(last_focused_record.get("date", ""))[:10]

    for supplemental_run in supplemental_runs:
        supplemental_date = str(supplemental_run.get("date", ""))[:10]
        latest_date = str(latest_focused_run.get("date", ""))[:10]
        if supplemental_date > latest_date or (
            supplemental_date == latest_date and (
                supplemental_date != focused_record_date
                or supplemental_run.get("most_recent_focused_verification") is True
            )
        ):
            latest_focused_run = supplemental_run

    serialization_focused_run = serialization_manifest.get("focused_verification", {})
    if str(serialization_focused_run.get("date", ""))[:10] > str(latest_focused_run.get("date", ""))[:10]:
        latest_focused_run = serialization_focused_run

    latest_focused_date = str(latest_focused_run.get("date", "not recorded"))
    if len(latest_focused_date) > 10 and latest_focused_date[10] == "T":
        latest_focused_date = latest_focused_date[:10]
    latest_focused_source = latest_focused_run.get("source_revision", "not recorded")
    if latest_focused_run.get("worktree_changes_included_in_checkpoint"):
        latest_focused_source += " plus recorded worktree changes"
    published_focused_commit = latest_focused_run.get("published_source_commit")
    published_focused_suffix = (
        f"; published [commit `{published_focused_commit}`](https://github.com/kerryhigh/zzt-port/commit/{published_focused_commit})"
        if published_focused_commit
        else ""
    )
    latest_focused_detail = latest_focused_run.get("detail", "").rstrip().rstrip(".")
    latest_focused_detail_suffix = f"; {latest_focused_detail}" if latest_focused_detail else ""
    latest_focused_evidence = latest_focused_run.get("evidence")
    latest_focused_evidence_suffix = (
        f"; [evidence]({latest_focused_evidence})" if latest_focused_evidence else ""
    )
    lines = [
        "# Engine 2.0 compatibility progress",
        "",
        f"**Milestone status:** {'complete' if closed == 11 and not remaining else 'in progress'}  ",
        f"**Mandatory blockers closed:** {closed}/11  ",
        f"**Most recent focused engine verification:** {latest_focused_date} — `{latest_focused_run.get('routine', 'no focused run recorded')}`{latest_focused_detail_suffix}; source `{latest_focused_source}`{published_focused_suffix}{latest_focused_evidence_suffix}  ",
        f"**Last full regression-suite run:** {runner.get('latest_regression_runner_attempt', {}).get('date', latest_clean_run.get('date', 'not recorded'))} — source `{runner.get('latest_regression_runner_attempt', {}).get('source_revision', latest_clean_run.get('source_revision', 'not recorded'))}` (reused staging directories; not the E2-11 fresh-staging gate)  ",
        f"**Frozen inventory:** revision `{inv['inventory_revision']}` (acceptance scope frozen {inv['frozen_date']}; source-inventory updates {inventory_correction_dates or 'none'}; location correction {location_correction_date or 'none'})  ",
        f"**Reference source hashes:** [`reference_source_hashes.sha256`](tools/compatibility/reference_source_hashes.sha256)",
        "",
        "Acceptance status counts are generated from the frozen checklist inventory and the latest recorded full-suite verification. Supplemental focused evidence is reported separately and does not add acceptance closure. Checklist completion markers do not close a release blocker until the blocker pass gate and clean rerun pass.",
        "",
        "## Blocker status",
        "",
        "| Blocker | Status | Complete / total acceptance cases | Partial | Pending | Checklist coverage |",
        "|---|---:|---:|---:|---:|---:|",
        *table,
        "",
        "A percentage is shown only for a finite checklist-case denominator. Source enumeration counts are reported separately and are not folded into these percentages.",
        "",
        "## Acceptance case status",
        "",
        f"- Passing/complete: **{acceptance_counts['complete']}**; partial: **{acceptance_counts['partial']}**; pending: **{acceptance_counts['pending']}**; failing: **{run.get('verification', {}).get('failing_acceptance_cases', 'not separately enumerated')}**.",
        f"- Required evidence classes mapped: **{len(inv['acceptance_cases']) - len(unmapped_required_classes)}/{len(inv['acceptance_cases'])}**; D: {required_class_counts['D']}, S: {required_class_counts['S']}, P: {required_class_counts['P']}, DP: {required_class_counts['DP']}, I: {required_class_counts['I']} cases (categories can overlap; required evidence is not a passing result).",
        f"- Acceptance cases missing or invalid required evidence classes: **{len(unmapped_required_classes)}**; IDs: {', '.join(unmapped_required_classes) or 'none'}.",
        f"- Acceptance cases without an evidence classification: **{len(unclassified_acceptance)}**; IDs: {', '.join(item['id'] for item in unclassified_acceptance) or 'none'}.",
        f"- Unclassified source inventory entries: **{unclassified}**; explicitly excluded adapter/presentation entries: **{explicitly_excluded}**.",
        f"- Frozen Pascal routine map: **{len(source_routine_rows) - source_routine_pending}/{len(source_routine_rows)}** records have a shared mapping or explicit scope decision; **{source_routine_pending}** still require one; **{source_routine_partial}** mapped records are partial according to the current inventory. Latest source audit matched **{routine_audit.get('matched_declaration_sites', 'not recorded')}/{routine_audit.get('pascal_declaration_sites', 'not recorded')}** declaration sites. This is source-inventory evidence, not behavioral verification.",
        f"- Frozen serialized-field source map: **{field_audit_summary.get('frozen_field_rows', 'not generated')}/{inv.get('summary', {}).get('serialized_fields', 'not recorded')}** field rows mapped; **{field_audit_summary.get('rows_with_valid_sample_file_fixture', 'not recorded')}** rows link to compiled-Pascal sample files and direct byte comparisons, while {field_audit_classes.get('runtime_only', 0)} runtime-only rows and {field_audit_classes.get('runtime_only_pointer_to_serialized_payload', 0)} pointer-container row are explicitly classified. Sample mapping does not satisfy the per-field boundary matrix or close acceptance cases. See [`serialization_field_audit.json`](tools/compatibility/serialization_field_audit.json) and [field-map evidence](tools/compatibility/evidence/2026-12-02-e2-02-serialized-field-map.md).",
        f"- Direct `.SAV` body-prefix WorldLoad matrix: **{body_prefix_cases_verified:,}/{body_prefix_cases_required:,}** strict prefixes verified in non-overlapping consecutive shards ({body_prefix_ranges_display}); **{body_prefix_fields_matched:,}/{body_prefix_fields_total:,}** comparable state fields matched across {body_prefix_sessions} DOSBox-X sessions, excluding the documented private board-buffer length; unexplained differences: {body_prefix_unexplained}; remaining prefixes: **{max(0, body_prefix_cases_required - body_prefix_cases_verified):,}**. These are supplemental shard results, not clean-suite or acceptance-closure credit. See [`serialization_fixture_manifest.json`](tools/compatibility/serialization_fixture_manifest.json).",
        f"- Direct `.ZZT` file-prefix WorldLoad matrix: **{zzt_prefix_cases_verified:,}/{zzt_prefix_cases_required:,}** strict prefixes verified in non-overlapping consecutive shards ({zzt_prefix_ranges_display}); **{zzt_prefix_fields_matched:,}/{zzt_prefix_fields_total:,}** comparable state fields matched across {zzt_prefix_sessions} DOSBox-X sessions, excluding the documented private board-buffer length; unexplained differences: {zzt_prefix_unexplained}; remaining prefixes: **{max(0, zzt_prefix_cases_required - zzt_prefix_cases_verified):,}**. This is supplemental D/DP coverage with no clean-suite or acceptance-closure credit. See [`serialization_fixture_manifest.json`](tools/compatibility/serialization_fixture_manifest.json).",
        f"- Pascal routine scope review: **{len(routine_rows) - routine_scope_pending}/{len(routine_rows)}** records have a scope decision; **{routine_scope_pending}** still require a shared mapping or explicit adapter exclusion. Current recorded subsets: **{video_adapter_exclusions}** VIDEO presentation adapters, **{input_adapter_exclusions}** platform input adapters, **{routine_audit.get('explicit_platform_startup_adapter_exclusions', 'not recorded')}** source-reviewed DOS process/configuration startup adapters, and **{input_update_mapped}** captured shared `InputUpdate` mapping. Startup adapter exclusions are S-only scope decisions, not behavior verification; E2-01-AC001 remains open.",
        "- Evidence totals remain separate: D counts compiled-Pascal sessions; DP counts configured direct comparisons; S counts source-derived model rows; P counts recorded production-only regressions; I counts only completed full integrated fixtures.",
        "",
        "## Evidence inventory",
        "",
        f"- Direct compiled-Pascal probe sessions in the last completed full suite: **{probes.get('sessions', 'not recorded')}** ({probes.get('standard_programs', 'not recorded')} standard programs; {probes.get('standalone_sessions', 'not recorded')} standalone sessions).",
        *([f"- Focused E2-03 typed-key player-save route ({e2_03_keyboard_save_tape.get('date', 'date not recorded')}): D {e2_03_keyboard_save_tape.get('direct_pascal_sessions_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('direct_pascal_sessions', 'not recorded')} compiled-Pascal sessions, including {e2_03_keyboard_save_tape.get('repeatability_sessions_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('repeatability_sessions', 'not recorded')} fresh-session repeatability and {e2_03_keyboard_save_tape.get('pinned_reverification_sessions_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('pinned_reverification_sessions', 'not recorded')} pinned-output sessions; DP {e2_03_keyboard_save_tape.get('canonical_differential_bytes_matched', 'not recorded')}/{e2_03_keyboard_save_tape.get('canonical_differential_bytes_total', 'not recorded')} exact save bytes in {e2_03_keyboard_save_tape.get('differential_replays_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('differential_replays', 'not recorded')} replays, plus {e2_03_keyboard_save_tape.get('state_routes_matched', 'not recorded')}/{e2_03_keyboard_save_tape.get('state_routes_total', 'not recorded')} prompt outcomes and {e2_03_keyboard_save_tape.get('state_fields_matched', 'not recorded')}/{e2_03_keyboard_save_tape.get('state_fields_total', 'not recorded')} selected state fields per replay in {e2_03_keyboard_save_tape.get('state_differential_replays_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('state_differential_replays', 'not recorded')} replays; P runtime {e2_03_keyboard_save_tape.get('runtime_suite_runs_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('runtime_suite_runs', 'not recorded')} and serializer {e2_03_keyboard_save_tape.get('serializer_suite_runs_passed', 'not recorded')}/{e2_03_keyboard_save_tape.get('serializer_suite_runs', 'not recorded')}. {e2_03_keyboard_save_tape.get('excluded_pre_alignment_attempts', 0)} earlier exploratory comparisons were excluded as non-equivalent harness setup; unexplained mismatches: {e2_03_keyboard_save_tape.get('unexplained_mismatches', 'not recorded')}. The trailing Pascal-only quit suffix and full state aftermath remain open. No acceptance status, integrated fixture, or clean-suite count changed. See [`2026-12-05-e2-03-keyboard-save-tape.md`](tools/compatibility/evidence/2026-12-05-e2-03-keyboard-save-tape.md)."] if e2_03_keyboard_save_tape else []),
        f"- Focused E2-02-AC006 verification ({oom_attempt.get('date', 'date not recorded')}): D {oom_attempt.get('direct_pascal_sessions_passed', 'not recorded')}/{oom_attempt.get('direct_pascal_sessions', 'not recorded')} fresh Pascal sessions; S source-order expectation recorded; P {oom_attempt.get('production_runtime_suite_runs_passed', 'not recorded')}/{oom_attempt.get('production_runtime_suite_runs', 'not recorded')} injected runtime-suite runs; DP {oom_attempt.get('direct_differential_comparisons', 'not recorded')} because Pascal halts before any post-failure return state. The shared engine terminal latch blocks further save, world-play, tick, and game-start operations; host-process exit remains the caller's responsibility. Unexplained production mismatches: {oom_attempt.get('production_unexplained_mismatches', 'not recorded')}. Local source `{oom_attempt.get('source_revision', 'not recorded')}` (tree `{oom_attempt.get('source_tree_sha', 'not recorded')}`); published mirror [`{next((x.get('published_commit') for x in runner.get('published_checkpoints', []) if isinstance(x, dict) and x.get('local_commit') == oom_attempt.get('source_revision')), 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{next((x.get('published_commit') for x in runner.get('published_checkpoints', []) if isinstance(x, dict) and x.get('local_commit') == oom_attempt.get('source_revision')), 'not recorded')}). Toolchain: Turbo Pascal {oom_attempt.get('toolchain', {}).get('turbo_pascal', 'not recorded')}; DOSBox-X {oom_attempt.get('toolchain', {}).get('dosbox_x', 'not recorded')}; Android NDK {oom_attempt.get('toolchain', {}).get('android_ndk_directory', 'not recorded')} / Clang {oom_attempt.get('toolchain', {}).get('clang', 'not recorded')}; Node {oom_attempt.get('toolchain', {}).get('node', 'not recorded')}. [Evidence]({oom_attempt.get('evidence', 'not recorded')}).",
        f"- Supplemental EditorAppendBoard evidence: **{editor_append_board_run.get('direct_pascal_sessions', 0)}** direct Pascal session; **{editor_append_board_run.get('direct_differential_comparisons', 0)}** D/DP comparisons, **{editor_append_board_run.get('direct_fields_matched', 'not recorded')}/{editor_append_board_run.get('direct_fields_total', 'not recorded')}** append-state fields, and **{editor_append_board_run.get('save_file_bytes_matched', 'not recorded')}/{editor_append_board_run.get('save_file_bytes_total', 'not recorded')}** complete .ZZT bytes match the pinned Pascal output (SHA-256 `{editor_append_board_run.get('save_file_sha256', 'not recorded')}`; zero differences); plus {editor_append_board_run.get('production_regression_cases', 0)} P-only assertions. The 28-field mutation comparator uses a BoardClose stub; the full save comparison invokes production BoardClose/WorldSave with no close/save stubs. Focused toolchain: TP {editor_append_board_run.get('toolchain', {}).get('turbo_pascal', 'not recorded')}, DOSBox-X {editor_append_board_run.get('toolchain', {}).get('dosbox_x', 'not recorded')}, Node {editor_append_board_run.get('toolchain', {}).get('node', 'not recorded')}, NDK {editor_append_board_run.get('toolchain', {}).get('android_ndk', 'not recorded')}. This focused evidence is separate from the last clean-suite totals and adds no acceptance closure.",
        f"- Supplemental EditorAppendBoard allocator-history probe: **{editor_append_history_run.get('history_runs_matched', 0)}/{editor_append_history_run.get('history_runs_total', 0)}** fresh direct-Pascal runs matched; the stale zero-length descriptor remained non-null, and the complete **{editor_append_history_run.get('serialized_board_bytes_matched_clean_control', 'not recorded')}/{editor_append_history_run.get('serialized_board_bytes_compared', 'not recorded')}** post-close board bytes matched the clean Pascal control. This is D-only, separate from production-differential and full-suite totals, with no acceptance closure; toolchain TP {editor_append_history_run.get('toolchain', {}).get('turbo_pascal', 'not recorded')}, DOSBox-X {editor_append_history_run.get('toolchain', {}).get('dosbox_x', 'not recorded')}, Node {editor_append_history_run.get('toolchain', {}).get('node', 'not recorded')}; local `{editor_append_history_run.get('tested_source_revision', 'not recorded')}` and published `{editor_append_history_run.get('published_source_revision', 'not recorded')}` use the same tree. See [`2026-12-03-e2-01-shared-editor-append-board.md`](tools/compatibility/evidence/2026-12-03-e2-01-shared-editor-append-board.md).",
        f"- Supplemental missing-board `BoardOpen` evidence: **{missing_board_open.get('board_open_returned_sessions', 'not recorded')}/{missing_board_open.get('configured_run_only_sessions', 'not recorded')}** direct Pascal runs returned under controlled heap fills; the separate Pascal/production control comparison matched **{missing_board_open_control.get('control_outcomes_matched', 'not recorded')}/{missing_board_open_control.get('control_outcomes_compared', 'not recorded')}** defined outcomes. Both are outside clean-suite totals; out-of-record heap bytes are excluded, with no acceptance closure.",
        f"- Supplemental missing-trailing-board title route: **{missing_trailing_title_route.get('state_fields_matched', 'not recorded')}/{missing_trailing_title_route.get('state_fields_compared', 'not recorded')}** state fields matched across {missing_trailing_title_route.get('checkpoints', 'not recorded')} title/play/return checkpoints; {missing_trailing_title_route.get('state_field_differences', 'not recorded')} differences. This route starts on complete board 0. The earlier focused capture used DOSBox-X file version {missing_trailing_title_route.get('toolchain', {}).get('dosbox_x_file_version', 'not recorded')}; the same route is included in the latest clean suite as one direct session and one comparison. It adds no E2-10 fixture or acceptance closure. See [`2026-11-28-e2-02-missing-trailing-title-route.md`](tools/compatibility/evidence/2026-11-28-e2-02-missing-trailing-title-route.md).",
        f"- Supplemental missing-current-board title route: **{missing_current_board_title_route.get('state_fields_matched', 'not recorded')}/{missing_current_board_title_route.get('state_fields_compared', 'not recorded')}** defined fields matched across {missing_current_board_title_route.get('checkpoints', 'not recorded')} P/C/T checkpoints; {missing_current_board_title_route.get('state_field_differences', 'not recorded')} differences. It selects absent CurrentBoard=1, opens the zero-length record, plays one paused cycle, and returns to title. The clean suite includes one direct session and one comparison. Pascal's stale board-name bytes and all out-of-record state are excluded as allocator-dependent. No E2-10 fixture or acceptance status is closed. See [`2026-11-28-e2-02-missing-current-board-title-route.md`](tools/compatibility/evidence/2026-11-28-e2-02-missing-current-board-title-route.md).",
        f"- Direct Pascal-to-production comparisons in the last completed full suite: **{differential.get('executions_passed', differential.get('passed', 'not recorded'))}/{differential.get('executions', differential.get('configured', len(compare_calls)))}** executions passed across **{differential.get('passed', 'not recorded')}/{differential.get('configured', len(compare_calls))}** configured comparator routes; failed executions: **{differential.get('execution_failures', differential.get('failed', 'not recorded'))}**; last complete result: **{differential.get('result', runner.get('pascal_suite_result', 'not recorded')).rstrip().rstrip('.')}**.",
        f"- Direct Player tick/cell-write differential for E2-08-AC004: **{player_draw.get('player_fields_matched', 'not recorded')}/{player_draw.get('player_fields_compared', 'not recorded')}** fields across {player_draw.get('player_routes', 'not recorded')} routes; phase residues **{player_draw.get('phase_residues_matched', 'not recorded')}/{player_draw.get('phase_residues_configured', 'not recorded')}**; result: {player_draw.get('result', 'not recorded')} ({player_draw.get('evidence_class', 'unclassified')}; included in the direct suite totals and not counted as an E2-10 fixture). See [`2026-11-28-e2-08-player-tick-draw.md`](tools/compatibility/evidence/2026-11-28-e2-08-player-tick-draw.md).",
        f"- E2-08-AC001 capture boundary: {sidebar_capture_scope.get('status', 'not recorded')}; exploratory x<80 trace {sidebar_capture_scope.get('parsed_event_count', 'not recorded')} writes ({sidebar_capture_scope.get('events_x_at_least_60', 'not recorded')} at x>=60), first widened-count divergence {sidebar_capture_scope.get('first_divergence', {}).get('pascal', 'not recorded')} versus {sidebar_capture_scope.get('first_divergence', {}).get('production', 'not recorded')} at {sidebar_capture_scope.get('first_divergence', {}).get('checkpoint', 'not recorded')}. Classified as sidebar presentation scope and explicitly excluded from clean-suite totals, acceptance pass counts, and unexplained mismatches. See [`2026-11-28-e2-08-platform-neutral-cell-capture.md`](tools/compatibility/evidence/2026-11-28-e2-08-platform-neutral-cell-capture.md).",
        f"- Direct `.HI` Pascal-to-shared-engine byte comparisons: **{high_score.get('passed', 'not recorded')}/{high_score.get('configured', 'not recorded')}** passed ({high_score.get('save_cases', 'not recorded')} save, {high_score.get('load_reset_cases', 'not recorded')} load/reset, {high_score.get('add_cases', 'not recorded')} insertion cases); source-model rows: **{high_score.get('source_derived_model_rows', 'not recorded')}**.",
        f"- Direct `.HI` incomplete-prefix sweep: **{high_score.get('truncation_sweep', {}).get('cases_matched', 'not recorded')}/{high_score.get('truncation_sweep', {}).get('cases_configured', 'not recorded')}** lengths ({high_score.get('truncation_sweep', {}).get('first_length', 'not recorded')}–{high_score.get('truncation_sweep', {}).get('last_length', 'not recorded')}); **{high_score.get('truncation_sweep', {}).get('bytes_matched', 'not recorded')}/{high_score.get('truncation_sweep', {}).get('bytes_total', 'not recorded')}** table bytes matched; matrix SHA-256 `{high_score.get('truncation_sweep', {}).get('pascal_matrix_sha256', high_score.get('truncation_sweep', {}).get('sha256', 'not recorded'))}`.",
        f"- Direct input-buffer differential for E2-07-AC001: **{input_buffer.get('matched_buffer_lengths', 'not recorded')}/{input_buffer.get('configured_buffer_lengths', 'not recorded')}** lengths; **{input_buffer.get('matched_transitions', 'not recorded')}/{input_buffer.get('configured_transitions', 'not recorded')}** transitions / {input_buffer.get('matrix_fields_compared', 'not recorded')} fields; differences: {input_buffer.get('matrix_field_differences', 'not recorded')}; wrapped ring result: {input_buffer.get('ring_wrap', {}).get('result', 'not recorded')}; `INPUTMAT.OUT` SHA-256 `{input_matrix_output.get('sha256', 'not recorded')}` ({input_buffer.get('evidence_class', 'unclassified')}; included in existing probe/comparison counts).",
        f"- Direct simultaneous-key ordering differential for E2-07-AC005: **{input_order.get('scenarios_matched', 'not recorded')}/{input_order.get('scenarios_configured', 'not recorded')}** scenarios; **{input_order.get('update_checkpoints_matched', 'not recorded')}/{input_order.get('update_checkpoints_configured', 'not recorded')}** update checkpoints; **{input_order.get('fields_matched', 'not recorded')}/{input_order.get('fields_compared', 'not recorded')}** fields; pre-fix first divergence `{input_order.get('pre_fix_first_divergence', {}).get('field', 'not recorded')}` was resolved ({input_order.get('result', 'not recorded')}; D/DP; no new acceptance IDs).",
        f"- Direct player-action differential for E2-07-AC002: **{player_action.get('direct_fields_matched', 'not recorded')}/{player_action.get('direct_fields_compared', 'not recorded')}** fields across {player_action.get('player_tick_cases', 'not recorded')} player-tick cases, {player_action.get('prompt_decision_cases', 'not recorded')} prompt cases, and {player_action.get('loop_paths', 'not recorded')} abort-loop paths; differences: {player_action.get('direct_field_differences', 'not recorded')}; F07 support: {player_action.get('f07_support', {}).get('matched_checkpoints', 'not recorded')}/{player_action.get('f07_support', {}).get('checkpoints', 'not recorded')} checkpoints and {player_action.get('f07_support', {}).get('matched_cycles', 'not recorded')}/{player_action.get('f07_support', {}).get('cycles', 'not recorded')} cycles ({player_action.get('evidence_class', 'unclassified')}; focused comparisons are included in direct suite totals, F07 remains counted only in E2-10).",
        f"- Direct Turbo Pascal seeded RNG primitive vector for E2-07-AC003: **{rng_vector.get('draws_matched', 'not recorded')}/{rng_vector.get('draws_configured', 'not recorded')}** draws and **{rng_vector.get('numeric_fields_matched', 'not recorded')}/{rng_vector.get('numeric_fields_compared', 'not recorded')}** numeric fields matched; call sites source-mapped **{len(rng_source_sites)}/{len(rng_sites)}**, directly verified **{len(rng_direct_sites)}/{len(rng_sites)}**, with integrated-only **I** support for **{len(rng_integrated_only_sites)}/{len(rng_sites)}** additional sites (credited only under E2-10); pending direct caller evidence **{len(rng_pending_sites)}** ({', '.join(item.get('id', '?') for item in rng_pending_sites) or 'none'}); `GenerateTransitionTable` directly matched {rng_vector.get('transition_table_caller_differential', {}).get('coordinate_entries_matched', 'not recorded')}/{rng_vector.get('transition_table_caller_differential', {}).get('coordinate_entries', 'not recorded')} coordinates plus {rng_vector.get('transition_table_caller_differential', {}).get('seed_words_matched', 'not recorded')}/2 seed words; vector output SHA-256 `{rng_vector.get('oracle_output_sha256', 'not recorded')}`; acceptance status: {acceptance_status_by_id.get('E2-07-AC003', 'unclassified')}.",
        f"- Direct Pascal `.BRD` `BoardClose` record: **{pascal_boardclose.get('record_bytes_matched', 'not recorded')}/{pascal_boardclose.get('record_size_bytes', 'not recorded')}** payload bytes matched through shared LibZoo import/export; external file: {pascal_boardclose.get('fixture_size_bytes', 'not recorded')} bytes; SHA-256 `{pascal_boardclose.get('sha256', 'not recorded')}`.",
        f"- Direct Pascal `.BRD` short-string boundaries: **{pascal_boardclose_strings.get('records_matched', 'not recorded')}/{pascal_boardclose_strings.get('records_configured', 'not recorded')}** complete records matched; {pascal_boardclose_strings.get('record_bytes_matched_per_case', 'not recorded')}/{pascal_boardclose_strings.get('record_bytes_total_per_case', 'not recorded')} bytes per record; raw lengths {', '.join(map(str, pascal_boardclose_strings.get('raw_name_lengths', []))) or 'not recorded'}; AC002 remains {pascal_boardclose_strings.get('acceptance_status', 'unclassified')}.",
        f"- Direct Pascal `.BRD` Boolean/reserved bytes: **{pascal_boardclose_booleans.get('records_matched', 'not recorded')}/{pascal_boardclose_booleans.get('records_configured', 'not recorded')}** complete records matched; raw values {', '.join(map(str, pascal_boardclose_booleans.get('raw_boolean_values', []))) or 'not recorded'} for both Boolean fields; {pascal_boardclose_booleans.get('reserved_byte_count', 'not recorded')} reserved bytes and {pascal_boardclose_booleans.get('record_bytes_matched_per_case', 'not recorded')}/{pascal_boardclose_booleans.get('record_bytes_total_per_case', 'not recorded')} record bytes per case; AC002 remains {pascal_boardclose_booleans.get('acceptance_status', 'unclassified')}.",
        f"- Direct Pascal `.BRD` shared-script aliases: **{pascal_boardclose_alias.get('record_bytes_matched_total', pascal_boardclose_alias.get('record_bytes_matched', 'not recorded'))}/{pascal_boardclose_alias.get('record_bytes_total', pascal_boardclose_alias.get('record_size_bytes', 'not recorded'))}** complete record bytes matched across {pascal_boardclose_alias.get('layouts_matched', 1)}/{pascal_boardclose_alias.get('layouts_configured', 1)} layouts; board {pascal_boardclose_alias.get('source_board_id', 'not recorded')}, stat {pascal_boardclose_alias.get('target_stat_id', 'not recorded')} -> stat {pascal_boardclose_alias.get('source_stat_id', 'not recorded')} (`DataLen={pascal_boardclose_alias.get('wire_alias_data_len', 'not recorded')}`), then stat {pascal_boardclose_alias.get('chain_target_stat_id', 'not recorded')} -> latest earlier shared stat {pascal_boardclose_alias.get('chain_last_prior_alias_stat_id', 'not recorded')} (`DataLen={pascal_boardclose_alias.get('chain_wire_alias_data_len', 'not recorded')}`); original BoardOpen and production parser resolve stats {', '.join(map(str, pascal_boardclose_alias.get('pascal_boardopen_resolved_stat_ids', []))) or 'not recorded'} to one {pascal_boardclose_alias.get('pascal_boardopen_data_len_bytes', 'not recorded')}-byte script allocation ({pascal_boardclose_alias.get('pascal_boardopen_pointer_equalities', 'not recorded')} Pascal and {pascal_boardclose_alias.get('production_parser_pointer_equalities', 'not recorded')} production pointer links); result {pascal_boardclose_alias.get('result', 'not recorded')} ([evidence](tools/compatibility/evidence/2026-11-27-e2-02-pascal-brd-datalen-alias-chain.md); D/DP; AC002 remains partial).",
        f"- Direct Pascal `.BRD` stat-count boundaries: **{pascal_boardclose_stat_counts.get('counts_matched', 'not recorded')}/{pascal_boardclose_stat_counts.get('counts_configured', 'not recorded')}** counts matched ({', '.join(map(str, pascal_boardclose_stat_counts.get('stat_counts', []))) or 'not recorded'}); {pascal_boardclose_stat_counts.get('record_bytes_matched', 'not recorded')}/{pascal_boardclose_stat_counts.get('record_bytes_total', 'not recorded')} full payload bytes matched, zero-script stats only; result {pascal_boardclose_stat_counts.get('result', 'not recorded')} (D/DP; AC002 remains partial).",
        f"- Direct Pascal BoardOpen RLE: **{pascal_board_rle.get('run_count_values_matched', 'not recorded')}/{pascal_board_rle.get('run_count_values_configured', 'not recorded')}** run-count bytes; {pascal_board_rle.get('snapshot_bytes_matched', 'not recorded')}/{pascal_board_rle.get('snapshot_bytes_total', 'not recorded')} complete decoder snapshot bytes match. Pascal BoardClose run lengths: {', '.join(map(str, pascal_board_rle.get('writer_run_lengths', []))) or 'not recorded'} for {pascal_board_rle.get('writer_cells', 'not recorded')} cells; {pascal_board_rle.get('brd_payload_bytes_matched', 'not recorded')} complete `.BRD` payload bytes and {pascal_board_rle.get('world_file_bytes_matched', 'not recorded')} complete `.ZZT` bytes match production; result {pascal_board_rle.get('result', 'not recorded')} ({pascal_board_rle.get('evidence_class', 'unclassified')}; [evidence](tools/compatibility/evidence/2026-11-27-e2-02-pascal-rle-boundaries.md); AC002 remains partial for its other matrix cases).",
        f"- Direct Pascal `.SAV`/`.ZZT` WorldSave board-count boundaries: **{pascal_world_board_counts.get('files_matched', 'not recorded')}/{pascal_world_board_counts.get('files_configured', 'not recorded')}** complete files matched for BoardCount {', '.join(map(str, pascal_world_board_counts.get('board_counts', []))) or 'not recorded'}; {pascal_world_board_counts.get('file_bytes_matched', 'not recorded')}/{pascal_world_board_counts.get('file_bytes_total', 'not recorded')} full-file bytes matched, including both IsSave values; result {pascal_world_board_counts.get('result', 'not recorded')} (D/DP; AC002 remains partial).",
        f"- Direct Pascal `.SAV` Boolean/reserved bytes: **{pascal_worldsave_booleans.get('files_matched', 'not recorded')}/{pascal_worldsave_booleans.get('files_configured', 'not recorded')}** complete files matched; raw values {', '.join(map(str, pascal_worldsave_booleans.get('raw_boolean_values', []))) or 'not recorded'} for all seven Keys fields and IsSave; {pascal_worldsave_booleans.get('reserved_byte_count', 'not recorded')} reserved bytes and {pascal_worldsave_booleans.get('file_bytes_matched_per_case', 'not recorded')}/{pascal_worldsave_booleans.get('file_bytes_total_per_case', 'not recorded')} file bytes per case; AC002 remains {pascal_worldsave_booleans.get('acceptance_status', 'unclassified')}.",
        f"- Direct Pascal `.ZZT` Boolean/reserved bytes: **{pascal_world_raw_booleans.get('files_matched', 'not recorded')}/{pascal_world_raw_booleans.get('files_configured', 'not recorded')}** complete files matched; raw values {', '.join(map(str, pascal_world_raw_booleans.get('raw_boolean_values', []))) or 'not recorded'} for all seven Keys fields and IsSave; {pascal_world_raw_booleans.get('reserved_byte_count', 'not recorded')} reserved bytes and {pascal_world_raw_booleans.get('file_bytes_matched_total', 'not recorded')}/{pascal_world_raw_booleans.get('file_bytes_total', 'not recorded')} full-file bytes matched; result {pascal_world_raw_booleans.get('result', 'not recorded')} (D/DP; AC002 remains partial).",
        f"- Direct Pascal `.SAV`/`.ZZT` WorldSave strings: **{pascal_world_cp437.get('fields_matched', 'not recorded')}/{pascal_world_cp437.get('fields_configured', 'not recorded')}** field instances across {pascal_world_cp437.get('files_matched', 'not recorded')}/{pascal_world_cp437.get('files_configured', 'not recorded')} files contain embedded NUL/CP437 bytes `{pascal_world_cp437.get('raw_bytes_hex', 'not recorded')}`; full file bytes **{pascal_world_cp437.get('file_bytes_matched', 'not recorded')}/{pascal_world_cp437.get('file_bytes_total', 'not recorded')}** matched; SHA-256: {pascal_world_cp437_hashes}; result {pascal_world_cp437.get('result', 'not recorded')} (D/DP; AC002 remains partial).",
        f"- Direct Pascal `.SAV` short-string stale tails: **{pascal_worldsave_stale_tails.get('fields_matched', 'not recorded')}/{pascal_worldsave_stale_tails.get('fields_configured', 'not recorded')}** fields and {pascal_worldsave_stale_tails.get('file_bytes_matched', 'not recorded')}/{pascal_worldsave_stale_tails.get('file_bytes_total', 'not recorded')} complete-file bytes matched; fields: {', '.join(pascal_worldsave_stale_tails.get('fields', [])) or 'not recorded'}; result {pascal_worldsave_stale_tails.get('result', 'not recorded')} (D/DP; AC002 remains partial).",
        f"- Direct Pascal `.ZZT` short-string stale tails: **{pascal_world_stale_tails.get('fields_matched', 'not recorded')}/{pascal_world_stale_tails.get('fields_configured', 'not recorded')}** fields and {pascal_world_stale_tails.get('file_bytes_matched', 'not recorded')}/{pascal_world_stale_tails.get('file_bytes_total', 'not recorded')} complete-file bytes matched; IsSave byte {pascal_world_stale_tails.get('is_save_byte', 'not recorded')}; result {pascal_world_stale_tails.get('result', 'not recorded')} (D/DP; AC002 remains partial).",
        f"- Direct Pascal `BoardClose`/`WorldSave` differential: **{pascal_boardclose_worldsave.get('bytes_matched', 'not recorded')}/{pascal_boardclose_worldsave.get('world_size_bytes', 'not recorded')}** full `.ZZT` bytes matched production serialization; SHA-256 `{pascal_boardclose_worldsave.get('sha256', 'not recorded')}`; unexplained mismatches: {pascal_boardclose_worldsave.get('byte_differences', 'not recorded')}.",
        f"- Source-produced legacy-format samples in [`serialization_fixture_manifest.json`](tools/compatibility/serialization_fixture_manifest.json): **{serialization_samples_matched}/{len(serialization_formats)}** have complete byte comparisons; this establishes one valid sample per listed format, not the outstanding serialized-field and malformed-boundary matrix.",
        f"- Checked-in source-produced valid format fixtures: **{len(checked_in_serialization_fixtures)}/{len(serialization_formats)}** have verified paths, sizes, and SHA-256 values; current exact production routes: **{checked_in_serialization_comparison_routes_passed}/{checked_in_serialization_comparison_routes}**; formats: {', '.join(checked_in_serialization_fixtures) or 'none'}; missing or mismatched: {len(checked_in_serialization_fixture_errors)}. Fixture samples do not close E2-02-AC001 by themselves.",
        *([
            f"  - `{item['format']}` `{item['path']}`: {item['fixture'].get('size_bytes', 'not recorded')} file bytes, SHA-256 `{item['fixture'].get('sha256', 'not recorded')}`; primary production route {item['comparison'].get('bytes_matched', 'not recorded')}/{item['comparison'].get('bytes_total', 'not recorded')} bytes {'pass' if item['comparison_is_complete'] else 'pending/fail'} ({item['fixture'].get('evidence_class', 'unclassified')});"
            + (f" separate game-save route {item['game_save_bytes']}/{item['fixture'].get('size_bytes', 'not recorded')} bytes {'pass' if item['comparison_is_complete'] and item['game_save_bytes'] == item['fixture'].get('size_bytes') else 'pending/fail'};" if item['game_save_bytes'] is not None else "")
            for item in checked_in_serialization_fixture_details
        ] if checked_in_serialization_fixture_details else ["  - No checked-in source-produced serialization samples are recorded in a manifest."]),
        f"- Checked-in tile-byte boundary fixtures: **{tile_boundary_files_passed}/{tile_boundary_files_total}** files passed path, size, SHA-256, and decoded 1,500-cell coverage checks; exact production routes **{tile_boundary_routes_passed}/{tile_boundary_routes_total}**; coverage: {'; '.join(tile_boundary_details) or 'none'}; manifest/file errors: {len(tile_boundary_fixture_errors)}. Supplemental E2-02 evidence only; it does not close an acceptance case.",
        *([f"  - Tile-boundary fixture verification issue: {error}" for error in tile_boundary_fixture_errors]),
        f"- Checked-in Board.Info boundary fixtures: **{board_info_files_passed}/{board_info_files_total}** files passed path, size, SHA-256, and decoded 86-byte field checks; exact production routes **{board_info_routes_passed}/{board_info_routes_total}**; neighbor IDs include 0, 1, MAX_BOARD-1, MAX_BOARD, and 255 with MAX_BOARD={board_info_groups[-1].get('max_board_source_value', 'not recorded') if board_info_groups else 'not recorded'}; errors: {len(board_info_fixture_errors)}. Supplemental E2-02 evidence only; no acceptance closure.",
        f"- Checked-in TWorldInfo header-boundary fixtures: **{world_header_files_passed}/{world_header_files_total}** files passed path, size, SHA-256, and decoded 275-byte field checks; exact production routes **{world_header_routes_passed}/{world_header_routes_total}**; six `.ZZT`/`.SAV` pairs cover signed values, valid CurrentBoard 0/1, raw Boolean bytes, short-string length/tail bytes, CP437/NUL payloads, and reserved bytes; errors: {len(world_header_fixture_errors)}. Supplemental E2-02 evidence only; no acceptance closure.",
        *([f"  - Board.Info fixture verification issue: {error}" for error in board_info_fixture_errors]),
        *([boundary_matrix_summary(item) for item in serialization_boundary_matrices] if serialization_boundary_matrices else []),
        f"- Source-derived expectation cases: **{evidence.get('source_derived_expectations', 'not enumerated')}**; these are separate from compiled-Pascal probes.",
        f"- Production-only regression cases: **{evidence.get('production_only_regressions', 'not enumerated')}**; these remain separate from direct Pascal probes and differentials.",
        f"- Integrated replay fixtures: **{len(completed_integrated_fixtures)}/{required_fixture_count}** complete from [`integrated_replay_fixture_manifest.json`](tools/compatibility/integrated_replay_fixture_manifest.json). Prototype comparisons: {integrated.get('prototype_field_comparisons', 'not recorded')} fields across {integrated.get('prototype_checkpoint_count', 'not recorded')} checkpoints; per-cycle checkpoints: {'present' if integrated.get('per_cycle_checkpoints') else 'not implemented'}.",
        f"- Integrated generated save: **{integrated_save.get('deterministic_bytes_matched', 'not recorded')}/{integrated_save.get('deterministic_bytes_total', 'not recorded')}** deterministic byte positions match; {integrated_save.get('classified_nondeterministic_positions', 'not recorded')} positions are classified as uninitialized Pascal padding or process-specific pointers; differing classified values: {integrated_save.get('classified_byte_differences', 'not recorded')}; production result: {integrated_save.get('production_result', 'not recorded')}.",
        f"- Integrated save reload: compiled Pascal WorldLoad={integrated_roundtrip.get('pascal_world_load_result', 'not recorded')}; production zoo_world_load={integrated_roundtrip.get('production_world_load_result', 'not recorded')}; round-trip save preserved {integrated_roundtrip.get('preserved_bytes_matched', 'not recorded')}/{integrated_roundtrip.get('preserved_bytes_total', 'not recorded')} bytes; {integrated_roundtrip.get('classified_process_pointer_positions', 'not recorded')} process-pointer positions classified.",
        f"- Serializer suite: {misc.get('serializer', 'not recorded').rstrip().rstrip('.')}.",
        f"- Runtime compatibility suite: {misc.get('runtime', 'not recorded').rstrip().rstrip('.')}.",
        f"- Android CP437/key bridge: {misc.get('android_compat', 'not recorded').rstrip().rstrip('.')}.",
        f"- Android build: {android_build_summary}",
        f"- Windows build/CTest: {windows_build_summary}",
        "",
        "## Frozen source inventory",
        "",
        "| Inventory | Cases | Classified with D/S/P/DP/I | Explicitly excluded | Unclassified |",
        "|---|---:|---:|---:|---:|",
    ]
    for label, key in [
        ("Pascal routines", "routines"),
        ("Element callback routines", "element_callback_routines"),
        ("Pascal branch sites", "pascal_branch_sites"),
        ("OOP words and aliases", "oop_words_aliases_and_parser_tokens"),
        ("OOP parser error paths", "oop_parser_error_paths"),
        ("Serialized fields", "serialized_fields"),
        ("RNG call sites", "rng_call_sites"),
        ("Editor routines requiring scope/mutation mapping", "editor_routines_requiring_scope_or_mutation_mapping"),
        ("Input paths requiring core/adapter mapping", "input_paths_requiring_core_or_adapter_mapping"),
    ]:
        items = source[key]
        excluded = sum(1 for item in items if item.get("scope_status", "").startswith("excluded_"))
        classified = sum(
            1 for item in items
            if item.get("evidence_class") and not item.get("scope_status", "").startswith("excluded_")
        )
        unclassified_rows = len(items) - classified - excluded
        lines.append(f"| {label} | {len(items)} | {classified} | {excluded} | {unclassified_rows} |")
    lines.extend([
        "",
        f"Total unclassified source inventory entries: **{unclassified}**; explicitly excluded: **{explicitly_excluded}**. Source locations, routine-to-production candidates, callback branches, parser words, serialized fields, RNG sites, editor procedures, and input routines are kept as explicit acceptance records; an empty test mapping is not treated as coverage.",
        f"- E2-05 finite OOP token/error inventory: {len(oop_token_rows)} token rows include {oop_named_elements} normalized element names, {oop_empty_elements} explicit empty-name element exclusions, {oop_colors} colors, and {len(oop_selectors)} special #BIND selectors. All {len(oop_parser_errors)} OopError call sites are enumerated; {oop_error_dp_pending} still lack both direct Pascal and direct production-comparison evidence. #BIND SELF is {oop_self_selector.get('evidence_class', 'unclassified')}; {oop_self_dp_summary}. This correction adds no acceptance case or blocker. See [inventory evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-dynamic-token-inventory.md).",
        f"- E2-05 OOP subinventory evidence (overlapping D/S/P/DP/I classes): {oop_token_direct_dp}/{len(oop_token_rows)} token rows have both D and DP; {oop_token_source_mapped}/{len(oop_token_rows)} have S source mapping; {oop_token_production_only}/{len(oop_token_rows)} have P production-only regression evidence; {oop_alias_direct_dp}/{len(oop_alias_groups)} alias groups have both D and DP; {len(oop_parser_errors) - oop_error_dp_pending}/{len(oop_parser_errors)} parser error paths have both D and DP. These source-inventory rows are subinventory counts, not top-level checklist acceptance closures.",
        f"- E2-05 OOP executable Pascal branch inventory: **{oop_branch_direct_dp}/{oop_branch_executable}** source branch rows have direct-Pascal plus production-comparison evidence; {oop_branch_without_direct_dp} executable rows still lack D+DP mapping; {oop_branch_excluded} comment/string rows are excluded. A mapped row records exercised route evidence, not exhaustive truth-table coverage for every compound predicate.",
        f"- Pascal branch lexical audit: **{branch_audit.get('executable_branch_lines', inv.get('summary', {}).get('branch_sites_executable', 'not audited'))}** executable branch lines; **{branch_audit.get('non_executable_records_excluded', inv.get('summary', {}).get('branch_sites_non_executable_excluded', 'not audited'))}** frozen non-code branch records excluded (comments: {inv.get('summary', {}).get('branch_comment_text_exclusions', 'not categorized')}; string literals: {inv.get('summary', {}).get('branch_string_text_exclusions', 'not categorized')}); unclassified: **{branch_audit.get('unclassified_non_executable_records', 'not recorded')}**; excluded without a comment/string token: **{branch_audit.get('unverified_exclusions', 'not recorded')}**; missing executable records: **{branch_audit.get('missing_executable_records', 'not recorded')}**; duplicate locations: **{branch_audit.get('duplicate_locations', 'not recorded')}**. This is source inventory accounting, not gameplay coverage.",
        "",
        "## Per-cycle integrated replay",
        "",
        f"- Required fixtures: {required_fixture_count} (fixed by `{integrated_fixture_manifest.get('schema_revision', 'unversioned')}`).",
        f"- Completed fixtures: {len(completed_integrated_fixtures)}/{required_fixture_count}; completed IDs: {', '.join(item['id'] for item in completed_integrated_fixtures) or 'none'}; pending IDs: {', '.join(item['id'] for item in pending_integrated_fixtures) or 'none'}.",
        f"- Logical-cycle snapshots in the latest verification record: {logical_cycle_matches}/{len(logical_cycle_results)} matched across {logical_cycle_fields} state-field comparisons.",
        f"- Prototype: {integrated.get('prototype_name', 'not recorded')} with {integrated.get('prototype_field_comparisons', 'not recorded')} total field comparisons across {integrated.get('prototype_checkpoint_count', 'not recorded')} checkpoints; per-checkpoint counts: {integrated.get('prototype_fields_compared', 'not recorded')}; this is not counted as a complete E2-10 fixture.",
        f"- Logical sound-queue events in the prototype: {integrated.get('sound_events_compared', 'not recorded')} events / {integrated.get('sound_event_fields_compared', 'not recorded')} event fields; checkpoint sound state: {'compared' if integrated.get('sound_checkpoint_state_compared') else 'outstanding'}; overflow: {integrated.get('sound_event_overflow', 'not recorded')}.",
        f"- Ordered playfield cell writes in the prototype: {integrated.get('cell_writes_compared', 'not recorded')} events / {integrated.get('cell_write_fields_compared', 'not recorded')} event fields; capture: {'matched' if integrated.get('logical_cell_write_capture') and not integrated.get('cell_event_overflow') else 'outstanding or overflowed'}; generated oracle sidecar SHA-256: {integrated.get('cell_oracle_output_sha256', 'not recorded')}.",
        f"- Generated `.SAV` comparison: {integrated_save.get('deterministic_bytes_matched', 'not recorded')}/{integrated_save.get('deterministic_bytes_total', 'not recorded')} stable bytes matched; {integrated_save.get('classified_nondeterministic_positions', 'not recorded')} classified positions ({integrated_save.get('classified_byte_differences', 'not recorded')} differing values); raw file size/hash: {integrated_save.get('size_bytes', 'not recorded')} bytes / `{integrated_save.get('sha256', 'not recorded')}`. Pascal save error result: {'captured' if integrated_save.get('pascal_error_outcome_compared') else 'no return value; failure-path outcome remains outstanding'}.",
        f"- Same-file reload/round-trip: Pascal WorldLoad={integrated_roundtrip.get('pascal_world_load_result', 'not recorded')}, production zoo_world_load={integrated_roundtrip.get('production_world_load_result', 'not recorded')}; {integrated_roundtrip.get('preserved_bytes_matched', 'not recorded')}/{integrated_roundtrip.get('preserved_bytes_total', 'not recorded')} loaded-file bytes preserved exactly; {integrated_roundtrip.get('classified_process_pointer_positions', 'not recorded')} process pointer bytes classified; input and second-save hashes: `{integrated_roundtrip.get('input_sha256', 'not recorded')}` / `{integrated_roundtrip.get('roundtrip_sha256', 'not recorded')}`.",
        f"- Per-cycle checkpoint comparisons: {'implemented' if integrated.get('per_cycle_checkpoints') else 'outstanding'}.",
        f"- State-transition checkpoints: {'implemented' if integrated.get('state_transition_checkpoints') else 'outstanding'}.",
        f"- First-divergence reporting: {'implemented' if integrated.get('first_divergence_reporting') else 'outstanding'}.",
        f"- First-divergence diagnostic negative control: {integrated_diagnostic.get('result', 'not recorded')}; {integrated_diagnostic.get('report', 'no controlled mismatch report recorded').rstrip().rstrip('.')}. This instrumentation check receives no replay-fixture or compatibility-case completion credit.",
        *(fixture_summary_lines if integrated_fixtures else ["- No frozen integrated fixture inventory is recorded."]),
        *([
            f"- {item.get('fixture', 'unnamed replay')}: {item.get('checkpoints', 'not recorded')} checkpoints; {item.get('field_comparisons', 'not recorded')} state-field comparisons total; {item.get('result', 'unclassified')} ({item.get('evidence_class', 'unclassified')} evidence){failed_load_state_suffix(item)}."
            for item in integrated.get("per_cycle_results", [])
        ] if integrated.get("per_cycle_results") else ["- Current per-cycle results: none recorded."]),
        *([
            f"  - {checkpoint.get('checkpoint', 'unnamed checkpoint')}: {checkpoint.get('fields_compared', 'not recorded')} fields; {checkpoint.get('result', 'unclassified')}."
            for item in integrated.get("per_cycle_results", [])
            for checkpoint in item.get("checkpoint_results", [])
        ] or ["- Per-checkpoint results: not recorded."]),
        "",
        "## Mismatches, limitations, and remaining work",
        "",
        f"- Known unexplained mismatches in the latest recorded run: **{len(known_mismatches)}**. This count does not imply complete coverage; unexplained mismatch triage is still a release gate.",
    ])
    for item in known_mismatches:
        lines.append(f"  - {item}")
    lines.extend(["", "### Mandatory remaining work", ""])
    for item in remaining:
        lines.append(f"- {item}")
    if not remaining:
        lines.append("- See open E2-01 through E2-11 acceptance cases above; the checklist remains authoritative.")
    lines.extend(["", "### Non-blocking limitations and optional investigations", ""])
    for item in limitations:
        lines.append(f"- {item}")
    if not limitations:
        lines.append("- No additional limitations were enumerated in the latest run record. Environment-dependent behavior remains governed by the checklist nondeterminism table.")
    lines.extend([
        "",
        "## Known discrepancies and unresolved questions",
        "",
    ])
    for item in discrepancies:
        lines.append(f"- {item}")
    if not discrepancies:
        lines.append("- See the known-quirks table in `ENGINE_2.0_CHECKLIST.md`; no separate discrepancy ledger is recorded.")
    lines.extend([
        "",
        "## Latest verification record",
        "",
        f"- Last completed full Pascal-runner record: exit code {runner.get('latest_attempt', {}).get('full_pascal_runner_exit_code', 'not recorded')}; {runner.get('latest_attempt', {}).get('status', 'not recorded').rstrip().rstrip('.')}"
        + (f". {runner['latest_attempt']['failure']}" if runner.get('latest_attempt', {}).get('failure') else "."),
        f"- Latest integrated Pascal differential `{latest_integrated.get('fixture_id', 'not recorded')}`: exit {runner.get('latest_attempt', {}).get('integrated_differential_exit_code', 'not recorded')}; {latest_integrated.get('state_fields_compared', 'not recorded')} snapshot fields, {latest_integrated.get('sound_events', 'not recorded')} logical sound events, {latest_integrated.get('cell_writes', 'not recorded')} ordered playfield cell writes, {latest_integrated.get('generated_save_stable_bytes_matched', 'not recorded')}/{latest_integrated.get('generated_save_stable_bytes_total', 'not recorded')} generated-save stable bytes, and {latest_integrated.get('roundtrip_stable_bytes_matched', 'not recorded')}/{latest_integrated.get('roundtrip_stable_bytes_total', 'not recorded')} loaded-file round-trip stable bytes matched.",
        f"- Toolchain: {runner.get('toolchain', {}).get('pascal', 'not recorded')}; {runner.get('toolchain', {}).get('dosbox_x', 'DOSBox-X version not recorded')}.",
        f"- Platform build toolchains: Windows: {runner.get('toolchain', {}).get('windows_build', 'not recorded').rstrip().rstrip('.')}; Android: {runner.get('toolchain', {}).get('android_gradle', 'not recorded').rstrip().rstrip('.')}.",
        f"- Source revision: LibZoo baseline `{inv['baseline']['libzoo_commit']}`; local LibZoo overlay `{runner.get('libzoo_local_commit', 'not recorded')}`; Pascal source hashes in the manifest; tested local root revision: `{runner.get('root_revision', 'not yet recorded')}`; published GitHub mirror: {published_revision_display}.",
        f"- Last completed full Pascal suite exit code: {runner.get('pascal_exit_code', 'not recorded')}; command recorded: `{runner.get('command', 'not recorded')}`.",
        f"- Recorded clean-stage runner checkpoint ({runner.get('latest_full_runner_attempt', {}).get('date', 'date not recorded')}): {runner.get('latest_full_runner_attempt', {}).get('status', 'not recorded')}; {runner.get('latest_full_runner_attempt', {}).get('observed_failure') or 'no failure reported'}. Its historical clean-run record is retained separately from the later regression rerun.",
        f"- Run record: [`latest_verification.json`](tools/compatibility/latest_verification.json).",
    ])
    most_recent_pascal_attempt = runner.get("most_recent_pascal_runner_attempt", {})
    if most_recent_pascal_attempt:
        if most_recent_pascal_attempt.get("runner_exit_code") == 0:
            run_summary = most_recent_pascal_attempt.get("run_summary", {})
            lines.append(
                f"- Most recent full Pascal-runner attempt ({most_recent_pascal_attempt.get('date', 'date not recorded')}): passed; "
                f"{run_summary.get('direct_pascal_sessions', 'not recorded')} direct Pascal sessions, "
                f"{run_summary.get('configured_differentials_passed', 'not recorded')}/{run_summary.get('configured_differentials_total', 'not recorded')} configured comparisons, "
                f"{run_summary.get('integrated_fixtures_completed', 'not recorded')}/10 integrated fixtures, "
                f"{run_summary.get('integrated_checkpoints', 'not recorded')} checkpoints / {run_summary.get('integrated_state_fields', 'not recorded')} state fields / "
                f"{run_summary.get('integrated_logical_cycles', 'not recorded')} logical cycles, runtime exit {run_summary.get('runtime_compatibility_exit_code', 'not recorded')}, "
                f"and {run_summary.get('unexplained_comparable_mismatches', 'not recorded')} unexplained comparable mismatches. "
                f"It reused existing staging; it earns no E2-11 clean-suite credit. Source `{most_recent_pascal_attempt.get('source_revision', 'not recorded')}`."
            )
        else:
            latest_runner_failure = str(most_recent_pascal_attempt.get("observed_failure", "failure details not recorded")).rstrip().rstrip(".")
            lines.append(
                f"- Most recent full Pascal-runner attempt ({most_recent_pascal_attempt.get('date', 'date not recorded')}): exit {most_recent_pascal_attempt.get('runner_exit_code', 'not recorded')}; {latest_runner_failure}. The corrected focused follow-ups passed, but the runner has not completed again; no full-runner or E2-11 clean-suite credit is claimed. Source `{most_recent_pascal_attempt.get('source_revision', 'not recorded')}`."
            )
        scroll_followup = most_recent_pascal_attempt.get("corrected_focused_followups", {})
        if scroll_followup.get("scroll_touch_only_exit_code") is not None:
            lines.append(
                f"- SCROLLTH pin correction follow-up: `-ScrollTouchOnly` exited {scroll_followup.get('scroll_touch_only_exit_code')}; direct Pascal probe completed; "
                f"{scroll_followup.get('scroll_touch_direct_differential_cases_matched', 'not recorded')}/{scroll_followup.get('scroll_touch_direct_differential_cases_total', 'not recorded')} cases, "
                f"{scroll_followup.get('scroll_touch_sound_queue_fields_matched', 'not recorded')}/{scroll_followup.get('scroll_touch_sound_queue_fields_total', 'not recorded')} sound-queue fields, "
                f"{scroll_followup.get('scroll_touch_ordered_cell_events_matched', 'not recorded')}/{scroll_followup.get('scroll_touch_ordered_cell_events_total', 'not recorded')} ordered cell events, and "
                f"{scroll_followup.get('scroll_touch_final_screen_bytes_matched', 'not recorded')}/{scroll_followup.get('scroll_touch_final_screen_bytes_total', 'not recorded')} final screen bytes matched. "
                f"The raw DOS capture was {most_recent_pascal_attempt.get('scrollth_capture', {}).get('raw_bytes', 'not recorded')} bytes; CRLF-to-LF normalization matched the pinned oracle."
            )
        ruffian_followup = most_recent_pascal_attempt.get("corrected_focused_followups", {})
        if ruffian_followup.get("ruffian_tick_only_exit_code") is not None:
            lines.append(
                f"- RUFFIAN tick follow-up: `-RuffianTickOnly` exited {ruffian_followup.get('ruffian_tick_only_exit_code')}; "
                f"{ruffian_followup.get('ruffian_tick_cases_matched', 'not recorded')}/{ruffian_followup.get('ruffian_tick_cases_total', 'not recorded')} cases and "
                f"{ruffian_followup.get('ruffian_tick_fields_matched', 'not recorded')}/{ruffian_followup.get('ruffian_tick_fields_total', 'not recorded')} fields matched."
            )
    regression_attempt = runner.get("latest_regression_runner_attempt", {})
    if regression_attempt:
        published_regression = regression_attempt.get("published_revision")
        publication_note = (
            f"published checkpoint [`{published_regression}`](https://github.com/kerryhigh/zzt-port/commit/{published_regression})"
            if published_regression else
            f"publication pending: {regression_attempt.get('publication_status', 'not recorded')}"
        )
        lines.append(
            f"- Latest compatibility regression rerun ({regression_attempt.get('date', 'date not recorded')}): {regression_attempt.get('direct_pascal_sessions_passed', 'not recorded')} direct Pascal sessions, {regression_attempt.get('configured_differentials_passed', 'not recorded')}/{regression_attempt.get('configured_differentials_passed', 0) + regression_attempt.get('configured_differentials_failed', 0)} comparisons, runtime exit {regression_attempt.get('runtime_compatibility_exit_code', 'not recorded')}, and {regression_attempt.get('integrated_fixtures_completed', 'not recorded')}/10 existing integrated fixtures. This reused existing staging directories and does not satisfy the E2-11 fresh-staging final gate. Source `{regression_attempt.get('source_revision', 'not recorded')}` (tree `{regression_attempt.get('source_tree_sha', 'not recorded')}`); {publication_note}."
        )
    full_attempt = runner.get("latest_full_runner_attempt", {})
    output_diagnostic = full_attempt.get("post_fix_output_manifest_diagnostic", {})
    if output_diagnostic:
        lines.append(
            f"- Post-fix expected-output manifest diagnostic: {output_diagnostic.get('entries_compared', 'not recorded') - output_diagnostic.get('missing', 0) - output_diagnostic.get('mismatched', 0)}/{output_diagnostic.get('entries_compared', 'not recorded')} entries matched. This used existing staged output (including one separately validated isolated BOARDENT capture); it did not rerun the oracle or full suite and earns no clean-suite credit. A fresh full-runner pass is required."
        )
    editor_board_info = runner.get("e2_09_editor_board_info", {})
    if editor_board_info:
        lines.extend([
            "",
            "### Supplemental E2-09 board-info numeric/toggle differential",
            "",
            f"- Direct compiled-Pascal/production comparison: {editor_board_info.get('cases_matched', 'not recorded')}/{editor_board_info.get('cases_total', 'not recorded')} selected board-info routes and {editor_board_info.get('fields_matched', 'not recorded')}/{editor_board_info.get('fields_total', 'not recorded')} max-shots/dark/dirty/re-enter fields; title/input checks {editor_board_info.get('title_and_input_tape_assertions_passed', 'not recorded')}/{editor_board_info.get('title_and_input_tape_assertions_total', 'not recorded')}. Result: {editor_board_info.get('pascal_result', 'not recorded')}; focused runtime exit {editor_board_info.get('production_runtime_suite_exit_code', 'not recorded')}. E2-09-AC002 remains partial; no acceptance-case, integrated-fixture, or blocker-closure credit.",
            f"- Evidence: [`{editor_board_info.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-12-03-e2-09-editor-board-info.md).",
        ])
        neighbor_routes = editor_board_info.get("neighbor_routes", {})
        if neighbor_routes:
            lines.extend([
                "",
                "### Supplemental E2-09 board-neighbor selector differential",
                "",
                f"- Direct compiled-Pascal sessions: {neighbor_routes.get('direct_pascal_sessions_passed', 'not recorded')}/{neighbor_routes.get('direct_pascal_sessions', 'not recorded')}; direct differential comparisons: {neighbor_routes.get('differential_comparisons_passed', 'not recorded')}/{neighbor_routes.get('direct_differential_comparisons', 'not recorded')}; production state fields: {neighbor_routes.get('production_fields_matched', 'not recorded')}/{neighbor_routes.get('production_fields_total', 'not recorded')} (four neighbors plus dirty flag). The pinned oracle record also verifies the controlled board count, current board, selector steps, and expected titles. Runtime compatibility suite exit: {neighbor_routes.get('runtime_suite_exit_code', 'not recorded')}.",
                f"- Result: `{neighbor_routes.get('oracle_result', 'not recorded')}`. Evidence class D/DP/S plus a production-only runtime regression run; no acceptance-case, integrated-fixture, clean-suite, or blocker-closure credit. E2-09-AC002 remains partial.",
                f"- Evidence: [`{neighbor_routes.get('evidence', 'evidence path not recorded')}`]({neighbor_routes.get('evidence', 'tools/compatibility/evidence/2026-12-04-e2-09-editor-board-neighbor-routes.md')}).",
            ])
        title_route = editor_board_info.get("title_route", {})
        if title_route:
            lines.extend([
                "",
                "### Supplemental E2-09 board-title short-string differential",
                "",
                f"- Direct compiled-Pascal output repeated identically in {title_route.get('direct_pascal_sessions_passed', 'not recorded')}/{title_route.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; {title_route.get('differential_comparisons_passed', 'not recorded')}/{title_route.get('direct_differential_comparisons', 'not recorded')} production comparison matched {title_route.get('fields_matched', 'not recorded')}/{title_route.get('fields_total', 'not recorded')} short-string and preserved board/dirty fields. The Pascal short-string length and all 50 payload bytes are compared, including the stale tail. Runtime suite exit: {title_route.get('runtime_suite_exit_code', 'not recorded')}; full Pascal runner exit: {title_route.get('full_runner_exit_code', 'not recorded')}.",
                f"- Result: `{title_route.get('pascal_result', 'not recorded')}`. The direct capture pins 62 values; 60 are compared with production, and two assert the input step and dialog title. The test-only redraw interception and all input/output hooks are listed in the evidence. E2-09-AC002 remains partial; no acceptance, new integrated-fixture, or blocker closure credit.",
                f"- Evidence: [`{title_route.get('evidence', 'evidence path not recorded')}`]({title_route.get('evidence', 'tools/compatibility/evidence/2026-12-04-e2-09-editor-board-title-mutation.md')}).",
            ])
        cancellation_route = editor_board_info.get("cancellation_route", {})
        if cancellation_route:
            lines.extend([
                "",
                "### Supplemental E2-09 numeric-prompt cancellation differential",
                "",
                f"- Direct compiled-Pascal output repeated identically in {cancellation_route.get('direct_pascal_sessions_passed', 'not recorded')}/{cancellation_route.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; {cancellation_route.get('differential_comparisons_passed', 'not recorded')}/{cancellation_route.get('direct_differential_comparisons', 'not recorded')} comparisons matched both cancel routes and {cancellation_route.get('fields_matched', 'not recorded')}/{cancellation_route.get('fields_total', 'not recorded')} state fields. Standalone runtime suite runs passed: {cancellation_route.get('runtime_suite_runs_passed', 'not recorded')}/{cancellation_route.get('runtime_suite_runs', 'not recorded')}; full regression runner exit: {cancellation_route.get('full_runner_exit_code', 'not recorded')}.",
                f"- Result: row 2 leaves MaxShots at 37 and sets dirty; row 9 leaves TimeLimitSec at 321 and preserves the false dirty flag. Raw DOS capture: {cancellation_route.get('oracle_output', {}).get('raw_dos_bytes', 'not recorded')} bytes, SHA-256 `{cancellation_route.get('oracle_output', {}).get('raw_dos_sha256', 'not recorded')}`. Staging-only input and animation-delay interventions are documented in the evidence. E2-09-AC002 remains partial; no acceptance, new integrated-fixture, clean-suite, or blocker closure credit.",
                f"- Evidence: [`{cancellation_route.get('evidence', 'evidence path not recorded')}`]({cancellation_route.get('evidence', 'tools/compatibility/evidence/2026-12-04-e2-09-editor-board-info-numeric-cancel.md')}).",
            ])
        limits_route = editor_board_info.get("limits_route", {})
        if limits_route:
            lines.extend([
                "",
                "### Supplemental E2-09 board-info legal numeric limits",
                "",
                f"- Direct compiled-Pascal output repeated identically in {limits_route.get('direct_pascal_sessions_passed', 'not recorded')}/{limits_route.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; {limits_route.get('differential_comparisons_passed', 'not recorded')}/{limits_route.get('direct_differential_comparisons', 'not recorded')} production comparisons matched {limits_route.get('cases_matched', 'not recorded')}/{limits_route.get('cases_total', 'not recorded')} routes and {limits_route.get('fields_matched', 'not recorded')}/{limits_route.get('fields_total', 'not recorded')} state fields.",
                f"- Verified legal endpoints: `MaxShots={limits_route.get('max_shots_max', 'not recorded')}`, `TimeLimitSec={limits_route.get('time_limit_min', 'not recorded')}/{limits_route.get('time_limit_max', 'not recorded')}`. Input-step/title assertions: {limits_route.get('direct_only_assertions_passed', 'not recorded')}/{limits_route.get('direct_only_assertions_total', 'not recorded')}; focused runtime exit {limits_route.get('runtime_suite_exit_code', 'not recorded')}; full regression exit {limits_route.get('full_runner_exit_code', 'not recorded')}. Other malformed numeric strings and broader editor integration remain open. E2-09-AC002 remains partial; no acceptance, new integrated-fixture, clean-suite, or blocker closure credit.",
                f"- Raw DOS capture: {limits_route.get('oracle_output_size_bytes', 'not recorded')} bytes, SHA-256 `{limits_route.get('oracle_output_sha256', 'not recorded')}`. Evidence: [`{limits_route.get('evidence', 'evidence path not recorded')}`]({limits_route.get('evidence', 'tools/compatibility/evidence/2026-12-04-e2-09-editor-board-info-numeric-limits.md')}).",
            ])
        overflow_route = editor_board_info.get("overflow_route", {})
        if overflow_route:
            overflow_route_results = []
            for route in overflow_route.get("routes", []):
                route_result = f"`{route.get('field', 'field')}={route.get('input', 'input')}` -> `{route.get('result', 'result')}`"
                if route.get("preserved_fields"):
                    preserved = ", ".join(f"`{field}={value}`" for field, value in route["preserved_fields"].items())
                    route_result += f" (preserves {preserved})"
                overflow_route_results.append(route_result)
            prompt_boundary = overflow_route.get("normal_prompt_boundary", {})
            prompt_boundary_text = (
                f"Source-derived normal input is width {prompt_boundary.get('width', 'not recorded')} and accepts `{prompt_boundary.get('accepted_characters', 'not recorded')}` only ({prompt_boundary.get('source_location', 'source location not recorded')}); "
                f"negative strings in the width-wrap matrix are injected at the prompt boundary, not ordinary keyboard input."
                if prompt_boundary else "Normal keyboard reachability was not recorded."
            )
            lines.extend([
                "",
                "### Supplemental E2-09 board-info integer-width wrap",
                "",
                f"- Direct compiled-Pascal output repeated identically in {overflow_route.get('direct_pascal_sessions_passed', 'not recorded')}/{overflow_route.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; {overflow_route.get('differential_comparisons_passed', 'not recorded')}/{overflow_route.get('direct_differential_comparisons', 'not recorded')} production comparison matched {overflow_route.get('cases_matched', 'not recorded')}/{overflow_route.get('cases_total', 'not recorded')} routes and {overflow_route.get('fields_matched', 'not recorded')}/{overflow_route.get('fields_total', 'not recorded')} state fields. Prompt/title assertions: {overflow_route.get('direct_only_assertions_passed', 'not recorded')}/{overflow_route.get('direct_only_assertions_total', 'not recorded')}; focused runtime exit {overflow_route.get('runtime_suite_exit_code', 'not recorded')}.",
                f"- Observed compiled-Pascal routes: {'; '.join(overflow_route_results) if overflow_route_results else 'no route details recorded'}. {prompt_boundary_text}",
                f"- Production-only runtime assertion (not a Pascal differential): {overflow_route.get('production_only_observations', 'not recorded')}",
                f"- The full reused-stage runner passed with {overflow_route.get('full_runner_direct_pascal_sessions', 'not recorded')} direct Pascal sessions, {overflow_route.get('full_runner_configured_differentials_passed', 'not recorded')}/{overflow_route.get('full_runner_configured_differentials_passed', 0) + overflow_route.get('full_runner_configured_differentials_failed', 0)} configured comparisons, {overflow_route.get('integrated_fixtures_completed', 'not recorded')}/10 existing fixtures ({overflow_route.get('integrated_checkpoint_total', 'not recorded')} checkpoints / {overflow_route.get('integrated_state_field_total', 'not recorded')} fields / {overflow_route.get('integrated_logical_cycle_total', 'not recorded')} cycles), and {overflow_route.get('unexplained_mismatches', 'not recorded')} unexplained comparable mismatches. Malformed `Val` strings and broader editor integration remain open; AC002 stays partial, with no acceptance, integrated-fixture, clean-suite, or blocker closure credit.",
                f"- Pinned raw DOS capture: {overflow_route.get('oracle_output_size_bytes', 'not recorded')} bytes, SHA-256 `{overflow_route.get('oracle_output_sha256', 'not recorded')}`. Evidence: [`{overflow_route.get('evidence', 'evidence path not recorded')}`]({overflow_route.get('evidence', 'tools/compatibility/evidence/2026-12-04-e2-09-editor-board-info-integer-wrap.md')}).",
            ])
        append_route = editor_board_info.get("append_route", {})
        if append_route:
            lines.extend([
                "",
                "### Supplemental E2-09 board-info Add new board route",
                "",
                f"- Direct compiled-Pascal output repeated in {append_route.get('direct_pascal_sessions_passed', 'not recorded')}/{append_route.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; {append_route.get('differential_comparisons_passed', 'not recorded')}/{append_route.get('direct_differential_comparisons', 'not recorded')} production comparison matched {append_route.get('fields_matched', 'not recorded')}/{append_route.get('fields_total', 'not recorded')} shared state fields and {append_route.get('controlled_oracle_assertions_matched', 'not recorded')}/{append_route.get('controlled_oracle_assertions_total', 'not recorded')} staged title/input assertions. Runtime suite: {append_route.get('runtime_suite_runs_passed', 'not recorded')}/{append_route.get('runtime_suite_runs', 'not recorded')} passed (exit {append_route.get('runtime_suite_exit_code', 'not recorded')}).",
                f"- Raw oracle: {append_route.get('oracle_output_raw_bytes', 'not recorded')} DOS bytes, SHA-256 `{append_route.get('oracle_output_sha256', 'not recorded')}`. This compares the original nested EditorEditBoardInfo -> EditorSelectBoard -> EditorAppendBoard result with shared `zoo_editor_update_board_info`/`zoo_editor_append_board`; the production harness sets the selected state directly and does not emulate the editor UI loop.",
                f"- Toolchain: Turbo Pascal {append_route.get('toolchain', {}).get('turbo_pascal', 'not recorded')}; DOSBox-X {append_route.get('toolchain', {}).get('dosbox_x', 'not recorded')}; Node {append_route.get('toolchain', {}).get('node', 'not recorded')}; Python {append_route.get('toolchain', {}).get('python', 'not recorded')}; NDK/Clang {append_route.get('toolchain', {}).get('android_ndk', 'not recorded')} / {append_route.get('toolchain', {}).get('clang', 'not recorded')} (shared WASM harness).",
                f"- E2-09-AC002 remains partial; no acceptance, integrated-fixture, full-runner, clean-suite, or blocker-closure credit. Evidence: [`{append_route.get('evidence', 'evidence path not recorded')}`]({append_route.get('evidence', 'tools/compatibility/evidence/2026-12-06-e2-09-board-info-append-route.md')}).",
                f"- Tested local source `{append_route.get('source_revision', 'not recorded')}` (tree `{append_route.get('source_tree_sha', 'not recorded')}`); published code checkpoint [`{append_route.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{append_route.get('published_source_commit', 'not recorded')}).",
            ])
        malformed_val_route = editor_board_info.get("malformed_val_route", {})
        if malformed_val_route:
            lines.extend([
                "",
                "### Supplemental E2-09 malformed numeric Val input",
                "",
                f"- Direct compiled-Pascal output repeated identically in {malformed_val_route.get('direct_pascal_sessions_passed', 'not recorded')}/{malformed_val_route.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; the focused D/DP comparison matched {malformed_val_route.get('fields_matched', 'not recorded')}/{malformed_val_route.get('fields_total', 'not recorded')} parser/state/dirty fields, and the runtime suite exited {malformed_val_route.get('runtime_suite_exit_code', 'not recorded')}. `Val('12x')` reports position {malformed_val_route.get('error_position', 'not recorded')} and clears its destination to zero; row-2 and row-9 dirty-flag outcomes are preserved.",
                f"- The full reused-stage runner passed with {malformed_val_route.get('full_runner_direct_pascal_sessions', 'not recorded')} direct Pascal sessions, {malformed_val_route.get('full_runner_configured_differentials_passed', 'not recorded')}/{malformed_val_route.get('full_runner_configured_differentials_total', 'not recorded')} comparisons, and {malformed_val_route.get('full_runner_integrated_fixtures', 'not recorded')}/10 existing fixtures. This does not satisfy E2-11. Other malformed `Val` forms remain open; E2-09-AC002 remains partial and no acceptance, fixture, or blocker closure is credited.",
                f"- Raw DOS output: {malformed_val_route.get('oracle_output_bytes', 'not recorded')} bytes, SHA-256 `{malformed_val_route.get('oracle_output_sha256', 'not recorded')}`. Evidence: [`{malformed_val_route.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-12-07-e2-09-editor-malformed-val.md).",
            ])
    editor_append_title_retry = runner.get("e2_09_editor_append_title_retry", {})
    if editor_append_title_retry:
        lines.extend([
            "",
            "### Supplemental E2-09 EditorAppendBoard empty-title retry",
            "",
            f"- Direct compiled-Pascal capture repeated identically in {editor_append_title_retry.get('direct_pascal_sessions_passed', 'not recorded')}/{editor_append_title_retry.get('direct_pascal_sessions', 'not recorded')} fresh Turbo Pascal/DOSBox-X sessions; {editor_append_title_retry.get('direct_differential_comparisons_passed', 'not recorded')}/{editor_append_title_retry.get('direct_differential_comparisons', 'not recorded')} focused comparisons matched the final append state ({editor_append_title_retry.get('fields_matched', 'not recorded')}/{editor_append_title_retry.get('fields_total', 'not recorded')} fields per comparison). Runtime, allocator-history, and serializer suites passed {editor_append_title_retry.get('focused_suite_runs_passed', 'not recorded')}/{editor_append_title_retry.get('focused_suite_runs', 'not recorded')} focused runs.",
            f"- Both direct captures are {editor_append_title_retry.get('oracle_output', {}).get('raw_dos_bytes', 'not recorded')} bytes with SHA-256 `{editor_append_title_retry.get('oracle_output', {}).get('raw_dos_sha256', 'not recorded')}`; the checked-in LF-normalized pin is {editor_append_title_retry.get('oracle_output', {}).get('normalized_bytes', 'not recorded')} bytes with SHA-256 `{editor_append_title_retry.get('oracle_output', {}).get('normalized_sha256', 'not recorded')}`. The staging hook supplies an empty title once and `NEW` next while the original Pascal repeat loop runs unchanged; the sentinel intervention and prompt-UI limitation are documented in the evidence.",
            f"- E2-09-AC002 remains partial. This verifies one retry route only and adds no acceptance-case completion, integrated-fixture, full-runner, clean-suite, or blocker-closure credit. Other allocator histories and production allocation-failure behavior remain open. Evidence: [`{editor_append_title_retry.get('evidence', 'evidence path not recorded')}`]({editor_append_title_retry.get('evidence', 'tools/compatibility/evidence/2026-12-04-e2-09-editor-append-title-retry.md')}).",
            f"- Tested source `{editor_append_title_retry.get('source_revision', 'not recorded')}` (tree `{editor_append_title_retry.get('source_tree_sha', 'not recorded')}`); published checkpoint [`{editor_append_title_retry.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{editor_append_title_retry.get('published_source_commit', 'not recorded')}).",
        ])
    editor_stat_board = runner.get("e2_09_editor_stat_board", {})
    if editor_stat_board:
        lines.extend([
            "",
            "### Supplemental E2-09 Passage board-selection differential",
            "",
            f"- Direct compiled-Pascal output repeated identically in {editor_stat_board.get('direct_pascal_sessions_passed', 'not recorded')}/{editor_stat_board.get('direct_pascal_sessions', 'not recorded')} fresh sessions; {editor_stat_board.get('differential_comparisons_passed', 'not recorded')}/{editor_stat_board.get('direct_differential_comparisons', 'not recorded')} production comparisons matched {editor_stat_board.get('fields_matched', 'not recorded')}/{editor_stat_board.get('fields_total', 'not recorded')} stat/default fields. The selected Passage P3 and board count/current fields were {editor_stat_board.get('pascal_result', 'not recorded')}; focused runtime-suite runs passed {editor_stat_board.get('runtime_suite_runs_passed', 'not recorded')}/{editor_stat_board.get('runtime_suite_runs', 'not recorded')} with one production-only regression check per run.",
            f"- Scope: one existing-board selection route only. Selector drawing and physical key handling are excluded; the selected state mutation maps to shared `zoo_editor_update_stat`. E2-09-AC002 and AC004 remain partial; no clean-suite, integrated-fixture, or blocker-closure credit.",
            f"- Tested source `{editor_stat_board.get('source_revision', 'not recorded')}` (tree `{editor_stat_board.get('source_tree_sha', 'not recorded')}`); published code checkpoint [`{editor_stat_board.get('published_source_commit', editor_stat_board.get('published_revision', 'not recorded'))}`](https://github.com/kerryhigh/zzt-port/commit/{editor_stat_board.get('published_source_commit', editor_stat_board.get('published_revision', 'not recorded'))}). Evidence: [`{editor_stat_board.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-12-03-e2-09-editor-passage-board-selection.md).",
        ])
    editor_stat_text = runner.get("e2_09_editor_stat_text", {})
    if editor_stat_text:
        lines.extend([
            "",
            "### Supplemental E2-09 Scroll program-text differential",
            "",
            f"- Direct compiled-Pascal output repeated identically in {editor_stat_text.get('direct_pascal_sessions_passed', 'not recorded')}/{editor_stat_text.get('direct_pascal_sessions', 'not recorded')} fresh sessions; {editor_stat_text.get('differential_comparisons_passed', 'not recorded')}/{editor_stat_text.get('direct_differential_comparisons', 'not recorded')} production comparison matched {editor_stat_text.get('fields_matched', 'not recorded')}/{editor_stat_text.get('fields_total', 'not recorded')} length/byte fields. Captured Pascal row: `{editor_stat_text.get('pascal_result', 'not recorded')}`. Focused runtime suite exit: {editor_stat_text.get('production_runtime_suite_exit_code', 'not recorded')}.",
            f"- Scope: one Scroll text-replacement path through the original nested editor routines and shared `zoo_editor_update_stat_text`. E2-09-AC002 and AC004 remain partial; no clean-suite, integrated-fixture, acceptance-closure, or blocker-closure credit.",
            f"- Tested from local revision `{editor_stat_text.get('source_revision', 'not recorded')}` (tree `{editor_stat_text.get('source_tree_sha', 'not recorded')}`). Evidence: [`{editor_stat_text.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-12-03-e2-09-editor-stat-text.md).",
        ])
        published_stat_text = editor_stat_text.get("published_source_commit", editor_stat_text.get("published_revision"))
        if published_stat_text:
            lines.append(f"- Published code checkpoint: [`{published_stat_text}`](https://github.com/kerryhigh/zzt-port/commit/{published_stat_text}).")
        else:
            lines.append("- The focused checkpoint is pending publication through the connected GitHub integration.")
    f08_followup = runner.get("e2_10_f08_followup", {})
    if f08_followup:
        lines.extend([
            "",
            "### Supplemental E2-10-F08 restore replay revalidation",
            "",
            f"- Focused direct-Pascal/production replay: {f08_followup.get('checkpoints_matched', 'not recorded')} checkpoints and {f08_followup.get('state_fields_matched', 'not recorded')} state fields; {f08_followup.get('logical_sound_events_matched', 'not recorded')} logical sounds / {f08_followup.get('sound_event_fields_matched', 'not recorded')} sound fields; {f08_followup.get('ordered_cell_writes_matched', 'not recorded')} ordered cell writes / {f08_followup.get('cell_event_fields_matched', 'not recorded')} event fields. Result: differential exit {f08_followup.get('focused_f08_differential_exit_code', 'not recorded')}; runtime suite exit {f08_followup.get('runtime_compatibility_suite_exit_code', 'not recorded')}; generated SAV {f08_followup.get('generated_save_stable_bytes_matched', 'not recorded')} stable bytes and round-trip {f08_followup.get('roundtrip_preserved_bytes_matched', 'not recorded')} preserved bytes matched.",
        f"- Toolchain: Turbo Pascal {f08_followup.get('toolchain', {}).get('turbo_pascal', 'not recorded')}; DOSBox-X {f08_followup.get('toolchain', {}).get('dosbox_x', 'not recorded')}; Node {f08_followup.get('toolchain', {}).get('node', 'not recorded')}; NDK/Clang {f08_followup.get('toolchain', {}).get('ndk_clang', 'not recorded')}; Python {f08_followup.get('toolchain', {}).get('python', 'not recorded')}. Source revision: `{f08_followup.get('source_revision', 'not recorded')}`.",
            f"- The earlier full-run attempt stopped before F09 because its production test harness omitted the Pascal caller's ReturnBoardId assignment after WorldLoad. The harness now mirrors SAVEIN.PAS after both SAV and ZZT loads; the Pascal source and production gameplay routines were unchanged. The later clean runner passed; this adds no extra fixture-completion, acceptance-closure, or blocker-closure credit.",
            f"- Evidence: [`{f08_followup.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-12-03-e2-10-f08-replay-harness-return-board.md).",
        ])
    abort_followup = full_attempt.get("focused_followup", {})
    if abort_followup.get("blocker") == "E2-03":
        lines.extend([
            "",
            "### Supplemental E2-03 abort-loop caller-order revalidation",
            "",
            f"- Focused direct-Pascal/production comparison: {abort_followup.get('cases_matched', 'not recorded')}/{abort_followup.get('cases_total', 'not recorded')} accepted/refused loop paths and {abort_followup.get('fields_matched', 'not recorded')}/{abort_followup.get('fields_total', 'not recorded')} state fields matched; runtime suite exit {abort_followup.get('runtime_suite_exit_code', 'not recorded')}; full clean-runner exit {full_attempt.get('runner_exit_code', 'not recorded')}.",
            f"- The earlier attempt failed because the C replay harness omitted the source callers' ReturnBoardId assignment after WorldLoad. Both ABORTLP and ABORTREF harness routes now mirror that ordering; no Pascal or shared gameplay semantics changed. No acceptance-case or blocker closure is claimed.",
            f"- Evidence: [`{abort_followup.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-12-03-e2-03-abort-loop-harness-caller-order.md).",
        ])
    star_tick_attempt = runner.get("star_tick_branch_cross_reference", {})
    engine_attempt = runner.get("latest_focused_engine_attempt", {})
    engine_attempt_date = str(engine_attempt.get("date", ""))[:10]
    # Supplemental records are append-ordered within the same day. Keep the
    # current-development section aligned with the newest recorded focused run,
    # rather than leaving it on the last full-run snapshot.
    for supplemental_run in supplemental_runs:
        supplemental_date = str(supplemental_run.get("date", ""))[:10]
        if supplemental_date and supplemental_date >= engine_attempt_date:
            engine_attempt = supplemental_run
            engine_attempt_date = supplemental_date
    colorname_alias = runner.get("e2_04_black_colorname_alias_differential", {})
    if engine_attempt:
        if "fields_matched" in engine_attempt and "fields_total" in engine_attempt:
            focused_measure = (
                f"{engine_attempt['fields_matched']}/{engine_attempt['fields_total']} fields matched"
            )
        elif "serialized_bytes_matched" in engine_attempt and "serialized_bytes_total" in engine_attempt:
            focused_measure = (
                f"{engine_attempt['serialized_bytes_matched']}/{engine_attempt['serialized_bytes_total']} serialized bytes matched"
            )
        else:
            focused_measure = "field-level totals not emitted"
        focused_published_commit = engine_attempt.get("published_source_commit")
        focused_publication_note = (
            f"published source checkpoint [`{focused_published_commit}`](https://github.com/kerryhigh/zzt-port/commit/{focused_published_commit})"
            if focused_published_commit else
            f"publication pending: {engine_attempt.get('publication_status', 'not recorded')}"
        )
        focused_toolchain = engine_attempt.get("toolchain", {})
        focused_toolchain_summary = (
            f"TP {focused_toolchain.get('turbo_pascal', 'not recorded').split(';')[0]}; "
            f"DOSBox-X {focused_toolchain.get('dosbox_x', 'not recorded').split(';')[0]}; "
            f"Android NDK/Clang {focused_toolchain.get('android_ndk_wasm_harness', 'not recorded').split(';')[0]}; "
            f"Node {focused_toolchain.get('node', 'not recorded')}; "
            f"Python {focused_toolchain.get('python', 'not recorded')}"
        )
        if engine_attempt.get("scope_classification") == "optional_nonblocking_investigation":
            focused_attempt_label = (
                f"Optional {engine_attempt.get('blocker', 'engine')} investigation "
                f"`{engine_attempt.get('id', 'not recorded')}`"
            )
            focused_route_summary = (
                f"{engine_attempt.get('comparison_routes_matched', 'not recorded')}/"
                f"{engine_attempt.get('comparison_routes_total', 'not recorded')} focused comparison routes"
            )
        else:
            focused_attempt_label = (
                f"Focused {engine_attempt.get('blocker', 'engine')} case "
                f"`{engine_attempt.get('id', 'not recorded')}`"
            )
            focused_route_summary = (
                f"{engine_attempt.get('cases_matched', 'not recorded')}/"
                f"{engine_attempt.get('cases_total', 'not recorded')} selected route"
            )
        lines.extend([
            "",
            "### Current development attempt",
            "",
            f"- {focused_attempt_label}: {focused_route_summary}; {focused_measure}. Direct Pascal sessions: {engine_attempt.get('direct_pascal_sessions_passed', 'not recorded')}/{engine_attempt.get('direct_pascal_sessions', 'not recorded')}; differential invocations: {engine_attempt.get('differential_comparisons_passed', 'not recorded')}/{engine_attempt.get('direct_differential_comparisons', 'not recorded')}; runtime-suite executions: {engine_attempt.get('runtime_suite_runs_passed', 'not recorded')}/{engine_attempt.get('runtime_suite_runs', 'not recorded')}; unexplained mismatches: {engine_attempt.get('unexplained_mismatches', 'not recorded')}.",
            f"- Source `{engine_attempt.get('source_revision', 'not recorded')}` (tree `{engine_attempt.get('source_tree_sha', 'not recorded')}`); {focused_publication_note}. "
            + (f"This verifies and closes `{engine_attempt.get('acceptance_case', 'the recorded acceptance case')}` only; it does not close blocker `{engine_attempt.get('blocker', 'not recorded')}` or earn clean-suite credit." if engine_attempt.get('acceptance_case_status') == 'complete' else "This supplemental route does not alter clean-suite totals or close an acceptance case."),
            f"- Toolchain: {focused_toolchain_summary}. Binary hashes and the exact command are in the linked focused evidence.",
            f"- Evidence: [`{engine_attempt.get('evidence', 'evidence path not recorded')}`]({engine_attempt.get('evidence', 'evidence path not recorded')}).",
        ])
    elif star_tick_attempt:
        star_toolchain = star_tick_attempt.get("toolchain", {})
        lines.extend([
            "",
            "### Current development attempt",
            "",
            f"- Focused `ElementStarTick` D/DP comparison: {star_tick_attempt.get('cases_matched', 'not recorded')}/{star_tick_attempt.get('cases_total', 'not recorded')} routes and {star_tick_attempt.get('direct_fields_matched', 'not recorded')}/{star_tick_attempt.get('direct_fields_total', 'not recorded')} fields matched.",
            f"- Five frozen branch rows have D/DP output plus S route mappings ({star_tick_attempt.get('branch_site_count', 'not recorded')}/5); internal predicate and push-call values are not emitted. No top-level acceptance IDs changed.",
            f"- Direct Pascal sessions {star_tick_attempt.get('direct_pascal_sessions_passed', 'not recorded')}/{star_tick_attempt.get('direct_pascal_sessions', 'not recorded')} passed; runtime suite exit {star_tick_attempt.get('runtime_suite_exit_code', 'not recorded')}; focused differential exit {star_tick_attempt.get('differential_exit_code', 'not recorded')}. No clean-suite, integrated-fixture, or blocker-closure credit.",
            f"- Toolchain: TP {star_toolchain.get('turbo_pascal', 'not recorded')}; DOSBox-X {star_toolchain.get('dosbox_x', 'not recorded')}; NDK/Clang {star_toolchain.get('android_ndk', 'not recorded')}; Node {star_toolchain.get('node', 'not recorded')}; Python {star_toolchain.get('python', 'not recorded')}.",
            f"- Evidence: [`{star_tick_attempt.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-30-e2-04-star-tick-branch-matrix.md).",
        ])
    elif colorname_alias:
        door_messages = colorname_alias.get("door_messages", {})
        key_messages = colorname_alias.get("black_key_messages", {})
        all_key_messages = colorname_alias.get("all_key_color_messages", {})
        door_sound = colorname_alias.get("door_sound_and_callback", {})
        platform_builds = colorname_alias.get("platform_builds", {})
        windows_build = platform_builds.get("windows", {})
        android_build = platform_builds.get("android", {})
        lines.extend([
            "",
            "### Current development attempt",
            "",
            f"- Focused `{colorname_alias.get('acceptance_case', 'unclassified')}` D/DP comparison: door messages {door_messages.get('cases_matched', 'not recorded')}/{door_messages.get('cases_total', 'not recorded')} branches and {door_messages.get('fields_matched', 'not recorded')}/{door_messages.get('fields_total', 'not recorded')} fields; Black-key messages {key_messages.get('cases_matched', 'not recorded')}/{key_messages.get('cases_total', 'not recorded')} branches and {key_messages.get('fields_matched', 'not recorded')}/{key_messages.get('fields_total', 'not recorded')} fields. Result: {colorname_alias.get('result', 'not recorded')}.",
            f"- `ElementKeyTouch` all-color differential: {all_key_messages.get('cases_matched', 'not recorded')}/{all_key_messages.get('cases_total', 'not recorded')} first-pickup/duplicate branches and {all_key_messages.get('fields_matched', 'not recorded')}/{all_key_messages.get('fields_total', 'not recorded')} state/message fields match; fresh-session repeat fields {all_key_messages.get('fresh_session_repeat_fields_matched', 'not recorded')}/{all_key_messages.get('fields_total', 'not recorded')}.",
            f"- Direct Pascal output repeated across {colorname_alias.get('direct_pascal_sessions', 'not recorded')} fresh DOSBox-X sessions; door sounds {door_sound.get('sound_fields_matched', 'not recorded')}/{door_sound.get('sound_fields_total', 'not recorded')} fields and full door callbacks {door_sound.get('callback_fields_matched', 'not recorded')}/{door_sound.get('callback_fields_total', 'not recorded')} fields. The authentic shipped DOS executable remains unverified; no clean-suite or E2-10 credit.",
            f"- Shared API builds: Windows CTest {windows_build.get('ctest_passed', 'not recorded')}/{windows_build.get('ctest_total', 'not recorded')} passed at `{windows_build.get('source_revision', 'source revision not recorded')}`; Android assembleDebug exit {android_build.get('exit_code', 'not recorded')} at `{android_build.get('source_revision', 'source revision not recorded')}`. Current focused-probe code `{colorname_alias.get('source_revision', 'not recorded')}` is published as [`{colorname_alias.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{colorname_alias.get('published_source_commit', 'not recorded')}).",
            f"- Evidence: [`{colorname_alias.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-04-black-colorname-alias.md).",
        ])
    elif development_attempt:
        scroll = development_attempt.get("focused_scroll_text_window", {})
        label_jump = development_attempt.get("label_jump_cell_differential", {})
        append = development_attempt.get("append_cell_differential", {})
        close_restore = development_attempt.get("close_restore_cell_differential", {})
        full_attempt = development_attempt.get("latest_full_clean_runner_attempt", {})
        focused_runner = development_attempt.get("standalone_focused_runner", {})
        label_runner = development_attempt.get("standalone_label_jump_runner", {})
        runtime = development_attempt.get("runtime_suite", {})
        lines.extend([
            "",
            "### Current development attempt",
            "",
            f"- Focused `{development_attempt.get('acceptance_case', 'unclassified')}` verification: {scroll.get('title_line_cases_matched', 'not recorded')}/{scroll.get('title_line_cases_total', 'not recorded')} title-line cases; {scroll.get('ordered_in_window_cell_events_matched', 'not recorded')}/{scroll.get('ordered_in_window_cell_events_total', 'not recorded')} ordered cell events ({scroll.get('event_fields_matched', 'not recorded')}/{scroll.get('event_fields_total', 'not recorded')} fields); {scroll.get('final_screen_bytes_matched', 'not recorded')}/{scroll.get('final_screen_bytes_total', 'not recorded')} final screen bytes. Result: {scroll.get('result', 'not recorded')} (supplemental {development_attempt.get('classification', 'evidence class not recorded')}; no E2-10 credit).",
            f"- Direct label-jump differential: {label_jump.get('selector_cases_matched', 'not recorded')}/{label_jump.get('selector_cases_total', 'not recorded')} selector cases; {label_jump.get('ordered_cell_events_matched', 'not recorded')}/{label_jump.get('ordered_cell_events_total', 'not recorded')} ordered cell writes ({label_jump.get('event_fields_matched', 'not recorded')}/{label_jump.get('event_fields_total', 'not recorded')} fields); {label_jump.get('final_screen_bytes_matched', 'not recorded')}/{label_jump.get('final_screen_bytes_total', 'not recorded')} final screen bytes. Result: {label_jump.get('result', 'not recorded')} (D/DP; no E2-10 credit).",
            f"- Text-window append differential: {append.get('append_cases_matched', 'not recorded')}/{append.get('append_cases_total', 'not recorded')} cases; {append.get('ordered_cell_events_matched', 'not recorded')}/{append.get('ordered_cell_events_total', 'not recorded')} cell writes ({append.get('event_fields_matched', 'not recorded')}/{append.get('event_fields_total', 'not recorded')} fields); {append.get('final_screen_bytes_matched', 'not recorded')}/{append.get('final_screen_bytes_total', 'not recorded')} screen bytes. Result: {append.get('result', 'not recorded')}; runtime suite exit {append.get('runtime_suite_exit_code', 'not recorded')}; no E2-10 credit.",
            f"- Text-window close/restore differential: {close_restore.get('frames_matched', 'not recorded')}/{close_restore.get('frames_total', 'not recorded')} frames; {close_restore.get('ordered_cell_events_matched', 'not recorded')}/{close_restore.get('ordered_cell_events_total', 'not recorded')} cell writes ({close_restore.get('event_fields_matched', 'not recorded')}/{close_restore.get('event_fields_total', 'not recorded')} fields); {close_restore.get('per_frame_screen_bytes_matched', 'not recorded')}/{close_restore.get('per_frame_screen_bytes_total', 'not recorded')} per-frame bytes; {close_restore.get('final_screen_bytes_matched', 'not recorded')}/{close_restore.get('final_screen_bytes_total', 'not recorded')} final bytes restored. Result: {close_restore.get('result', 'not recorded')}; runtime suite exit {close_restore.get('runtime_suite_exit_code', 'not recorded')}; no E2-10 credit.",
            f"- Standalone focused runner: {focused_runner.get('result', 'not recorded')} (direct Pascal exit {focused_runner.get('direct_pascal_compile_and_run_exit_code', 'not recorded')}, runtime exit {focused_runner.get('runtime_suite_exit_code', 'not recorded')}, differential exit {focused_runner.get('differential_exit_code', 'not recorded')}); command: `{focused_runner.get('command', 'not recorded')}`.",
            f"- Standalone label-jump runner: {label_runner.get('result', 'not recorded')} (direct Pascal exit {label_runner.get('direct_pascal_compile_and_run_exit_code', 'not recorded')}, runtime exit {label_runner.get('runtime_suite_exit_code', 'not recorded')}, differential exit {label_runner.get('differential_exit_code', 'not recorded')}); command: `{label_runner.get('command', 'not recorded')}`.",
            f"- Tested implementation commit: `{development_attempt.get('tested_source_revision', 'not recorded')}` (tree `{development_attempt.get('tested_source_tree_sha', 'not recorded')}`); published mirror: [`{development_attempt.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{development_attempt.get('published_source_commit', 'not recorded')}) (tree `{development_attempt.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Runtime suite: {runtime.get('result', 'not recorded')} (exit code {runtime.get('exit_code', 'not recorded')}).",
            f"- Fresh full Pascal runner: {full_attempt.get('status', 'not recorded')}; {full_attempt.get('observed_failure', 'no failure details recorded')} This attempt is excluded from completed-run totals.",
            f"- Last completed full clean run remains `{development_attempt.get('last_completed_full_clean_suite', {}).get('source_revision', 'not recorded')}`: {development_attempt.get('last_completed_full_clean_suite', {}).get('direct_pascal_sessions', 'not recorded')} direct sessions, {development_attempt.get('last_completed_full_clean_suite', {}).get('direct_comparisons_passed', 'not recorded')}/{development_attempt.get('last_completed_full_clean_suite', {}).get('direct_comparisons_configured', 'not recorded')} comparisons, and {development_attempt.get('last_completed_full_clean_suite', {}).get('integrated_fixtures_completed', 'not recorded')}/10 fixtures. It predates the current Scroll, label-jump, append, close/restore, SoundQueue, OOP PLAY, OOP SHOOT, Bomb-touch, Bomb-tick, Torch-touch, Energizer-touch, terrain-touch, and bullet-tick sound changes.",
        ])
    touch_refresh = runner.get("e2_04_touch_callback_revalidation", {})
    if touch_refresh:
        runtime_exit_codes = touch_refresh.get("runtime_suite_exit_codes", [])
        runtime_passed = sum(code == 0 for code in runtime_exit_codes)
        differential_exit_codes = touch_refresh.get("differential_exit_codes", [])
        differential_passed = sum(code == 0 for code in differential_exit_codes)
        comparison_setup_failures = touch_refresh.get("differential_comparison_setup_failures", 0)
        comparison_harness_failures = touch_refresh.get("differential_comparison_harness_failures", 0)
        comparable_comparisons = max(0, len(differential_exit_codes) - comparison_setup_failures - comparison_harness_failures)
        branch_rows_updated = len(touch_refresh.get("branch_inventory_rows_updated", []))
        bullet_rows_newly_covered = touch_refresh.get("bullet_tick_branch_rows_newly_covered", [])
        partial_callback_routes = touch_refresh.get("partial_callback_routes", [])
        focused_toolchain = touch_refresh.get("toolchain", {})
        lines.extend([
            "",
            "### E2-04 focused callback refresh",
            "",
            f"- Current shared-build refresh: {touch_refresh.get('callback_count', 'not recorded')} callbacks, {touch_refresh.get('cases_matched', 'not recorded')}/{touch_refresh.get('cases_total', 'not recorded')} focused cases, and {touch_refresh.get('fields_matched', 'not recorded')}/{touch_refresh.get('fields_total', 'not recorded')} compared fields. Direct Pascal sessions: {touch_refresh.get('direct_pascal_sessions', 'not recorded')}; D/DP comparable comparisons passed: {differential_passed}/{comparable_comparisons} ({len(differential_exit_codes)} invocations, {comparison_setup_failures} fixture-setup and {comparison_harness_failures} harness failures); focused runtime-suite runs passed: {runtime_passed}/{touch_refresh.get('runtime_suite_runs', 'not recorded')}. Unexplained engine differences: {touch_refresh.get('unexplained_differences', 'not recorded')}.",
            "| Callback | Focused cases | Compared fields |",
            "| --- | ---: | ---: |",
        ])
        for symbol, callback in touch_refresh.get("callbacks", {}).items():
            lines.append(
                f"| `{symbol}` | {callback.get('cases_matched', 'not recorded')}/{callback.get('cases_total', 'not recorded')} | {callback.get('fields_matched', 'not recorded')}/{callback.get('fields_total', 'not recorded')} |"
            )
        lines.extend([
            f"- {branch_rows_updated} existing callback branch rows received evidence; the newly covered BulletTick rows are `{', '.join(bullet_rows_newly_covered) or 'none recorded'}`. Remaining partial callback routes: `{'; '.join(partial_callback_routes) or 'none recorded'}`.",
            f"- Preliminary runtime harness failures: {touch_refresh.get('preliminary_runtime_harness_failures', 0)}; {touch_refresh.get('preliminary_runtime_harness_failure', 'none recorded')} Initial-state comparison setup failures: {touch_refresh.get('differential_comparison_setup_failures', 0)}; {touch_refresh.get('differential_comparison_setup_failure', 'none recorded')} Differential-harness wiring failures: {touch_refresh.get('differential_comparison_harness_failures', 0)}; {touch_refresh.get('differential_comparison_harness_failure', 'none recorded')} Latest committed focused run: {touch_refresh.get('latest_committed_run', {}).get('cases_matched', 'not recorded')} cases, {touch_refresh.get('latest_committed_run', {}).get('fields_matched', 'not recorded')} fields; runtime exit {touch_refresh.get('latest_committed_run', {}).get('runtime_suite_exit_code', 'not recorded')}.",
            f"- Focused toolchain: {focused_toolchain.get('pascal', 'Pascal version not recorded')}; DOSBox-X {focused_toolchain.get('dosbox_x', 'version not recorded')}; Node {focused_toolchain.get('node', 'version not recorded')}; Python {focused_toolchain.get('python', 'version not recorded')}.",
            f"- Tested source `{touch_refresh.get('tested_source_revision', 'not recorded')}` (tree `{touch_refresh.get('tested_source_tree_sha', 'not recorded')}`); the equivalent published source tree was available at [`{touch_refresh.get('published_equivalent_source_commit_before_documentation_checkpoint', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{touch_refresh.get('published_equivalent_source_commit_before_documentation_checkpoint', 'not recorded')}).",
            f"- The focused rerun does not add acceptance IDs, clean-suite credit, integrated replay credit, or blocker closure. See [`2026-11-29-e2-04-touch-producer-refresh.md`](tools/compatibility/evidence/2026-11-29-e2-04-touch-producer-refresh.md) and [`{touch_refresh.get('evidence', 'tools/compatibility/evidence/2026-11-29-e2-04-touch-producer-refresh.md')}`]({touch_refresh.get('evidence', 'tools/compatibility/evidence/2026-11-29-e2-04-touch-producer-refresh.md')}).",
        ])
    bear_tick = runner.get("e2_04_bear_tick_solid_block_differential", {})
    if bear_tick:
        bear_toolchain = bear_tick.get("toolchain", {})
        lines.extend([
            "",
            "### Supplemental E2-04-AC003 Bear tick differential",
            "",
            f"- Focused D/DP comparison: {bear_tick.get('cases_matched', 'not recorded')}/{bear_tick.get('cases_total', 'not recorded')} cases and {bear_tick.get('captured_integers_matched', 'not recorded')}/{bear_tick.get('captured_integers_total', 'not recorded')} captured integers ({bear_tick.get('behavior_fields_matched', 'not recorded')} behavior fields plus {bear_tick.get('case_identifier_fields', 'not recorded')} route identifiers); direct Pascal sessions {bear_tick.get('direct_pascal_sessions', 'not recorded')}, D/DP comparisons {bear_tick.get('differential_invocations', 'not recorded')}, unexplained differences {bear_tick.get('unexplained_differences', 'not recorded')}. Runtime P suite exit: {bear_tick.get('runtime_suite_exit_code', 'not recorded')}.",
            f"- Tested source revision: `{bear_tick.get('tested_source_revision', 'not recorded')}` (tree `{bear_tick.get('tested_source_tree_sha', 'not recorded')}`). Result: {bear_tick.get('result', 'not recorded')}. Direct Bear branches still open: {', '.join(bear_tick.get('open_branches', [])) or 'none among the six captured routes'}; remaining coverage: {', '.join(bear_tick.get('open_coverage', [])) or 'none recorded'}. This probe adds no acceptance ID, clean-suite credit, E2-10 fixture credit, or blocker closure.",
            f"- Toolchain: {bear_toolchain.get('pascal', 'Pascal version not recorded')}; {bear_toolchain.get('dosbox_x', 'DOSBox-X version not recorded')}; Node {bear_toolchain.get('node', 'not recorded')}; Python {bear_toolchain.get('python', 'not recorded')}; {bear_toolchain.get('clang', 'Clang version not recorded')}. Command: `{bear_tick.get('command', 'not recorded')}`.",
            f"- Evidence: [`{bear_tick.get('evidence', 'tools/compatibility/evidence/2026-11-29-e2-04-bear-tick-solid-block.md')}`]({bear_tick.get('evidence', 'tools/compatibility/evidence/2026-11-29-e2-04-bear-tick-solid-block.md')}).",
        ])

    damage_sound = development_attempt.get("damage_stat_sound_probe", {})
    if damage_sound:
        pending_damage_dependency = damage_sound.get("pending_dependency")
        if pending_damage_dependency:
            damage_dependency_line = (
                f"- Pending dependency: {pending_damage_dependency}. Runner command: "
                f"`{damage_sound.get('command', 'not recorded')}`."
            )
        else:
            damage_dependency_line = (
                f"- Toolchain available: DOSBox-X "
                f"{damage_sound.get('toolchain', {}).get('dosbox_x_file_version', 'version not recorded')}. "
                f"Runner command: `{damage_sound.get('command', 'not recorded')}`."
            )
        lines.extend([
            "",
            "### Current E2-08-AC003 DamageStat probe",
            "",
            f"- Production capture status {damage_sound.get('production_capture_exit_code', 'not recorded')}; {damage_sound.get('production_capture_cases_ready', 'not recorded')} source routes prepared (player nonlethal/lethal/re-entry and non-player Bullet/Object/default). Runtime suite exit {damage_sound.get('runtime_suite_exit_code', 'not recorded')}. Direct Pascal sessions: {damage_sound.get('direct_pascal_sessions', 0)}; D/DP comparisons passed: {damage_sound.get('direct_differential_cases_passed', 0)}/{damage_sound.get('direct_differential_cases_total', 'not run')}. Status: {damage_sound.get('status', 'not recorded')}; this production capture is not counted as D/DP evidence, acceptance completion, clean-suite credit, or E2-10 fixture credit.",
            damage_dependency_line,
        ])
    sound_queue = runner.get("e2_08_sound_queue_matrix_differential", {})
    if sound_queue:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 SoundQueue matrix",
            "",
            f"- Focused direct Pascal/production differential ({sound_queue.get('date', 'date not recorded')}): {sound_queue.get('cases_matched', 'not recorded')}/{sound_queue.get('cases_total', 'not recorded')} queue-state cases; {sound_queue.get('fields_matched', 'not recorded')}/{sound_queue.get('fields_total', 'not recorded')} fields; {sound_queue.get('active_buffer_bytes_matched', 'not recorded')}/{sound_queue.get('active_buffer_bytes_total', 'not recorded')} active buffer bytes. Result: {sound_queue.get('result', 'not recorded')} ({sound_queue.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {sound_queue.get('direct_pascal_sessions', 'not recorded')}, runtime exit {sound_queue.get('runtime_suite_exit_code', 'not recorded')}, differential exit {sound_queue.get('differential_exit_code', 'not recorded')}; AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{sound_queue.get('tested_source_revision', 'not recorded')}` (tree `{sound_queue.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{sound_queue.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{sound_queue.get('published_source_commit', 'not recorded')}) (tree `{sound_queue.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {sound_queue.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {sound_queue.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {sound_queue.get('toolchain', {}).get('node', 'version not recorded')}; Android NDK Clang {sound_queue.get('toolchain', {}).get('android_ndk_clang', 'version not recorded')}.",
            f"- Evidence: [`{sound_queue.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-sound-queue-matrix.md).",
        ])
    oop_play_sound = runner.get("e2_08_oop_play_sound_differential", {})
    if oop_play_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 OOP PLAY producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({oop_play_sound.get('date', 'date not recorded')}): {oop_play_sound.get('cases_matched', 'not recorded')}/{oop_play_sound.get('cases_total', 'not recorded')} producer cases; {oop_play_sound.get('state_fields_matched', 'not recorded')}/{oop_play_sound.get('state_fields_total', 'not recorded')} state fields; {oop_play_sound.get('active_buffer_bytes_matched', 'not recorded')}/{oop_play_sound.get('active_buffer_bytes_total', 'not recorded')} active queue bytes; {oop_play_sound.get('fields_matched', 'not recorded')}/{oop_play_sound.get('fields_total', 'not recorded')} total fields. Result: {oop_play_sound.get('result', 'not recorded')} ({oop_play_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {oop_play_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {oop_play_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {oop_play_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{oop_play_sound.get('tested_source_revision', 'not recorded')}` (tree `{oop_play_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{oop_play_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{oop_play_sound.get('published_source_commit', 'not recorded')}) (tree `{oop_play_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {oop_play_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {oop_play_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {oop_play_sound.get('toolchain', {}).get('node', 'version not recorded')}; Android NDK Clang {oop_play_sound.get('toolchain', {}).get('android_ndk_clang', 'version not recorded')}.",
            f"- Evidence: [`{oop_play_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-oop-play-producer.md).",
        ])
    oop_shoot_sound = runner.get("e2_08_oop_shoot_sound_differential", {})
    if oop_shoot_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 OOP SHOOT producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({oop_shoot_sound.get('date', 'date not recorded')}): {oop_shoot_sound.get('cases_matched', 'not recorded')}/{oop_shoot_sound.get('cases_total', 'not recorded')} success/blocked cases; {oop_shoot_sound.get('fields_matched', 'not recorded')}/{oop_shoot_sound.get('fields_total', 'not recorded')} state and active-queue fields, including {oop_shoot_sound.get('active_buffer_bytes_matched', 'not recorded')} success-cue bytes. Result: {oop_shoot_sound.get('result', 'not recorded')} ({oop_shoot_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {oop_shoot_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {oop_shoot_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {oop_shoot_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{oop_shoot_sound.get('tested_source_revision', 'not recorded')}` (tree `{oop_shoot_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{oop_shoot_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{oop_shoot_sound.get('published_source_commit', 'not recorded')}) (tree `{oop_shoot_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {oop_shoot_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {oop_shoot_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {oop_shoot_sound.get('toolchain', {}).get('node', 'version not recorded')}; Android NDK Clang {oop_shoot_sound.get('toolchain', {}).get('android_ndk_clang', 'version not recorded')}.",
            f"- Evidence: [`{oop_shoot_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-oop-shoot-producer.md).",
        ])
    bomb_touch_sound = runner.get("e2_08_bomb_touch_producer_differential", {})
    if bomb_touch_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 Bomb-touch producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({bomb_touch_sound.get('date', 'date not recorded')}): {bomb_touch_sound.get('cases_matched', 'not recorded')}/{bomb_touch_sound.get('cases_total', 'not recorded')} activation cases; {bomb_touch_sound.get('fields_matched', 'not recorded')}/{bomb_touch_sound.get('fields_total', 'not recorded')} state and sound fields. Result: {bomb_touch_sound.get('result', 'not recorded')} ({bomb_touch_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {bomb_touch_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {bomb_touch_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {bomb_touch_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{bomb_touch_sound.get('tested_source_revision', 'not recorded')}` (tree `{bomb_touch_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{bomb_touch_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{bomb_touch_sound.get('published_source_commit', 'not recorded')}) (tree `{bomb_touch_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {bomb_touch_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {bomb_touch_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {bomb_touch_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {bomb_touch_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- Evidence: [`{bomb_touch_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-bomb-touch-producer.md).",
        ])
    torch_touch_sound = runner.get("e2_08_torch_touch_producer_differential", {})
    if torch_touch_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 Torch-touch producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({torch_touch_sound.get('date', 'date not recorded')}): {torch_touch_sound.get('cases_matched', 'not recorded')}/{torch_touch_sound.get('cases_total', 'not recorded')} first-use/repeat cases; {torch_touch_sound.get('fields_matched', 'not recorded')}/{torch_touch_sound.get('fields_total', 'not recorded')} state and sound fields. Result: {torch_touch_sound.get('result', 'not recorded')} ({torch_touch_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {torch_touch_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {torch_touch_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {torch_touch_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{torch_touch_sound.get('tested_source_revision', 'not recorded')}` (tree `{torch_touch_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{torch_touch_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{torch_touch_sound.get('published_source_commit', 'not recorded')}) (tree `{torch_touch_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {torch_touch_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {torch_touch_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {torch_touch_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {torch_touch_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- Evidence: [`{torch_touch_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-torch-touch-producer.md).",
        ])
    energizer_touch_sound = runner.get("e2_08_energizer_touch_producer_differential", {})
    if energizer_touch_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 Energizer-touch producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({energizer_touch_sound.get('date', 'date not recorded')}): {energizer_touch_sound.get('cases_matched', 'not recorded')}/{energizer_touch_sound.get('cases_total', 'not recorded')} broadcast/first/repeat pickup routes; {energizer_touch_sound.get('fields_matched', 'not recorded')}/{energizer_touch_sound.get('fields_total', 'not recorded')} state, message, and sound fields, including {energizer_touch_sound.get('sound_bytes_matched', 'not recorded')} logical sound bytes. Result: {energizer_touch_sound.get('result', 'not recorded')} ({energizer_touch_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {energizer_touch_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {energizer_touch_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {energizer_touch_sound.get('differential_exit_code', 'not recorded')}. This D/DP run is cross-listed under E2-04-AC003 and is not added again to aggregate run totals. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{energizer_touch_sound.get('tested_source_revision', 'not recorded')}` (tree `{energizer_touch_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{energizer_touch_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{energizer_touch_sound.get('published_source_commit', 'not recorded')}) (tree `{energizer_touch_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {energizer_touch_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {energizer_touch_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {energizer_touch_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {energizer_touch_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- First-use evidence: [original probe record](tools/compatibility/evidence/2026-11-29-e2-08-energizer-touch-producer.md); first/repeat differential: [`{energizer_touch_sound.get('evidence', 'evidence path not recorded')}`]({energizer_touch_sound.get('evidence', 'evidence path not recorded')}).",
        ])
    terrain_touch_sound = runner.get("e2_08_terrain_touch_producer_differential", {})
    if terrain_touch_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 terrain-touch producers",
            "",
            f"- Direct compiled-Pascal/production comparison ({terrain_touch_sound.get('date', 'date not recorded')}): {terrain_touch_sound.get('cases_matched', 'not recorded')}/{terrain_touch_sound.get('cases_total', 'not recorded')} Invisible/Forest/Fake/Water cases; {terrain_touch_sound.get('fields_matched', 'not recorded')}/{terrain_touch_sound.get('fields_total', 'not recorded')} state and sound fields. Result: {terrain_touch_sound.get('result', 'not recorded')} ({terrain_touch_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {terrain_touch_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {terrain_touch_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {terrain_touch_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{terrain_touch_sound.get('tested_source_revision', 'not recorded')}` (tree `{terrain_touch_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{terrain_touch_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{terrain_touch_sound.get('published_source_commit', 'not recorded')}) (tree `{terrain_touch_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {terrain_touch_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {terrain_touch_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {terrain_touch_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {terrain_touch_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- Evidence: [`{terrain_touch_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md).",
        ])
    bullet_tick_sound = runner.get("e2_08_bullet_tick_sound_differential", {})
    if bullet_tick_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 bullet-tick sound producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({bullet_tick_sound.get('date', 'date not recorded')}): {bullet_tick_sound.get('cases_matched', 'not recorded')}/{bullet_tick_sound.get('cases_total', 'not recorded')} bullet paths; {bullet_tick_sound.get('fields_matched', 'not recorded')}/{bullet_tick_sound.get('fields_total', 'not recorded')} state and sound fields. The three ricochet branches match priority-{bullet_tick_sound.get('sound_priority', 'not recorded')} cue bytes {bullet_tick_sound.get('sound_bytes', 'not recorded')}; movement, water, and blocked paths stay silent. Result: {bullet_tick_sound.get('result', 'not recorded')} ({bullet_tick_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {bullet_tick_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {bullet_tick_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {bullet_tick_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{bullet_tick_sound.get('tested_source_revision', 'not recorded')}` (tree `{bullet_tick_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{bullet_tick_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{bullet_tick_sound.get('published_source_commit', 'not recorded')}) (tree `{bullet_tick_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {bullet_tick_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {bullet_tick_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {bullet_tick_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {bullet_tick_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- Evidence: [`{bullet_tick_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-bullet-tick-sound.md).",
        ])
    bomb_tick_sound = runner.get("e2_08_bomb_tick_sound_differential", {})
    if bomb_tick_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 Bomb-tick sound producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({bomb_tick_sound.get('date', 'date not recorded')}): {bomb_tick_sound.get('cases_matched', 'not recorded')}/{bomb_tick_sound.get('cases_total', 'not recorded')} Bomb tick cases; {bomb_tick_sound.get('fields_matched', 'not recorded')}/{bomb_tick_sound.get('fields_total', 'not recorded')} captured state and sound fields. Both countdown parity paths match the priority-1 cues [245,1] (odd) and [248,1] (even); the negative byte input wraps to 254 and queues the even-count cue. The isolated warning tick queues the complete six-note priority-1 melody [96,1,80,1,64,1,48,1,32,1,16,1]. Result: {bomb_tick_sound.get('result', 'not recorded')} ({bomb_tick_sound.get('evidence_class', 'evidence class not recorded')}); direct Pascal sessions {bomb_tick_sound.get('direct_pascal_sessions', 'not recorded')}, runtime exit {bomb_tick_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {bomb_tick_sound.get('differential_exit_code', 'not recorded')}. AC003 remains partial and no E2-10 credit is claimed.",
            f"- Tested source commit `{bomb_tick_sound.get('tested_source_revision', 'not recorded')}` (tree `{bomb_tick_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{bomb_tick_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{bomb_tick_sound.get('published_source_commit', 'not recorded')}) (tree `{bomb_tick_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {bomb_tick_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {bomb_tick_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {bomb_tick_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {bomb_tick_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- Evidence: [`{bomb_tick_sound.get('evidence', 'evidence path not recorded')}`]({bomb_tick_sound.get('evidence', 'evidence path not recorded')}).",
        ])
    door_touch_sound = runner.get("e2_08_door_touch_sound_differential", {})
    if door_touch_sound:
        lines.extend([
            "",
            "### Supplemental E2-08-AC003 door-touch sound producer",
            "",
            f"- Direct compiled-Pascal/production comparison ({door_touch_sound.get('date', 'date not recorded')}): {door_touch_sound.get('cases_matched', 'not recorded')}/{door_touch_sound.get('cases_total', 'not recorded')} colored locked/open door routes; {door_touch_sound.get('sound_fields_matched', 'not recorded')}/{door_touch_sound.get('sound_fields_total', 'not recorded')} sound fields; full door callback {door_touch_sound.get('context_fields_matched', 'not recorded')}/{door_touch_sound.get('context_fields_total', 'not recorded')} fields. Result: {door_touch_sound.get('result', 'not recorded')} ({door_touch_sound.get('evidence_class', 'evidence class not recorded')}); runtime exit {door_touch_sound.get('runtime_suite_exit_code', 'not recorded')}, differential exit {door_touch_sound.get('differential_exit_code', 'not recorded')}. E2-08-AC003 remains partial; no E2-10 credit.",
            f"- The E2-04 message follow-up matches {colorname_alias.get('door_messages', {}).get('fields_matched', 'not recorded')}/{colorname_alias.get('door_messages', {}).get('fields_total', 'not recorded')} door-message fields and {colorname_alias.get('black_key_messages', {}).get('fields_matched', 'not recorded')}/{colorname_alias.get('black_key_messages', {}).get('fields_total', 'not recorded')} Black-key-message fields. Its repeatable compiled-Pascal alias is not yet verified against an authentic shipped DOS executable.",
            f"- Tested source commit `{door_touch_sound.get('tested_source_revision', 'not recorded')}` (tree `{door_touch_sound.get('tested_source_tree_sha', 'not recorded')}`); published mirror [`{door_touch_sound.get('published_source_commit', 'not recorded')}`](https://github.com/kerryhigh/zzt-port/commit/{door_touch_sound.get('published_source_commit', 'not recorded')}) (tree `{door_touch_sound.get('published_source_tree_sha', 'not recorded')}`).",
            f"- Toolchain: {door_touch_sound.get('toolchain', {}).get('pascal', 'Pascal version not recorded')}; DOSBox-X {door_touch_sound.get('toolchain', {}).get('dosbox_x', 'version not recorded')}; Node {door_touch_sound.get('toolchain', {}).get('node', 'version not recorded')}; Python {door_touch_sound.get('toolchain', {}).get('python', 'version not recorded')}.",
            f"- Evidence: [`{door_touch_sound.get('evidence', 'evidence path not recorded')}`](tools/compatibility/evidence/2026-11-29-e2-08-door-touch-sound.md).",
        ])
    sound_source_summary = sound_producer_inventory.get("summary", {})
    integrated_sound = sound_producer_inventory.get("integrated_order_evidence", {})
    if sound_source_summary:
        lines.extend([
            "",
            "### Current E2-08 sound-producer inventory",
            "",
            f"- Frozen source-call inventory: **{sound_source_summary.get('runtime_gameplay_callsites_verified_D_DP', 0)}/{sound_source_summary.get('runtime_gameplay_callsites_total', 0)}** runtime and **{sound_source_summary.get('all_source_callsites_verified_D_DP', 0)}/{sound_source_summary.get('source_callsites_total', 0)}** total `SoundQueue` call sites have direct compiled-Pascal and production differential evidence; **{sound_source_summary.get('pending_callsites', 0)}** call sites remain unverified. `PauseOnError` verifies its shared sound event only; the editor refusal UI/delay is not covered by that comparison. The subordinate inventory adds no acceptance IDs or duplicate probe totals: [`e2_08_sound_producer_inventory.json`](tools/compatibility/e2_08_sound_producer_inventory.json).",
            f"- Integrated sound-order evidence: **{integrated_sound.get('completed_fixtures', 0)}/{integrated_sound.get('required_fixtures', 0)}** frozen gameplay fixtures; **{integrated_sound.get('logical_sound_events', 0)}** ordered logical sound events and **{integrated_sound.get('logical_sound_event_differences', 0)}** event differences across per-cycle/state-transition checkpoints. Physical speaker output remains environment-dependent and excluded.",
            f"- E2-08-AC003 acceptance status: **{acceptance_status_by_id.get('E2-08-AC003', 'unclassified')}** (D/DP producer matrix plus I replay support). E2-08 remains open; this acceptance closure does not change the **{closed}/11** release-blocker count.",
        ])
    stored_cell_source_summary = cell_producer_inventory.get("summary", {})
    cell_source_sites = cell_producer_inventory.get("callsites", [])
    if cell_source_sites:
        cell_source_summary = {
            "source_callsites_total": len(cell_source_sites),
            "board_draw_tile_callsites": sum(item.get("source_kind") == "BoardDrawTile" for item in cell_source_sites),
            "video_write_text_callsites": sum(item.get("source_kind") == "VideoWriteText" for item in cell_source_sites),
            "verified_direct_D_DP": sum(
                item.get("status") == "verified"
                and "D" in item.get("evidence_class", "").split("+")
                and "DP" in item.get("evidence_class", "").split("+")
                for item in cell_source_sites
            ),
            "partial_direct_evidence": sum(
                item.get("status") == "partial" and "D" in item.get("evidence_class", "").split("+")
                for item in cell_source_sites
            ),
            "presentation_only_S": sum(
                item.get("status") == "presentation_only" and item.get("evidence_class") == "S"
                for item in cell_source_sites
            ),
            "pending": sum(item.get("status") == "pending" for item in cell_source_sites),
        }
        for key, value in cell_source_summary.items():
            if stored_cell_source_summary.get(key) != value:
                raise ValueError(
                    f"E2-08 cell inventory summary {key}={stored_cell_source_summary.get(key)!r} "
                    f"does not match the {value} case records"
                )
        accounted = sum(
            cell_source_summary[key]
            for key in ("verified_direct_D_DP", "partial_direct_evidence", "presentation_only_S", "pending")
        )
        if accounted != len(cell_source_sites):
            raise ValueError(f"E2-08 cell inventory has {len(cell_source_sites) - accounted} unclassified call sites")
    else:
        cell_source_summary = stored_cell_source_summary
    if cell_source_summary:
        ac005_status = acceptance_status_by_id.get("E2-08-AC005", "unclassified")
        if ac005_status == "complete":
            ac005_summary = (
                f"E2-08-AC005 is complete: {cell_source_summary.get('verified_direct_D_DP', 0)} direct D/DP cell rows, "
                f"{cell_source_summary.get('presentation_only_S', 0)} S presentation-only rows, "
                f"{cell_source_summary.get('partial_direct_evidence', 0)} partial, and {cell_source_summary.get('pending', 0)} pending; "
                f"{sound_source_summary.get('all_source_callsites_verified_D_DP', 0)}/{sound_source_summary.get('source_callsites_total', 0)} "
                "sound producers have direct D/DP evidence. Static source counts add no duplicate probe or integrated-fixture credit."
            )
        else:
            ac005_summary = (
                f"E2-08-AC005 remains {ac005_status}: partial and pending cell producer rows must be resolved, "
                f"and all {sound_source_summary.get('source_callsites_total', 0)} sound producers must be directly covered. "
                "Static source counts add no duplicate probe or integrated-fixture credit."
            )
        lines.extend([
            "",
            "### Current E2-08 cell-output source inventory",
            "",
            f"- Frozen source-call inventory: **{cell_source_summary.get('source_callsites_total', 0)}** logical cell-output sites (**{cell_source_summary.get('board_draw_tile_callsites', 0)}** `BoardDrawTile` requests; **{cell_source_summary.get('video_write_text_callsites', 0)}** direct `VideoWriteText` leaves). Status: **{cell_source_summary.get('verified_direct_D_DP', 0)}** directly verified; **{cell_source_summary.get('partial_direct_evidence', 0)}** partial D/DP; **{cell_source_summary.get('presentation_only_S', 0)}** source-classified presentation-only; **{cell_source_summary.get('pending', 0)}** pending. S classifications and call-site counts are not test totals: [`e2_08_cell_producer_inventory.json`](tools/compatibility/e2_08_cell_producer_inventory.json).",
            f"- E2-08-AC002 remains **{acceptance_status_by_id.get('E2-08-AC002', 'unclassified')}** for broader cell-write coverage; {ac005_summary}",
        ])
    lines.extend([
        "",
        "## Recent progress (latest 8 recorded entries)",
        "",
    ])
    # Keep the published summary readable while preserving the full append-only
    # checkpoint history in latest_verification.json.
    recent_progress = runner.get("recent_progress_entries")
    if not isinstance(recent_progress, list):
        recent_progress = runner.get("recent_progress", [])
    if isinstance(recent_progress, str):
        # Older run records stored the combined history as one string. Do not
        # accidentally render its final characters as separate progress items.
        recent_progress = []
    recent_progress = list(recent_progress)
    recent_progress.extend(
        {
            "date": item.get("date", "date not recorded"),
            "summary": item.get("summary", "supplemental verification record"),
            "evidence": item.get("evidence"),
        }
        for item in supplemental_runs
    )
    for item in recent_progress[-8:]:
        if isinstance(item, dict):
            entry_date = item.get("date", "date not recorded")
            summary = RECENT_PROGRESS_SUMMARY_OVERRIDES.get(
                item.get("id"), item.get("summary", "summary not recorded")
            )
            evidence = item.get("evidence")
            evidence_link = f" [evidence]({evidence})" if evidence else ""
            lines.append(f"- {entry_date}: {summary}{evidence_link}")
        else:
            lines.append(f"- Earlier record: {item}")
    if not recent_progress:
        if isinstance(runner.get("recent_progress"), str) and runner["recent_progress"]:
            lines.append("- Earlier unstructured progress history remains in `latest_verification.json`; no structured recent entries are recorded.")
        else:
            lines.append("- Compatibility reporting and the frozen source/checklist inventory are being established; Engine 2.0 remains open.")
    star_draw_branch = runner.get("star_draw_branch_cross_reference", {})
    door_touch_branch = runner.get("e2_04_door_touch_branch_cross_reference", {})
    slime_tick_branch = runner.get("slime_tick_branch_cross_reference", {})
    scroll_tick_branch = runner.get("scroll_tick_branch_cross_reference", {})
    board_edge_branch = runner.get("board_edge_branch_cross_reference", {})
    board_edge_no_neighbor = runner.get("board_edge_no_neighbor_branch_cross_reference", {})
    monitor_tick_branch = runner.get("monitor_tick_branch_cross_reference", {})
    if star_draw_branch or door_touch_branch or slime_tick_branch or scroll_tick_branch or board_edge_branch or board_edge_no_neighbor or monitor_tick_branch:
        lines.extend([
            "",
            "## Latest E2-04 focused follow-ups",
            "",
        ])
        if door_touch_branch:
            lines.extend([
                f"- `ElementDoorTouch` branch `{door_touch_branch.get('branch_site_ids', ['unclassified'])[0]}`: true routes `{', '.join(door_touch_branch.get('true_case_names', []))}`; false routes `{', '.join(door_touch_branch.get('false_case_names', []))}`; no not-reached cases.",
                f"- Current production recheck: {door_touch_branch.get('door_message_fields_matched', 'not recorded')}/{door_touch_branch.get('door_message_fields_total', 'not recorded')} message fields, {door_touch_branch.get('door_sound_fields_matched', 'not recorded')}/{door_touch_branch.get('door_sound_fields_total', 'not recorded')} sound fields, and {door_touch_branch.get('callback_fields_matched', 'not recorded')}/{door_touch_branch.get('callback_fields_total', 'not recorded')} full callback fields matched across {door_touch_branch.get('door_cases_matched', 'not recorded')}/{door_touch_branch.get('door_cases_total', 'not recorded')} routes.",
                f"- Direct Pascal output reused from two fresh sessions; two DP comparators passed. AC002 is partial; other touch handlers/interactions remain open. No new acceptance case, clean-suite, integrated-fixture, or blocker-closure credit.",
                f"- Evidence: [`{door_touch_branch.get('evidence', 'evidence path not recorded')}`]({door_touch_branch.get('evidence', 'evidence path not recorded')}).",
            ])
        if slime_tick_branch:
            lines.extend([
                f"- `ElementSlimeTick`: five frozen branch rows mapped; the reused direct-Pascal matrix and current production callback match {slime_tick_branch.get('cases_matched', 'not recorded')}/{slime_tick_branch.get('cases_total', 'not recorded')} cases and {slime_tick_branch.get('fields_matched', 'not recorded')}/{slime_tick_branch.get('fields_total', 'not recorded')} fields.",
                f"- One DP comparator invocation passed; no Pascal session was rerun. Predicate values and loop iterations remain S-derived from controlled cases/source. AC001 remains partial; no new acceptance case, clean-suite, integrated-fixture, or blocker-closure credit. [Evidence]({slime_tick_branch.get('evidence', 'evidence path not recorded')}).",
            ])
        if scroll_tick_branch:
            lines.extend([
                f"- `ElementScrollTick` branch `E2-04-BR-ELEMENTS-1014`: current production matched {scroll_tick_branch.get('cases_matched', 'not recorded')}/{scroll_tick_branch.get('cases_total', 'not recorded')} color inputs and {scroll_tick_branch.get('input_result_values_matched', 'not recorded')}/{scroll_tick_branch.get('input_result_values_total', 'not recorded')} printed values; source routes cover inputs 0-255.",
                f"- One DP comparator invocation passed using reused direct Pascal output; no Pascal session was rerun. Branch outcomes are S-derived, and the capture does not compare BoardDrawTile writes. AC001 remains partial; no new acceptance case, clean-suite, integrated-fixture, or blocker-closure credit. [Evidence]({scroll_tick_branch.get('evidence', 'evidence path not recorded')}).",
            ])
        if board_edge_no_neighbor:
            lines.extend([
                f"- `ElementBoardEdgeTouch`: seven directly compiled-Pascal routes matched {board_edge_no_neighbor.get('callback_boundary_fields_matched', 'not recorded')}/{board_edge_no_neighbor.get('callback_boundary_fields_total', 'not recorded')} callback fields and {board_edge_no_neighbor.get('full_transition_fields_matched', 'not recorded')}/{board_edge_no_neighbor.get('full_transition_fields_total', 'not recorded')} fields through the production board-change path.",
                f"- The `NeighborBoards[neighborId] = 0` false route is now included; direct Pascal state plus production call counters match the no-transition result. Branch route assignment remains source-derived. One focused D session and {board_edge_no_neighbor.get('direct_differential_comparisons', 'not recorded')} DP invocation passed; runtime suite exit {board_edge_no_neighbor.get('runtime_suite_exit_code', 'not recorded')}. No E2-10 fixture credit; AC001 remains partial. [Evidence]({board_edge_no_neighbor.get('evidence', 'evidence path not recorded')}).",
            ])
        elif board_edge_branch:
            lines.extend([
                f"- `ElementBoardEdgeTouch`: six reused direct-Pascal routes matched {board_edge_branch.get('callback_boundary_fields_matched', 'not recorded')}/{board_edge_branch.get('callback_boundary_fields_total', 'not recorded')} callback fields and {board_edge_branch.get('full_transition_fields_matched', 'not recorded')}/{board_edge_branch.get('full_transition_fields_total', 'not recorded')} fields through the production board-change path.",
                f"- Seven frozen branch rows received S-derived route maps; the `NeighborBoards[neighborId] = 0` false route remains untested. No Pascal session was rerun, and this is not E2-10 fixture credit. AC001 remains partial; no new acceptance case, clean-suite, or blocker closure. [Evidence]({board_edge_branch.get('evidence', 'evidence path not recorded')}).",
            ])
        if monitor_tick_branch:
            lines.extend([
                f"- `ElementMonitorTick` branch `{monitor_tick_branch.get('branch_site_ids', ['unclassified'])[0]}` maps true across {monitor_tick_branch.get('true_route_count', 'not recorded')} key cases and false across {monitor_tick_branch.get('false_route_count', 'not recorded')} cases, including one sticky preexisting exit request; no route is not reached.",
                f"- D/DP output was reused (28/28 cases, 84/84 fields); no new Pascal session or differential invocation was run. Predicate-to-route assignment is S-derived, and the current production runtime suite exit was {monitor_tick_branch.get('runtime_suite_exit_code', 'not recorded')}. AC001 remains partial with no E2-10 credit. [Evidence]({monitor_tick_branch.get('evidence', 'evidence path not recorded')}).",
            ])
        if star_draw_branch:
            lines.extend([
                f"- `ElementStarDraw` branch `{star_draw_branch.get('branch_site_ids', ['unclassified'])[0]}`: source routes true `{', '.join(star_draw_branch.get('true_case_names', []))}`, false `{', '.join(star_draw_branch.get('false_case_names', []))}`, not reached `{', '.join(star_draw_branch.get('not_reached_case_names', [])) or 'none'}`; current draw matrix {star_draw_branch.get('matrix_rows_matched', 'not recorded')}/{star_draw_branch.get('matrix_rows_total', 'not recorded')} rows and {star_draw_branch.get('matrix_fields_matched', 'not recorded')}/{star_draw_branch.get('matrix_fields_total', 'not recorded')} production values matched.",
                f"- One DP comparator invocation passed; direct Pascal output reused ({star_draw_branch.get('direct_pascal_sessions', 'not recorded')} new Pascal sessions). No unique acceptance cases, clean-suite, integrated-fixture, or blocker-closure credit. [Evidence]({star_draw_branch.get('evidence', 'evidence path not recorded')}).",
            ])
    focused_differentials = list(runner.get("focused_differentials", []))
    focused_differential_ids = {item.get("id") for item in focused_differentials}
    focused_differentials.extend(
        item for item in supplemental_runs if item.get("id") not in focused_differential_ids
    )
    if focused_differentials:
        lines.extend(["", "## Supplemental focused direct runs", ""])
        for item in focused_differentials:
            toolchain = item.get("toolchain", {})
            runtime_suite_runs = item.get("runtime_suite_runs")
            if runtime_suite_runs:
                runtime_suite_summary = (
                    f"{item.get('runtime_suite_runs_passed', 'not recorded')}/"
                    f"{runtime_suite_runs} runs passed"
                )
                if item.get("runtime_suite_exit_code") is not None:
                    runtime_suite_summary += f" (last exit {item['runtime_suite_exit_code']})"
            elif item.get("runtime_suite_exit_code") is None:
                runtime_suite_summary = "not run for this focused matrix"
            else:
                runtime_suite_summary = f"exit {item.get('runtime_suite_exit_code')}"
            if item.get("runtime_suite_rerun_for_this_record") is False:
                runtime_suite_summary += " (not rerun)"
            if item.get("no_differential_reason"):
                differential_summary = "direct differential invocations not applicable (0); "
            else:
                differential_summary = (
                    f"direct differential invocations {item.get('differential_comparisons_passed', 'not recorded')}/"
                    f"{item.get('direct_differential_comparisons', 'not recorded')} passed; "
                )
            published_revision = item.get("published_revision")
            published_suffix = (
                f"; published [`{published_revision}`](https://github.com/kerryhigh/zzt-port/commit/{published_revision})"
                if published_revision
                else ""
            )
            toolchain_summary = (
                f"TP {toolchain.get('turbo_pascal', 'not recorded')}; "
                f"DOSBox-X {toolchain.get('dosbox_x_file_version', toolchain.get('dosbox_x', 'not recorded'))}; "
                f"NDK/Clang {toolchain.get('android_ndk', toolchain.get('android_ndk_wasm_harness', 'not recorded'))}; "
                f"Node {toolchain.get('node', 'not recorded')}; "
                f"Python {toolchain.get('python', 'not recorded')}"
            )
            pascal_sessions = item.get("direct_pascal_sessions", 0)
            if pascal_sessions:
                pascal_summary = (
                    f"{item.get('direct_pascal_sessions_passed', 'not recorded')}/{pascal_sessions} sessions passed"
                )
            else:
                reused = (
                    item.get("direct_pascal_output_reused_from_clean_run")
                    or item.get("direct_pascal_output_reused_from")
                )
                pascal_summary = (
                    f"no new session; direct output reused from {reused}"
                    if reused
                    else "no new session; prior oracle use not recorded"
                )
            if "header_field_groups_matched" in item and "header_field_groups_total" in item:
                field_summary = (
                    f"{item['header_field_groups_matched']}/{item['header_field_groups_total']} header field groups matched"
                )
                serialized_matched = item.get("serialized_bytes_matched")
                serialized_total = item.get("serialized_bytes_total")
                if serialized_matched is not None and serialized_total is not None:
                    field_summary += f" and {serialized_matched}/{serialized_total} serialized bytes"
            elif "fields_matched" in item and "fields_total" in item:
                field_summary = f"{item['fields_matched']}/{item['fields_total']} fields matched"
                serialized_matched = item.get("serialized_bytes_matched", item.get("serialized_board_bytes_matched"))
                serialized_total = item.get("serialized_bytes_total", item.get("serialized_board_bytes_total"))
                if serialized_matched is not None and serialized_total is not None:
                    field_summary += f" and {serialized_matched}/{serialized_total} serialized bytes"
            elif "serialized_bytes_matched" in item and "serialized_bytes_total" in item:
                field_summary = (
                    f"{item['serialized_bytes_matched']}/{item['serialized_bytes_total']} serialized bytes matched"
                )
            elif item.get("no_differential_reason"):
                field_summary = "direct differential state-field totals not applicable"
            else:
                field_summary = "field-level totals not emitted by this comparator"
            if "comparison_routes_total" in item:
                comparison_summary = (
                    f"{item.get('comparison_routes_matched', 'not recorded')}/"
                    f"{item['comparison_routes_total']} focused comparison routes and "
                )
            elif "cases_total" in item:
                comparison_summary = (
                    f"{item.get('cases_matched', 'not recorded')}/{item['cases_total']} cases and "
                )
            elif item.get("no_differential_reason"):
                comparison_summary = f"{str(item['no_differential_reason']).rstrip('.')}; "
            else:
                comparison_summary = "focused comparison routes not counted; "
            source_revision = item.get("source_revision", "not recorded")
            if item.get("worktree_changes_included_in_checkpoint"):
                source_revision += " plus recorded worktree changes"
            production_harness_summary = ""
            if "production_harness_assertions_total" in item:
                production_harness_summary = (
                    f"production harness assertions "
                    f"{item.get('production_harness_assertions_passed', 'not recorded')}/"
                    f"{item['production_harness_assertions_total']} passed; "
                )
            new_acceptance_case_ids = item.get("new_acceptance_case_ids", [])
            if new_acceptance_case_ids:
                acceptance_scope_summary = (
                    "adds evidence-justified acceptance case(s) "
                    + ", ".join(new_acceptance_case_ids)
                    + "; no integrated fixture or blocker closure"
                )
            elif item.get("new_acceptance_cases", 0):
                acceptance_scope_summary = (
                    f"adds {item['new_acceptance_cases']} acceptance case(s); "
                    "no integrated fixture or blocker closure"
                )
            else:
                acceptance_scope_summary = "no new acceptance case, integrated fixture, or blocker closure"
            lines.append(
                f"- {item.get('date', 'date not recorded')} {item.get('blocker', 'blocker not recorded')} `[{FOCUSED_DIFFERENTIAL_ROUTINE_OVERRIDES.get(item.get('id'), item.get('routine', 'routine not recorded'))}]`: "
                f"{item.get('evidence_class', 'unclassified')}; {pascal_summary}; "
                f"{differential_summary}"
                f"{comparison_summary}"
                f"{field_summary}; "
                f"{production_harness_summary}"
                f"runtime suite {runtime_suite_summary}; source `{source_revision}`{published_suffix}; "
                f"toolchain: {toolchain_summary}; {acceptance_scope_summary}. "
                f"[evidence]({item.get('evidence', 'not recorded')})."
            )
    if self_nonnil_alias:
        lines.extend([
            "",
            "## Latest E2-02 controlled non-nil self-alias differential",
            "",
            f"- `{self_nonnil_alias.get('acceptance_case', 'E2-02-AC008')}` is complete as one finite case; E2-02 remains partial. Direct Pascal: {self_nonnil_alias.get('direct_pascal_sessions_passed', 'not recorded')}/{self_nonnil_alias.get('direct_pascal_sessions', 'not recorded')} fresh sessions repeated the normalized board and state, each with a nonzero allocator pointer word and same-live-pointer self identity.",
            f"- D/DP captures: BoardOpen {self_nonnil_alias.get('board_open_fields_matched', 'not recorded')}/{self_nonnil_alias.get('board_open_fields_total', 'not recorded')} fields and editor import {self_nonnil_alias.get('editor_import_fields_matched', 'not recorded')}/{self_nonnil_alias.get('editor_import_fields_total', 'not recorded')} fields across {self_nonnil_alias.get('comparison_captures', 'not recorded')} captures. Pointer words stay opaque; no host pointer dereference or numeric address equality is required.",
            f"- The full reused-stage runner then passed {self_nonnil_alias.get('full_suite_pascal_sessions', 'not recorded')} Pascal sessions, {self_nonnil_alias.get('full_suite_direct_comparison_executions_passed', 'not recorded')}/{self_nonnil_alias.get('full_suite_direct_comparison_executions', 'not recorded')} comparator executions across {self_nonnil_alias.get('full_suite_configured_routes', 'not recorded')} configured routes, and {self_nonnil_alias.get('integrated_fixtures_completed', 'not recorded')}/{self_nonnil_alias.get('integrated_fixtures_required', 'not recorded')} integrated fixtures; unexplained mismatches: {self_nonnil_alias.get('unexplained_mismatches', 'not recorded')}. This is not the E2-11 fresh-staging gate.",
            f"- Windows x64 build/CTest: {self_nonnil_alias.get('windows_ctest_passed', 'not recorded')}/{self_nonnil_alias.get('windows_ctest_total', 'not recorded')}; Android debug and androidTest builds: {self_nonnil_alias.get('android_builds_passed', 'not recorded')}/{self_nonnil_alias.get('android_builds_total', 'not recorded')}; device/emulator smoke: {'passed' if self_nonnil_alias.get('device_smoke_passed') else 'not run'}.",
            f"- Tested local source `{self_nonnil_alias.get('source_revision', 'not recorded')}` (tree `{self_nonnil_alias.get('source_tree_sha', 'not recorded')}`); published code checkpoint [`{self_nonnil_alias.get('published_source_commit', 'not yet published')}`](https://github.com/kerryhigh/zzt-port/commit/{self_nonnil_alias.get('published_source_commit', 'not-yet-published')}). Toolchain: {self_nonnil_alias.get('toolchain_summary', 'not recorded')}. [Evidence]({self_nonnil_alias.get('evidence', 'not recorded')}).",
        ])
    if forward_nonnil_alias:
        lines.extend([
            "",
            "## Latest E2-02 controlled forward non-nil alias differential",
            "",
            f"- `{forward_nonnil_alias.get('acceptance_case', 'E2-02-AC009')}` is complete as one finite case; E2-02 remains partial. Direct Pascal: {forward_nonnil_alias.get('direct_pascal_sessions_passed', 'not recorded')}/{forward_nonnil_alias.get('direct_pascal_sessions', 'not recorded')} fresh sessions repeat the normalized `.BRD` and state output, with each raw pointer word required nonzero and excluded from address equality.",
            f"- D/DP captures: BoardOpen {forward_nonnil_alias.get('board_open_fields_matched', 'not recorded')}/{forward_nonnil_alias.get('board_open_fields_total', 'not recorded')} fields and editor import {forward_nonnil_alias.get('editor_import_fields_matched', 'not recorded')}/{forward_nonnil_alias.get('editor_import_fields_total', 'not recorded')} fields per capture across {forward_nonnil_alias.get('comparison_captures', 'not recorded')} captures. Identities remain opaque; no DOS address is dereferenced.",
            f"- The full reused-stage runner passed {forward_nonnil_alias.get('full_suite_pascal_sessions', 'not recorded')} Pascal sessions, {forward_nonnil_alias.get('full_suite_direct_comparison_executions_passed', 'not recorded')}/{forward_nonnil_alias.get('full_suite_direct_comparison_executions', 'not recorded')} comparator executions across {forward_nonnil_alias.get('full_suite_configured_routes', 'not recorded')} configured routes, and {forward_nonnil_alias.get('integrated_fixtures_completed', 'not recorded')}/{forward_nonnil_alias.get('integrated_fixtures_required', 'not recorded')} integrated fixtures; unexplained mismatches: {forward_nonnil_alias.get('unexplained_mismatches', 'not recorded')}. Reused staging earns no E2-11 clean-staging credit.",
            f"- Windows x64 build/CTest: {forward_nonnil_alias.get('windows_ctest_passed', 'not recorded')}/{forward_nonnil_alias.get('windows_ctest_total', 'not recorded')}; Android debug and androidTest builds: {forward_nonnil_alias.get('android_builds_passed', 'not recorded')}/{forward_nonnil_alias.get('android_builds_total', 'not recorded')}; device/emulator smoke: {'passed' if forward_nonnil_alias.get('device_smoke_passed') else 'not run'}.",
            f"- Tested local source `{forward_nonnil_alias.get('source_revision', 'not recorded')}` (tree `{forward_nonnil_alias.get('source_tree_sha', 'not recorded')}`); published code checkpoint [`{forward_nonnil_alias.get('published_source_commit', 'not yet published')}`](https://github.com/kerryhigh/zzt-port/commit/{forward_nonnil_alias.get('published_source_commit', 'not-yet-published')}). Toolchain: {forward_nonnil_alias.get('toolchain_summary', 'not recorded')}. [Evidence]({forward_nonnil_alias.get('evidence', 'not recorded')}).",
        ])
    lines.extend(["", "Generated by `python tools/compatibility/generate_progress.py`. Do not edit this report manually.", ""])
    OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"Wrote {OUT.relative_to(ROOT)}: {closed}/11 blockers closed; {len(inv['acceptance_cases'])} finite checklist acceptance cases.")


if __name__ == "__main__":
    main()
