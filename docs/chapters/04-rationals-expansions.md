# Chapter 4: Rational Numbers and Duodecimal Expansions

Reference summary for Chapter 4 of the [Treatise PDF](../pdf/base12.pdf).

## Section 4.1: Terminating Duodecimal Expansions

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Terminating definition** | $q \in \Q$ terminates in base $12$ iff $\mathrm{den}(q) \mid 12^k$ for some $k \in \N$, equivalently $q = m / 12^k$ ($m \in \Z$) | `Base12.IsTerminating`, `Base12.isTerminating_iff_exists_int_div_pow` | Formalized |
| **Prime-factor criterion** | $q$ terminates in base $12$ iff every prime factor of $\mathrm{den}(q)$ lies in $\{2, 3\}$, iff $\mathrm{den}(q) = 2^a \cdot 3^b$ | `Base12.dvd_radix_pow_iff_prime_factors`, `Base12.dvd_radix_pow_iff_exists_two_three_pow`, `Base12.isTerminating_iff_prime_factors`, `Base12.isTerminating_iff_exists_two_three_pow` | Formalized |
| **Exact length** | $2^a \cdot 3^b \mid 12^k \iff a \le 2k$ and $b \le k$, so $k_{\min} = \max(\lceil a/2 \rceil, b)$ | `Base12.two_three_pow_dvd_radix_pow_iff` | Formalized |

## Section 4.2: Periodic Expansions, Multiplicative Order, and Generating Fractions

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Periodicity & order** | For $\gcd(d, 12) = 1$, $d \mid (12^{\varphi(d)} - 1)$; in general $d \mid (12^p - 1) \iff \ord_d(12) \mid p$ | `Base12.exists_pow_sub_one_dvd_of_coprime`, `Base12.dvd_radix_pow_sub_one_iff_orderOf` | Formalized |
| **Repunit of $\el$** | $12^p - 1 = \val_{12}(11, \dots, 11) = \bTwelve{\el\dots\el}$ ($p$ digits) | `Base12.radix_pow_sub_one_eq_ofDigits_replicate_el` | Formalized |
| **Generating fraction** | Repeating block $R$ of length $p$ after $k$ digits sums in $\R$ to $R / (12^k (12^p - 1))$, yielding $I + (N(12^p - 1) + R) / (12^k (12^p - 1))$ | `Base12.hasSum_repeating_block`, `Base12.generating_fraction_eq` | Formalized |

## Worked Examples

- **Terminating unit fractions:** $\frac{1}{2} = \bTwelve{0\radixsep 6}$, $\frac{1}{3} = \bTwelve{0\radixsep 4}$, $\frac{1}{4} = \bTwelve{0\radixsep 3}$, $\frac{1}{6} = \bTwelve{0\radixsep 2}$, $\frac{1}{8} = \bTwelve{0\radixsep 16}$, $\frac{1}{9} = \bTwelve{0\radixsep 14}$, $\frac{1}{12} = \bTwelve{0\radixsep 1}$. Among $2 \le n \le 24$, $10$ unit fractions terminate in base $12$ versus $7$ in base $10$.
- **Periodic unit fractions:** $\frac{1}{5} = \bTwelve{0\radixsep\overline{2497}}$ ($\ord_5(12) = 4$), $\frac{1}{7} = \bTwelve{0\radixsep\overline{186\dek 35}}$ ($\ord_7(12) = 6$), $\frac{1}{10} = \bTwelve{0\radixsep 1\overline{2497}}$ ($k = 1, p = 4$), $\frac{1}{11} = \bTwelve{0\radixsep\overline{1}}$, and $\frac{1}{13} = \bTwelve{0\radixsep\overline{0\el}}$.
- **Generating fraction:** $\bTwelve{0\radixsep 1\overline{4}} = \frac{1 \cdot (12 - 1) + 4}{12 \cdot (12 - 1)} = \frac{15}{132} = \frac{5}{44}$.

## Sources

- **LaTeX:** [`tex/chapters/04_rationals_expansions.tex`](https://github.com/GodJeam/Base12/blob/main/tex/chapters/04_rationals_expansions.tex)
- **Generated table:** [`tex/generated/unit_fractions_base12.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/unit_fractions_base12.tex)
- **Lean 4:** [`formal/Base12/Rationals.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Rationals.lean)
- **Python:** [`src/base12/rationals.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/rationals.py), [`src/base12/tables.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/tables.py), and [`tests/test_rationals.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_rationals.py)
