"""Focused regression checks for the source-inventory Pascal lexer."""

from __future__ import annotations

import sys
import re
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pascal_lexer import mask_pascal_comments_and_strings, pascal_lexical_kinds


class PascalMaskTests(unittest.TestCase):
    def assert_mask_preserves_positions(self, source: str, masked: str) -> None:
        self.assertEqual(len(source), len(masked))
        self.assertEqual(source.count("\n"), masked.count("\n"))

    def test_brace_and_nested_paren_comments_are_masked(self) -> None:
        source = "if Live then { for comment } begin (* while (* case *) *) end;"
        masked = mask_pascal_comments_and_strings(source)
        self.assertIn("if Live then", masked)
        self.assertIn("begin", masked)
        self.assertNotRegex(masked, r"\b(for|while|case)\b")
        self.assert_mask_preserves_positions(source, masked)
        self.assertEqual(pascal_lexical_kinds(source)[source.index("for")], "comment")

    def test_line_comment_is_masked_without_erasing_newline(self) -> None:
        source = "if Live then begin // repeat while\nend;"
        masked = mask_pascal_comments_and_strings(source)
        self.assertEqual(masked.count("\n"), 1)
        self.assertNotRegex(masked, r"\b(repeat|while)\b")
        self.assertIn("end;", masked)
        self.assert_mask_preserves_positions(source, masked)

    def test_strings_and_doubled_quotes_are_masked(self) -> None:
        source = "Write('for it''s not code: if'); if Live then Done;"
        masked = mask_pascal_comments_and_strings(source)
        self.assertEqual(len(list(re.finditer(r"\bif\b", masked, re.I))), 1)
        self.assertIn("Done", masked)
        self.assert_mask_preserves_positions(source, masked)
        self.assertEqual(pascal_lexical_kinds(source)[source.index("for")], "string")

    def test_comment_markers_inside_string_are_not_comments(self) -> None:
        source = "Write('(* if *) // for'); while Ready do Tick;"
        masked = mask_pascal_comments_and_strings(source)
        self.assertEqual(len(list(re.finditer(r"\bwhile\b", masked, re.I))), 1)
        self.assert_mask_preserves_positions(source, masked)


if __name__ == "__main__":
    unittest.main()
