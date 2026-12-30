import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from cart import apply_tax, subtotal, total


class IntegrationTest(unittest.TestCase):
    def test_exports_and_composition(self):
        items = [{"price_cents": 1015, "qty": 1}]
        self.assertEqual(subtotal(items), 1015)
        self.assertEqual(apply_tax(1015), 1117)
        self.assertEqual(total(items), 1117)


if __name__ == "__main__":
    unittest.main()
