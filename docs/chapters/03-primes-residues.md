# Chapter 3: Prime Numbers and Modular Residues

Reference summary for Chapter 3 of the [Treatise PDF](../pdf/base12.pdf).

## Section 3.1: Last Base-12 Digits of Primes and Twin Primes

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Primes mod $12$** | Every prime $p > 3$ ends in $1, 5, 7,$ or $\el$ in base $12$ | `Base12.prime_mod_radix_mem`, `Base12.prime_head!_digits_mem` | Formalized |
| **Twin primes** | Every twin prime pair $(p, p + 2)$ with $p > 3$ has $p \bmod 12 \in \{5, 11\}$ and $6 \mid (p + 1)$ | `Base12.twin_prime_mod_radix`, `Base12.six_dvd_twin_prime_mid` | Formalized |

## Section 3.2: Quadratic, Cubic, and Higher Power Residues Modulo 12

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Quadratic residues** | Every square ($n^2$ or $z^2$) satisfies $n^2 \bmod 12 \in \{0, 1, 4, 9\}$ | `Base12.sq_mod_radix_mem`, `Base12.sq_head!_digits_mem`, `Base12.int_sq_emod_radix_mem` | Formalized |
| **Squares of primes** | For every prime $p > 3$, $p^2 \equiv 1 \pmod{12}$ and $24 \mid (p^2 - 1)$ | `Base12.prime_sq_mod_radix`, `Base12.twenty_four_dvd_prime_sq_sub_one` | Formalized |
| **Cubic residues** | No cube modulo $12$ ends in $2, 6,$ or $\dek$ | `Base12.cube_mod_radix_mem` | Formalized |
| **Fourth powers** | $n^4 \equiv n^2 \pmod{12}$ for every $n \in \N$ | `Base12.pow_four_modEq_sq_radix` | Formalized |

## Section 3.3: Base-Invariant Arithmetic Foundations

| Result | Summary | Lean 4 Declaration | Status |
| :--- | :--- | :--- | :--- |
| **Euclid & Bézout** | $\gcd(a, b) = \gcd(b \bmod a, a)$ and $\gcd(a, b) = au + bv$ | `Base12.gcd_rec`, `Base12.gcd_bezout` | Formalized |
| **Infinitude of primes** | For every $n \in \N$, there exists a prime $p \ge n$ | `Base12.exists_infinite_primes` | Formalized |

## Worked Examples

- **Squares of primes:** $\bTwelve{5}^2 = \bTwelve{21}$, $\bTwelve{7}^2 = \bTwelve{41}$, $\bTwelve{\el}^2 = \bTwelve{\dek 1}$, $\bTwelve{11}^2 = \bTwelve{121}$, $\bTwelve{15}^2 = \bTwelve{201}$ (always an even penultimate digit followed by $1$).
- **Euclid's algorithm in base 12:** $\gcd(\bTwelve{230}, \bTwelve{166}) = \bTwelve{6}$, with Bézout identity $-\bTwelve{11} \cdot \bTwelve{230} + \bTwelve{17} \cdot \bTwelve{166} = \bTwelve{6}$.

## Sources

- **LaTeX:** [`tex/chapters/03_primes_residues.tex`](https://github.com/GodJeam/Base12/blob/main/tex/chapters/03_primes_residues.tex)
- **Generated tables:** [`tex/generated/power_residues_mod12.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/power_residues_mod12.tex) and [`tex/generated/primes_base12.tex`](https://github.com/GodJeam/Base12/blob/main/tex/generated/primes_base12.tex)
- **Lean 4:** [`formal/Base12/Primes.lean`](https://github.com/GodJeam/Base12/blob/main/formal/Base12/Primes.lean)
- **Python:** [`src/base12/primes.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/primes.py), [`src/base12/tables.py`](https://github.com/GodJeam/Base12/blob/main/src/base12/tables.py), and [`tests/test_primes.py`](https://github.com/GodJeam/Base12/blob/main/tests/test_primes.py)
