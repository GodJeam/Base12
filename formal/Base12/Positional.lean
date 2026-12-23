import Base12.Basic
import Mathlib.Data.Nat.Digits.Lemmas

/-!
# Base 12: Positional Shifts, Truncation, and Digit Length

Formalization of Section 1.2 of the treatise (`tex/chapters/01_positional_representation.tex`):
positional shifts by powers of 12, Euclidean decomposition modulo `12 ^ k`, and digit-length
bounds.
-/

namespace Base12

/-- Concatenating two LSF base-12 digit lists shifts the upper block by `12 ^ l₁.length`. -/
theorem ofDigits_append (l₁ l₂ : List ℕ) :
    ofDigits (l₁ ++ l₂) = ofDigits l₁ + radix ^ l₁.length * ofDigits l₂ :=
  Nat.ofDigits_append

/-- Prepending `k` zeros to an LSF base-12 digit list multiplies its value by `12 ^ k`. -/
theorem ofDigits_replicate_zero_append (k : ℕ) (l : List ℕ) :
    ofDigits (List.replicate k 0 ++ l) = radix ^ k * ofDigits l := by
  dsimp only [ofDigits]
  rw [Nat.ofDigits_append, Nat.ofDigits_replicate_zero, List.length_replicate, Nat.zero_add]

/-- Multiplying a positive natural number by `12` prepends `0` to its LSF digit list. -/
theorem digits_radix_mul {n : ℕ} (hn : 0 < n) :
    digits (radix * n) = 0 :: digits n :=
  Nat.digits_base_mul (b := radix) (by decide) hn

/-- Multiplying a positive natural number by `12 ^ k` prepends `k` zeros to its LSF digit list. -/
theorem digits_radix_pow_mul (k : ℕ) {n : ℕ} (hn : 0 < n) :
    digits (radix ^ k * n) = List.replicate k 0 ++ digits n :=
  Nat.digits_base_pow_mul (b := radix) (by decide) hn

/-- The remainder of `n` modulo `12 ^ k` equals the value of its `k` least significant digits. -/
theorem mod_radix_pow_eq_ofDigits_take (k n : ℕ) :
    n % radix ^ k = ofDigits ((digits n).take k) :=
  Nat.self_mod_pow_eq_ofDigits_take (p := radix) k n (by decide)

/-- The quotient `n / 12 ^ k` equals the value after dropping the `k` least significant digits. -/
theorem div_radix_pow_eq_ofDigits_drop (k n : ℕ) :
    n / radix ^ k = ofDigits ((digits n).drop k) :=
  Nat.self_div_pow_eq_ofDigits_drop (p := radix) k n (by decide)

/-- The least significant base-12 digit of `n` is `n % 12` (with `0` for `n = 0`). -/
theorem head!_digits (n : ℕ) : (digits n).head! = n % radix :=
  Nat.head!_digits (b := radix) (by decide)

/-- Every natural number `n` satisfies `n < 12 ^ (digits n).length`. -/
theorem lt_radix_pow_digits_length (n : ℕ) : n < radix ^ (digits n).length :=
  Nat.lt_base_pow_length_digits (b := radix) (by decide)

/-- For every nonzero `n`, the number of base-12 digits of `n` is `Nat.log 12 n + 1`. -/
theorem digits_length_eq_log_succ {n : ℕ} (hn : n ≠ 0) :
    (digits n).length = Nat.log radix n + 1 :=
  Nat.length_digits radix n (by decide) hn

/-- Every nonzero `n` satisfies `12 ^ ((digits n).length - 1) ≤ n`. -/
theorem radix_pow_digits_length_sub_one_le {n : ℕ} (hn : n ≠ 0) :
    radix ^ ((digits n).length - 1) ≤ n := by
  rw [digits_length_eq_log_succ hn, Nat.add_sub_cancel]
  exact Nat.pow_log_le_self radix hn

/-- `n` has at most `k` base-12 digits if and only if `n < 12 ^ k`. -/
theorem digits_length_le_iff (k n : ℕ) :
    (digits n).length ≤ k ↔ n < radix ^ k :=
  Nat.digits_length_le_iff (b := radix) (k := k) (by decide) n

/-- `n` has strictly more than `k` base-12 digits if and only if `12 ^ k ≤ n`. -/
theorem lt_digits_length_iff (k n : ℕ) :
    k < (digits n).length ↔ radix ^ k ≤ n :=
  Nat.lt_digits_length_iff (b := radix) (k := k) (by decide) n

end Base12
