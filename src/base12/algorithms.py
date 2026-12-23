"""Positional base-12 arithmetic algorithms on LSF digit sequences (Chapter 5).

Mirrors the executable algorithms formalized in ``formal/Base12/Algorithms.lean``:
canonical normalization, column addition with carry, column subtraction with borrow,
single-digit and schoolbook multiplication, and MSF-to-LSF positional long division.
"""

from __future__ import annotations

from collections.abc import Sequence

from base12.core import RADIX, from_digits_lsf, to_digits_lsf


def _validate_digits(digits: Sequence[int]) -> None:
    for d in digits:
        if d < 0 or d >= RADIX:
            raise ValueError(f"Base-12 digit must be in 0..11, got {d}.")


def normalize_lsf(digits: Sequence[int]) -> tuple[int, ...]:
    """Strip trailing zeros from an LSF base-12 digit sequence."""
    _validate_digits(digits)
    end = len(digits)
    while end > 0 and digits[end - 1] == 0:
        end -= 1
    return tuple(digits[:end])


def add_digits_lsf(a: Sequence[int], b: Sequence[int]) -> tuple[int, ...]:
    """Column base-12 addition of two LSF digit sequences with carry propagation."""
    _validate_digits(a)
    _validate_digits(b)
    out: list[int] = []
    carry = 0
    max_len = max(len(a), len(b))
    for i in range(max_len):
        da = a[i] if i < len(a) else 0
        db = b[i] if i < len(b) else 0
        total = da + db + carry
        out.append(total % RADIX)
        carry = total // RADIX
    if carry:
        out.extend(to_digits_lsf(carry))
    return tuple(out)


def sub_digits_lsf(a: Sequence[int], b: Sequence[int]) -> tuple[int, ...]:
    """Canonical base-12 column subtraction of LSF digit sequences for ``val(b) <= val(a)``."""
    _validate_digits(a)
    _validate_digits(b)
    if from_digits_lsf(b) > from_digits_lsf(a):
        raise ValueError("Cannot subtract a larger base-12 numeral from a smaller one in N.")
    out: list[int] = []
    borrow = 0
    for i, da in enumerate(a):
        db = b[i] if i < len(b) else 0
        subtrahend = db + borrow
        if subtrahend <= da:
            out.append(da - subtrahend)
            borrow = 0
        else:
            out.append(da + RADIX - subtrahend)
            borrow = 1
    return normalize_lsf(out)


def mul_digit_lsf(k: int, a: Sequence[int]) -> tuple[int, ...]:
    """Multiply an LSF base-12 digit sequence by a single base-12 digit ``k``."""
    if k < 0 or k >= RADIX:
        raise ValueError(f"Single base-12 factor must be in 0..11, got {k}.")
    _validate_digits(a)
    out: list[int] = []
    carry = 0
    for da in a:
        total = da * k + carry
        out.append(total % RADIX)
        carry = total // RADIX
    if carry:
        out.extend(to_digits_lsf(carry))
    return tuple(out)


def mul_digits_lsf(a: Sequence[int], b: Sequence[int]) -> tuple[int, ...]:
    """Canonical schoolbook base-12 multiplication of two LSF digit sequences."""
    _validate_digits(a)
    _validate_digits(b)
    acc: tuple[int, ...] = ()
    for shift, db in enumerate(b):
        partial = mul_digit_lsf(db, a)
        shifted = (0,) * shift + partial
        acc = add_digits_lsf(acc, shifted)
    return normalize_lsf(acc)


def divmod_digits_lsf(a: Sequence[int], d: int) -> tuple[tuple[int, ...], int]:
    """Positional base-12 long division of LSF dividend ``a`` by positive divisor ``d``.

    Returns ``(canonical_quotient_lsf, remainder)`` matching ``Base12.divModDigits``.
    """
    _validate_digits(a)
    if d <= 0:
        raise ValueError(f"Divisor must be positive, got {d}.")
    q_msf: list[int] = []
    rem = 0
    for digit in reversed(a):
        cur = RADIX * rem + digit
        q_msf.append(cur // d)
        rem = cur % d
    q_lsf = normalize_lsf(tuple(reversed(q_msf)))
    return q_lsf, rem
