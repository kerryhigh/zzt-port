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
        self.assertEqual(result["scope_mapping_still_required"], 49)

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


if __name__ == "__main__":
    unittest.main()
