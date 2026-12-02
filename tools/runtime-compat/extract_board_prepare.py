from pathlib import Path
import sys


if len(sys.argv) != 3:
    raise SystemExit("Usage: python extract_board_prepare.py zoo_game.c output.inc")

source = Path(sys.argv[1]).read_text(encoding="utf-8")
signatures = ["bool zoo_board_prepare_tile_for_placement("]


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


Path(sys.argv[2]).write_text(
    "\n\n".join(extract_function(signature) for signature in signatures) + "\n",
    encoding="utf-8",
)
