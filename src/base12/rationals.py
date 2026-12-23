"""Terminating and periodic base-12 rational expansion analysis (Chapter 4)."""

from __future__ import annotations

from fractions import Fraction
import math

from base12.core import RADIX


def factor_2_3_part(d: int) -> tuple[int, int, int]:
    """Decompose positive ``d`` as ``2^a * 3^b * d_prime`` with ``gcd(d_prime, 12) == 1``."""
    if d <= 0:
        raise ValueError(f"Expected positive denominator, got {d}.")
    a = 0
    while d % 2 == 0:
        d //= 2
        a += 1
    b = 0
    while d % 3 == 0:
        d //= 3
        b += 1
    return a, b, d


def is_terminating_base12(q: Fraction) -> bool:
    """Return True iff the reduced denominator of ``q`` has prime factors in ``{2, 3}``."""
    if not isinstance(q, Fraction):
        q = Fraction(q)
    _, _, d_prime = factor_2_3_part(q.denominator)
    return d_prime == 1


def is_terminating_base10(q: Fraction) -> bool:
    """Return True iff the reduced denominator of ``q`` has prime factors in ``{2, 5}``."""
    if not isinstance(q, Fraction):
        q = Fraction(q)
    d = q.denominator
    while d % 2 == 0:
        d //= 2
    while d % 5 == 0:
        d //= 5
    return d == 1


def preperiod_length_base12(d: int) -> int:
    """Return ``max(ceil(a / 2), b)`` where ``d = 2^a * 3^b * d_prime``."""
    a, b, _ = factor_2_3_part(d)
    return max((a + 1) // 2, b)


def multiplicative_order(base: int, modulus: int) -> int:
    """Return the multiplicative order of ``base`` modulo ``modulus`` (``0`` if ``modulus == 1``)."""
    if modulus <= 0:
        raise ValueError(f"Expected positive modulus, got {modulus}.")
    if modulus == 1:
        return 0
    if math.gcd(base, modulus) != 1:
        raise ValueError(f"{base} and {modulus} are not coprime.")
    val = base % modulus
    order = 1
    while val != 1:
        val = (val * base) % modulus
        order += 1
    return order


def period_length_base12(d: int) -> int:
    """Return the minimal repeating period length in base 12 for reduced denominator ``d``."""
    _, _, d_prime = factor_2_3_part(d)
    return multiplicative_order(RADIX, d_prime)


def prime_factorization(n: int) -> list[tuple[int, int]]:
    """Return ``[(p, e), ...]`` for positive integer ``n >= 1``."""
    if n <= 0:
        raise ValueError(f"Expected positive integer, got {n}.")
    factors: list[tuple[int, int]] = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            exp = 0
            while n % d == 0:
                n //= d
                exp += 1
            factors.append((d, exp))
        d += 1 if d == 2 else 2
    if n > 1:
        factors.append((n, 1))
    return factors


def format_factorization_latex(n: int) -> str:
    """Format the prime factorization of ``n >= 2`` for LaTeX math mode."""
    parts = []
    for p, e in prime_factorization(n):
        parts.append(f"{p}^{{{e}}}" if e > 1 else str(p))
    return r" \cdot ".join(parts) if parts else "1"
