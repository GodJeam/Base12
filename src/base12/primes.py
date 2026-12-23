"""Prime numbers, modular power residues, and Euclidean GCD utilities (Chapter 3)."""

from __future__ import annotations

from math import isqrt

from base12.core import RADIX


def is_prime(n: int) -> bool:
    """Return True iff ``n`` is a prime integer."""
    if n < 2:
        return False
    if n in (2, 3):
        return True
    if n % 2 == 0 or n % 3 == 0:
        return False
    limit = isqrt(n)
    d = 5
    while d <= limit:
        if n % d == 0 or n % (d + 2) == 0:
            return False
        d += 6
    return True


def primes_up_to(limit: int) -> list[int]:
    """Return all primes ``<= limit`` using the sieve of Eratosthenes."""
    if limit < 2:
        return []
    sieve = bytearray(b"\x01") * (limit + 1)
    sieve[0] = sieve[1] = 0
    for p in range(2, isqrt(limit) + 1):
        if sieve[p]:
            sieve[p * p : limit + 1 : p] = bytearray(len(range(p * p, limit + 1, p)))
    return [i for i, flag in enumerate(sieve) if flag]


def first_n_primes(count: int) -> list[int]:
    """Return the first ``count`` prime numbers."""
    if count < 0:
        raise ValueError(f"Expected non-negative count, got {count}.")
    primes: list[int] = []
    candidate = 2
    while len(primes) < count:
        if is_prime(candidate):
            primes.append(candidate)
        candidate += 1
    return primes


def power_residues_mod12(exp: int) -> set[int]:
    """Return the set ``{r^exp mod 12 : 0 <= r < 12}``."""
    if exp < 0:
        raise ValueError(f"Expected non-negative exponent, got {exp}.")
    return {pow(r, exp, RADIX) for r in range(RADIX)}


def extended_gcd(a: int, b: int) -> tuple[int, int, int]:
    """Return ``(g, u, v)`` with ``g = gcd(|a|, |b|)`` and ``a * u + b * v == g``."""
    old_r, r = a, b
    old_s, s = 1, 0
    old_t, t = 0, 1
    while r != 0:
        q = old_r // r
        old_r, r = r, old_r - q * r
        old_s, s = s, old_s - q * s
        old_t, t = t, old_t - q * t
    if old_r < 0:
        return -old_r, -old_s, -old_t
    return old_r, old_s, old_t
