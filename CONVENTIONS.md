# Notational & Editorial Conventions

This document defines the mathematical, notational, and editorial conventions used
consistently across the LaTeX treatise (`tex/`), web documentation (`docs/`),
Python verification package (`src/base12/`), and Lean 4 formalization (`formal/`).

## 1. Base-12 Digits

- **Digits $0$ through $9$:** standard Arabic numerals `0, 1, 2, 3, 4, 5, 6, 7, 8, 9`.
- **Ten ($10_{10}$) and eleven ($11_{10}$):** Pitman duodecimal glyphs:
  - **`↊`** (Unicode `U+218A`, *dek*) for ten, written via `\dek` in LaTeX/MathJax.
  - **`↋`** (Unicode `U+218B`, *el*) for eleven, written via `\el` in LaTeX/MathJax.
- **Rationale:** avoids collision with algebraic variables ($A, B, T, E, X$) in formal proofs.

## 2. Radix Separator & Periodic Expansions

- **Radix separator (Humphrey point):** semicolon **`;`** via `\radixsep`, used exclusively
  for positional expansions of rational numbers with negative powers of $12$
  (e.g., $\frac{1}{3} = (0;4)_{12}$, $\frac{1}{8} = (0;16)_{12}$).
- **Repeating expansions:** periodic blocks are indicated with an overline
  (e.g., $\frac{1}{5} = (0;\overline{2497})_{12}$).
- Fractions themselves remain standard rational expressions $p/q \in \mathbb{Q}$.

## 3. Metalanguage vs. Positional Numerals

- **Mathematical metalanguage:** standard mathematical conventions apply for abstract
  objects, exponents, indices, chapter/theorem numbers, and standard structures
  (e.g., $\mathbb{Z}/12\mathbb{Z}$, $12 = 2^2 \cdot 3$, Chapter 1, Theorem 1.3).
  This ensures zero ambiguity and direct alignment with Lean 4 / Mathlib.
- **Positional numerals:** every explicit base-12 positional representation is written with
  the base subscript $(n)_{12}$ via `\bTwelve{...}` (e.g., `(1↊↋)₁₂`, written `\bTwelve{1\dek\el}`
  in LaTeX/MathJax). When contrasting with base 10, explicit $(n)_{10}$ via `\bTen{...}` is used.

## 4. Powers of Twelve

- Powers of twelve are written mathematically ($12, 12^2, 12^3, \dots$).
- Historical/traditional English names (*dozen*, *gross*, *great gross*) are not used in
  formal statements or proofs and may appear only in historical remarks.

## 5. Digit Ordering (MSF vs. LSF)

- **Written positional notation (MSF: Most-Significant First):** numerals are always
  written left-to-right from highest to lowest power of $12$, e.g., $(105)_{12}$ for
  $1 \cdot 12^2 + 0 \cdot 12^1 + 5 \cdot 12^0$.
- **Formal digit sequences & Lean/Python internals (LSF: Least-Significant First):**
  inductive definitions and Lean 4 lists (`Base12.digits`, matching Mathlib's
  `Nat.digits 12`) store digits in least-significant-first order $(d_0, d_1, \dots, d_{k-1})$,
  so index $i$ corresponds directly to $12^i$ and $0$ is represented by the empty list `[]`.

## 6. Editorial & Verification Standards

- **Language:** English across the treatise, documentation, code, and formal proofs.
- **Punctuation:** do not use long dashes (em-dashes or en-dashes) in document prose; use colons, parentheses, or separate sentences instead.
- **Formal structure:** theorems and exposition use standard mathematical environments
  (`Definition`, `Lemma`, `Proposition`, `Theorem`, `Corollary`, `Remark`, `Example`).
- **Verification discipline:**
  - Every numerical table in the treatise is code-generated into `tex/generated/`.
  - Every computational claim and example is verified via `pytest` in `tests/`.
  - Core theorems carry explicit references (`\leanref{...}`) to machine-checked Lean 4
    declarations in `formal/`.
