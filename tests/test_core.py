"""Unit tests for ``base12.core``."""

from fractions import Fraction
import pytest

from base12 import (
    DigitAlphabet,
    expand_rational,
    format_int,
    from_digits_lsf,
    from_digits_msf,
    parse_int,
    rational_from_expansion,
    to_digits_lsf,
    to_digits_msf,
)


def test_lsf_digits_roundtrip_and_zero() -> None:
    assert to_digits_lsf(0) == ()
    assert from_digits_lsf(()) == 0
    assert to_digits_lsf(12) == (0, 1)
    assert to_digits_lsf(144) == (0, 0, 1)
    for n in range(0, 500):
        assert from_digits_lsf(to_digits_lsf(n)) == n


def test_msf_digits_roundtrip_and_zero() -> None:
    assert to_digits_msf(0) == (0,)
    assert from_digits_msf((0,)) == 0
    assert to_digits_msf(12) == (1, 0)
    assert to_digits_msf(1728) == (1, 0, 0, 0)
    for n in range(0, 500):
        assert from_digits_msf(to_digits_msf(n)) == n


def test_format_and_parse_default_and_custom_alphabet() -> None:
    assert format_int(0) == "0"
    assert format_int(10) == "A"
    assert format_int(11) == "B"
    assert format_int(12) == "10"
    assert format_int(-144) == "-100"

    pitman = DigitAlphabet(
        digits=("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "↊", "↋"),
        radix_point=";",
    )
    assert format_int(143, pitman) == "↋↋"
    assert parse_int("-↊↋", pitman) == -(10 * 12 + 11)

    for n in range(-200, 201):
        assert parse_int(format_int(n)) == n
        assert parse_int(format_int(n, pitman), pitman) == n


@pytest.mark.parametrize(
    ("q", "expected_nr", "expected_rep"),
    [
        (Fraction(1, 2), (6,), ()),
        (Fraction(1, 3), (4,), ()),
        (Fraction(1, 4), (3,), ()),
        (Fraction(1, 6), (2,), ()),
        (Fraction(1, 8), (1, 6), ()),
        (Fraction(1, 9), (1, 4), ()),
        (Fraction(1, 12), (1,), ()),
        (Fraction(1, 5), (), (2, 4, 9, 7)),
        (Fraction(1, 7), (), (1, 8, 6, 10, 3, 5)),
        (Fraction(1, 10), (1,), (2, 4, 9, 7)),
    ],
)
def test_known_unit_fraction_expansions(
    q: Fraction,
    expected_nr: tuple[int, ...],
    expected_rep: tuple[int, ...],
) -> None:
    exp = expand_rational(q)
    assert exp.sign == 1
    assert exp.integer_digits == (0,)
    assert exp.non_repeating == expected_nr
    assert exp.repeating == expected_rep
    assert exp.is_terminating == (len(expected_rep) == 0)
    assert rational_from_expansion(exp) == q


def test_rational_expansion_roundtrip() -> None:
    for den in range(1, 37):
        for num in range(-25, 26):
            q = Fraction(num, den)
            assert rational_from_expansion(expand_rational(q)) == q


def test_invalid_inputs_raise() -> None:
    with pytest.raises(ValueError):
        to_digits_lsf(-1)
    with pytest.raises(ValueError):
        from_digits_msf((12,))
    with pytest.raises(ValueError):
        parse_int("")
