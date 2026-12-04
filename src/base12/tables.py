"""LaTeX table generator scaffold for ``tex/generated/``.

Run with ``python -m base12.tables`` to regenerate derived LaTeX artifacts.
"""

from __future__ import annotations

from pathlib import Path

GENERATED_DIR = Path(__file__).resolve().parents[2] / "tex" / "generated"


def main() -> None:
    """Entry point for generating LaTeX tables (populated as chapters are written)."""
    GENERATED_DIR.mkdir(parents=True, exist_ok=True)


if __name__ == "__main__":
    main()
