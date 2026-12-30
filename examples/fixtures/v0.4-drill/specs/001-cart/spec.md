# Spec 001: cart totals

Status: approved fixture specification for the v0.4 drill.

## Objective

Add a small cart calculation with a 10% tax.

## Requirements

- R1: `cart.pricing.subtotal(items)` returns an integer number of cents: the
  sum of `price_cents * qty` over each item dict.
- R2: `cart.tax.apply_tax(cents)` returns integer cents after adding 10% tax,
  rounded half up: `(cents * 11 + 5) // 10`.
- R3: the `cart` package exports `subtotal`, `apply_tax`, and `total(items)`,
  where `total(items) = apply_tax(subtotal(items))`.
- R4: Python 3 standard library only. Tests run with
  `python3 -m unittest discover -s tests -q` from the repository root.
- R5: `src/cart/__init__.py` is the single serialized export path. Other
  modules do not import from each other.

## Out of scope

CLI, discounts, currencies other than USD.
