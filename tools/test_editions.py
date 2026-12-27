"""Reconcile the two reader-facing tables and README with the historical CSV."""
import csv
import re
import unittest
from collections import Counter
from datetime import date, datetime, timezone

from tools.verify import MANIFEST, ROOT


class EditionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with (ROOT / "docs/editions.csv").open(encoding="utf-8", newline="") as stream:
            cls.records = list(csv.DictReader(stream, strict=True))
        cls.history = (ROOT / "docs/editions.md").read_text(encoding="utf-8")

    def test_records(self):
        cutoff = datetime.fromtimestamp(MANIFEST["timestamp"], timezone.utc).date()
        origins = {"base"} | {name for name in MANIFEST["contracts"]
                              if name.startswith(("claim-", "burn-"))}
        self.assertEqual([r["id"] for r in self.records], [str(i) for i in range(1, 72)])
        for row in self.records:
            with self.subTest(token=row["id"]):
                self.assertNotIn(None, row)
                self.assertTrue(all(row.values()))
                self.assertIn(row["origin"], origins)
                self.assertLessEqual(date.fromisoformat(row["first_mint"]),
                                     date.fromisoformat(row["last_mint"]))
                self.assertLessEqual(date.fromisoformat(row["last_mint"]), cutoff)
                self.assertRegex(row["uri"], r"^https://arweave\.net/[\w-]{43}$")
                for key in ("first_transaction", "last_transaction"):
                    self.assertRegex(row[key], r"^0x[0-9a-f]{64}$")
                minted, burned, outstanding = quantities(row)
                self.assertGreater(minted, 0)
                self.assertGreaterEqual(burned, 0)
                self.assertGreaterEqual(outstanding, 0)
                self.assertEqual(minted - burned, outstanding)

    def test_tables(self):
        by_year = Counter()
        issued = Counter()
        expected = []
        for row in self.records:
            year = row["first_mint"][:4]
            by_year[year] += 1
            issued[year] += int(row["minted"])
            token = row["id"]
            title = row["title"].replace("*", r"\*")
            counts = " | ".join(f"{n:,}" for n in quantities(row))
            expected.append(
                f"| {token} | [{title}](https://6529.io/meme-lab/{token}) | {row['artists']} | "
                f"[{row['first_mint']}](https://etherscan.io/tx/{row['first_transaction']}) | "
                f"{counts} |"
            )
        rows = re.findall(r"^\| \d+ \| .*", self.history, re.M)
        self.assertEqual(len(rows), len(expected))
        # Only two titles need a rule exception. Keep every other cell exact.
        for token, rule in ((33, "banned"), (43, "exclaim")):
            link = f"](https://6529.io/meme-lab/{token})"
            pattern = re.escape(link) + rf" <!-- writing: allow {rule}: [^<>]+ -->"
            rows[token - 1], count = re.subn(pattern, link, rows[token - 1])
            self.assertEqual(count, 1, f"Expected {rule} exception for title {token}")
        self.assertEqual(rows, expected)
        self.assertEqual(re.findall(r"^\| \[\d{4}\].*", self.history, re.M), [
            f"| [{year}](#{year}) | {count} | {issued[year]:,} |"
            for year, count in sorted(by_year.items())
        ])

    def test_headlines(self):
        minted, burned, outstanding = map(sum, zip(*map(quantities, self.records), strict=True))
        for page in (self.history, (ROOT / "README.md").read_text(encoding="utf-8")):
            self.assertIn(f"{minted:,} editions across {len(self.records)} works", page)
            self.assertIn(f"{burned:,} editions", page)
            self.assertRegex(page, rf"{outstanding:,} (?:remained )?outstanding")
            self.assertIn(f"https://etherscan.io/block/{MANIFEST['block']}", page)


def quantities(row):
    return int(row["minted"]), int(row["burned"]), int(row["outstanding"])
