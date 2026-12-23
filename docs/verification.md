# Verification & Lean 4 Roadmap

Every claim in the treatise is designed to be checked at two complementary levels:

1. **Computational verification (Python + `pytest`):** exact integer and rational base-12 arithmetic, numerical examples, and automated generation of LaTeX tables in `tex/generated/`.
2. **Formal verification (Lean 4 + Mathlib):** machine-checked proofs guaranteeing universal validity across all $\mathbb{N}$, $\mathbb{Z}$, and $\mathbb{Q}$.

## Lean 4 Formalization Plan

| Phase | Topic | Key Theorems | Status |
| :--- | :--- | :--- | :--- |
| **Phase 1** | Positional Representation | Digit bounds (`Fin 12`), existence & uniqueness (`ofDigits_digits`, `digits_ofDigits`), shifts by $12^k$, truncation mod $12^k$, and digit-length bounds | Formalized (`Base12.Basic`, `Base12.Positional`) |
| **Phase 2** | Congruences & Divisibility | Rules for divisors of $12$ and $12^2$; $b - 1 = 11$ (casting out elevens); $b + 1 = 13$ (and even-length palindromes); rules for $5$ and $7$ | Formalized (`Base12.Divisibility`) |
| **Phase 3** | Primes & Residues mod $12$ | Last digits of primes $p > 3$ ($\in \{1, 5, 7, 11\}$) and twin primes; quadratic/cubic/fourth-power residues mod $12$; $24 \mid (p^2 - 1)$; Euclid & infinitude of primes | Formalized (`Base12.Primes`) |
| **Phase 4** | Rationals & Expansions | Terminating iff denominator prime factors $\subseteq \{2, 3\}$; exact length $k_{\min} = \max(\lceil a/2 \rceil, b)$; multiplicative order $\ord_d(12)$; repunit $12^p - 1$; generating fractions & geometric series | Formalized (`Base12.Rationals`) |
| **Phase 5** | Positional Algorithms | LSF normalization; column addition with carry, subtraction with borrow, single-digit and schoolbook multiplication, and MSF-to-LSF long division | Formalized (`Base12.Algorithms`) |
