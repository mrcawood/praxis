import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from cart.pricing import subtotal


class PricingTest(unittest.TestCase):
    def test_subtotal_cents(self):
        items = [{"price_cents": 250, "qty": 2}, {"price_cents": 99, "qty": 1}]
        self.assertEqual(subtotal(items), 599)


if __name__ == "__main__":
    unittest.main()
