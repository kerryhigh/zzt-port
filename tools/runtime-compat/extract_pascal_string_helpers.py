from pathlib import Path
import sys

if len(sys.argv) != 3:
    raise SystemExit("Usage: extract_pascal_string_helpers.py zoo_game_io.c output.inc")

source = Path(sys.argv[1]).read_text(encoding="utf-8")

def extract_function(signature: str) -> str:
    name_index = source.index(signature)
    start = source.rfind("\n", 0, name_index) + 1
    open_brace = source.index("{", name_index)
    depth = 0
    for index in range(open_brace, len(source)):
        if source[index] == "{":
            depth += 1
        elif source[index] == "}":
            depth -= 1
            if depth == 0:
                return source[start:index + 1]
    raise SystemExit("Could not find function: " + signature)

functions = [
    extract_function("void zoo_io_pstring_assign_pascal("),
    extract_function("bool zoo_io_pstring_matches_pascal("),
    extract_function("void zoo_io_world_info_clear_pascal_strings("),
]
Path(sys.argv[2]).write_text("\n\n".join(functions) + "\n", encoding="utf-8")
