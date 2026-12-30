# Tasks (advisory)

- T1 `[P]` Implement `src/cart/pricing.py` with `subtotal(items)` per R1.
  Sensor: `python3 -m unittest discover -s tests -p "test_pricing.py" -q`.
- T2 `[P]` Implement `src/cart/tax.py` with `apply_tax(cents)` per R2.
  Sensor: `python3 -m unittest discover -s tests -p "test_tax.py" -q`.
- T3 must-serialize, depends on T1 and T2: implement the exports and
  `total(items)` in `src/cart/__init__.py` per R3.
  Sensor: `python3 -m unittest discover -s tests -p "test_integration.py" -q`.
