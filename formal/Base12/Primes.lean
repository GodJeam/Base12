import Base12.Divisibility
import Mathlib.Data.Int.GCD
import Mathlib.Data.Nat.Prime.Infinite

/-!
# Base 12: Prime Numbers and Modular Residues

Formalization of Chapter 3 of the treatise (`tex/chapters/03_primes_residues.tex`):
last base-12 digits of primes and twin primes, quadratic/cubic/fourth-power residues modulo 12,
squares of primes modulo 12 and 24, and base-invariant foundations (Euclid's algorithm, Bezout's
identity, and infinitude of primes).
-/

namespace Base12

/-! ## Last Base-12 Digits of Primes and Twin Primes -/

/-- Every prime `p > 3` satisfies `p % 12 ∈ {1, 5, 7, 11}`. -/
theorem prime_mod_radix_mem {p : ℕ} (hp : Nat.Prime p) (h3 : 3 < p) :
    p % radix = 1 ∨ p % radix = 5 ∨ p % radix = 7 ∨ p % radix = 11 := by
  dsimp only [radix]
  have h2 : p % 2 ≠ 0 := fun h => by
    rcases hp.eq_one_or_self_of_dvd 2 (Nat.dvd_iff_mod_eq_zero.mpr h) with h' | h' <;> omega
  have h3' : p % 3 ≠ 0 := fun h => by
    rcases hp.eq_one_or_self_of_dvd 3 (Nat.dvd_iff_mod_eq_zero.mpr h) with h' | h' <;> omega
  omega

/-- The least significant base-12 digit of every prime `p > 3` is `1`, `5`, `7`, or `11`. -/
theorem prime_head!_digits_mem {p : ℕ} (hp : Nat.Prime p) (h3 : 3 < p) :
    (digits p).head! = 1 ∨ (digits p).head! = 5 ∨
    (digits p).head! = 7 ∨ (digits p).head! = 11 := by
  rw [head!_digits]
  exact prime_mod_radix_mem hp h3

/-- Every twin prime pair `(p, p + 2)` with `p > 3` satisfies `p % 12 = 5` or `p % 12 = 11`. -/
theorem twin_prime_mod_radix {p : ℕ} (hp : Nat.Prime p) (hp2 : Nat.Prime (p + 2))
    (h3 : 3 < p) : p % radix = 5 ∨ p % radix = 11 := by
  have h1 := prime_mod_radix_mem hp h3
  have h2 := prime_mod_radix_mem hp2 (by omega)
  dsimp only [radix] at h1 h2 ⊢
  omega

/-- For every twin prime pair `(p, p + 2)` with `p > 3`, `6` divides `p + 1`. -/
theorem six_dvd_twin_prime_mid {p : ℕ} (hp : Nat.Prime p) (hp2 : Nat.Prime (p + 2))
    (h3 : 3 < p) : 6 ∣ p + 1 := by
  have h := twin_prime_mod_radix hp hp2 h3
  dsimp only [radix] at h
  exact Nat.dvd_iff_mod_eq_zero.mpr (by omega)

/-! ## Quadratic, Cubic, and Fourth-Power Residues Modulo 12 -/

/-- Every natural square ends in `0`, `1`, `4`, or `9` modulo `12`. -/
theorem sq_mod_radix_mem (n : ℕ) :
    n ^ 2 % radix = 0 ∨ n ^ 2 % radix = 1 ∨
    n ^ 2 % radix = 4 ∨ n ^ 2 % radix = 9 := by
  have hr : n % radix < 12 := Nat.mod_lt n (by decide)
  rw [Nat.pow_mod]
  generalize n % radix = r at hr ⊢
  interval_cases r <;> decide

/-- The least significant base-12 digit of every square is `0`, `1`, `4`, or `9`. -/
theorem sq_head!_digits_mem (n : ℕ) :
    (digits (n ^ 2)).head! = 0 ∨ (digits (n ^ 2)).head! = 1 ∨
    (digits (n ^ 2)).head! = 4 ∨ (digits (n ^ 2)).head! = 9 := by
  rw [head!_digits]
  exact sq_mod_radix_mem n

/-- Every integer square ends in `0`, `1`, `4`, or `9` modulo `12`. -/
theorem int_sq_emod_radix_mem (z : ℤ) :
    z ^ 2 % (radix : ℤ) = 0 ∨ z ^ 2 % (radix : ℤ) = 1 ∨
    z ^ 2 % (radix : ℤ) = 4 ∨ z ^ 2 % (radix : ℤ) = 9 := by
  have hsq : z ^ 2 = ((z.natAbs ^ 2 : ℕ) : ℤ) := by
    cases z with
    | ofNat _ => rfl
    | negSucc n =>
      have h1 : (Int.negSucc n).natAbs = n + 1 := rfl
      rw [h1, Int.negSucc_eq, Int.natCast_pow]
      have h2 : ((n + 1 : ℕ) : ℤ) = (n : ℤ) + 1 := by omega
      rw [h2]
      ring
  rw [hsq]
  have hn := sq_mod_radix_mem z.natAbs
  omega

/-- The square of every prime `p > 3` satisfies `p ^ 2 % 12 = 1`. -/
theorem prime_sq_mod_radix {p : ℕ} (hp : Nat.Prime p) (h3 : 3 < p) :
    p ^ 2 % radix = 1 := by
  have h := prime_mod_radix_mem hp h3
  rw [Nat.pow_mod]
  rcases h with h | h | h | h <;> (conv_lhs => rw [h]) <;> decide

/-- For every prime `p > 3`, `24` divides `p ^ 2 - 1`. -/
theorem twenty_four_dvd_prime_sq_sub_one {p : ℕ} (hp : Nat.Prime p) (h3 : 3 < p) :
    24 ∣ p ^ 2 - 1 := by
  have h2 : p % 2 ≠ 0 := fun h => by
    rcases hp.eq_one_or_self_of_dvd 2 (Nat.dvd_iff_mod_eq_zero.mpr h) with h' | h' <;> omega
  have h3' : p % 3 ≠ 0 := fun h => by
    rcases hp.eq_one_or_self_of_dvd 3 (Nat.dvd_iff_mod_eq_zero.mpr h) with h' | h' <;> omega
  have h24 : p % 24 = 1 ∨ p % 24 = 5 ∨ p % 24 = 7 ∨ p % 24 = 11 ∨
      p % 24 = 13 ∨ p % 24 = 17 ∨ p % 24 = 19 ∨ p % 24 = 23 := by omega
  have hsq : p ^ 2 % 24 = 1 := by
    rw [Nat.pow_mod]
    rcases h24 with h | h | h | h | h | h | h | h <;> rw [h]
  have h1 : 1 ≤ p ^ 2 := Nat.one_le_pow 2 p (by omega)
  exact Nat.dvd_iff_mod_eq_zero.mpr (by omega)

/-- Every natural cube modulo `12` avoids `2`, `6`, and `10`. -/
theorem cube_mod_radix_mem (n : ℕ) :
    n ^ 3 % radix = 0 ∨ n ^ 3 % radix = 1 ∨ n ^ 3 % radix = 3 ∨
    n ^ 3 % radix = 4 ∨ n ^ 3 % radix = 5 ∨ n ^ 3 % radix = 7 ∨
    n ^ 3 % radix = 8 ∨ n ^ 3 % radix = 9 ∨ n ^ 3 % radix = 11 := by
  have hr : n % radix < 12 := Nat.mod_lt n (by decide)
  rw [Nat.pow_mod]
  generalize n % radix = r at hr ⊢
  interval_cases r <;> decide

/-- For every natural number `n`, `n ^ 4 ≡ n ^ 2 [MOD 12]`. -/
theorem pow_four_modEq_sq_radix (n : ℕ) : n ^ 4 ≡ n ^ 2 [MOD radix] := by
  unfold Nat.ModEq
  have hr : n % radix < 12 := Nat.mod_lt n (by decide)
  rw [Nat.pow_mod n 4, Nat.pow_mod n 2]
  generalize n % radix = r at hr ⊢
  interval_cases r <;> decide

/-! ## Base-Invariant Arithmetic Foundations -/

/-- Euclidean GCD recurrence (base-invariant). -/
theorem gcd_rec (a b : ℕ) : Nat.gcd a b = Nat.gcd (b % a) a :=
  Nat.gcd_rec a b

/-- Bezout's identity for the greatest common divisor (base-invariant). -/
theorem gcd_bezout (a b : ℕ) :
    (Nat.gcd a b : ℤ) = a * Nat.gcdA a b + b * Nat.gcdB a b :=
  Nat.gcd_eq_gcd_ab a b

/-- Infinitude of prime numbers (base-invariant). -/
theorem exists_infinite_primes (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p :=
  Nat.exists_infinite_primes n

end Base12
