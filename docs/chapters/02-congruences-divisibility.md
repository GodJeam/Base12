# Chapter 2: Congruences and Divisibility Criteria

Reference summary for Chapter 2 of the [Treatise PDF](../pdf/base12.pdf).

## Section 2.1: Divisors of Powers of 12

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **General truncation** | If $d \mid 12^k$, then $d \mid n \iff d \mid \val_{12}(\mathrm{take}_k(\mathrm{digits}_{12}(n)))$ | `Base12.dvd_iff_dvd_ofDigits_take` | Formalized |
| **Single-digit rule** | If $d \mid 12$, then $d \mid n \iff d \mid d_0$ | `Base12.dvd_iff_dvd_head!` | Formalized |
| **Divisors of $12$** | Last-digit tests for $2, 3, 4, 6$ and $12 \mid n \iff d_0 = 0$ | `Base12.two_dvd_iff_head!`, `Base12.three_dvd_iff_head!`, `Base12.four_dvd_iff_head!`, `Base12.six_dvd_iff_head!`, `Base12.twelve_dvd_iff_head!` | Formalized |
| **Divisors of $144$** | Last-two-digit tests for $8, 9, 16$ | `Base12.eight_dvd_iff_take_two`, `Base12.nine_dvd_iff_take_two`, `Base12.sixteen_dvd_iff_take_two` | Formalized |

## Section 2.2: Divisibility by 11 and Casting Out Elevens

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Base-12 digit sum** | $S_{12}(n) = \sum_i d_i$ | `Base12.digitsSum` | Formalized |
| **Congruence mod $11$** | $n \equiv S_{12}(n) \pmod{11}$ | `Base12.modEq_digitsSum_eleven` | Formalized |
| **Divisibility by $11$** | $11 \mid n \iff 11 \mid S_{12}(n)$ | `Base12.eleven_dvd_iff` | Formalized |
| **Casting out elevens** | $S_{12}(a + b) \equiv S_{12}(a) + S_{12}(b)$ and $S_{12}(ab) \equiv S_{12}(a)S_{12}(b) \pmod{11}$ | `Base12.casting_out_elevens_add`, `Base12.casting_out_elevens_mul` | Formalized |

## Section 2.3: Divisibility by 13

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Alternating digit sum** | $A_{12}(n) = \sum_i (-1)^i d_i \in \Z$ | `Base12.altDigitsSum` | Formalized |
| **Congruence mod $13$** | $n \equiv A_{12}(n) \pmod{13}$ in $\Z$ | `Base12.zmodEq_altDigitsSum_thirteen` | Formalized |
| **Divisibility by $13$** | $13 \mid n \iff 13 \mid A_{12}(n)$ | `Base12.thirteen_dvd_iff` | Formalized |
| **Even-length palindromes** | Every even-length base-12 palindrome is divisible by $13$ | `Base12.thirteen_dvd_of_palindrome` | Formalized |

## Section 2.4: Divisibility by 5 and 7

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Congruence & test for $5$** | $n \equiv \sum_i d_i \cdot 2^i \pmod{5}$ and $12^2 \equiv -1 \pmod{5}$ | `Base12.modEq_ofDigits_two_five`, `Base12.five_dvd_iff`, `Base12.radix_sq_zmodEq_neg_one_five` | Formalized |
| **Congruence & test for $7$** | $n \equiv \sum_i d_i \cdot (-2)^i \pmod{7}$ and $12^3 \equiv -1 \pmod{7}$ | `Base12.zmodEq_ofDigits_neg_two_seven`, `Base12.seven_dvd_iff`, `Base12.radix_cube_zmodEq_neg_one_seven` | Formalized |

## Worked Examples

- **Casting out elevens:** $\bTwelve{1\dek 5} \cdot \bTwelve{2\el} = \bTwelve{5547}$ ($\bTen{269} \cdot \bTen{35} = \bTen{9415}$), with $S_{12}$ residues $5 \cdot 2 \equiv 10 \pmod{11}$.
- **Even-length palindrome:** $\bTwelve{1\dek\dek 1} = \bTen{3289} = 13 \cdot 253$, with $A_{12} = 1 - 10 + 10 - 1 = 0$.
- **Block sums for $5$ and $7$:** $\bTwelve{2344}$ has two-digit alternating sum $\bTwelve{44} - \bTwelve{23} = 52 - 27 = 25$ (divisible by $5$); $\bTwelve{102109}$ has three-digit alternating sum $\bTwelve{109} - \bTwelve{102} = 7$ (divisible by $7$).

## Sources

- **LaTeX:** [`tex/chapters/02_congruences_divisibility.tex`](https://github.com/GodJeam/Base12/blob/main/tex/chapters/02_congruences_divisibility.tex)
- **Generated table:** [`tex/generated/powers_of_12_mod.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/powers_of_12_mod.tex)
- **Lean 4:** [`formal/Base12/Divisibility.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Divisibility.lean)
- **Python:** [`src/base12/divisibility.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/divisibility.py), [`src/base12/tables.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/tables.py), and [`tests/test_divisibility.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_divisibility.py)
