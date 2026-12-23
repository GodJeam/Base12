"""Unit tests for ``base12.divisibility`` (Chapter 2 criteria)."""

import pytest

from base12 import (
    alt_block_sum,
    alt_digits_sum,
    digits_sum,
    eval_digits_at,
    format_int,
    format_latex_int,
    is_palindrome_base12,
    last_k_digits_value,
    parse_int,
    to_digits_lsf,
)


def test_single_and_two_digit_divisors() -> None:
    for n in range(0, 2000):
        last1 = last_k_digits_value(n, 1)
        last2 = last_k_digits_value(n, 2)
        for d in (2, 3, 4, 6, 12):
            assert (n % d == 0) == (last1 % d == 0)
        assert (n % 12 == 0) == (last1 == 0)
        for d in (8, 9, 16):
            assert (n % d == 0) == (last2 % d == 0)


def test_eleven_divisibility_and_casting_out_elevens() -> None:
    for n in range(0, 3000):
        assert n % 11 == digits_sum(n) % 11
        assert (n % 11 == 0) == (digits_sum(n) % 11 == 0)

    for a in range(0, 80):
        for b in range(0, 80):
            assert digits_sum(a + b) % 11 == (digits_sum(a) + digits_sum(b)) % 11
            assert digits_sum(a * b) % 11 == (digits_sum(a) * digits_sum(b)) % 11


def test_thirteen_divisibility_and_palindromes() -> None:
    for n in range(0, 3000):
        assert n % 13 == alt_digits_sum(n) % 13
        assert (n % 13 == 0) == (alt_digits_sum(n) % 13 == 0)
        if is_palindrome_base12(n) and len(to_digits_lsf(n)) % 2 == 0:
            assert n % 13 == 0


def test_five_and_seven_divisibility() -> None:
    for n in range(0, 3000):
        assert n % 5 == eval_digits_at(n, 2) % 5
        assert (n % 5 == 0) == (eval_digits_at(n, 2) % 5 == 0)
        assert (n % 5 == 0) == (alt_block_sum(n, 2) % 5 == 0)

        assert n % 7 == eval_digits_at(n, -2) % 7
        assert (n % 7 == 0) == (eval_digits_at(n, -2) % 7 == 0)
        assert (n % 7 == 0) == (alt_block_sum(n, 3) % 7 == 0)


def test_chapter2_worked_examples() -> None:
    # Casting out elevens example: (1↊5)_12 * (2↋)_12
    a = parse_int("1↊5")
    b = parse_int("2↋")
    prod = a * b
    assert a == 269
    assert b == 35
    assert prod == 9415
    assert format_int(prod) == "5547"
    assert format_latex_int(prod) == r"\bTwelve{5547}"
    assert digits_sum(a) == 16  # ≡ 5 (mod 11)
    assert digits_sum(b) == 13  # ≡ 2 (mod 11)
    assert digits_sum(prod) == 21  # ≡ 10 (mod 11) == 5 * 2 (mod 11)
    assert (digits_sum(a) * digits_sum(b)) % 11 == digits_sum(prod) % 11 == 10

    # Divisibility by 11 example: (3↋47)_12
    n11 = parse_int("3↋47")
    assert digits_sum(n11) == 3 + 11 + 4 + 7 == 25
    assert n11 % 11 == 3
    n11_ok = parse_int("3↋44")
    assert digits_sum(n11_ok) == 22
    assert n11_ok % 11 == 0

    # Divisibility by 13 and even-length palindrome: (1↊↊1)_12 = 3289 = 13 * 253
    pal = parse_int("1↊↊1")
    assert pal == 3289
    assert is_palindrome_base12(pal)
    assert alt_digits_sum(pal) == 0
    assert pal % 13 == 0

    # Divisibility by 5 and 7 examples
    n5 = parse_int("2341")
    assert n5 == 3937
    assert eval_digits_at(n5, 2) == 1 + 2 * 4 + 4 * 3 + 8 * 2 == 37
    n5_ok = parse_int("2344")
    assert n5_ok == 3940
    assert eval_digits_at(n5_ok, 2) == 40
    assert alt_block_sum(n5_ok, 2) == parse_int("44") - parse_int("23") == 52 - 27 == 25
    assert n5_ok % 5 == 0

    n7 = parse_int("102109")
    assert alt_block_sum(n7, 3) == parse_int("109") - parse_int("102") == 7
    assert n7 % 7 == 0
    assert eval_digits_at(n7, -2) % 7 == 0


def test_invalid_divisibility_inputs() -> None:
    with pytest.raises(ValueError):
        last_k_digits_value(10, -1)
    with pytest.raises(ValueError):
        alt_block_sum(10, 0)
