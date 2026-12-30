import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from cart.tax import apply_tax


class TaxTest(unittest.TestCase):
    def test_apply_tax_rounds_half_up(self):
        self.assertEqual(apply_tax(1000), 1100)
        self.assertEqual(apply_tax(1015), 1117)


if __name__ == "__main__":
    unittest.main()
