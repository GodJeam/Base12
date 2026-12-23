"""Exact base-12 congruence and divisibility criteria (Chapter 2)."""

from __future__ import annotations

from base12.core import from_digits_lsf, to_digits_lsf


def last_k_digits_value(n: int, k: int) -> int:
    """Return the value of the ``k`` least significant base-12 digits of ``n``."""
    if k < 0:
        raise ValueError(f"Expected non-negative k, got {k}.")
    return from_digits_lsf(to_digits_lsf(n)[:k])


def digits_sum(n: int) -> int:
    """Return the sum of the base-12 digits of ``n`` (matches ``Base12.digitsSum``)."""
    return sum(to_digits_lsf(n))


def eval_digits_at(n: int, c: int) -> int:
    """Evaluate ``sum(d_i * c^i)`` over the LSF base-12 digits of ``n``."""
    total = 0
    for d in reversed(to_digits_lsf(n)):
        total = total * c + d
    return total


def alt_digits_sum(n: int) -> int:
    """Return the alternating sum ``d_0 - d_1 + d_2 - ...`` (matches ``Base12.altDigitsSum``)."""
    return eval_digits_at(n, -1)


def alt_block_sum(n: int, block_len: int) -> int:
    """Return the alternating sum of ``block_len``-digit base-12 blocks of ``n``."""
    if block_len <= 0:
        raise ValueError(f"Expected positive block_len, got {block_len}.")
    digits = to_digits_lsf(n)
    total = 0
    sign = 1
    for i in range(0, len(digits), block_len):
        block_val = from_digits_lsf(digits[i : i + block_len])
        total += sign * block_val
        sign = -sign
    return total


def is_palindrome_base12(n: int) -> bool:
    """Return True iff the LSF base-12 digit sequence of ``n`` is a palindrome."""
    digits = to_digits_lsf(n)
    return digits == digits[::-1]
