from pathlib import Path
import sys


if len(sys.argv) != 3:
    raise SystemExit("Usage: extract_board_create.py zoo_game.c output.inc")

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
    raise SystemExit(f"Could not find the end of {signature}.")


tile_constants = """static const zoo_tile zoo_board_tile_edge = {ZOO_E_BOARD_EDGE, 0x00};
static const zoo_tile zoo_board_tile_border = {ZOO_E_NORMAL, 0x0E};"""
functions = [
    extract_function("void zoo_board_data_heap_reset("),
    extract_function("void zoo_board_create("),
]
Path(sys.argv[2]).write_text(tile_constants + "\n\n" + "\n\n".join(functions) + "\n", encoding="utf-8")
