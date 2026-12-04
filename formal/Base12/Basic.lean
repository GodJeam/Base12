import Mathlib.Data.Nat.Digits.Defs

/-!
# Base 12: Core Definitions

Foundational definitions for positional arithmetic in base 12 (duodecimal system),
aligned with Chapter 1 of the formal treatise (`tex/chapters/01_positional_representation.tex`).
-/

namespace Base12

/-- The positional radix of the duodecimal numeral system. -/
abbrev radix : ℕ := 12

/-- A valid base-12 digit (`0, 1, ..., 11`). -/
abbrev Digit : Type := Fin radix

/-- Base-12 digits of a natural number, ordered least-significant first. -/
def digits (n : ℕ) : List ℕ :=
  Nat.digits radix n

/-- Positional evaluation of a least-significant-first list of base-12 digits. -/
def ofDigits (l : List ℕ) : ℕ :=
  Nat.ofDigits radix l

/-- Every digit produced by `Base12.digits` is strictly less than 12. -/
theorem digits_lt_radix {n d : ℕ} (hd : d ∈ digits n) : d < radix :=
  Nat.digits_lt_base (b := radix) (by decide) hd

/-- Evaluating the base-12 digits of `n` recovers `n`. -/
theorem ofDigits_digits (n : ℕ) : ofDigits (digits n) = n :=
  Nat.ofDigits_digits radix n

/-- Canonical base-12 digit lists (without trailing zeros) are uniquely recovered. -/
theorem digits_ofDigits (l : List ℕ) (h_lt : ∀ d ∈ l, d < radix)
    (h_last : ∀ h : l ≠ [], l.getLast h ≠ 0) :
    digits (ofDigits l) = l :=
  Nat.digits_ofDigits radix (by decide) l h_lt h_last

end Base12
