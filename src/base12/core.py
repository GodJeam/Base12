"""Core exact base-12 positional representation and rational expansion utilities.

Digit arithmetic operates on integers in ``range(12)`` so that mathematical logic
is decoupled from surface notational conventions (see ``CONVENTIONS.md``).
"""

from __future__ import annotations

from dataclasses import dataclass
from fractions import Fraction
from typing import Iterable

RADIX: int = 12


@dataclass(frozen=True)
class DigitAlphabet:
    """Configurable surface notation for base-12 digits and radix separator."""

    digits: tuple[str, ...]
    radix_point: str = ";"

    def __post_init__(self) -> None:
        if len(self.digits) != RADIX:
            raise ValueError(f"Expected {RADIX} digit symbols, got {len(self.digits)}.")
        if len(set(self.digits)) != RADIX:
            raise ValueError("Digit symbols must be distinct.")
        if any(len(sym) != 1 for sym in self.digits):
            raise ValueError("Each digit symbol must be a single character.")
        if self.radix_point in self.digits or self.radix_point in {"+", "-"}:
            raise ValueError("Radix point must not collide with digits or sign characters.")

    def digit_to_char(self, d: int) -> str:
        if not (0 <= d < RADIX):
            raise ValueError(f"Digit out of range 0..{RADIX - 1}: {d}")
        return self.digits[d]

    def char_to_digit(self, ch: str) -> int:
        try:
            return self.digits.index(ch)
        except ValueError as exc:
            raise ValueError(f"Invalid base-12 digit symbol: {ch!r}") from exc


PITMAN_ALPHABET = DigitAlphabet(
    digits=("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "↊", "↋"),
    radix_point=";",
)

ASCII_ALPHABET = DigitAlphabet(
    digits=("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B"),
    radix_point=";",
)

DEFAULT_ALPHABET = PITMAN_ALPHABET

_LATEX_DIGITS: tuple[str, ...] = (
    "0",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    r"\dek",
    r"\el",
)


def _validate_digits(digits: Iterable[int]) -> tuple[int, ...]:
    result = tuple(digits)
    for d in result:
        if not isinstance(d, int) or isinstance(d, bool) or not (0 <= d < RADIX):
            raise ValueError(f"Invalid base-12 digit: {d!r}")
    return result


def to_digits_lsf(n: int) -> tuple[int, ...]:
    """Return base-12 digits of a non-negative integer, least-significant first.

    Follows Lean / Mathlib's ``Nat.digits 12`` convention: ``to_digits_lsf(0) == ()``.
    """
    if n < 0:
        raise ValueError(f"Expected non-negative integer, got {n}.")
    out: list[int] = []
    while n > 0:
        n, rem = divmod(n, RADIX)
        out.append(rem)
    return tuple(out)


def from_digits_lsf(digits: Iterable[int]) -> int:
    """Evaluate a least-significant-first sequence of base-12 digits."""
    seq = _validate_digits(digits)
    total = 0
    for d in reversed(seq):
        total = total * RADIX + d
    return total


def to_digits_msf(n: int) -> tuple[int, ...]:
    """Return canonical base-12 digits of a non-negative integer, most-significant first.

    Returns ``(0,)`` for ``n == 0``.
    """
    if n < 0:
        raise ValueError(f"Expected non-negative integer, got {n}.")
    if n == 0:
        return (0,)
    return tuple(reversed(to_digits_lsf(n)))


def from_digits_msf(digits: Iterable[int]) -> int:
    """Evaluate a most-significant-first sequence of base-12 digits."""
    seq = _validate_digits(digits)
    total = 0
    for d in seq:
        total = total * RADIX + d
    return total


def format_int(n: int, alphabet: DigitAlphabet = DEFAULT_ALPHABET) -> str:
    """Format an integer in base 12 using ``alphabet``."""
    sign = "-" if n < 0 else ""
    body = "".join(alphabet.digit_to_char(d) for d in to_digits_msf(abs(n)))
    return f"{sign}{body}"


def parse_int(text: str, alphabet: DigitAlphabet = DEFAULT_ALPHABET) -> int:
    """Parse a signed base-12 integer string using ``alphabet``."""
    s = text.strip()
    if not s:
        raise ValueError("Cannot parse empty string as base-12 integer.")
    sign = 1
    if s[0] == "-":
        sign = -1
        s = s[1:]
    elif s[0] == "+":
        s = s[1:]
    if not s:
        raise ValueError(f"Missing digits in base-12 integer: {text!r}")
    digits = [alphabet.char_to_digit(ch) for ch in s]
    return sign * from_digits_msf(digits)


@dataclass(frozen=True)
class RationalExpansion:
    """Exact base-12 positional expansion of a rational number."""

    sign: int
    integer_digits: tuple[int, ...]
    non_repeating: tuple[int, ...]
    repeating: tuple[int, ...]

    @property
    def is_terminating(self) -> bool:
        return len(self.repeating) == 0


def expand_rational(q: Fraction) -> RationalExpansion:
    """Compute the exact base-12 expansion (terminating or periodic) of ``q``."""
    if not isinstance(q, Fraction):
        q = Fraction(q)
    sign = -1 if q < 0 else 1
    q_abs = abs(q)
    int_part, rem = divmod(q_abs.numerator, q_abs.denominator)
    den = q_abs.denominator

    seen: dict[int, int] = {}
    frac_digits: list[int] = []
    while rem != 0 and rem not in seen:
        seen[rem] = len(frac_digits)
        digit, rem = divmod(rem * RADIX, den)
        frac_digits.append(digit)

    if rem == 0:
        non_repeating = tuple(frac_digits)
        repeating: tuple[int, ...] = ()
    else:
        split = seen[rem]
        non_repeating = tuple(frac_digits[:split])
        repeating = tuple(frac_digits[split:])

    return RationalExpansion(
        sign=sign,
        integer_digits=to_digits_msf(int_part),
        non_repeating=non_repeating,
        repeating=repeating,
    )


def rational_from_expansion(exp: RationalExpansion) -> Fraction:
    """Reconstruct the exact ``Fraction`` represented by ``exp``."""
    int_val = from_digits_msf(exp.integer_digits)
    k = len(exp.non_repeating)
    p = len(exp.repeating)

    value = Fraction(int_val)
    if k > 0:
        value += Fraction(from_digits_msf(exp.non_repeating), RADIX**k)
    if p > 0:
        value += Fraction(from_digits_msf(exp.repeating), (RADIX**k) * (RADIX**p - 1))

    return -value if exp.sign < 0 else value


def _digits_to_latex(digits: Iterable[int]) -> str:
    return "".join(_LATEX_DIGITS[d] for d in _validate_digits(digits))


def format_latex_int(n: int) -> str:
    """Format an integer using the treatise LaTeX macros (e.g. ``\\bTwelve{1\\dek\\el}``)."""
    sign = "-" if n < 0 else ""
    body = _digits_to_latex(to_digits_msf(abs(n)))
    return f"{sign}\\bTwelve{{{body}}}"


def format_latex_rational(q: Fraction) -> str:
    """Format a rational number using the treatise LaTeX macros."""
    exp = expand_rational(q)
    sign = "-" if exp.sign < 0 else ""
    int_str = _digits_to_latex(exp.integer_digits)
    if not exp.non_repeating and not exp.repeating:
        return f"{sign}\\bTwelve{{{int_str}}}"

    nr_str = _digits_to_latex(exp.non_repeating)
    rep_str = f"\\overline{{{_digits_to_latex(exp.repeating)}}}" if exp.repeating else ""
    sep = r"\radixsep " if nr_str and not nr_str.startswith("\\") else r"\radixsep"
    return f"{sign}\\bTwelve{{{int_str}{sep}{nr_str}{rep_str}}}"
