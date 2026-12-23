import Base12.Positional

/-!
# Base 12: Positional Arithmetic Algorithms

Formalization of Chapter 5 of the treatise (`tex/chapters/05_positional_algorithms.tex`):
canonical normalization of LSF base-12 digit lists, executable column addition with carry,
column subtraction with borrow, single-digit and multi-digit schoolbook multiplication,
and MSF-to-LSF positional long division, together with machine-checked correctness,
carry/borrow/digit bounds, and canonical digit-list identities.
-/

namespace Base12

/-! ## Normalization of LSF Base-12 Digit Lists -/

/-- Strip trailing zeros from a least-significant-first digit list. -/
def normalize : List ℕ → List ℕ
  | [] => []
  | d :: ds =>
    match normalize ds with
    | [] => if d = 0 then [] else [d]
    | ns => d :: ns

/-- Normalization preserves the base-12 positional value. -/
theorem ofDigits_normalize (l : List ℕ) : ofDigits (normalize l) = ofDigits l := by
  induction l with
  | nil => rfl
  | cons d ds ih =>
    simp only [normalize]
    cases h : normalize ds with
    | nil =>
      rw [h] at ih
      have hds : ofDigits ds = 0 := ih.symm
      by_cases hd : d = 0
      · subst hd
        change 0 = 0 + radix * ofDigits ds
        rw [hds]
        simp
      · simp only [hd, ↓reduceIte]
        change d + radix * 0 = d + radix * ofDigits ds
        rw [hds]
    | cons n ns =>
      rw [h] at ih
      change d + radix * ofDigits (n :: ns) = d + radix * ofDigits ds
      rw [ih]

/-- Normalization preserves the digit bound `< 12`. -/
theorem normalize_lt_radix {l : List ℕ} (hl : ∀ d ∈ l, d < radix) :
    ∀ d ∈ normalize l, d < radix := by
  induction l with
  | nil =>
    intro d hd
    cases hd
  | cons a as ih =>
    have ha : a < radix := hl a (List.mem_cons_self ..)
    have has : ∀ d ∈ as, d < radix := fun d hd => hl d (List.mem_cons_of_mem a hd)
    have ih' := ih has
    simp only [normalize]
    cases h : normalize as with
    | nil =>
      by_cases ha0 : a = 0
      · simp [ha0]
      · simp [ha0, ha]
    | cons n ns =>
      rw [h] at ih'
      intro d hd
      rcases List.mem_cons.mp hd with rfl | htail
      · exact ha
      · exact ih' d htail

/-- A nonempty normalized LSF digit list has a nonzero most significant (last) digit. -/
theorem normalize_getLast_ne_zero (l : List ℕ) (h : normalize l ≠ []) :
    (normalize l).getLast h ≠ 0 := by
  induction l with
  | nil => exact absurd rfl h
  | cons a as ih =>
    by_cases hnil : normalize as = []
    · simp only [normalize, hnil] at h ⊢
      by_cases ha : a = 0
      · simp [ha] at h
      · simp [ha]
    · obtain ⟨n, ns, hcons⟩ := List.exists_cons_of_ne_nil hnil
      simp only [normalize, hcons] at h ⊢
      have ih' := ih hnil
      simpa [hcons] using ih'

/-- Normalizing any list of valid base-12 digits produces the canonical `digits (ofDigits l)`. -/
theorem normalize_eq_digits {l : List ℕ} (hl : ∀ d ∈ l, d < radix) :
    normalize l = digits (ofDigits l) := by
  rw [← ofDigits_normalize l]
  exact (digits_ofDigits (normalize l) (normalize_lt_radix hl) (normalize_getLast_ne_zero l)).symm

/-! ## Positional Addition with Carry -/

/-- Column addition of two LSF base-12 digit lists with incoming carry `c`. -/
def addWithCarry : List ℕ → List ℕ → ℕ → List ℕ
  | [], [], c => digits c
  | [], b :: bs, c => ((b + c) % radix) :: addWithCarry [] bs ((b + c) / radix)
  | a :: as, [], c => ((a + c) % radix) :: addWithCarry as [] ((a + c) / radix)
  | a :: as, b :: bs, c => ((a + b + c) % radix) :: addWithCarry as bs ((a + b + c) / radix)

/-- Positional base-12 addition of two LSF digit lists. -/
def addDigits (a b : List ℕ) : List ℕ :=
  addWithCarry a b 0

/-- For valid base-12 digits `a, b < 12` and carry `c ≤ 1`, the outgoing carry is at most `1`. -/
theorem add_carry_le_one {a b c : ℕ} (ha : a < radix) (hb : b < radix) (hc : c ≤ 1) :
    (a + b + c) / radix ≤ 1 := by
  dsimp only [radix] at *
  omega

/-- Correctness of `addWithCarry` with respect to positional evaluation `ofDigits`. -/
theorem ofDigits_addWithCarry (a b : List ℕ) (c : ℕ) :
    ofDigits (addWithCarry a b c) = ofDigits a + ofDigits b + c := by
  match a, b with
  | [], [] =>
    unfold addWithCarry
    rw [ofDigits_digits]
    simp [ofDigits]
  | [], b :: bs =>
    unfold addWithCarry
    change (b + c) % radix + radix * ofDigits (addWithCarry [] bs ((b + c) / radix)) =
      0 + (b + radix * ofDigits bs) + c
    rw [ofDigits_addWithCarry [] bs ((b + c) / radix)]
    have hdiv := Nat.mod_add_div (b + c) radix
    dsimp only [ofDigits, radix] at *
    simp only [Nat.ofDigits]
    omega
  | a :: as, [] =>
    unfold addWithCarry
    change (a + c) % radix + radix * ofDigits (addWithCarry as [] ((a + c) / radix)) =
      (a + radix * ofDigits as) + 0 + c
    rw [ofDigits_addWithCarry as [] ((a + c) / radix)]
    have hdiv := Nat.mod_add_div (a + c) radix
    dsimp only [ofDigits, radix] at *
    simp only [Nat.ofDigits]
    omega
  | a :: as, b :: bs =>
    unfold addWithCarry
    change (a + b + c) % radix + radix * ofDigits (addWithCarry as bs ((a + b + c) / radix)) =
      (a + radix * ofDigits as) + (b + radix * ofDigits bs) + c
    rw [ofDigits_addWithCarry as bs ((a + b + c) / radix)]
    have hdiv := Nat.mod_add_div (a + b + c) radix
    dsimp only [radix] at *
    omega

/-- Every digit produced by `addWithCarry` is strictly less than `12`. -/
theorem addWithCarry_lt_radix (a b : List ℕ) (c : ℕ) :
    ∀ d ∈ addWithCarry a b c, d < radix := by
  match a, b with
  | [], [] =>
    intro d hd
    unfold addWithCarry at hd
    exact digits_lt_radix hd
  | [], b :: bs =>
    intro d hd
    unfold addWithCarry at hd
    rcases List.mem_cons.mp hd with rfl | htail
    · exact Nat.mod_lt _ (by decide)
    · exact addWithCarry_lt_radix [] bs ((b + c) / radix) d htail
  | a :: as, [] =>
    intro d hd
    unfold addWithCarry at hd
    rcases List.mem_cons.mp hd with rfl | htail
    · exact Nat.mod_lt _ (by decide)
    · exact addWithCarry_lt_radix as [] ((a + c) / radix) d htail
  | a :: as, b :: bs =>
    intro d hd
    unfold addWithCarry at hd
    rcases List.mem_cons.mp hd with rfl | htail
    · exact Nat.mod_lt _ (by decide)
    · exact addWithCarry_lt_radix as bs ((a + b + c) / radix) d htail

private theorem digits_getLast_ne_zero (n : ℕ) (h : digits n ≠ []) :
    (digits n).getLast h ≠ 0 := by
  have hn : n ≠ 0 := by
    intro h0
    subst h0
    exact h rfl
  exact Nat.getLast_digit_ne_zero radix hn

/-- Adding two canonical LSF lists with carry never produces a trailing zero. -/
theorem addWithCarry_getLast_ne_zero (a b : List ℕ) (c : ℕ)
    (ha : ∀ h : a ≠ [], a.getLast h ≠ 0)
    (hb : ∀ h : b ≠ [], b.getLast h ≠ 0) :
    ∀ h : addWithCarry a b c ≠ [], (addWithCarry a b c).getLast h ≠ 0 := by
  match a, b with
  | [], [] =>
    intro h
    unfold addWithCarry at h ⊢
    exact digits_getLast_ne_zero c h
  | [], b :: bs =>
    intro h
    unfold addWithCarry at h ⊢
    cases bs with
    | nil =>
      have hb0 : b ≠ 0 := hb (List.cons_ne_nil b [])
      by_cases hq : (b + c) / radix = 0
      · have hdig : digits ((b + c) / radix) = [] := by rw [hq]; rfl
        have hrem : (b + c) % radix ≠ 0 := by
          dsimp only [radix] at hq ⊢
          omega
        simpa [addWithCarry, hdig] using hrem
      · have hne : digits ((b + c) / radix) ≠ [] := by
          intro hempty
          have h0 : ofDigits (digits ((b + c) / radix)) = 0 := by rw [hempty]; rfl
          rw [ofDigits_digits] at h0
          exact hq h0
        have hlast := digits_getLast_ne_zero ((b + c) / radix) hne
        simpa [addWithCarry, List.getLast_cons hne] using hlast
    | cons b' bs' =>
      have hb' : ∀ h' : b' :: bs' ≠ [], (b' :: bs').getLast h' ≠ 0 := fun h' => by
        simpa [List.getLast_cons h'] using hb (List.cons_ne_nil b (b' :: bs'))
      have hne : addWithCarry [] (b' :: bs') ((b + c) / radix) ≠ [] := by
        unfold addWithCarry
        exact List.cons_ne_nil _ _
      have ih := addWithCarry_getLast_ne_zero [] (b' :: bs') ((b + c) / radix)
        (fun h' => absurd rfl h') hb' hne
      simpa [List.getLast_cons hne] using ih
  | a :: as, [] =>
    intro h
    unfold addWithCarry at h ⊢
    cases as with
    | nil =>
      have ha0 : a ≠ 0 := ha (List.cons_ne_nil a [])
      by_cases hq : (a + c) / radix = 0
      · have hdig : digits ((a + c) / radix) = [] := by rw [hq]; rfl
        have hrem : (a + c) % radix ≠ 0 := by
          dsimp only [radix] at hq ⊢
          omega
        simpa [addWithCarry, hdig] using hrem
      · have hne : digits ((a + c) / radix) ≠ [] := by
          intro hempty
          have h0 : ofDigits (digits ((a + c) / radix)) = 0 := by rw [hempty]; rfl
          rw [ofDigits_digits] at h0
          exact hq h0
        have hlast := digits_getLast_ne_zero ((a + c) / radix) hne
        simpa [addWithCarry, List.getLast_cons hne] using hlast
    | cons a' as' =>
      have ha' : ∀ h' : a' :: as' ≠ [], (a' :: as').getLast h' ≠ 0 := fun h' => by
        simpa [List.getLast_cons h'] using ha (List.cons_ne_nil a (a' :: as'))
      have hne : addWithCarry (a' :: as') [] ((a + c) / radix) ≠ [] := by
        unfold addWithCarry
        exact List.cons_ne_nil _ _
      have ih := addWithCarry_getLast_ne_zero (a' :: as') [] ((a + c) / radix)
        ha' (fun h' => absurd rfl h') hne
      simpa [List.getLast_cons hne] using ih
  | a :: as, b :: bs =>
    intro h
    unfold addWithCarry at h ⊢
    cases as with
    | nil =>
      cases bs with
      | nil =>
        have ha0 : a ≠ 0 := ha (List.cons_ne_nil a [])
        by_cases hq : (a + b + c) / radix = 0
        · have hdig : digits ((a + b + c) / radix) = [] := by rw [hq]; rfl
          have hrem : (a + b + c) % radix ≠ 0 := by
            dsimp only [radix] at hq ⊢
            omega
          simpa [addWithCarry, hdig] using hrem
        · have hne : digits ((a + b + c) / radix) ≠ [] := by
            intro hempty
            have h0 : ofDigits (digits ((a + b + c) / radix)) = 0 := by rw [hempty]; rfl
            rw [ofDigits_digits] at h0
            exact hq h0
          have hlast := digits_getLast_ne_zero ((a + b + c) / radix) hne
          simpa [addWithCarry, List.getLast_cons hne] using hlast
      | cons b' bs' =>
        have hb' : ∀ h' : b' :: bs' ≠ [], (b' :: bs').getLast h' ≠ 0 := fun h' => by
          simpa [List.getLast_cons h'] using hb (List.cons_ne_nil b (b' :: bs'))
        have hne : addWithCarry [] (b' :: bs') ((a + b + c) / radix) ≠ [] := by
          unfold addWithCarry
          exact List.cons_ne_nil _ _
        have ih := addWithCarry_getLast_ne_zero [] (b' :: bs') ((a + b + c) / radix)
          (fun h' => absurd rfl h') hb' hne
        simpa [List.getLast_cons hne] using ih
    | cons a' as' =>
      have ha' : ∀ h' : a' :: as' ≠ [], (a' :: as').getLast h' ≠ 0 := fun h' => by
        simpa [List.getLast_cons h'] using ha (List.cons_ne_nil a (a' :: as'))
      have hb' : ∀ h' : bs ≠ [], bs.getLast h' ≠ 0 := fun h' => by
        simpa [List.getLast_cons h'] using hb (List.cons_ne_nil b bs)
      have hne : addWithCarry (a' :: as') bs ((a + b + c) / radix) ≠ [] := by
        cases bs <;> unfold addWithCarry <;> exact List.cons_ne_nil _ _
      have ih := addWithCarry_getLast_ne_zero (a' :: as') bs ((a + b + c) / radix) ha' hb' hne
      simpa [List.getLast_cons hne] using ih

/-- Correctness of `addDigits`: evaluating the digit sum equals adding the evaluated operands. -/
theorem ofDigits_addDigits (a b : List ℕ) :
    ofDigits (addDigits a b) = ofDigits a + ofDigits b := by
  simpa [addDigits] using ofDigits_addWithCarry a b 0

/-- Every digit returned by `addDigits` is strictly less than `12`. -/
theorem addDigits_lt_radix (a b : List ℕ) :
    ∀ d ∈ addDigits a b, d < radix :=
  addWithCarry_lt_radix a b 0

/-- Adding the canonical base-12 digit lists of `m` and `n` directly yields `digits (m + n)`. -/
theorem addDigits_digits (m n : ℕ) :
    addDigits (digits m) (digits n) = digits (m + n) := by
  have hval : ofDigits (addDigits (digits m) (digits n)) = m + n := by
    rw [ofDigits_addDigits, ofDigits_digits, ofDigits_digits]
  rw [← hval]
  exact (digits_ofDigits (addDigits (digits m) (digits n))
    (addDigits_lt_radix (digits m) (digits n))
    (addWithCarry_getLast_ne_zero (digits m) (digits n) 0
      (digits_getLast_ne_zero m)
      (digits_getLast_ne_zero n))).symm

/-! ## Positional Subtraction with Borrow -/

/-- Column subtraction of two LSF base-12 digit lists with incoming borrow `r ∈ {0, 1}`. -/
def subWithBorrow : List ℕ → List ℕ → ℕ → List ℕ
  | [], _, _ => []
  | a :: as, [], r =>
    if r ≤ a then (a - r) :: subWithBorrow as [] 0
    else (a + radix - r) :: subWithBorrow as [] 1
  | a :: as, b :: bs, r =>
    if b + r ≤ a then (a - (b + r)) :: subWithBorrow as bs 0
    else (a + radix - (b + r)) :: subWithBorrow as bs 1

/-- Canonical base-12 subtraction of LSF digit lists (strips trailing zeros). -/
def subDigits (a b : List ℕ) : List ℕ :=
  normalize (subWithBorrow a b 0)

/-- Correctness of `subWithBorrow` for valid base-12 operands (`ofDigits b + r ≤ ofDigits a`). -/
theorem ofDigits_subWithBorrow (a b : List ℕ) (r : ℕ)
    (ha : ∀ d ∈ a, d < radix) (hb : ∀ d ∈ b, d < radix) (hr : r ≤ 1)
    (hle : ofDigits b + r ≤ ofDigits a) :
    ofDigits (subWithBorrow a b r) = ofDigits a - (ofDigits b + r) := by
  match a, b with
  | [], b =>
    simp [subWithBorrow, ofDigits] at hle ⊢
  | a :: as, [] =>
    have ha0 : a < radix := ha a (List.mem_cons_self ..)
    have has : ∀ d ∈ as, d < radix := fun d hd => ha d (List.mem_cons_of_mem a hd)
    unfold subWithBorrow
    split_ifs with hcond
    · change (a - r) + radix * ofDigits (subWithBorrow as [] 0) =
        (a + radix * ofDigits as) - (0 + r)
      have hle' : ofDigits [] + 0 ≤ ofDigits as := by simp [ofDigits]
      rw [ofDigits_subWithBorrow as [] 0 has (fun _ h => by cases h) (by decide) hle']
      simp only [ofDigits, Nat.ofDigits]
      dsimp only [radix] at *
      omega
    · change (a + radix - r) + radix * ofDigits (subWithBorrow as [] 1) =
        (a + radix * ofDigits as) - (0 + r)
      have hle' : ofDigits [] + 1 ≤ ofDigits as := by
        change 0 + 1 ≤ ofDigits as
        change 0 + r ≤ a + radix * ofDigits as at hle
        dsimp only [radix] at *
        omega
      rw [ofDigits_subWithBorrow as [] 1 has (fun _ h => by cases h) (by decide) hle']
      change (a + radix - r) + radix * (ofDigits as - (0 + 1)) =
        (a + radix * ofDigits as) - (0 + r)
      change 0 + 1 ≤ ofDigits as at hle'
      dsimp only [radix] at *
      omega
  | a :: as, b :: bs =>
    have ha0 : a < radix := ha a (List.mem_cons_self ..)
    have has : ∀ d ∈ as, d < radix := fun d hd => ha d (List.mem_cons_of_mem a hd)
    have hb0 : b < radix := hb b (List.mem_cons_self ..)
    have hbs : ∀ d ∈ bs, d < radix := fun d hd => hb d (List.mem_cons_of_mem b hd)
    change (b + radix * ofDigits bs) + r ≤ a + radix * ofDigits as at hle
    unfold subWithBorrow
    split_ifs with hcond
    · change (a - (b + r)) + radix * ofDigits (subWithBorrow as bs 0) =
        (a + radix * ofDigits as) - ((b + radix * ofDigits bs) + r)
      have hle' : ofDigits bs + 0 ≤ ofDigits as := by
        dsimp only [radix] at *
        omega
      rw [ofDigits_subWithBorrow as bs 0 has hbs (by decide) hle']
      dsimp only [radix] at *
      omega
    · change (a + radix - (b + r)) + radix * ofDigits (subWithBorrow as bs 1) =
        (a + radix * ofDigits as) - ((b + radix * ofDigits bs) + r)
      have hle' : ofDigits bs + 1 ≤ ofDigits as := by
        dsimp only [radix] at *
        omega
      rw [ofDigits_subWithBorrow as bs 1 has hbs (by decide) hle']
      dsimp only [radix] at *
      omega

/-- Every digit produced by `subWithBorrow` on valid base-12 inputs is strictly less than `12`. -/
theorem subWithBorrow_lt_radix (a b : List ℕ) (r : ℕ)
    (ha : ∀ d ∈ a, d < radix) (hb : ∀ d ∈ b, d < radix) (hr : r ≤ 1) :
    ∀ d ∈ subWithBorrow a b r, d < radix := by
  match a, b with
  | [], _ =>
    intro d hd
    cases hd
  | a :: as, [] =>
    have ha0 : a < radix := ha a (List.mem_cons_self ..)
    have has : ∀ d ∈ as, d < radix := fun d hd => ha d (List.mem_cons_of_mem a hd)
    intro d hd
    unfold subWithBorrow at hd
    split_ifs at hd with hcond
    · rcases List.mem_cons.mp hd with rfl | htail
      · dsimp only [radix] at *; omega
      · exact subWithBorrow_lt_radix as [] 0 has (fun _ h => by cases h) (by decide) d htail
    · rcases List.mem_cons.mp hd with rfl | htail
      · dsimp only [radix] at *; omega
      · exact subWithBorrow_lt_radix as [] 1 has (fun _ h => by cases h) (by decide) d htail
  | a :: as, b :: bs =>
    have ha0 : a < radix := ha a (List.mem_cons_self ..)
    have has : ∀ d ∈ as, d < radix := fun d hd => ha d (List.mem_cons_of_mem a hd)
    have hb0 : b < radix := hb b (List.mem_cons_self ..)
    have hbs : ∀ d ∈ bs, d < radix := fun d hd => hb d (List.mem_cons_of_mem b hd)
    intro d hd
    unfold subWithBorrow at hd
    split_ifs at hd with hcond
    · rcases List.mem_cons.mp hd with rfl | htail
      · dsimp only [radix] at *; omega
      · exact subWithBorrow_lt_radix as bs 0 has hbs (by decide) d htail
    · rcases List.mem_cons.mp hd with rfl | htail
      · dsimp only [radix] at *; omega
      · exact subWithBorrow_lt_radix as bs 1 has hbs (by decide) d htail

/-- Correctness of `subDigits` for valid base-12 operands with `ofDigits b ≤ ofDigits a`. -/
theorem ofDigits_subDigits {a b : List ℕ}
    (ha : ∀ d ∈ a, d < radix) (hb : ∀ d ∈ b, d < radix)
    (hle : ofDigits b ≤ ofDigits a) :
    ofDigits (subDigits a b) = ofDigits a - ofDigits b := by
  unfold subDigits
  rw [ofDigits_normalize]
  simpa using ofDigits_subWithBorrow a b 0 ha hb (by decide) (by simpa using hle)

/-- Every digit returned by `subDigits` on valid base-12 inputs is strictly less than `12`. -/
theorem subDigits_lt_radix {a b : List ℕ}
    (ha : ∀ d ∈ a, d < radix) (hb : ∀ d ∈ b, d < radix) :
    ∀ d ∈ subDigits a b, d < radix :=
  normalize_lt_radix (subWithBorrow_lt_radix a b 0 ha hb (by decide))

/-- Subtracting canonical base-12 digit lists for `n ≤ m` yields `digits (m - n)`. -/
theorem subDigits_digits {m n : ℕ} (h : n ≤ m) :
    subDigits (digits m) (digits n) = digits (m - n) := by
  have ha : ∀ d ∈ digits m, d < radix := fun _ hd => digits_lt_radix hd
  have hb : ∀ d ∈ digits n, d < radix := fun _ hd => digits_lt_radix hd
  have hle : ofDigits (digits n) ≤ ofDigits (digits m) := by
    rwa [ofDigits_digits, ofDigits_digits]
  unfold subDigits
  rw [normalize_eq_digits (subWithBorrow_lt_radix (digits m) (digits n) 0 ha hb (by decide))]
  have hval := ofDigits_subWithBorrow (digits m) (digits n) 0 ha hb (by decide) (by simpa using hle)
  simpa [ofDigits_digits] using congrArg digits hval

/-! ## Positional Multiplication -/

/-- Multiply an LSF base-12 digit list by a single factor `k` with incoming carry `c`. -/
def mulDigitWithCarry (k : ℕ) : List ℕ → ℕ → List ℕ
  | [], c => digits c
  | a :: as, c => ((a * k + c) % radix) :: mulDigitWithCarry k as ((a * k + c) / radix)

/-- Multiply an LSF base-12 digit list by a single digit `k`. -/
def mulDigit (k : ℕ) (a : List ℕ) : List ℕ :=
  mulDigitWithCarry k a 0

/-- Schoolbook positional multiplication of two LSF base-12 digit lists. -/
def mulDigits : List ℕ → List ℕ → List ℕ
  | _, [] => []
  | a, b :: bs => addDigits (mulDigit b a) (0 :: mulDigits a bs)

/-- For valid base-12 digits `a, k, c < 12`, the outgoing multiplication carry is `< 12`. -/
theorem mul_carry_lt_radix {a k c : ℕ} (ha : a < radix) (hk : k < radix) (hc : c < radix) :
    (a * k + c) / radix < radix := by
  have hbound : a * k + c < radix * radix := by
    have h1 : a ≤ 11 := by dsimp only [radix] at ha; omega
    have h2 : k ≤ 11 := by dsimp only [radix] at hk; omega
    have hmul : a * k ≤ 11 * 11 := Nat.mul_le_mul h1 h2
    dsimp only [radix] at hc ⊢
    omega
  exact Nat.div_lt_of_lt_mul hbound

/-- Correctness of `mulDigitWithCarry`. -/
theorem ofDigits_mulDigitWithCarry (k : ℕ) (a : List ℕ) (c : ℕ) :
    ofDigits (mulDigitWithCarry k a c) = ofDigits a * k + c := by
  induction a generalizing c with
  | nil =>
    unfold mulDigitWithCarry
    rw [ofDigits_digits]
    simp [ofDigits]
  | cons a as ih =>
    unfold mulDigitWithCarry
    change (a * k + c) % radix + radix * ofDigits (mulDigitWithCarry k as ((a * k + c) / radix)) =
      (a + radix * ofDigits as) * k + c
    rw [ih]
    have hdiv := Nat.mod_add_div (a * k + c) radix
    calc
      (a * k + c) % radix + radix * (ofDigits as * k + (a * k + c) / radix)
        = ((a * k + c) % radix + radix * ((a * k + c) / radix)) + radix * (ofDigits as * k) := by
          ring
      _ = (a * k + c) + radix * (ofDigits as * k) := by rw [hdiv]
      _ = (a + radix * ofDigits as) * k + c := by ring

/-- Every digit produced by `mulDigitWithCarry` is strictly less than `12`. -/
theorem mulDigitWithCarry_lt_radix (k : ℕ) (a : List ℕ) (c : ℕ) :
    ∀ d ∈ mulDigitWithCarry k a c, d < radix := by
  induction a generalizing c with
  | nil =>
    intro d hd
    exact digits_lt_radix hd
  | cons a as ih =>
    intro d hd
    unfold mulDigitWithCarry at hd
    rcases List.mem_cons.mp hd with rfl | htail
    · exact Nat.mod_lt _ (by decide)
    · exact ih ((a * k + c) / radix) d htail

/-- Correctness of single-digit multiplication `mulDigit`. -/
theorem ofDigits_mulDigit (k : ℕ) (a : List ℕ) :
    ofDigits (mulDigit k a) = ofDigits a * k := by
  simpa [mulDigit] using ofDigits_mulDigitWithCarry k a 0

/-- Correctness of schoolbook base-12 multiplication `mulDigits`. -/
theorem ofDigits_mulDigits (a b : List ℕ) :
    ofDigits (mulDigits a b) = ofDigits a * ofDigits b := by
  induction b with
  | nil =>
    simp [mulDigits, ofDigits]
  | cons b bs ih =>
    unfold mulDigits
    rw [ofDigits_addDigits, ofDigits_mulDigit]
    change ofDigits a * b + (0 + radix * ofDigits (mulDigits a bs)) =
      ofDigits a * (b + radix * ofDigits bs)
    rw [ih]
    ring

/-- Every digit produced by `mulDigits` is strictly less than `12`. -/
theorem mulDigits_lt_radix (a b : List ℕ) :
    ∀ d ∈ mulDigits a b, d < radix := by
  induction b with
  | nil =>
    intro d hd
    cases hd
  | cons b bs _ =>
    exact addDigits_lt_radix (mulDigit b a) (0 :: mulDigits a bs)

/-- Normalized schoolbook multiplication of canonical digit lists yields `digits (m * n)`. -/
theorem normalize_mulDigits_digits (m n : ℕ) :
    normalize (mulDigits (digits m) (digits n)) = digits (m * n) := by
  rw [normalize_eq_digits (mulDigits_lt_radix (digits m) (digits n)),
    ofDigits_mulDigits, ofDigits_digits, ofDigits_digits]

/-! ## Positional Long Division (MSF-to-LSF Euclidean Recurrence) -/

/-- Process a most-significant-first base-12 digit list by Euclidean division by `d`,
carrying the running remainder `r` and returning `(quotient_msf, remainder)`. -/
def divModMsfAux (d : ℕ) : List ℕ → ℕ → List ℕ × ℕ
  | [], r => ([], r)
  | x :: xs, r =>
    let cur := radix * r + x
    let (qs, rem) := divModMsfAux d xs (cur % d)
    ((cur / d) :: qs, rem)

/-- Positional base-12 long division on an LSF dividend list `a` and divisor `d`,
returning `(canonical_quotient_lsf, remainder)`. -/
def divModDigits (a : List ℕ) (d : ℕ) : List ℕ × ℕ :=
  let (qMsf, rem) := divModMsfAux d a.reverse 0
  (normalize qMsf.reverse, rem)

/-- The quotient list returned by `divModMsfAux` has the same length as the input list. -/
theorem divModMsfAux_length (d : ℕ) (xs : List ℕ) (r : ℕ) :
    (divModMsfAux d xs r).1.length = xs.length := by
  induction xs generalizing r with
  | nil => rfl
  | cons x xs ih =>
    simp [divModMsfAux, ih]

/-- Fundamental Horner-Euclidean invariant of positional long division. -/
theorem divModMsfAux_spec (d : ℕ) (xs : List ℕ) (r : ℕ) :
    d * ofDigits (divModMsfAux d xs r).1.reverse + (divModMsfAux d xs r).2 =
      radix ^ xs.length * r + ofDigits xs.reverse := by
  induction xs generalizing r with
  | nil =>
    simp [divModMsfAux, ofDigits]
  | cons x xs ih =>
    simp only [divModMsfAux, List.reverse_cons, List.length_cons]
    have hih := ih ((radix * r + x) % d)
    have hlen := divModMsfAux_length d xs ((radix * r + x) % d)
    rw [ofDigits_append, ofDigits_append, List.length_reverse, hlen, List.length_reverse]
    have hdiv := Nat.div_add_mod (radix * r + x) d
    change d * (ofDigits (divModMsfAux d xs ((radix * r + x) % d)).1.reverse +
        radix ^ xs.length * ((radix * r + x) / d + radix * 0)) +
      (divModMsfAux d xs ((radix * r + x) % d)).2 =
      radix ^ (xs.length + 1) * r + (ofDigits xs.reverse + radix ^ xs.length * (x + radix * 0))
    calc
      d * (ofDigits (divModMsfAux d xs ((radix * r + x) % d)).1.reverse +
          radix ^ xs.length * ((radix * r + x) / d + radix * 0)) +
        (divModMsfAux d xs ((radix * r + x) % d)).2
        = (d * ofDigits (divModMsfAux d xs ((radix * r + x) % d)).1.reverse +
            (divModMsfAux d xs ((radix * r + x) % d)).2) +
          radix ^ xs.length * (d * ((radix * r + x) / d)) := by ring
      _ = (radix ^ xs.length * ((radix * r + x) % d) + ofDigits xs.reverse) +
          radix ^ xs.length * (d * ((radix * r + x) / d)) := by rw [hih]
      _ = radix ^ xs.length * (d * ((radix * r + x) / d) + (radix * r + x) % d) +
          ofDigits xs.reverse := by ring
      _ = radix ^ xs.length * (radix * r + x) + ofDigits xs.reverse := by rw [hdiv]
      _ = radix ^ (xs.length + 1) * r +
            (ofDigits xs.reverse + radix ^ xs.length * (x + radix * 0)) := by
          rw [pow_succ]
          ring

/-- For positive divisor `d` and incoming remainder `r < d`, the final remainder is `< d`. -/
theorem divModMsfAux_rem_lt {d : ℕ} (hd : 0 < d) (xs : List ℕ) {r : ℕ} (hr : r < d) :
    (divModMsfAux d xs r).2 < d := by
  induction xs generalizing r with
  | nil => exact hr
  | cons x xs ih =>
    exact ih (Nat.mod_lt _ hd)

/-- For positive divisor `d`, `r < d`, and valid base-12 digits `xs`, quotient digits are `< 12`. -/
theorem divModMsfAux_lt_radix {d : ℕ} (hd : 0 < d) (xs : List ℕ)
    (hxs : ∀ x ∈ xs, x < radix) {r : ℕ} (hr : r < d) :
    ∀ qd ∈ (divModMsfAux d xs r).1, qd < radix := by
  induction xs generalizing r with
  | nil =>
    intro qd hq
    cases hq
  | cons x xs ih =>
    have hx : x < radix := hxs x (List.mem_cons_self ..)
    have hxs' : ∀ y ∈ xs, y < radix := fun y hy => hxs y (List.mem_cons_of_mem x hy)
    intro qd hq
    simp only [divModMsfAux] at hq
    rcases List.mem_cons.mp hq with rfl | htail
    · have hcur : radix * r + x < radix * d := by
        have h1 : radix * r + radix ≤ radix * d := by
          have : r + 1 ≤ d := hr
          calc
            radix * r + radix = radix * (r + 1) := by ring
            _ ≤ radix * d := Nat.mul_le_mul_left radix this
        omega
      rw [mul_comm radix d] at hcur
      exact Nat.div_lt_of_lt_mul hcur
    · exact ih hxs' (Nat.mod_lt _ hd) qd htail

/-- Full correctness of positional base-12 long division `divModDigits`. -/
theorem divModDigits_eq (a : List ℕ) {d : ℕ} (hd : 0 < d) (ha : ∀ x ∈ a, x < radix) :
    divModDigits a d = (digits (ofDigits a / d), ofDigits a % d) := by
  unfold divModDigits
  have hspec := divModMsfAux_spec d a.reverse 0
  simp only [mul_zero, zero_add, List.reverse_reverse] at hspec
  have hrem_lt : (divModMsfAux d a.reverse 0).2 < d :=
    divModMsfAux_rem_lt hd a.reverse hd
  have hdivmod :
      ofDigits a / d = ofDigits (divModMsfAux d a.reverse 0).1.reverse ∧
      ofDigits a % d = (divModMsfAux d a.reverse 0).2 :=
    (Nat.div_mod_unique hd).mpr ⟨by linarith, hrem_lt⟩
  have ha_rev : ∀ x ∈ a.reverse, x < radix := fun x hx => ha x (List.mem_reverse.mp hx)
  have hq_lt : ∀ qd ∈ (divModMsfAux d a.reverse 0).1.reverse, qd < radix := fun qd hq =>
    divModMsfAux_lt_radix hd a.reverse ha_rev hd qd (List.mem_reverse.mp hq)
  change (normalize (divModMsfAux d a.reverse 0).1.reverse, (divModMsfAux d a.reverse 0).2) =
    (digits (ofDigits a / d), ofDigits a % d)
  rw [normalize_eq_digits hq_lt, hdivmod.1, hdivmod.2]

/-- Applying `divModDigits` to `digits n` computes `(digits (n / d), n % d)`. -/
theorem divModDigits_digits (n : ℕ) {d : ℕ} (hd : 0 < d) :
    divModDigits (digits n) d = (digits (n / d), n % d) := by
  have ha : ∀ x ∈ digits n, x < radix := fun _ hx => digits_lt_radix hx
  simpa [ofDigits_digits] using divModDigits_eq (digits n) hd ha

end Base12
