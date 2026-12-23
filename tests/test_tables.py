"""Tests verifying generated LaTeX tables in ``tex/generated/``."""

from base12.tables import (
    GENERATED_DIR,
    render_addition_table,
    render_multiplication_table,
    render_numerals_table,
    render_power_residues_mod12_table,
    render_powers_of_12_mod_table,
    render_powers_of_12_table,
    render_primes_base12_table,
    render_unit_fractions_table,
)


def test_numerals_table_content_and_sync() -> None:
    rendered = render_numerals_table(24)
    assert r"\(\bTen{10}\) & \((10)\) & \(\bTwelve{\dek}\)" in rendered
    assert r"\(\bTen{11}\) & \((11)\) & \(\bTwelve{\el}\)" in rendered
    assert r"\(\bTen{23}\) & \((11, 1)\) & \(\bTwelve{1\el}\)" in rendered

    disk_path = GENERATED_DIR / "numerals_0_to_23.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_powers_of_12_table_content_and_sync() -> None:
    rendered = render_powers_of_12_table(6)
    assert r"\(0\) & \(\bTen{1}\) & \(\bTwelve{1}\) & \(1\)" in rendered
    assert r"\(2\) & \(\bTen{144}\) & \(\bTwelve{100}\) & \(3\)" in rendered
    assert r"\(6\) & \(\bTen{2985984}\) & \(\bTwelve{1000000}\) & \(7\)" in rendered

    disk_path = GENERATED_DIR / "powers_of_12.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_powers_of_12_mod_table_content_and_sync() -> None:
    rendered = render_powers_of_12_mod_table()
    assert r"\(11\) & \(1\) & \(1\) & \(1\) & \(1\) & \(1\) & \(1\)" in rendered
    assert r"\(13\) & \(1\) & \(-1\) & \(1\) & \(-1\) & \(1\) & \(-1\)" in rendered
    assert r"\(5\) & \(1\) & \(2\) & \(-1\) & \(-2\) & \(1\) & \(2\)" in rendered
    assert r"\(7\) & \(1\) & \(-2\) & \(-3\) & \(-1\) & \(2\) & \(3\)" in rendered

    disk_path = GENERATED_DIR / "powers_of_12_mod.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_power_residues_mod12_table_content_and_sync() -> None:
    rendered = render_power_residues_mod12_table()
    assert r"  \(\dek\) & \(4\) & \(4\) & \(4\) & no \\" in rendered
    assert r"  \(\el\) & \(1\) & \(\el\) & \(1\) & yes \\" in rendered

    disk_path = GENERATED_DIR / "power_residues_mod12.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_primes_base12_table_content_and_sync() -> None:
    rendered = render_primes_base12_table(24)
    assert r"\(\bTen{11}\) & \(\bTwelve{\el}\) & \(\el\) & \(\bTwelve{\dek1}\)" in rendered
    assert r"\(\bTen{89}\) & \(\bTwelve{75}\) & \(5\) & \(\bTwelve{4701}\)" in rendered

    disk_path = GENERATED_DIR / "primes_base12.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_unit_fractions_table_content_and_sync() -> None:
    rendered = render_unit_fractions_table(24)
    assert r"  \(3\) & \(3\) & \(\bTwelve{0\radixsep 4}\) & \(1\) & \(0\) & yes / no \\" in rendered
    assert r"  \(11\) & \(11\) & \(\bTwelve{0\radixsep\overline{1}}\) & \(0\) & \(1\) & no / no \\" in rendered
    assert r"  \(13\) & \(13\) & \(\bTwelve{0\radixsep\overline{0\el}}\) & \(0\) & \(2\) & no / no \\" in rendered

    disk_path = GENERATED_DIR / "unit_fractions_base12.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_addition_table_content_and_sync() -> None:
    rendered = render_addition_table()
    # ↋ + ↋ = (1↊)_12, 6 + 6 = (10)_12, 7 + 8 = (13)_12
    assert r"\(\el\) & \(\el\) & \(10\) & \(11\) & \(12\) & \(13\) & \(14\) & \(15\) & \(16\) & \(17\) & \(18\) & \(19\) & \(1\dek\) \\" in rendered
    assert r"\(6\) & \(6\) & \(7\) & \(8\) & \(9\) & \(\dek\) & \(\el\) & \(10\)" in rendered

    disk_path = GENERATED_DIR / "addition_table_base12.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered


def test_multiplication_table_content_and_sync() -> None:
    rendered = render_multiplication_table()
    # ↋ * ↋ = (↊1)_12, 6 * 6 = (30)_12, 5 * ↋ = (47)_12
    assert r"\(\el\) & \(0\) & \(\el\) & \(1\dek\) & \(29\) & \(38\) & \(47\) & \(56\) & \(65\) & \(74\) & \(83\) & \(92\) & \(\dek1\) \\" in rendered
    assert r"\(6\) & \(0\) & \(6\) & \(10\) & \(16\) & \(20\) & \(26\) & \(30\)" in rendered

    disk_path = GENERATED_DIR / "multiplication_table_base12.tex"
    assert disk_path.exists(), "Run `python -m base12.tables` to generate missing tables."
    assert disk_path.read_text(encoding="utf-8") == rendered
