# Chapter 1: Positional Representation

Reference summary for Chapter 1 of the [Treatise PDF](../pdf/base12.pdf).

## Section 1.1: Digits and Evaluation

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Digit** | Elements of $\{0, 1, \dots, 11\}$ (with Pitman glyphs $\dek, \el$) | `Base12.Digit` | Formalized |
| **Digit bound** | Every digit of $\mathrm{digits}_{12}(n)$ satisfies $d < 12$ | `Base12.digits_lt_radix` | Formalized |
| **Existence** | $\val_{12}(\mathrm{digits}_{12}(n)) = n$ for all $n \in \N$ | `Base12.ofDigits_digits` | Formalized |
| **Uniqueness** | Canonical digit sequences (no trailing zeros) invert $\val_{12}$ | `Base12.digits_ofDigits` | Formalized |

## Section 1.2: Positional Shifts and Euclidean Decomposition

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Concatenation** | $\val_{12}(L_1 \mathbin{+\!+} L_2) = \val_{12}(L_1) + 12^{\lvert L_1 \rvert}\val_{12}(L_2)$ | `Base12.ofDigits_append` | Formalized |
| **Zero-prefix shift** | Prepending $k$ zeros multiplies $\val_{12}(L)$ by $12^k$ | `Base12.ofDigits_replicate_zero_append` | Formalized |
| **Multiply by $12$** | $\mathrm{digits}_{12}(12n) = 0 \mathbin{::} \mathrm{digits}_{12}(n)$ for $n > 0$ | `Base12.digits_radix_mul` | Formalized |
| **Multiply by $12^k$** | $\mathrm{digits}_{12}(12^k n) = 0^k \mathbin{+\!+} \mathrm{digits}_{12}(n)$ for $n > 0$ | `Base12.digits_radix_pow_mul` | Formalized |
| **Remainder mod $12^k$** | $n \bmod 12^k = \val_{12}(\mathrm{take}_k(\mathrm{digits}_{12}(n)))$ | `Base12.mod_radix_pow_eq_ofDigits_take` | Formalized |
| **Quotient by $12^k$** | $\lfloor n / 12^k \rfloor = \val_{12}(\mathrm{drop}_k(\mathrm{digits}_{12}(n)))$ | `Base12.div_radix_pow_eq_ofDigits_drop` | Formalized |
| **Least significant digit** | First LSF digit of $n$ equals $n \bmod 12$ | `Base12.head!_digits` | Formalized |

## Section 1.3: Digit Length Bounds

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Upper bound** | $n < 12^{\lvert \mathrm{digits}_{12}(n) \rvert}$ for all $n \in \N$ | `Base12.lt_radix_pow_digits_length` | Formalized |
| **Lower bound** | $12^{\lvert \mathrm{digits}_{12}(n) \rvert - 1} \le n$ for $n \neq 0$ | `Base12.radix_pow_digits_length_sub_one_le` | Formalized |
| **Logarithm formula** | $\lvert \mathrm{digits}_{12}(n) \rvert = \lfloor \log_{12} n \rfloor + 1$ for $n \neq 0$ | `Base12.digits_length_eq_log_succ` | Formalized |
| **Length thresholds** | $\lvert \mathrm{digits}_{12}(n) \rvert \le k \iff n < 12^k$ and $k < \lvert \mathrm{digits}_{12}(n) \rvert \iff 12^k \le n$ | `Base12.digits_length_le_iff`, `Base12.lt_digits_length_iff` | Formalized |

## Examples

- $\bTen{149} = 5 \cdot 12^0 + 0 \cdot 12^1 + 1 \cdot 12^2$: LSF sequence $(5, 0, 1)$, written numeral $\bTwelve{105}$.
- $\bTen{275} = 11 \cdot 12^0 + 10 \cdot 12^1 + 1 \cdot 12^2$: LSF sequence $(11, 10, 1)$, written numeral $\bTwelve{1\dek\el}$.

## Sources

- **LaTeX:** [`tex/chapters/01_positional_representation.tex`](https://github.com/GodJeam/Base12/blob/main/tex/chapters/01_positional_representation.tex)
- **Generated tables:** [`tex/generated/numerals_0_to_23.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/numerals_0_to_23.tex) and [`tex/generated/powers_of_12.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/powers_of_12.tex)
- **Lean 4:** [`formal/Base12/Basic.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Basic.lean) and [`formal/Base12/Positional.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Positional.lean)
- **Python:** [`src/base12/core.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/core.py), [`src/base12/tables.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/tables.py), [`tests/test_core.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_core.py), and [`tests/test_tables.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_tables.py)
