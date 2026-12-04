# Chapter 1: Positional Representation

Reference summary for Chapter 1 of the [Treatise PDF](../pdf/base12.pdf).

## Core Results

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Digit** | Elements of $\{0, 1, \dots, 11\}$ (with Pitman glyphs $\dek, \el$) | `Base12.Digit` | Formalized |
| **Digit bound** | Every digit of $\mathrm{digits}_{12}(n)$ satisfies $d < 12$ | `Base12.digits_lt_radix` | Formalized |
| **Existence** | $\val_{12}(\mathrm{digits}_{12}(n)) = n$ for all $n \in \N$ | `Base12.ofDigits_digits` | Formalized |
| **Uniqueness** | Canonical digit sequences (no trailing zeros) invert $\val_{12}$ | `Base12.digits_ofDigits` | Formalized |

## Examples

- $\bTen{149} = 5 \cdot 12^0 + 0 \cdot 12^1 + 1 \cdot 12^2$: LSF sequence $(5, 0, 1)$, written numeral $\bTwelve{105}$.
- $\bTen{275} = 11 \cdot 12^0 + 10 \cdot 12^1 + 1 \cdot 12^2$: LSF sequence $(11, 10, 1)$, written numeral $\bTwelve{1\dek\el}$.

## Sources

- **LaTeX:** [`tex/chapters/01_positional_representation.tex`](https://github.com/GodJeam/Base12/blob/main/tex/chapters/01_positional_representation.tex)
- **Lean 4:** [`formal/Base12/Basic.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Basic.lean)
- **Python:** [`src/base12/core.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/core.py) and [`tests/test_core.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_core.py)
