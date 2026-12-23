"""Guard tests for documentation Markdown, math tables, and editorial conventions."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOCS_DIR = ROOT / "docs"
TEX_DIR = ROOT / "tex"


def test_no_unescaped_pipes_breaking_table_math() -> None:
    """Every Markdown table cell must have balanced `$` delimiters (use \\lvert/\\rvert/\\mid, not `|`)."""
    for md_file in sorted(DOCS_DIR.rglob("*.md")):
        for lineno, line in enumerate(md_file.read_text(encoding="utf-8").splitlines(), 1):
            stripped = line.strip()
            if not stripped.startswith("|"):
                continue
            # Split into table cells and ensure no cell has an odd number of `$` signs.
            cells = stripped.strip("|").split("|")
            for cell in cells:
                # Ignore inline code spans when counting `$` delimiters.
                outside_code = "".join(cell.split("`")[0::2])
                assert outside_code.count("$") % 2 == 0, (
                    f"Unbalanced `$` in Markdown table cell at "
                    f"{md_file.relative_to(ROOT)}:{lineno}: {cell!r} "
                    f"(use \\lvert, \\rvert, or \\mid instead of literal `|` inside math)"
                )


def test_no_long_dashes_in_documents() -> None:
    """Enforce CONVENTIONS.md rule prohibiting em-dashes and en-dashes in prose."""
    targets: list[Path] = [
        ROOT / "README.md",
        ROOT / "CONVENTIONS.md",
        ROOT / "CONTRIBUTING.md",
        *sorted(DOCS_DIR.rglob("*.md")),
        *sorted((TEX_DIR / "chapters").glob("*.tex")),
    ]
    for path in targets:
        text = path.read_text(encoding="utf-8")
        for forbidden in ("—", "–"):
            assert forbidden not in text, (
                f"Forbidden long dash {forbidden!r} found in {path.relative_to(ROOT)}"
            )
