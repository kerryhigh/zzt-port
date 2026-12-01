from pathlib import Path
import sys

source = Path(sys.argv[1]).read_text(encoding="utf-8")
function_names = (
    "void zoo_stat_remove(",
    "void zoo_board_damage_stat(",
)

def extract_function(name: str) -> str:
    start = source.index(name)
    open_brace = source.index("{", start)
    depth = 0
    for index in range(open_brace, len(source)):
        if source[index] == "{":
            depth += 1
        elif source[index] == "}":
            depth -= 1
            if depth == 0:
                return source[start:index + 1]
    raise SystemExit(f"Could not find the end of {name}.")

Path(sys.argv[2]).write_text(
    "\n\n".join(extract_function(name) for name in function_names) + "\n",
    encoding="utf-8",
)
