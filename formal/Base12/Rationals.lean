import Base12.Primes
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.GroupTheory.OrderOfElement

/-!
# Base 12: Rational Numbers and Duodecimal Expansions

Formalization of Chapter 4 of the treatise (`tex/chapters/04_rationals_expansions.tex`):
characterization of terminating base-12 expansions (`q.den ∣ 12 ^ k ↔ prime factors ⊆ {2, 3}`),
exact terminating length (`2 ^ a * 3 ^ b ∣ 12 ^ k ↔ a ≤ 2 * k ∧ b ≤ k`), multiplicative order
and period length for denominators coprime to `12`, `12 ^ p - 1` as `p` copies of digit `11`,
and the generating fraction geometric series identity.
-/

namespace Base12

/-! ## Terminating Base-12 Expansions -/

/-- A rational number has a terminating base-12 expansion iff its reduced denominator
divides some power of `12`. -/
def IsTerminating (q : ℚ) : Prop :=
  ∃ k : ℕ, q.den ∣ radix ^ k

/-- `q` is terminating in base 12 iff `q = m / 12 ^ k` for some `m : ℤ` and `k : ℕ`. -/
theorem isTerminating_iff_exists_int_div_pow (q : ℚ) :
    IsTerminating q ↔ ∃ (m : ℤ) (k : ℕ), q = (m : ℚ) / (radix : ℚ) ^ k := by
  constructor
  · rintro ⟨k, c, hc⟩
    refine ⟨q.num * (c : ℤ), k, ?_⟩
    have hc_ne : (c : ℚ) ≠ 0 := by
      intro hc0
      have hc0' : c = 0 := Nat.cast_eq_zero.mp hc0
      rw [hc0', mul_zero] at hc
      exact Nat.ne_of_gt (Nat.pow_pos (by decide : 0 < radix)) hc
    have hden_ne : (q.den : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr q.den_nz
    have hcQ : ((radix : ℚ) ^ k) = (q.den : ℚ) * (c : ℚ) := by exact_mod_cast hc
    conv_lhs => rw [← Rat.num_div_den q]
    rw [hcQ]
    push_cast
    field_simp [hden_ne, hc_ne]
  · rintro ⟨m, k, hq⟩
    refine ⟨k, ?_⟩
    have hq_eq : q = Rat.divInt m (radix ^ k) := by
      rw [hq, Rat.divInt_eq_div]
      push_cast
      rfl
    have hden_dvd : (q.den : ℤ) ∣ ((radix ^ k : ℕ) : ℤ) := by
      rw [hq_eq]
      exact_mod_cast Rat.den_dvd m (radix ^ k)
    exact Int.natCast_dvd_natCast.mp hden_dvd

/-- `2 ^ a * 3 ^ b` divides `12 ^ k` if and only if `a ≤ 2 * k` and `b ≤ k`. -/
theorem two_three_pow_dvd_radix_pow_iff (a b k : ℕ) :
    2 ^ a * 3 ^ b ∣ radix ^ k ↔ a ≤ 2 * k ∧ b ≤ k := by
  have h12 : radix ^ k = 2 ^ (2 * k) * 3 ^ k := by
    have : radix = 2 ^ 2 * 3 := by decide
    rw [this, mul_pow, ← pow_mul]
  rw [h12]
  constructor
  · intro h
    have hcop23 : Nat.Coprime (2 ^ a) (3 ^ k) :=
      Nat.Coprime.pow_left a (Nat.Coprime.pow_right k (by decide : Nat.Coprime 2 3))
    have hcop32 : Nat.Coprime (3 ^ b) (2 ^ (2 * k)) :=
      Nat.Coprime.pow_left b (Nat.Coprime.pow_right (2 * k) (by decide : Nat.Coprime 3 2))
    have h2 : 2 ^ a ∣ 2 ^ (2 * k) :=
      hcop23.dvd_of_dvd_mul_right (dvd_trans (dvd_mul_right _ _) h)
    have h3 : 3 ^ b ∣ 3 ^ k :=
      hcop32.dvd_of_dvd_mul_left (dvd_trans (dvd_mul_left _ _) h)
    exact ⟨(Nat.pow_dvd_pow_iff_le_right (by decide : 1 < 2)).mp h2,
           (Nat.pow_dvd_pow_iff_le_right (by decide : 1 < 3)).mp h3⟩
  · rintro ⟨ha, hb⟩
    exact mul_dvd_mul (Nat.pow_dvd_pow 2 ha) (Nat.pow_dvd_pow 3 hb)

/-- A positive natural number divides a power of `12` iff every prime divisor is `2` or `3`. -/
theorem dvd_radix_pow_iff_prime_factors {d : ℕ} (hd : d ≠ 0) :
    (∃ k : ℕ, d ∣ radix ^ k) ↔ ∀ p : ℕ, Nat.Prime p → p ∣ d → p = 2 ∨ p = 3 := by
  constructor
  · rintro ⟨k, hdk⟩ p hp hpd
    have hpr : p ∣ radix := hp.dvd_of_dvd_pow (dvd_trans hpd hdk)
    have h23 : radix = 2 * (2 * 3) := by decide
    rw [h23] at hpr
    rcases hp.dvd_mul.mp hpr with h2 | h6
    · left
      exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h2
    · rcases hp.dvd_mul.mp h6 with h2 | h3
      · left
        exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h2
      · right
        exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3
  · intro hpf
    induction d using Nat.strongRecOn with
    | ind n ih =>
      rcases eq_or_ne n 1 with rfl | hn1
      · exact ⟨0, by decide⟩
      · have hp : Nat.Prime n.minFac := Nat.minFac_prime hn1
        have hpd : n.minFac ∣ n := Nat.minFac_dvd n
        have hq_pos : 0 < n / n.minFac :=
          Nat.div_pos (Nat.le_of_dvd (Nat.pos_of_ne_zero hd) hpd) hp.pos
        have hq_lt : n / n.minFac < n := Nat.div_lt_self (Nat.pos_of_ne_zero hd) hp.one_lt
        have hq_pf : ∀ p : ℕ, Nat.Prime p → p ∣ n / n.minFac → p = 2 ∨ p = 3 :=
          fun p hpp hpq => hpf p hpp (dvd_trans hpq (Nat.div_dvd_of_dvd hpd))
        obtain ⟨k, hk⟩ := ih (n / n.minFac) hq_lt (Nat.ne_of_gt hq_pos) hq_pf
        have hm_dvd : n.minFac ∣ radix := by
          rcases hpf n.minFac hp hpd with h2 | h3
          · rw [h2]; decide
          · rw [h3]; decide
        refine ⟨k + 1, ?_⟩
        rw [← Nat.mul_div_cancel' hpd, pow_succ']
        exact mul_dvd_mul hm_dvd hk

/-- A natural number divides a power of `12` iff it has the form `2 ^ a * 3 ^ b`. -/
theorem dvd_radix_pow_iff_exists_two_three_pow (d : ℕ) :
    (∃ k : ℕ, d ∣ radix ^ k) ↔ ∃ a b : ℕ, d = 2 ^ a * 3 ^ b := by
  constructor
  · rintro ⟨k, hdk⟩
    have hd0 : d ≠ 0 := fun h => by
      subst h
      have hpos : 0 < radix ^ k := Nat.pow_pos (by decide)
      exact Nat.ne_of_gt hpos (zero_dvd_iff.mp hdk)
    have hpf := (dvd_radix_pow_iff_prime_factors hd0).mp ⟨k, hdk⟩
    induction d using Nat.strongRecOn with
    | ind n ih =>
      rcases eq_or_ne n 1 with rfl | hn1
      · exact ⟨0, 0, by decide⟩
      · have hp : Nat.Prime n.minFac := Nat.minFac_prime hn1
        have hpd : n.minFac ∣ n := Nat.minFac_dvd n
        have hq_pos : 0 < n / n.minFac :=
          Nat.div_pos (Nat.le_of_dvd (Nat.pos_of_ne_zero hd0) hpd) hp.pos
        have hq_lt : n / n.minFac < n := Nat.div_lt_self (Nat.pos_of_ne_zero hd0) hp.one_lt
        have hq_pf : ∀ p : ℕ, Nat.Prime p → p ∣ n / n.minFac → p = 2 ∨ p = 3 :=
          fun p hpp hpq => hpf p hpp (dvd_trans hpq (Nat.div_dvd_of_dvd hpd))
        obtain ⟨a, b, hab⟩ :=
          ih (n / n.minFac) hq_lt (dvd_trans (Nat.div_dvd_of_dvd hpd) hdk)
            (Nat.ne_of_gt hq_pos) hq_pf
        rcases hpf n.minFac hp hpd with h2 | h3
        · refine ⟨a + 1, b, ?_⟩
          rw [← Nat.mul_div_cancel' hpd, hab, h2, pow_succ', mul_assoc]
        · refine ⟨a, b + 1, ?_⟩
          rw [← Nat.mul_div_cancel' hpd, hab, h3, pow_succ', mul_left_comm]
  · rintro ⟨a, b, rfl⟩
    exact ⟨max a b, (two_three_pow_dvd_radix_pow_iff a b (max a b)).mpr
      ⟨by omega, le_max_right a b⟩⟩

/-- Characterization of terminating base-12 rationals by prime factors of the denominator. -/
theorem isTerminating_iff_prime_factors (q : ℚ) :
    IsTerminating q ↔ ∀ p : ℕ, Nat.Prime p → p ∣ q.den → p = 2 ∨ p = 3 :=
  dvd_radix_pow_iff_prime_factors q.den_nz

/-- Characterization of terminating base-12 rationals as denominators `2 ^ a * 3 ^ b`. -/
theorem isTerminating_iff_exists_two_three_pow (q : ℚ) :
    IsTerminating q ↔ ∃ a b : ℕ, q.den = 2 ^ a * 3 ^ b :=
  dvd_radix_pow_iff_exists_two_three_pow q.den

/-! ## Periodic Expansions, Multiplicative Order, and Generating Fractions -/

/-- For every positive `d` coprime to `12`, `d` divides `12 ^ p - 1` for some `p > 0`
(in particular `p = φ(d)` by Euler's theorem). -/
theorem exists_pow_sub_one_dvd_of_coprime {d : ℕ} (hd : 0 < d) (hcop : Nat.Coprime d radix) :
    ∃ p : ℕ, 0 < p ∧ d ∣ radix ^ p - 1 := by
  refine ⟨Nat.totient d, Nat.totient_pos.mpr hd, ?_⟩
  have heul : radix ^ Nat.totient d ≡ 1 [MOD d] := Nat.ModEq.pow_totient hcop.symm
  have hge : 1 ≤ radix ^ Nat.totient d := Nat.one_le_pow _ _ (by decide)
  exact (Nat.modEq_iff_dvd' hge).mp heul.symm

/-- For every `d, p : ℕ`, `d ∣ 12 ^ p - 1` if and only if the multiplicative order of `12`
in `ZMod d` divides `p`. -/
theorem dvd_radix_pow_sub_one_iff_orderOf (d p : ℕ) :
    d ∣ radix ^ p - 1 ↔ orderOf (radix : ZMod d) ∣ p := by
  have hge : 1 ≤ radix ^ p := Nat.one_le_pow p radix (by decide)
  rw [orderOf_dvd_iff_pow_eq_one, ← Nat.modEq_iff_dvd' hge, Nat.ModEq.comm,
    ← ZMod.natCast_eq_natCast_iff]
  push_cast
  rfl

/-- `12 ^ p - 1` equals the base-12 value of `p` copies of the digit `11` (`↋...↋`). -/
theorem radix_pow_sub_one_eq_ofDigits_replicate_el (p : ℕ) :
    radix ^ p - 1 = ofDigits (List.replicate p 11) := by
  induction p with
  | zero => rfl
  | succ p ih =>
    rw [List.replicate_succ]
    change radix ^ (p + 1) - 1 = 11 + radix * ofDigits (List.replicate p 11)
    rw [← ih]
    have hge : 1 ≤ radix ^ p := Nat.one_le_pow p radix (by decide)
    dsimp only [radix] at *
    omega

/-- Exact generating-fraction identity combining integer part `I`, `k`-digit preperiod `N`,
and `p`-digit repeating block `R` (`p > 0`). -/
theorem generating_fraction_eq (I N R k : ℕ) {p : ℕ} (hp : 0 < p) :
    (I : ℚ) + (N : ℚ) / (radix : ℚ) ^ k +
      (R : ℚ) / ((radix : ℚ) ^ k * ((radix : ℚ) ^ p - 1)) =
    (I : ℚ) + ((N * (radix ^ p - 1) + R : ℕ) : ℚ) /
      ((radix : ℚ) ^ k * ((radix : ℚ) ^ p - 1)) := by
  have hpow_ne : ((radix : ℚ) ^ k) ≠ 0 := pow_ne_zero k (by norm_num)
  have hsub_pos : (1 : ℚ) < (radix : ℚ) ^ p := one_lt_pow₀ (by norm_num) (Nat.ne_of_gt hp)
  have hsub_ne : ((radix : ℚ) ^ p - 1) ≠ 0 := sub_ne_zero.mpr (ne_of_gt hsub_pos)
  have hge : 1 ≤ radix ^ p := Nat.one_le_pow p radix (by decide)
  rw [Nat.cast_add, Nat.cast_mul, Nat.cast_sub hge]
  dsimp only [radix] at hpow_ne hsub_ne ⊢
  push_cast at hpow_ne hsub_ne ⊢
  field_simp [hpow_ne, hsub_ne]
  ring

/-- The infinite geometric series of a `p`-digit repeating block `R` starting after `k`
base-12 fractional digits sums to `R / (12 ^ k * (12 ^ p - 1))`. -/
theorem hasSum_repeating_block (R k : ℕ) {p : ℕ} (hp : 0 < p) :
    HasSum (fun j : ℕ => (R : ℝ) / (radix : ℝ) ^ (k + (j + 1) * p))
      ((R : ℝ) / ((radix : ℝ) ^ k * ((radix : ℝ) ^ p - 1))) := by
  have hpow_gt : (1 : ℝ) < (radix : ℝ) ^ p := one_lt_pow₀ (by norm_num) (Nat.ne_of_gt hp)
  have hr_nonneg : (0 : ℝ) ≤ ((radix : ℝ) ^ p)⁻¹ := inv_nonneg.mpr (le_of_lt (by positivity))
  have hr_lt : ((radix : ℝ) ^ p)⁻¹ < 1 := inv_lt_one_of_one_lt₀ hpow_gt
  have hgeom := (hasSum_geometric_of_lt_one hr_nonneg hr_lt).mul_left
    ((R : ℝ) / ((radix : ℝ) ^ k * (radix : ℝ) ^ p))
  have hfun : (fun j : ℕ => (R : ℝ) / (radix : ℝ) ^ (k + (j + 1) * p)) =
      fun j : ℕ => (R : ℝ) / ((radix : ℝ) ^ k * (radix : ℝ) ^ p) * (((radix : ℝ) ^ p)⁻¹) ^ j := by
    ext j
    rw [pow_add, add_mul, one_mul, pow_add, mul_comm j p, pow_mul, inv_pow]
    ring
  have hval : (R : ℝ) / ((radix : ℝ) ^ k * (radix : ℝ) ^ p) * (1 - ((radix : ℝ) ^ p)⁻¹)⁻¹ =
      (R : ℝ) / ((radix : ℝ) ^ k * ((radix : ℝ) ^ p - 1)) := by
    have hpk_ne : ((radix : ℝ) ^ k) ≠ 0 := by positivity
    have hpp_ne : ((radix : ℝ) ^ p) ≠ 0 := by positivity
    have hsub_ne : ((radix : ℝ) ^ p - 1) ≠ 0 := sub_ne_zero.mpr (ne_of_gt hpow_gt)
    field_simp [hpk_ne, hpp_ne, hsub_ne]
  rw [hfun, ← hval]
  exact hgeom

end Base12
