from pathlib import Path
import sys


if len(sys.argv) != 3:
    raise SystemExit("Usage: extract_board_change.py zoo_game.c output.inc")

source = Path(sys.argv[1]).read_text(encoding="utf-8")
signature = "void zoo_board_change("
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
            Path(sys.argv[2]).write_text(source[start:index + 1] + "\n", encoding="utf-8")
            break
else:
    raise SystemExit("Could not find the end of zoo_board_change.")
