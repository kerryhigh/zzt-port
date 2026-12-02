#!/usr/bin/env python3
"""Validate and record one direct-Pascal .ZZT strict file-prefix shard."""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "tools/compatibility/serialization_fixture_manifest.json"
SOURCE_HASHES = ROOT / "tools/compatibility/reference_source_hashes.sha256"


def digest_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def committed_file_hash(revision: str, path: str) -> str:
    data = subprocess.check_output(["git", "show", f"{revision}:{path}"], cwd=ROOT)
    return digest_bytes(data)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("summary", help="build staging summary written by verify-sav-body-boundaries.ps1 -Format ZZT")
    parser.add_argument(
        "--evidence",
        default="tools/compatibility/evidence/2026-12-02-e2-02-pascal-zzt-file-prefix-shards.md",
    )
    args = parser.parse_args()

    summary_path = Path(args.summary)
    if not summary_path.is_absolute():
        summary_path = ROOT / summary_path
    summary = json.loads(summary_path.read_text(encoding="utf-8"))
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))

    if summary.get("scenario") != "supplemental E2-02 .ZZT WorldLoad prefix differential":
        raise ValueError("Summary is not the compiled-Pascal .ZZT WorldLoad prefix differential")
    if summary.get("format") != ".ZZT" or summary.get("matrixScope") != "consecutive_file_prefix_shard":
        raise ValueError("Only a bounded consecutive .ZZT file-prefix shard can be recorded")
    if summary.get("evidenceClass") != "D+DP":
        raise ValueError("Shard lacks direct Pascal and production comparison evidence")

    prefix_range = summary.get("prefixRange", {})
    first = prefix_range.get("firstBytes")
    last = prefix_range.get("lastBytes")
    cuts = summary.get("cuts", [])
    case_results = summary.get("caseResults", [])
    fixture_size = summary.get("sourceFixtureBytes", 0)
    case_count = last - first + 1 if isinstance(first, int) and isinstance(last, int) else 0
    if first < 0 or last >= fixture_size or case_count <= 0:
        raise ValueError("Shard range is outside the strict .ZZT file-prefix interval")
    if not prefix_range.get("consecutive") or cuts != list(range(first, last + 1)):
        raise ValueError("Shard cuts are not the exact consecutive range recorded in its summary")
    if summary.get("casesMatched") != case_count or summary.get("casesTotal") != case_count:
        raise ValueError("Not every configured prefix cut completed")
    if len(case_results) != case_count:
        raise ValueError("Per-cut result rows do not cover the declared shard range")
    for index, item in enumerate(case_results):
        source_loaded = item.get("sourceLoaded")
        production_result = item.get("productionResult")
        if (
            item.get("prefixBytes") != first + index
            or not isinstance(source_loaded, bool)
            or (production_result == 0) != source_loaded
            or item.get("comparableFieldsMatched") != 3385
        ):
            raise ValueError("One or more prefix rows lacks a matching load result and complete comparable state")
    if summary.get("comparableFieldsTotal") != case_count * 3385:
        raise ValueError("Comparable field denominator does not match the frozen capture schema")
    if (
        not summary.get("pascalFreshSessionCapturesIdentical")
        or summary.get("unexplainedDifferences") != 0
        or summary.get("blockerClosure") is not False
        or summary.get("acceptanceInventoryChanges") != 0
    ):
        raise ValueError("Captures differ, mismatches remain, or the run claims unauthorized closure")
    sessions = summary.get("dosboxSessions", [])
    if not sessions or any(s.get("failed") or not (s.get("markerObserved") or s.get("captureComplete")) for s in sessions):
        raise ValueError("One or more DOSBox-X sessions did not report successful completion")

    source_revision = summary.get("sourceRevision", "")
    if len(source_revision) != 40:
        raise ValueError("Engine source revision is missing or malformed")
    if committed_file_hash(source_revision, "third_party/reconstruction-of-zzt/SRC/GAME.PAS").lower() != summary.get("gamePasSha256", "").lower():
        raise ValueError("Reconstructed GAME.PAS hash does not match the recorded engine source revision")
    harness_revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    required_hashes = {
        "tools/pascal-compat/verify-sav-body-boundaries.ps1": summary.get("verificationScriptSha256"),
        "tools/pascal-compat/compare-sav-body-boundaries.js": summary.get("comparatorScriptSha256"),
        "tools/pascal-compat/SAVBODY.PAS": summary.get("pascalProbeSourceSha256"),
    }
    for path, expected in required_hashes.items():
        if not expected or committed_file_hash(harness_revision, path).lower() != expected.lower():
            raise ValueError(f"Committed verification harness {harness_revision} does not match the run: {path}")
    if digest_bytes(SOURCE_HASHES.read_bytes()).lower() != summary.get("sourceHashManifestSha256", "").lower():
        raise ValueError("Reference-source hash manifest changed since the oracle run")

    sweep = manifest.get("zzt_file_prefix_sweep")
    if sweep is None:
        sweep = {
            "format": ".ZZT",
            "prefix_start_inclusive": 0,
            "prefix_end_exclusive": fixture_size,
            "required_prefix_count": fixture_size,
            "source_fixture_bytes": fixture_size,
            "source_fixture_sha256": summary.get("sourceFixtureSha256"),
            "verified_shards": [],
            "acceptance_case_closure_credit": False,
            "clean_suite_credit": False,
            "integrated_replay_credit": False,
        }
    elif sweep.get("source_fixture_bytes") != fixture_size or sweep.get("source_fixture_sha256") != summary.get("sourceFixtureSha256"):
        raise ValueError("Shard source fixture differs from the first recorded source-produced .ZZT fixture")

    verified = sweep["verified_shards"]
    for existing in verified:
        existing_first = existing["prefix_range"]["first_bytes"]
        existing_last = existing["prefix_range"]["last_bytes"]
        if not (last < existing_first or first > existing_last):
            raise ValueError(f"Shard {first}..{last} overlaps recorded shard {existing_first}..{existing_last}")

    ordered_fixture_hashes = "\n".join(item["fixtureSha256"] for item in case_results).encode("ascii") + b"\n"
    shard = {
        "date": date.today().isoformat(),
        "result": "passed",
        "evidence_class": "D+DP",
        "prefix_range": {"first_bytes": first, "last_bytes": last, "consecutive": True},
        "cases_matched": case_count,
        "cases_total": case_count,
        "comparable_fields_matched": summary["comparableFieldsTotal"],
        "comparable_fields_total": summary["comparableFieldsTotal"],
        "comparable_fields_per_case": 3385,
        "excluded_field_per_case": "World.BoardLen[0] private internal board-buffer length",
        "prefix_bytes_verified": summary["prefixBytesVerified"],
        "generated_prefix_fixture_hashes_sha256": digest_bytes(ordered_fixture_hashes),
        "pascal_capture_sha256": summary["pascalFreshSessionCaptureSha256"],
        "pascal_captures_identical_across_fresh_sessions": True,
        "dosbox_x_sessions": len(sessions),
        "unexplained_differences": 0,
        "source_fixture_sha256": summary["sourceFixtureSha256"],
        "source_fixture_bytes": fixture_size,
        "source_revision": source_revision,
        "verification_harness_revision": harness_revision,
        "source_hash_manifest_sha256": summary["sourceHashManifestSha256"],
        "game_pas_sha256": summary["gamePasSha256"],
        "verification_script_sha256": summary["verificationScriptSha256"],
        "comparator_script_sha256": summary["comparatorScriptSha256"],
        "pascal_probe_source_sha256": summary["pascalProbeSourceSha256"],
        "turbo_pascal": summary["turboPascal"],
        "turbo_pascal_compiler_sha256": summary["turboPascalCompilerSha256"],
        "turbo_pascal_runtime_sha256": summary["turboPascalRuntimeSha256"],
        "dosbox_x_sha256": summary["dosboxSha256"],
        "production_wasm_harness_sha256": summary["wasmHarnessSha256"],
        "oracle_intervention": summary["oracleIntervention"],
        "acceptance_case_ids_relevant": summary.get("acceptanceCases", []),
        "acceptance_case_ids_added": [],
        "acceptance_case_closure_credit": False,
        "clean_suite_credit": False,
        "integrated_replay_credit": False,
        "evidence": args.evidence.replace("\\", "/"),
    }
    verified.append(shard)
    verified.sort(key=lambda item: item["prefix_range"]["first_bytes"])
    manifest["zzt_file_prefix_sweep"] = sweep
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(json.dumps({
        "recorded_range": [first, last],
        "cases_matched": case_count,
        "engine_source_revision": source_revision,
        "harness_revision": harness_revision,
        "verified_shards": len(verified),
        "closure_credit": False,
    }, indent=2))


if __name__ == "__main__":
    main()
