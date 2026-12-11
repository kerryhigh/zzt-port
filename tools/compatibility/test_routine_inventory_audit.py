"""Check that reused callback mappings cannot silently lose their evidence links."""

from __future__ import annotations

import contextlib
import copy
import io
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import audit_pascal_routine_inventory as audit


class CallbackMappingAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.inventory = json.loads(audit.INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.row_id = "E2-04-ROUTINE-ELEMENTS-ELEMENTOBJECTTOUCH"

    def check_inventory(self, mutation=None):
        inventory = copy.deepcopy(self.inventory)
        row = next(x for x in inventory["source_inventory"]["routines"] if x["id"] == self.row_id)
        if mutation:
            mutation(row)
        with tempfile.TemporaryDirectory() as directory:
            candidate = Path(directory) / "acceptance_inventory.json"
            candidate.write_text(json.dumps(inventory), encoding="utf-8")
            output = io.StringIO()
            with mock.patch.object(audit, "INVENTORY_PATH", candidate), contextlib.redirect_stdout(output):
                code = audit.main()
        return code, json.loads(output.getvalue())

    def test_current_inventory_passes(self):
        code, result = self.check_inventory()
        self.assertEqual(code, 0)
        self.assertGreaterEqual(result["reused_element_callback_mappings"], 21)
        self.assertEqual(result["element_callback_mapping_errors"], [])

    def test_rejects_wrong_callback(self):
        code, result = self.check_inventory(lambda row: row.update(callback_cross_reference="missing"))
        self.assertEqual(code, 1)
        self.assertTrue(any(self.row_id in error for error in result["element_callback_mapping_errors"]))

    def test_rejects_wrong_implementation(self):
        code, result = self.check_inventory(lambda row: row.update(callback_mapping_implementation="missing"))
        self.assertEqual(code, 1)
        self.assertTrue(any(self.row_id in error for error in result["element_callback_mapping_errors"]))

    def test_rejects_wrong_fixture(self):
        code, result = self.check_inventory(lambda row: row.update(callback_mapping_fixture="missing"))
        self.assertEqual(code, 1)
        self.assertTrue(any(self.row_id in error for error in result["element_callback_mapping_errors"]))

    def test_rejects_missing_oracle(self):
        code, result = self.check_inventory(lambda row: row.update(oracle_output=None))
        self.assertEqual(code, 1)
        self.assertTrue(any(self.row_id in error for error in result["element_callback_mapping_errors"]))

    def test_rejects_missing_direct_evidence(self):
        code, result = self.check_inventory(lambda row: row.update(evidence_class="P"))
        self.assertEqual(code, 1)
        self.assertTrue(any(self.row_id in error for error in result["element_callback_mapping_errors"]))


class ZztStartupAdapterAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.inventory = json.loads(audit.INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.row_ids = {
            "E2-01-ROUTINE-ZZT-GAMECONFIGURE",
            "E2-01-ROUTINE-ZZT-PARSEARGUMENTS",
        }

    def check_inventory(self, mutation=None):
        inventory = copy.deepcopy(self.inventory)
        rows = inventory["source_inventory"]["routines"]
        for row in rows:
            if row["id"] in self.row_ids and mutation:
                mutation(row)
        with tempfile.TemporaryDirectory() as directory:
            candidate = Path(directory) / "acceptance_inventory.json"
            candidate.write_text(json.dumps(inventory), encoding="utf-8")
            output = io.StringIO()
            with mock.patch.object(audit, "INVENTORY_PATH", candidate), contextlib.redirect_stdout(output):
                code = audit.main()
        return code, json.loads(output.getvalue())

    def test_current_inventory_classifies_both_startup_adapters_without_test_credit(self):
        code, result = self.check_inventory()
        self.assertEqual(code, 0)
        self.assertEqual(result["explicit_platform_startup_adapter_exclusions"], 2)
        self.assertEqual(result["startup_adapter_exclusion_errors"], [])
        self.assertEqual(result["scope_mapping_still_required"], 33)

    def test_rejects_missing_exclusion_reason(self):
        code, result = self.check_inventory(lambda row: row.update(exclusion_reason=""))
        self.assertEqual(code, 1)
        self.assertTrue(result["startup_adapter_exclusion_errors"])

    def test_rejects_missing_or_non_source_evidence(self):
        code, result = self.check_inventory(lambda row: row.update(evidence_class="D"))
        self.assertEqual(code, 1)
        self.assertTrue(result["startup_adapter_exclusion_errors"])

    def test_rejects_claimed_production_oracle_credit(self):
        code, result = self.check_inventory(lambda row: row.update(test_fixture=["invented-test"]))
        self.assertEqual(code, 1)
        self.assertTrue(result["startup_adapter_exclusion_errors"])


class TitleRoutineMappingAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.inventory = json.loads(audit.INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.routines = {
            row["id"]: row for row in cls.inventory["source_inventory"]["routines"]
        }
        cls.branches = {
            row["id"]: row for row in cls.inventory["source_inventory"]["pascal_branch_sites"]
        }
        cls.evidence_path = (
            "tools/compatibility/evidence/2026-12-11-e2-03-title-routine-mappings.md"
        )

    def test_title_routine_mappings_resolve_and_keep_partial_scope(self):
        expected = {
            "E2-03-ROUTINE-GAME-GAMETITLELOOP",
            "E2-03-ROUTINE-GAME-GAMEWORLDLOAD",
        }
        self.assertTrue(expected.issubset(self.routines))
        for row_id in expected:
            row = self.routines[row_id]
            self.assertTrue({"D", "DP", "S"}.issubset(set(row["evidence_class"].split("+"))))
            self.assertIn("partial", row["scope_status"])
            for implementation in row["production_implementation"]:
                relative_path, symbol = implementation.rsplit("::", 1)
                source_path = audit.ROOT / relative_path
                self.assertTrue(source_path.is_file(), implementation)
                source = source_path.read_text(encoding="utf-8")
                self.assertRegex(source, rf"\b{symbol}\s*\(")
            for path in row["test_fixture"] + row["oracle_output"]:
                self.assertTrue((audit.ROOT / path).is_file(), path)
        correction = self.inventory["source_inventory_mapping_correction_23"]
        self.assertEqual(correction["acceptance_case_count"], 59)
        self.assertEqual(correction["acceptance_case_ids_changed"], [])
        self.assertEqual(correction["new_direct_pascal_sessions"], 0)
        self.assertEqual(correction["new_direct_differential_comparisons"], 0)
        self.assertFalse(correction["acceptance_closure_credit"])

    def test_title_transition_rows_remain_partial(self):
        expected = {
            "E2-03-BR-GAME-1619",
            "E2-03-BR-GAME-1621",
            "E2-03-BR-GAME-1628",
            "E2-03-BR-GAME-1630",
            "E2-03-BR-GAME-1636",
            "E2-03-BR-GAME-1642",
            "E2-03-BR-GAME-1660",
            "E2-03-BR-GAME-1678",
        }
        self.assertTrue(expected.issubset(self.branches))
        for row_id in expected:
            row = self.branches[row_id]
            self.assertEqual(row["scope_status"], "shared_transition_mapping_partial")
            self.assertTrue({"D", "DP", "S"}.issubset(set(row["evidence_class"].split("+"))))
        self.assertEqual(
            self.branches["E2-03-BR-GAME-1650"]["verification_result"], "unclassified"
        )

    def test_world_selector_branches_are_explicit_adapter_exclusions(self):
        expected = {
            "E2-03-BR-GAME-0837",
            "E2-03-BR-GAME-0845",
            "E2-03-BR-GAME-0848",
            "E2-03-BR-GAME-0849",
            "E2-03-BR-GAME-0861",
            "E2-03-BR-GAME-0863",
        }
        self.assertTrue(expected.issubset(self.branches))
        for row_id in expected:
            row = self.branches[row_id]
            self.assertEqual(row["scope_status"], "excluded_platform_file_selector_adapter")
            self.assertEqual(row["evidence_class"], "S")
            self.assertEqual(row["verification_result"], "scope_excluded_source_review_only")
            self.assertTrue(row["exclusion_reason"])
            self.assertIn(self.evidence_path, row["exclusion_evidence"])


if __name__ == "__main__":
    unittest.main()
