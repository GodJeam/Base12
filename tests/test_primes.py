"""Unit tests for ``base12.primes`` (Chapter 3 theorems and examples)."""

import math
import pytest

from base12 import (
    extended_gcd,
    first_n_primes,
    format_int,
    is_prime,
    parse_int,
    power_residues_mod12,
    primes_up_to,
    to_digits_lsf,
)


def test_primes_mod_radix_and_squares() -> None:
    primes = primes_up_to(5000)
    assert primes[:6] == [2, 3, 5, 7, 11, 13]
    for p in primes:
        assert is_prime(p)
        if p > 3:
            assert p % 12 in {1, 5, 7, 11}
            assert to_digits_lsf(p)[0] == p % 12
            assert (p * p) % 12 == 1
            assert (p * p - 1) % 24 == 0
            # Penultimate base-12 digit of p^2 is always even, last digit is 1
            sq_digits = to_digits_lsf(p * p)
            assert sq_digits[0] == 1
            assert sq_digits[1] % 2 == 0


def test_twin_primes_mod_radix() -> None:
    prime_set = set(primes_up_to(5000))
    twins = [(p, p + 2) for p in sorted(prime_set) if p > 3 and (p + 2) in prime_set]
    assert len(twins) > 50
    for p, q in twins:
        assert (p % 12, q % 12) in {(5, 7), (11, 1)}
        assert (p + 1) % 6 == 0


def test_power_residues_mod12() -> None:
    assert power_residues_mod12(2) == {0, 1, 4, 9}
    assert power_residues_mod12(3) == {0, 1, 3, 4, 5, 7, 8, 9, 11}
    assert power_residues_mod12(4) == {0, 1, 4, 9}

    for n in range(-500, 501):
        assert (n * n) % 12 in {0, 1, 4, 9}
        assert (n**3) % 12 not in {2, 6, 10}
        assert (n**4) % 12 == (n**2) % 12


def test_extended_gcd_and_chapter3_examples() -> None:
    for a in range(0, 80):
        for b in range(0, 80):
            g, u, v = extended_gcd(a, b)
            assert g == math.gcd(a, b)
            assert a * u + b * v == g

    # Worked Euclidean algorithm example in base 12: gcd((230)_12, (166)_12)
    a = parse_int("230")  # 324
    b = parse_int("166")  # 222
    assert a == 324 and b == 222
    assert divmod(a, b) == (1, 102) and format_int(102) == "86"
    assert divmod(b, 102) == (2, 18) and format_int(18) == "16"
    assert divmod(102, 18) == (5, 12) and format_int(12) == "10"
    assert divmod(18, 12) == (1, 6) and format_int(6) == "6"
    assert divmod(12, 6) == (2, 0)
    g, u, v = extended_gcd(a, b)
    assert g == 6
    assert a * u + b * v == 6

    # Squares of primes example
    assert format_int(5**2) == "21"
    assert format_int(7**2) == "41"
    assert format_int(11**2) == "↊1"
    assert format_int(13**2) == "121"
    assert format_int(17**2) == "201"


def test_invalid_prime_inputs() -> None:
    with pytest.raises(ValueError):
        first_n_primes(-1)
    with pytest.raises(ValueError):
        power_residues_mod12(-1)
