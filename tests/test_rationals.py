"""Unit tests for ``base12.rationals`` (Chapter 4 theorems and examples)."""

from fractions import Fraction
import pytest

from base12 import (
    RationalExpansion,
    expand_rational,
    factor_2_3_part,
    format_latex_rational,
    from_digits_lsf,
    is_terminating_base10,
    is_terminating_base12,
    multiplicative_order,
    period_length_base12,
    preperiod_length_base12,
    rational_from_expansion,
)


def test_termination_preperiod_and_period_lengths() -> None:
    for d in range(1, 300):
        q = Fraction(1, d)
        exp = expand_rational(q)
        assert is_terminating_base12(q) == exp.is_terminating
        assert len(exp.non_repeating) == preperiod_length_base12(d)
        assert len(exp.repeating) == period_length_base12(d)
        assert rational_from_expansion(exp) == q


def test_terminating_count_base12_vs_base10() -> None:
    term12 = [n for n in range(2, 25) if is_terminating_base12(Fraction(1, n))]
    term10 = [n for n in range(2, 25) if is_terminating_base10(Fraction(1, n))]
    assert term12 == [2, 3, 4, 6, 8, 9, 12, 16, 18, 24]
    assert term10 == [2, 4, 5, 8, 10, 16, 20]
    assert len(term12) == 10
    assert len(term10) == 7


def test_radix_pow_sub_one_as_replicate_el() -> None:
    for p in range(0, 8):
        assert 12**p - 1 == from_digits_lsf((11,) * p)


def test_chapter4_worked_examples() -> None:
    # Terminating unit fractions
    assert format_latex_rational(Fraction(1, 2)) == r"\bTwelve{0\radixsep 6}"
    assert format_latex_rational(Fraction(1, 3)) == r"\bTwelve{0\radixsep 4}"
    assert format_latex_rational(Fraction(1, 4)) == r"\bTwelve{0\radixsep 3}"
    assert format_latex_rational(Fraction(1, 6)) == r"\bTwelve{0\radixsep 2}"
    assert format_latex_rational(Fraction(1, 8)) == r"\bTwelve{0\radixsep 16}"
    assert format_latex_rational(Fraction(1, 9)) == r"\bTwelve{0\radixsep 14}"
    assert format_latex_rational(Fraction(1, 12)) == r"\bTwelve{0\radixsep 1}"

    # Purely periodic: 1/5, 1/7, 1/11, 1/13
    assert multiplicative_order(12, 5) == 4
    assert format_latex_rational(Fraction(1, 5)) == r"\bTwelve{0\radixsep\overline{2497}}"
    assert multiplicative_order(12, 7) == 6
    assert format_latex_rational(Fraction(1, 7)) == r"\bTwelve{0\radixsep\overline{186\dek35}}"
    assert multiplicative_order(12, 11) == 1
    assert format_latex_rational(Fraction(1, 11)) == r"\bTwelve{0\radixsep\overline{1}}"
    assert multiplicative_order(12, 13) == 2
    assert format_latex_rational(Fraction(1, 13)) == r"\bTwelve{0\radixsep\overline{0\el}}"

    # Mixed periodic: 1/10 = 1/(2*5) -> k=1, p=4; (0;1\overline{4})_12 -> (1*11 + 4)/(12*11) = 15/132 = 5/44
    assert factor_2_3_part(10) == (1, 0, 5)
    assert preperiod_length_base12(10) == 1
    assert period_length_base12(10) == 4
    assert format_latex_rational(Fraction(1, 10)) == r"\bTwelve{0\radixsep 1\overline{2497}}"

    mixed = RationalExpansion(sign=1, integer_digits=(0,), non_repeating=(1,), repeating=(4,))
    assert rational_from_expansion(mixed) == Fraction(5, 44)
    assert expand_rational(Fraction(5, 44)) == mixed


def test_invalid_rational_inputs() -> None:
    with pytest.raises(ValueError):
        factor_2_3_part(0)
    with pytest.raises(ValueError):
        multiplicative_order(12, 6)
    with pytest.raises(ValueError):
        multiplicative_order(12, 0)
