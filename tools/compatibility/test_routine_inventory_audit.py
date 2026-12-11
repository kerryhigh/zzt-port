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
        self.assertEqual(result["scope_mapping_still_required"], 28)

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


class CopyStatDataToTextWindowAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.inventory = json.loads(audit.INVENTORY_PATH.read_text(encoding="utf-8"))

    def test_current_copy_stat_data_mapping_has_d_dp_and_partial_limits(self):
        source = self.inventory["source_inventory"]
        routines = {row["id"]: row for row in source["routines"]}
        branches = {row["id"]: row for row in source["pascal_branch_sites"]}
        row = routines["E2-03-ROUTINE-GAME-COPYSTATDATATOTEXTWINDOW"]
        self.assertEqual(row["evidence_class"], "D+DP+P+S")
        self.assertEqual(row["oracle_output"].split(" ", 1)[0],
                         "tools/pascal-compat/oracle-outputs/EDTCOPY.OUT")
        self.assertIn("partial", row["scope_status"])
        self.assertEqual(row["production_implementation"], [
            "third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_copy_stat_data_to_window",
            "third_party/libzoo/src/libzoo/zoo_window.c::zoo_window_append_pascal_bytes",
        ])
        for fixture in row["test_fixture"]:
            fixture_path = fixture.split("::", 1)[0]
            self.assertTrue((audit.ROOT / fixture_path).is_file(), fixture)
        for branch_id in ("E2-03-BR-GAME-0885", "E2-03-BR-GAME-0887"):
            branch = branches[branch_id]
            self.assertEqual(branch["evidence_class"], "D+DP")
            self.assertIn("matched", branch["verification_result"])
            for fixture in branch["test_fixture"]:
                self.assertTrue((audit.ROOT / fixture).is_file(), fixture)
        correction = self.inventory["source_inventory_mapping_correction_26"]
        self.assertEqual(correction["acceptance_case_count"], 59)
        self.assertEqual(correction["acceptance_case_ids_changed"], [])
        self.assertEqual(correction["new_direct_pascal_sessions"], 2)
        self.assertEqual(correction["new_direct_differential_comparisons"], 1)
        self.assertEqual(correction["direct_pascal_cases_matched"], "8/8")
        self.assertEqual(correction["direct_differential_fields_matched"], "139/139")
        self.assertEqual(correction["unexplained_mismatches"], 0)
        self.assertFalse(correction["acceptance_closure_credit"])


class GameDebugPromptMappingAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.inventory = json.loads(audit.INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.routines = {
            row["id"]: row for row in cls.inventory["source_inventory"]["routines"]
        }

    def test_debug_prompt_mapping_resolves_evidence_and_stays_partial(self):
        row = self.routines["E2-03-ROUTINE-GAME-GAMEDEBUGPROMPT"]
        self.assertTrue({"D", "DP", "P", "S"}.issubset(set(row["evidence_class"].split("+"))))
        self.assertIn("partial", row["scope_status"])
        self.assertTrue(row["verification_result"].startswith("Current DebugPromptOnly focus rerun passed"))
        for implementation in row["production_implementation"]:
            relative_path, symbols = implementation.rsplit("::", 1)
            source = (audit.ROOT / relative_path).read_text(encoding="utf-8")
            for symbol in symbols.split("/"):
                self.assertRegex(source, rf"\b{symbol}\s*\(")
        for fixture in row["test_fixture"]:
            self.assertTrue((audit.ROOT / fixture).is_file(), fixture)
        for output in row["oracle_output"]["files"]:
            self.assertTrue((audit.ROOT / output["path"]).is_file(), output["path"])
        self.assertTrue(
            (audit.ROOT / row["mapping_evidence"]).is_file(), row["mapping_evidence"]
        )

    def test_debug_prompt_mapping_correction_does_not_close_acceptance(self):
        correction = self.inventory["source_inventory_mapping_correction_24"]
        self.assertEqual(correction["revision"], "engine-2.0-initial-freeze-correction-31")
        self.assertEqual(correction["acceptance_case_count"], 59)
        self.assertEqual(correction["acceptance_case_ids_changed"], [])
        self.assertEqual(correction["new_direct_pascal_sessions"], 8)
        self.assertEqual(correction["new_direct_differential_comparisons"], 4)
        self.assertEqual(correction["routine_specific_comparison"], "16/16 command routes; 4000/4000 state fields")
        self.assertFalse(correction["acceptance_closure_credit"])
        self.assertEqual(correction["integrated_fixture_credit"], 0)
        self.assertFalse(correction["clean_suite_credit"])
        self.assertFalse(correction["blocker_closure_credit"])


class TransitionDrawingRoutineMappingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.inventory = json.loads(audit.INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.routines = {
            row["id"]: row for row in cls.inventory["source_inventory"]["routines"]
        }
        cls.row_ids = {
            "E2-03-ROUTINE-GAME-TRANSITIONDRAWTOFILL",
            "E2-03-ROUTINE-GAME-TRANSITIONDRAWTOBOARD",
            "E2-03-ROUTINE-GAME-TRANSITIONDRAWBOARDCHANGE",
        }

    def test_transition_routine_rows_link_current_production_and_oracle(self):
        self.assertTrue(self.row_ids.issubset(self.routines))
        for row_id in self.row_ids:
            row = self.routines[row_id]
            self.assertTrue({"D", "DP", "S"}.issubset(set(row["evidence_class"].split("+"))))
            self.assertIn("partial", row["scope_status"])
            for implementation in row["production_implementation"]:
                relative_path, symbols = implementation.rsplit("::", 1)
                source = (audit.ROOT / relative_path).read_text(encoding="utf-8")
                for symbol in symbols.split("/"):
                    self.assertRegex(source, rf"\b{symbol}\s*\(")
            for fixture in row["test_fixture"]:
                self.assertTrue((audit.ROOT / fixture).is_file(), fixture)
            for output in row["oracle_output"]["files"]:
                self.assertTrue((audit.ROOT / output["path"]).is_file(), output["path"])
            self.assertTrue((audit.ROOT / row["mapping_evidence"]).is_file())

    def test_transition_mapping_reuses_frozen_scope_without_closing_cases(self):
        correction = self.inventory["source_inventory_mapping_correction_25"]
        self.assertEqual(correction["revision"], "engine-2.0-initial-freeze-correction-32")
        self.assertEqual(correction["acceptance_case_count"], 59)
        self.assertEqual(correction["acceptance_case_ids_changed"], [])
        self.assertEqual(correction["new_direct_pascal_sessions"], 2)
        self.assertEqual(correction["new_direct_differential_comparisons"], 1)
        self.assertEqual(correction["current_tree_routes_matched"], "2/2")
        self.assertEqual(correction["current_tree_ordered_cell_writes_matched"], "4670/4670")
        self.assertEqual(correction["current_tree_event_fields_matched"], "18680/18680")
        self.assertFalse(correction["acceptance_closure_credit"])
        self.assertEqual(correction["integrated_fixture_credit"], 0)
        self.assertFalse(correction["clean_suite_credit"])
        self.assertFalse(correction["blocker_closure_credit"])

if __name__ == "__main__":
    unittest.main()
