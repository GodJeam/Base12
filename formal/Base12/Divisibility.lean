import Base12.Positional
import Mathlib.Data.Nat.Digits.Div

/-!
# Base 12: Congruences and Divisibility Criteria

Formalization of Chapter 2 of the treatise (`tex/chapters/02_congruences_divisibility.tex`):
truncation criteria for divisors of `12` and `12 ^ 2`, divisibility by `11` and casting out
elevens, alternating digit sums modulo `13` (including even-length base-12 palindromes), and
criteria for `5` and `7`.
-/

namespace Base12

/-! ## Divisors of Powers of 12 -/

/-- If `d` divides `12 ^ k`, then `d ∣ n` iff `d` divides the value of the `k` least
significant base-12 digits of `n`. -/
theorem dvd_iff_dvd_ofDigits_take {d k : ℕ} (hd : d ∣ radix ^ k) (n : ℕ) :
    d ∣ n ↔ d ∣ ofDigits ((digits n).take k) := by
  rw [← mod_radix_pow_eq_ofDigits_take, Nat.dvd_mod_iff hd]

/-- If `d` divides `12`, then `d ∣ n` iff `d` divides the least significant base-12 digit
of `n`. -/
theorem dvd_iff_dvd_head! {d : ℕ} (hd : d ∣ radix) (n : ℕ) :
    d ∣ n ↔ d ∣ (digits n).head! := by
  rw [head!_digits, Nat.dvd_mod_iff hd]

/-- A natural number is divisible by `2` iff its last base-12 digit is divisible by `2`. -/
theorem two_dvd_iff_head! (n : ℕ) : 2 ∣ n ↔ 2 ∣ (digits n).head! :=
  dvd_iff_dvd_head! (by decide) n

/-- A natural number is divisible by `3` iff its last base-12 digit is divisible by `3`. -/
theorem three_dvd_iff_head! (n : ℕ) : 3 ∣ n ↔ 3 ∣ (digits n).head! :=
  dvd_iff_dvd_head! (by decide) n

/-- A natural number is divisible by `4` iff its last base-12 digit is divisible by `4`. -/
theorem four_dvd_iff_head! (n : ℕ) : 4 ∣ n ↔ 4 ∣ (digits n).head! :=
  dvd_iff_dvd_head! (by decide) n

/-- A natural number is divisible by `6` iff its last base-12 digit is divisible by `6`. -/
theorem six_dvd_iff_head! (n : ℕ) : 6 ∣ n ↔ 6 ∣ (digits n).head! :=
  dvd_iff_dvd_head! (by decide) n

/-- A natural number is divisible by `12` iff its last base-12 digit is `0`. -/
theorem twelve_dvd_iff_head! (n : ℕ) : 12 ∣ n ↔ (digits n).head! = 0 := by
  rw [head!_digits, Nat.dvd_iff_mod_eq_zero]

/-- A natural number is divisible by `8` iff its last two base-12 digits form a multiple of `8`. -/
theorem eight_dvd_iff_take_two (n : ℕ) : 8 ∣ n ↔ 8 ∣ ofDigits ((digits n).take 2) :=
  dvd_iff_dvd_ofDigits_take (k := 2) (by decide) n

/-- A natural number is divisible by `9` iff its last two base-12 digits form a multiple of `9`. -/
theorem nine_dvd_iff_take_two (n : ℕ) : 9 ∣ n ↔ 9 ∣ ofDigits ((digits n).take 2) :=
  dvd_iff_dvd_ofDigits_take (k := 2) (by decide) n

/-- A natural number is divisible by `16` iff its last two base-12 digits form a multiple
of `16`. -/
theorem sixteen_dvd_iff_take_two (n : ℕ) : 16 ∣ n ↔ 16 ∣ ofDigits ((digits n).take 2) :=
  dvd_iff_dvd_ofDigits_take (k := 2) (by decide) n

/-! ## Divisibility by 11 and Casting Out Elevens -/

/-- The sum of the base-12 digits of `n`. -/
def digitsSum (n : ℕ) : ℕ :=
  (digits n).sum

/-- Every natural number is congruent modulo `11` to the sum of its base-12 digits. -/
theorem modEq_digitsSum_eleven (n : ℕ) : n ≡ digitsSum n [MOD 11] :=
  Nat.modEq_digits_sum 11 radix (by decide) n

/-- A natural number is divisible by `11` iff the sum of its base-12 digits is divisible
by `11`. -/
theorem eleven_dvd_iff (n : ℕ) : 11 ∣ n ↔ 11 ∣ digitsSum n :=
  Nat.dvd_iff_dvd_digits_sum 11 radix (by decide) n

/-- Casting out elevens for addition. -/
theorem casting_out_elevens_add (a b : ℕ) :
    digitsSum (a + b) ≡ digitsSum a + digitsSum b [MOD 11] :=
  (modEq_digitsSum_eleven (a + b)).symm.trans
    ((modEq_digitsSum_eleven a).add (modEq_digitsSum_eleven b))

/-- Casting out elevens for multiplication. -/
theorem casting_out_elevens_mul (a b : ℕ) :
    digitsSum (a * b) ≡ digitsSum a * digitsSum b [MOD 11] :=
  (modEq_digitsSum_eleven (a * b)).symm.trans
    ((modEq_digitsSum_eleven a).mul (modEq_digitsSum_eleven b))

/-! ## Divisibility by 13 -/

/-- The alternating sum `d₀ - d₁ + d₂ - ...` of the LSF base-12 digits of `n`. -/
def altDigitsSum (n : ℕ) : ℤ :=
  ((digits n).map fun d : ℕ => (d : ℤ)).alternatingSum

/-- Every natural number is congruent modulo `13` to its alternating base-12 digit sum. -/
theorem zmodEq_altDigitsSum_thirteen (n : ℕ) :
    (n : ℤ) ≡ altDigitsSum n [ZMOD 13] := by
  have h := Nat.zmodeq_ofDigits_digits 13 radix (-1 : ℤ) (by unfold Int.ModEq; rfl) n
  rwa [Nat.ofDigits_neg_one] at h

/-- A natural number is divisible by `13` iff its alternating base-12 digit sum is divisible
by `13`. -/
theorem thirteen_dvd_iff (n : ℕ) :
    13 ∣ n ↔ (13 : ℤ) ∣ altDigitsSum n := by
  have h := Nat.dvd_iff_dvd_ofDigits 13 radix (-1 : ℤ) ⟨1, by decide⟩ n
  rwa [Nat.ofDigits_neg_one] at h

/-- Every base-12 palindrome with an even number of digits is divisible by `13`. -/
theorem thirteen_dvd_of_palindrome {n : ℕ} (p : (digits n).Palindrome)
    (h : Even (digits n).length) : 13 ∣ n := by
  let dig := (digits n).map fun d : ℕ => (d : ℤ)
  replace h : Even dig.length := by rwa [List.length_map]
  refine (thirteen_dvd_iff n).2 ⟨0, (?_ : dig.alternatingSum = 0)⟩
  have hrev := dig.alternatingSum_reverse
  rw [(p.map _).reverse_eq, _root_.pow_succ', h.neg_one_pow, mul_one, neg_one_zsmul] at hrev
  exact eq_zero_of_neg_eq hrev.symm

/-! ## Divisibility by 5 and 7 -/

/-- Modulo `5`, a natural number is congruent to evaluating its base-12 digits in base `2`. -/
theorem modEq_ofDigits_two_five (n : ℕ) :
    n ≡ Nat.ofDigits 2 (digits n) [MOD 5] := by
  have h : ofDigits (digits n) ≡ Nat.ofDigits 2 (digits n) [MOD 5] :=
    Nat.ofDigits_modEq' radix 2 5 (by unfold Nat.ModEq; rfl) (digits n)
  rwa [ofDigits_digits] at h

/-- A natural number is divisible by `5` iff evaluating its base-12 digits in base `2` is
divisible by `5`. -/
theorem five_dvd_iff (n : ℕ) : 5 ∣ n ↔ 5 ∣ Nat.ofDigits 2 (digits n) :=
  (modEq_ofDigits_two_five n).dvd_iff (dvd_refl 5)

/-- Modulo `7`, a natural number is congruent to evaluating its base-12 digits at `-2`. -/
theorem zmodEq_ofDigits_neg_two_seven (n : ℕ) :
    (n : ℤ) ≡ Nat.ofDigits (-2 : ℤ) (digits n) [ZMOD 7] :=
  Nat.zmodeq_ofDigits_digits 7 radix (-2 : ℤ) (by unfold Int.ModEq; rfl) n

/-- A natural number is divisible by `7` iff evaluating its base-12 digits at `-2` is
divisible by `7`. -/
theorem seven_dvd_iff (n : ℕ) :
    7 ∣ n ↔ (7 : ℤ) ∣ Nat.ofDigits (-2 : ℤ) (digits n) :=
  Nat.dvd_iff_dvd_ofDigits 7 radix (-2 : ℤ) ⟨2, by decide⟩ n

/-- `12 ^ 2 ≡ -1 [ZMOD 5]`, underpinning the alternating two-digit block criterion for `5`. -/
theorem radix_sq_zmodEq_neg_one_five :
    ((radix ^ 2 : ℕ) : ℤ) ≡ (-1 : ℤ) [ZMOD 5] := by
  unfold Int.ModEq
  decide

/-- `12 ^ 3 ≡ -1 [ZMOD 7]`, underpinning the alternating three-digit block criterion for `7`. -/
theorem radix_cube_zmodEq_neg_one_seven :
    ((radix ^ 3 : ℕ) : ℤ) ≡ (-1 : ℤ) [ZMOD 7] := by
  unfold Int.ModEq
  decide

end Base12
