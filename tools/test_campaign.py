"""Regression checks for the evidence used in the validation record."""
import copy
import json
import unittest

import campaign
import symbolic


class CampaignTest(unittest.TestCase):
    def test_trial_rejects_incomplete_or_unrelated_failures(self):
        record = {"status": "Failure", "reason": "assertion failed"}
        case = {"suite": {"test_results": {"testOne()": record}}}
        self.assertEqual(campaign.classify(case, 1)[1], ["suite:testOne()"])
        for data, status in (({}, 1), (case, 0), (case, 2)):
            with self.assertRaises(ValueError):
                campaign.classify(data, status)
        for reason in ("OutOfGas", "timeout", "setUp failed", "failed to read", None):
            record["reason"] = reason
            with self.assertRaises(ValueError):
                campaign.classify(case, 1)

    def test_report_rejects_regressions_and_missing_edits(self):
        baseline = json.loads(campaign.REPORT.read_bytes())
        rows = copy.deepcopy(baseline)
        key = next(k for k, v in rows.items() if v.get("failures"))
        rows[key]["failures"] = []
        with self.assertRaisesRegex(ValueError, "Lost detection"):
            campaign.compare(rows, baseline)
        rows[key] = {"duplicate": "original"}
        with self.assertRaisesRegex(ValueError, "Executable changed or repeated") as error:
            campaign.compare(rows, baseline)
        self.assertIn(key, str(error.exception))
        del rows[key]
        with self.assertRaisesRegex(ValueError, "inventory"):
            campaign.compare(rows, baseline)

    def test_proofs_need_both_outcomes(self):
        proofs = [dict(name=f"check_{action}(uint96,uint96)", exitcode=0, num_paths=[5, 2, 0],
                       num_bounded_loops=0, num_models=0) for action in ("burn", "transfer")]
        report = {"exitcode": 0, "test_results": {"src/LedgerSymbolic.sol:LedgerSymbolic": proofs}}
        symbolic.validate(report)
        for counts in ([5, 1, 0], [5, 0, 0], [5, 2, 1]):
            proofs[0]["num_paths"] = counts
            with self.assertRaises(ValueError):
                symbolic.validate(report)
        proofs.pop()
        with self.assertRaisesRegex(ValueError, "Missing proof"):
            symbolic.validate(report)
