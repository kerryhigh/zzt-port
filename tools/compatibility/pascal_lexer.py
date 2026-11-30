"""Small source masker for Pascal inventory scans.

The frozen routine/branch inventories need source tokens, not keywords that
appear in Pascal comments or string literals. This preserves every character
position and newline so source line numbers remain stable.
"""


def pascal_lexical_kinds(source: str) -> list[str]:
    """Label each character as executable code, a comment, or a string."""
    kinds = ["code"] * len(source)
    index = 0
    brace_depth = 0
    paren_depth = 0
    line_comment = False
    string_literal = False

    while index < len(source):
        char = source[index]
        next_char = source[index + 1] if index + 1 < len(source) else ""

        if line_comment:
            if char == "\n":
                line_comment = False
            else:
                kinds[index] = "comment"
            index += 1
            continue

        if brace_depth:
            if char == "{":
                brace_depth += 1
            elif char == "}":
                brace_depth -= 1
            if char not in "\r\n":
                kinds[index] = "comment"
            index += 1
            continue

        if paren_depth:
            if char == "(" and next_char == "*":
                paren_depth += 1
                kinds[index] = kinds[index + 1] = "comment"
                index += 2
                continue
            if char == "*" and next_char == ")":
                paren_depth -= 1
                kinds[index] = kinds[index + 1] = "comment"
                index += 2
                continue
            if char not in "\r\n":
                kinds[index] = "comment"
            index += 1
            continue

        if string_literal:
            if char == "'" and next_char == "'":
                kinds[index] = kinds[index + 1] = "string"
                index += 2
                continue
            if char == "'":
                string_literal = False
            kinds[index] = "string"
            index += 1
            continue

        if char == "{":
            brace_depth = 1
            kinds[index] = "comment"
            index += 1
            continue
        if char == "(" and next_char == "*":
            paren_depth = 1
            kinds[index] = kinds[index + 1] = "comment"
            index += 2
            continue
        if char == "/" and next_char == "/":
            line_comment = True
            kinds[index] = kinds[index + 1] = "comment"
            index += 2
            continue
        if char == "'":
            string_literal = True
            kinds[index] = "string"
            index += 1
            continue

        index += 1

    return kinds


def mask_pascal_comments_and_strings(source: str) -> str:
    """Replace comments and quoted strings with spaces, preserving newlines."""
    kinds = pascal_lexical_kinds(source)
    return "".join(
        char if kind == "code" or char in "\r\n" else " "
        for char, kind in zip(source, kinds)
    )
