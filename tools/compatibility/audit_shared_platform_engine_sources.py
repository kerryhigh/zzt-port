"""Verify Android and Windows build the same semantic LibZoo and share fixtures."""

from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
ANDROID_CMAKE = ROOT / "app/src/main/cpp/CMakeLists.txt"
WINDOWS_CMAKE = ROOT / "windows/CMakeLists.txt"
LIBZOO = ROOT / "third_party/libzoo"


def fail(message: str) -> None:
    raise ValueError(message)


def cmake_block(text: str, expression: str, label: str) -> str:
    match = re.search(expression, text, re.IGNORECASE | re.DOTALL)
    if not match:
        fail(f"could not locate {label} in CMake source")
    return match.group(1)


def main() -> int:
    android_text = ANDROID_CMAKE.read_text(encoding="utf-8")
    windows_text = WINDOWS_CMAKE.read_text(encoding="utf-8")

    android_core = {
        path.name
        for path in (LIBZOO / "src/libzoo").rglob("*.c")
        if path.name != "zoo_oop_label_cache.c"
    }
    windows_sources = cmake_block(
        windows_text, r"set\(LIBZOO_SOURCES(.*?)\n\)", "Windows LIBZOO_SOURCES"
    )
    windows_core = set(
        re.findall(r"\$\{LIBZOO\}/src/libzoo/([^\s)]+\.c)", windows_sources)
    )
    if android_core != windows_core:
        fail(
            "platform LibZoo core source sets differ: "
            f"Android-only={sorted(android_core - windows_core)}, "
            f"Windows-only={sorted(windows_core - android_core)}"
        )

    android_ui = {
        path.name
        for path in (LIBZOO / "src/ui").rglob("*.c")
        if path.name not in {"zoo_ui_debug.c", "zoo_ui_osk.c"}
    }
    windows_ui = set(
        re.findall(r"\$\{LIBZOO\}/src/ui/([^\s)]+\.c)", windows_sources)
    )
    android_ui_only = android_ui - windows_ui
    windows_ui_only = windows_ui - android_ui
    if android_ui_only != {"zoo_sidebar_slim.c"} or windows_ui_only:
        fail(
            "platform LibZoo UI differences changed without review: "
            f"Android-only={sorted(android_ui_only)}, "
            f"Windows-only={sorted(windows_ui_only)}"
        )

    android_definitions = set(
        re.findall(
            r"^\s*(ZOO_[A-Z0-9_]+)\s*$",
            cmake_block(
                android_text,
                r"target_compile_definitions\(zztengine PRIVATE(.*?)\)",
                "Android engine compile definitions",
            ),
            re.MULTILINE,
        )
    )
    windows_definitions = set(
        re.findall(
            r"^\s*(ZOO_[A-Z0-9_]+)\s*$",
            cmake_block(
                windows_text,
                r"target_compile_definitions\(zzt_core PRIVATE(.*?)\)",
                "Windows engine compile definitions",
            ),
            re.MULTILINE,
        )
    )
    if android_definitions != windows_definitions:
        fail(
            "platform LibZoo compile definitions differ: "
            f"Android={sorted(android_definitions)}, Windows={sorted(windows_definitions)}"
        )

    generated_token_path = "src/libzoo/zoo_oop_token.tok"
    if (
        "tools/tok2c.py" not in android_text
        or "tools/tok2c.py" not in windows_text
        or generated_token_path not in android_text
        or generated_token_path not in windows_text
        or '#include "libzoo/zoo_oop_token.c"' not in (LIBZOO / "src/libzoo/zoo_oop.c").read_text(encoding="utf-8")
    ):
        fail("platforms do not share the same generated OOP token source")

    manifest_path = ROOT / "tools/compatibility/integrated_replay_fixture_manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    f01 = next((row for row in manifest["fixtures"] if row.get("id") == "E2-10-F01"), None)
    if not f01 or f01.get("test_fixture") != "third_party/reconstruction-of-zzt/RES/DEMO.ZZT":
        fail("F01 does not identify the canonical reconstructed Pascal DEMO.ZZT fixture")
    canonical_demo = ROOT / f01["test_fixture"]
    android_demo = ROOT / "app/src/main/assets/DEMO.ZZT"
    canonical_hash = hashlib.sha256(canonical_demo.read_bytes()).hexdigest()
    android_hash = hashlib.sha256(android_demo.read_bytes()).hexdigest()
    if canonical_hash != android_hash:
        fail(f"Android DEMO.ZZT differs from canonical fixture: {android_hash} != {canonical_hash}")
    if "../app/src/main/assets/DEMO.ZZT" not in windows_text:
        fail("Windows engine smoke test does not use the Android-shared DEMO.ZZT asset")

    pascal_runner = ROOT / "tools/pascal-compat/verify.ps1"
    runtime_runner = ROOT / "tools/runtime-compat/verify.ps1"
    if not pascal_runner.is_file() or not runtime_runner.is_file():
        fail("canonical Pascal or shared-engine compatibility runner is missing")

    result = {
        "audit": "shared_platform_engine_sources",
        "result": "passed",
        "libzoo_core_sources_matched": len(android_core),
        "libzoo_core_source_names": sorted(android_core),
        "libzoo_ui_sources_common": len(android_ui & windows_ui),
        "android_presentation_adapter_only": sorted(android_ui_only),
        "windows_presentation_adapter_only": sorted(windows_ui_only),
        "shared_engine_compile_definitions": sorted(android_definitions),
        "generated_oop_token_source_shared": True,
        "canonical_f01_fixture": f01["test_fixture"],
        "android_demo_asset_sha256": android_hash,
        "windows_smoke_uses_android_demo_asset": True,
        "canonical_pascal_runner": pascal_runner.relative_to(ROOT).as_posix(),
        "canonical_runtime_runner": runtime_runner.relative_to(ROOT).as_posix(),
        "integrated_fixture_manifest": manifest_path.relative_to(ROOT).as_posix(),
        "platform_adapters_remain_separate": [
            "app/src/main/cpp/native-lib.c",
            "app/src/main/cpp/zzt_sound_pcm.c",
            "windows/win32_frontend.c",
            "windows/win32_io.c",
            "windows/sharp_bilinear.c",
        ],
    }
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as error:
        print(json.dumps({"audit": "shared_platform_engine_sources", "result": "failed", "error": str(error)}, indent=2))
        raise SystemExit(1)
