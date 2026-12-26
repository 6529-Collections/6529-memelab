"""Check that archive comparisons reject changes outside the five recorded digests."""
import unittest
from tools.verify import compare, read_code


class CompareTests(unittest.TestCase):
    def test_exact_includes_metadata(self):
        runtime = read_code("proxy", "runtime")
        with self.assertRaises(ValueError):
            compare("proxy", runtime[:-20] + bytes(20), runtime)

    def test_partial_allows_only_digest(self):
        runtime = read_code("burn-fc29", "runtime")
        rebuilt = runtime[:-43] + bytes(32) + runtime[-11:]
        compare("burn-fc29", rebuilt, runtime)
        for index in [0, -54, -53, -44, -11, -1]:
            altered = bytearray(rebuilt)
            altered[index] ^= 1
            with self.subTest(index=index), self.assertRaises(ValueError):
                compare("burn-fc29", bytes(altered), runtime)

    def test_new_exact_match_requires_review(self):
        runtime = read_code("claim-44e9", "runtime")
        with self.assertRaises(ValueError):
            compare("claim-44e9", runtime, runtime)
