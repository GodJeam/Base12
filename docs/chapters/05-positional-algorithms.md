# Chapter 5: Positional Arithmetic Algorithms

Reference summary for Chapter 5 of the [Treatise PDF](../pdf/base12.pdf).

## Section 5.1: Canonical Normalization of Digit Lists

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **LSF normalization** | Stripping trailing zeros preserves $\val_{12}(L)$ and digit bounds $< 12$, guarantees a nonzero last digit, and yields $\mathrm{digits}_{12}(\val_{12}(L))$ | `Base12.normalize`, `Base12.ofDigits_normalize`, `Base12.normalize_lt_radix`, `Base12.normalize_getLast_ne_zero`, `Base12.normalize_eq_digits` | Formalized |

## Section 5.2: Positional Addition and Subtraction

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Addition with carry** | Carry bound $\lfloor(a + b + c)/12\rfloor \le 1$, exact value preservation, digit bound $< 12$, and canonical closure `addDigits (digits m) (digits n) = digits (m + n)` | `Base12.addWithCarry`, `Base12.addDigits`, `Base12.add_carry_le_one`, `Base12.ofDigits_addWithCarry`, `Base12.ofDigits_addDigits`, `Base12.addDigits_lt_radix`, `Base12.addWithCarry_getLast_ne_zero`, `Base12.addDigits_digits` | Formalized |
| **Subtraction with borrow** | Borrow $r \in \{0, 1\}$, value preservation for $\val_{12}(B) \le \val_{12}(A)$, digit bound $< 12$, and canonical difference `subDigits (digits m) (digits n) = digits (m - n)` | `Base12.subWithBorrow`, `Base12.subDigits`, `Base12.ofDigits_subWithBorrow`, `Base12.subWithBorrow_lt_radix`, `Base12.ofDigits_subDigits`, `Base12.subDigits_lt_radix`, `Base12.subDigits_digits` | Formalized |

## Section 5.3: Positional Multiplication

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Single-digit & schoolbook multiplication** | Single-digit carry bound $< 12$, exact value preservation for `mulDigit` and shift-and-add `mulDigits`, digit bound $< 12$, and canonical product after `normalize` | `Base12.mulDigitWithCarry`, `Base12.mulDigit`, `Base12.mulDigits`, `Base12.mul_carry_lt_radix`, `Base12.ofDigits_mulDigitWithCarry`, `Base12.mulDigitWithCarry_lt_radix`, `Base12.ofDigits_mulDigit`, `Base12.ofDigits_mulDigits`, `Base12.mulDigits_lt_radix`, `Base12.normalize_mulDigits_digits` | Formalized |

## Section 5.4: Positional Long Division

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **MSF-to-LSF long division** | Horner-Euclidean invariant $d \cdot \val_{12}(Q^{\mathrm{rev}}) + \mathrm{rem} = 12^{\lvert M \rvert} r + \val_{12}(M^{\mathrm{rev}})$, quotient digits $< 12$, remainder $< d$, and `divModDigits (digits n) d = (digits (n / d), n % d)` | `Base12.divModMsfAux`, `Base12.divModDigits`, `Base12.divModMsfAux_length`, `Base12.divModMsfAux_spec`, `Base12.divModMsfAux_rem_lt`, `Base12.divModMsfAux_lt_radix`, `Base12.divModDigits_eq`, `Base12.divModDigits_digits` | Formalized |

## Worked Examples

- **Addition:** $\bTwelve{5\dek 7} + \bTwelve{3\el 8} = \bTwelve{9\dek 3}$ (in base $10$: $847 + 572 = 1419$), and $\bTwelve{7\el\dek} + \bTwelve{645} = \bTwelve{1243}$.
- **Subtraction:** $\bTwelve{105} - \bTwelve{\el 7} = \bTwelve{\dek}$ (raw LSF output $(10, 0, 0)$ normalized to $(10)$; in base $10$: $149 - 139 = 10$).
- **Multiplication:** $\bTwelve{2\el} \times \bTwelve{15} = \bTwelve{127} + \bTwelve{2\el 0} = \bTwelve{417}$ (in base $10$: $35 \times 17 = 595$).
- **Long division:** $\bTwelve{2\dek 8} \div 7 = \bTwelve{4\el}$ with remainder $3$ (in base $10$: $416 = 7 \cdot 59 + 3$).

## Sources

- **LaTeX:** [`tex/chapters/05_positional_algorithms.tex`](https://github.com/GodJeam/Base12/blob/main/tex/chapters/05_positional_algorithms.tex)
- **Generated tables:** [`tex/generated/addition_table_base12.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/addition_table_base12.tex) and [`tex/generated/multiplication_table_base12.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/multiplication_table_base12.tex)
- **Lean 4:** [`formal/Base12/Algorithms.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Algorithms.lean)
- **Python:** [`src/base12/algorithms.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/algorithms.py), [`src/base12/tables.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/tables.py), and [`tests/test_algorithms.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_algorithms.py)
