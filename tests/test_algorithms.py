"""Tests for Chapter 5 positional base-12 arithmetic algorithms."""

from __future__ import annotations

import pytest

from base12 import (
    RADIX,
    add_digits_lsf,
    divmod_digits_lsf,
    format_int,
    from_digits_lsf,
    mul_digit_lsf,
    mul_digits_lsf,
    normalize_lsf,
    parse_int,
    sub_digits_lsf,
    to_digits_lsf,
)


def test_normalize_lsf() -> None:
    assert normalize_lsf(()) == ()
    assert normalize_lsf((0, 0, 0)) == ()
    assert normalize_lsf((10, 0, 0)) == (10,)
    assert normalize_lsf((0, 5, 0)) == (0, 5)
    assert normalize_lsf((11, 4)) == (11, 4)


def test_add_digits_lsf_matches_integer_addition() -> None:
    samples = [0, 1, 11, 12, 13, 143, 144, 572, 847, 1727, 1728, 9999]
    for m in samples:
        for n in samples:
            res = add_digits_lsf(to_digits_lsf(m), to_digits_lsf(n))
            assert res == to_digits_lsf(m + n)
            assert from_digits_lsf(res) == m + n
            assert all(0 <= d < RADIX for d in res)


def test_sub_digits_lsf_matches_integer_subtraction() -> None:
    samples = [0, 1, 10, 11, 12, 139, 144, 149, 1728, 5000]
    for m in samples:
        for n in samples:
            if n <= m:
                res = sub_digits_lsf(to_digits_lsf(m), to_digits_lsf(n))
                assert res == to_digits_lsf(m - n)
                assert from_digits_lsf(res) == m - n
                assert all(0 <= d < RADIX for d in res)


def test_mul_digit_and_mul_digits_lsf() -> None:
    for m in [0, 1, 11, 12, 35, 144, 419, 1727]:
        dm = to_digits_lsf(m)
        for k in range(RADIX):
            prod_k = mul_digit_lsf(k, dm)
            assert from_digits_lsf(prod_k) == m * k
            assert normalize_lsf(prod_k) == to_digits_lsf(m * k)
        for n in [0, 1, 5, 11, 12, 17, 144, 321]:
            prod = mul_digits_lsf(dm, to_digits_lsf(n))
            assert prod == to_digits_lsf(m * n)
            assert from_digits_lsf(prod) == m * n


def test_divmod_digits_lsf_matches_euclidean_division() -> None:
    dividends = [0, 1, 6, 11, 12, 143, 416, 1728, 12345]
    divisors = [1, 2, 3, 5, 7, 11, 12, 13, 29, 144]
    for n in dividends:
        dn = to_digits_lsf(n)
        for d in divisors:
            q_lsf, rem = divmod_digits_lsf(dn, d)
            assert q_lsf == to_digits_lsf(n // d)
            assert rem == n % d
            assert d * from_digits_lsf(q_lsf) + rem == n
            assert 0 <= rem < d


def test_chapter5_worked_examples() -> None:
    # Addition: (5↊7)_12 + (3↋8)_12 = (9↊3)_12
    a1, b1 = parse_int("5↊7"), parse_int("3↋8")
    assert a1 == 847 and b1 == 572
    s1 = add_digits_lsf(to_digits_lsf(a1), to_digits_lsf(b1))
    assert format_int(from_digits_lsf(s1)) == "9↊3"

    # Addition with new leading digit: (7↋↊)_12 + (645)_12 = (1243)_12
    a2, b2 = parse_int("7↋↊"), parse_int("645")
    s2 = add_digits_lsf(to_digits_lsf(a2), to_digits_lsf(b2))
    assert format_int(from_digits_lsf(s2)) == "1243"

    # Subtraction with borrow and leading-zero cancellation: (105)_12 - (↋7)_12 = (↊)_12
    m_sub, n_sub = parse_int("105"), parse_int("↋7")
    assert m_sub == 149 and n_sub == 139
    diff = sub_digits_lsf(to_digits_lsf(m_sub), to_digits_lsf(n_sub))
    assert diff == (10,)
    assert format_int(from_digits_lsf(diff)) == "↊"

    # Multiplication: (2↋)_12 * (15)_12 = (417)_12
    x_mul, y_mul = parse_int("2↋"), parse_int("15")
    assert x_mul == 35 and y_mul == 17
    assert format_int(from_digits_lsf(mul_digit_lsf(5, to_digits_lsf(x_mul)))) == "127"
    prod = mul_digits_lsf(to_digits_lsf(x_mul), to_digits_lsf(y_mul))
    assert format_int(from_digits_lsf(prod)) == "417"

    # Long division: (2↊8)_12 / 7 = (4↋)_12 remainder 3
    div_n = parse_int("2↊8")
    assert div_n == 416
    q_lsf, rem = divmod_digits_lsf(to_digits_lsf(div_n), 7)
    assert format_int(from_digits_lsf(q_lsf)) == "4↋"
    assert rem == 3


def test_invalid_algorithm_inputs() -> None:
    with pytest.raises(ValueError):
        normalize_lsf([12])
    with pytest.raises(ValueError):
        add_digits_lsf([-1], [0])
    with pytest.raises(ValueError):
        sub_digits_lsf(to_digits_lsf(5), to_digits_lsf(6))
    with pytest.raises(ValueError):
        mul_digit_lsf(12, [1])
    with pytest.raises(ValueError):
        divmod_digits_lsf([1, 2], 0)
