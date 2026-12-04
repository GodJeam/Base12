# Conventions

!!! note "Work in Progress"
    Surface notational conventions have not yet been finalized. See [`CONVENTIONS.md`](https://github.com/GodJeam/Base12/blob/main/CONVENTIONS.md) in the repository root for the active list of open decisions.

## Provisional Placeholders

Until finalized, both the LaTeX treatise and the Python verification engine abstract surface symbols so they can be updated globally from a single place:

- **LaTeX (`tex/preamble.tex`):** semantic macros `\dek`, `\el`, `\radixsep`, `\bTwelve{...}`, `\bTen{...}`.
- **Python (`src/base12/core.py`):** internal arithmetic runs on integer digits in `0..11`, with formatting decoupled into `DigitAlphabet`.
- **Lean 4 (`formal/`):** mathematical statements work directly over `Fin 12` and `Nat.digits 12`, completely independent of glyphs.
