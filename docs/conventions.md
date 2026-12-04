# Conventions

This page summarizes the finalized mathematical, notational, and editorial conventions defined in [`CONVENTIONS.md`](https://github.com/GodJeam/Base12/blob/main/CONVENTIONS.md).

## 1. Base-12 Digits

- **Digits $0$ through $9$:** standard Arabic numerals $0, 1, \dots, 9$.
- **Ten and eleven:** Pitman duodecimal glyphs $\dek$ (`U+218A`, *dek*) and $\el$ (`U+218B`, *el*), written via `\dek` and `\el` in LaTeX and MathJax to avoid collisions with algebraic variables ($A, B, T, E, X$).

## 2. Radix Separator & Periodic Expansions

- **Radix separator (Humphrey point):** semicolon `;` (`\radixsep`), used for positional expansions of rational numbers, e.g., $\frac{1}{3} = \bTwelve{0\radixsep 4}$ and $\frac{1}{8} = \bTwelve{0\radixsep 16}$.
- **Repeating expansions:** periodic blocks are indicated with an overline, e.g., $\frac{1}{5} = \bTwelve{0\radixsep\overline{2497}}$.
- Fractions themselves remain standard rational expressions $p/q \in \Q$.

## 3. Metalanguage vs. Positional Numerals

- **Mathematical metalanguage:** abstract mathematical expressions, indices, and structural labels use standard conventions (e.g., $\Z/12\Z$, $12 = 2^2 \cdot 3$, Chapter 1, Theorem 1.3), staying directly aligned with Lean 4 and Mathlib.
- **Positional numerals:** explicit base-12 numerals always carry the subscript $\bTwelve{\dots}$ (and $\bTen{\dots}$ when comparing with base 10), e.g., $\bTen{275} = \bTwelve{1\dek\el}$.

## 4. Powers of Twelve

Powers of twelve are written mathematically ($12, 12^2, 12^3, \dots$). Traditional English names (*dozen*, *gross*, *great gross*) are omitted from formal statements and proofs and reserved at most for historical remarks.

## 5. Digit Ordering (MSF vs. LSF)

- **Written positional notation (MSF):** numerals are written left-to-right from highest to lowest power of $12$, e.g., $\bTwelve{105}$.
- **Formal sequences and Lean/Python internals (LSF):** digit lists store least-significant digits first, matching Mathlib's `Nat.digits 12` (so index $i$ matches $12^i$ and $0$ is the empty list `[]`).

## 6. Synchronization Across Layers

- **LaTeX (`tex/preamble.tex`):** semantic macros `\dek`, `\el`, `\radixsep`, `\bTwelve{...}`, `\bTen{...}` and upright `\leanref{...}` tags.
- **Web (`docs/javascripts/mathjax.js`):** matching MathJax macros for identical rendering.
- **Python (`src/base12/core.py`):** `PITMAN_ALPHABET` as default, plus LaTeX formatting helpers (`format_latex_int`, `format_latex_rational`).
- **Lean 4 (`formal/`):** formal statements over `Fin 12` and `Nat.digits 12`, independent of surface glyphs.
