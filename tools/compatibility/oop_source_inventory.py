"""Finite source enumerators for dynamic ZZT-OOP argument and error tokens."""

from __future__ import annotations

import re
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SOURCE_ROOT = ROOT / "third_party/reconstruction-of-zzt/SRC"
ROUTINE_RE = re.compile(r"^\s*(?:procedure|function)\s+([A-Za-z][A-Za-z0-9_]*)", re.I)
ELEMENT_NAME_RE = re.compile(r"ElementDefs\[(\d+)\]\.Name\s*:=\s*'([^']*)'\s*;", re.I)
OOP_ERROR_RE = re.compile(r"OopError\s*\(\s*statId\s*,\s*'([^']*)'", re.I)
COLOR_ARRAY_RE = re.compile(r"ColorNames\s*:\s*array[^=]*=\s*\((.*?)\)\s*;", re.I | re.S)
STRING_RE = re.compile(r"'([^']*)'")
MAX_ELEMENT_RE = re.compile(r"\bMAX_ELEMENT\s*=\s*(\d+)\s*;", re.I)
WORD_NORMALIZE_RE = re.compile(r"[^A-Za-z0-9]")


def _source(unit: str) -> tuple[str, list[str], str]:
    text = (SOURCE_ROOT / unit).read_text(encoding="latin-1")
    return text, text.splitlines(), f"third_party/reconstruction-of-zzt/SRC/{unit}"


def _line_of(lines: list[str], contains: str) -> int:
    matches = [index for index, line in enumerate(lines, 1) if contains in line]
    if len(matches) != 1:
        raise ValueError(f"Expected one source line containing {contains!r}; found {len(matches)}")
    return matches[0]


def normalize_pascal_word(value: str) -> str:
    """Mirror OopStringToWord's ASCII alphanumeric uppercase result."""
    return WORD_NORMALIZE_RE.sub("", value).upper()


def static_oop_word_records() -> list[dict]:
    """Enumerate literal OopWord comparisons across OOP.PAS."""
    text, lines, relative = _source("OOP.PAS")
    current = "<unit>"
    occurrences: dict[str, list[dict]] = defaultdict(list)
    for number, line in enumerate(lines, 1):
        match = ROUTINE_RE.match(line)
        if match:
            current = match.group(1)
        for word in re.findall(r"\bOopWord\s*=\s*'([^']+)'", line, re.I):
            upper = word.upper()
            occurrences[upper].append({
                "word": upper,
                "source_location": f"{relative}:{number}",
                "routine": current,
                "source_text": line.strip(),
            })
    return [
        {
            "id": f"E2-05-OOP-WORD-{word}",
            "blocker": "E2-05",
            "kind": "oop_command_condition_direction_or_tile_word",
            "word": word,
            "source_occurrences": locations,
            "evidence_class": None,
            "test_fixture": [],
            "verification_result": "unclassified",
        }
        for word, locations in sorted(occurrences.items())
    ]


def static_oop_alias_records() -> list[dict]:
    """Enumerate source lines that accept more than one literal word."""
    _, lines, relative = _source("OOP.PAS")
    current = "<unit>"
    records = []
    for number, line in enumerate(lines, 1):
        match = ROUTINE_RE.match(line)
        if match:
            current = match.group(1)
        words = re.findall(r"\bOopWord\s*=\s*'([^']+)'", line, re.I)
        if len(words) > 1:
            records.append({
                "id": f"E2-05-OOP-ALIAS-{number:04d}",
                "blocker": "E2-05",
                "kind": "oop_alias_group",
                "words": [word.upper() for word in words],
                "source_location": f"{relative}:{number}",
                "routine": current,
                "source_text": line.strip(),
                "evidence_class": None,
                "test_fixture": [],
                "verification_result": "unclassified",
            })
    return records


def dynamic_oop_word_records() -> list[dict]:
    """Enumerate the finite table-driven words and special #BIND selectors."""
    element_text, element_lines, element_relative = _source("ELEMENTS.PAS")
    game_text, game_lines, game_relative = _source("GAME.PAS")
    oop_text, oop_lines, oop_relative = _source("OOP.PAS")
    gamevars_text, _, _ = _source("GAMEVARS.PAS")

    max_match = MAX_ELEMENT_RE.search(gamevars_text)
    if not max_match:
        raise ValueError("Could not read MAX_ELEMENT from GAMEVARS.PAS")
    max_element = int(max_match.group(1))

    name_assignments: dict[int, tuple[str, int, str]] = {}
    for number, line in enumerate(element_lines, 1):
        match = ELEMENT_NAME_RE.search(line)
        if match:
            element_id, name = int(match.group(1)), match.group(2)
            if element_id in name_assignments:
                raise ValueError(f"Duplicate ElementDefs[{element_id}].Name assignment")
            name_assignments[element_id] = (name, number, line.strip())
    default_name_matches = [
        index for index, line in enumerate(element_lines, 1)
        if re.match(r"\s*Name\s*:=\s*''\s*;", line, re.I)
    ]
    if len(default_name_matches) != 1:
        raise ValueError(f"Expected one default element Name initialization; found {len(default_name_matches)}")
    default_name_line = default_name_matches[0]
    element_parser_line = _line_of(oop_lines, "if OopWord = OopStringToWord(ElementDefs[i].Name) then begin")
    element_records: list[dict] = []
    for element_id in range(max_element + 1):
        name, name_line, name_text = name_assignments.get(element_id, ("", default_name_line, "Name := '';"))
        token = normalize_pascal_word(name)
        record = {
            "id": f"E2-05-OOP-TILE-ID-{element_id:02d}",
            "blocker": "E2-05",
            "kind": "oop_tile_element_token",
            "element_id": element_id,
            "name": name,
            "word": token,
            "source_occurrences": [
                {
                    "source_location": f"{element_relative}:{name_line}",
                    "routine": "InitElementDefs",
                    "source_text": name_text,
                },
                {
                    "source_location": f"{oop_relative}:{element_parser_line}",
                    "routine": "OopParseTile",
                    "source_text": oop_lines[element_parser_line - 1].strip(),
                },
            ],
            "evidence_class": None,
            "test_fixture": [],
            "verification_result": "unclassified",
        }
        if not token:
            record["scope_status"] = "excluded_empty_normalized_element_name"
            record["scope_resolution"] = (
                "The element table initializes this entry to an empty name and OopStringToWord produces no token; "
                "the OOPANY probe reports this ID as SKIP."
            )
        element_records.append(record)

    color_match = COLOR_ARRAY_RE.search(game_text)
    if not color_match:
        raise ValueError("Could not read the ColorNames array from GAME.PAS")
    colors = [match.group(1) for match in STRING_RE.finditer(color_match.group(1))]
    if len(colors) != 7:
        raise ValueError(f"Expected seven ColorNames entries, got {len(colors)}")
    color_declaration_line = _line_of(game_lines, "ColorNames: array[1 .. 7]")
    color_parser_line = _line_of(oop_lines, "if OopWord = OopStringToWord(ColorNames[i]) then begin")
    color_records = []
    for index, name in enumerate(colors, 1):
        token = normalize_pascal_word(name)
        color_records.append({
            "id": f"E2-05-OOP-COLOR-{token}",
            "blocker": "E2-05",
            "kind": "oop_tile_color_token",
            "color_index": index,
            "name": name,
            "word": token,
            "source_occurrences": [
                {
                    "source_location": f"{game_relative}:{color_declaration_line}",
                    "routine": "ColorNames",
                    "source_text": game_lines[color_declaration_line - 1].strip(),
                },
                {
                    "source_location": f"{oop_relative}:{color_parser_line}",
                    "routine": "OopParseTile",
                    "source_text": oop_lines[color_parser_line - 1].strip(),
                },
            ],
            "evidence_class": None,
            "test_fixture": [],
            "verification_result": "unclassified",
        })

    selector_start = next(i for i, line in enumerate(oop_lines) if re.match(r"\s*function\s+OopIterateStat\b", line, re.I))
    selector_end = next(
        (i for i in range(selector_start + 1, len(oop_lines)) if ROUTINE_RE.match(oop_lines[i])),
        len(oop_lines),
    )
    selector_records = []
    for number in range(selector_start, selector_end):
        line = oop_lines[number]
        match = re.search(r"\blookup\s*=\s*'([^']+)'", line, re.I)
        if not match:
            continue
        token = match.group(1).upper()
        selector_records.append({
            "id": f"E2-05-OOP-BIND-SELECTOR-{token}",
            "blocker": "E2-05",
            "kind": "oop_bind_selector",
            "word": token,
            "source_occurrences": [{
                "source_location": f"{oop_relative}:{number + 1}",
                "routine": "OopIterateStat",
                "source_text": line.strip(),
            }],
            "evidence_class": None,
            "test_fixture": [],
            "verification_result": "unclassified",
        })

    expected_selectors = {"ALL", "OTHERS", "SELF"}
    if {item["word"] for item in selector_records} != expected_selectors:
        raise ValueError("OopIterateStat special selector set changed; review the finite E2-05 inventory")
    return element_records + color_records + selector_records


_ERROR_SITE_IDS = {
    ("OopReadDirection", "Bad direction"): (
        "READ-DIRECTION", "OopReadDirection receives a direction word OopParseDirection rejects.",
        ["zoo_oop_read_direction", "zoo_oop_error"],
    ),
    ("OopCheckCondition", "Bad object kind"): (
        "OBJECT-KIND", "#IF ANY is followed by a tile name OopParseTile does not recognize.",
        ["zoo_oop_check_condition", "zoo_oop_parse_tile", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad direction"): (
        "DIRECTION-ARGUMENT", "A command direction argument is rejected by OopParseDirection.",
        ["zoo_oop_execute", "zoo_oop_read_direction", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad #BECOME"): (
        "BECOME-TILE", "#BECOME is followed by a word OopParseTile does not recognize.",
        ["zoo_oop_execute", "zoo_oop_parse_tile", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad #PUT", 1): (
        "PUT-ZERO-DIRECTION", "#PUT receives a zero direction vector.",
        ["zoo_oop_execute", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad #PUT", 2): (
        "PUT-TILE", "#PUT receives an unrecognized tile after a valid direction.",
        ["zoo_oop_execute", "zoo_oop_parse_tile", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad #CHANGE", 1): (
        "CHANGE-SOURCE-TILE", "#CHANGE receives an unrecognized source tile.",
        ["zoo_oop_execute", "zoo_oop_parse_tile", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad #CHANGE", 2): (
        "CHANGE-DESTINATION-TILE", "#CHANGE receives an unrecognized destination tile.",
        ["zoo_oop_execute", "zoo_oop_parse_tile", "zoo_oop_error"],
    ),
    ("OopExecute", "Bad command ", "prefix"): (
        "UNKNOWN-COMMAND", "An unrecognized command word reaches the Bad command fallback.",
        ["zoo_oop_execute", "zoo_oop_error"],
    ),
}


def parser_error_records() -> list[dict]:
    """Enumerate every OopError call site without inferring its expected output."""
    _, lines, relative = _source("OOP.PAS")
    current = "<unit>"
    seen: dict[tuple[str, str], int] = defaultdict(int)
    records = []
    for number, line in enumerate(lines, 1):
        routine_match = ROUTINE_RE.match(line)
        if routine_match:
            current = routine_match.group(1)
        match = OOP_ERROR_RE.search(line)
        if not match:
            continue
        message = match.group(1)
        base = (current, message)
        seen[base] += 1
        key = (current, message, seen[base]) if (current, message, seen[base]) in _ERROR_SITE_IDS else (current, message)
        if key not in _ERROR_SITE_IDS:
            key = (current, message, "prefix") if message.endswith(" ") else key
        if key not in _ERROR_SITE_IDS:
            raise ValueError(f"Unenumerated OopError call at {relative}:{number}: {line.strip()}")
        suffix, trigger, production_symbols = _ERROR_SITE_IDS[key]
        records.append({
            "id": f"E2-05-OOP-ERROR-{suffix}",
            "blocker": "E2-05",
            "kind": "oop_parser_error_path",
            "error_message_prefix": message,
            "trigger": trigger,
            "routine": current,
            "source_location": f"{relative}:{number}",
            "source_text": line.strip(),
            "production_implementation": [
                f"third_party/libzoo/src/libzoo/zoo_oop.c::{symbol}"
                for symbol in production_symbols
            ],
            "test_fixture": [],
            "oracle_output": None,
            "evidence_class": None,
            "verification_result": "unclassified",
        })
    return records


def expected_dynamic_oop_inventory() -> tuple[list[dict], list[dict]]:
    return dynamic_oop_word_records(), parser_error_records()
