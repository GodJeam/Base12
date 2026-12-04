# Notational & Editorial Conventions

> **Status:** Draft — conventions are intentionally kept provisional until formally finalized.
> Both the LaTeX treatise (`tex/preamble.tex`) and the Python verification library (`src/base12/core.py`)
> abstract digit symbols behind configurable macros/alphabets so notation can be changed globally without
> rewriting content.

## Open Decisions

1. **Digit glyphs for ten ($10_{10}$) and eleven ($11_{10}$):**
   - Candidates: Pitman symbols (`↊`, `↋`), letters (`T`, `E` or `X`, `E`), or hexadecimal-style (`A`, `B`).
   - Current provisional placeholder: `A`, `B` in code; `\dek`, `\el` macros in LaTeX.
2. **Radix separator:**
   - Candidates: semicolon (`;`, traditional dozenal notation) vs. period (`.`).
   - Current provisional placeholder: `;` via `\radixsep` in LaTeX and configurable in Python.
3. **Explicit base annotation:**
   - Decide when to write explicit subscripts (e.g., $(10)_{12}$ vs. $(10)_{10}$) when comparing bases.
4. **Spoken / written nomenclature:**
   - Naming convention for powers of twelve ($12^1, 12^2, 12^3, \dots$) if used in prose.

## Structural Standards (Agreed)

- **Language:** English across the treatise, documentation, code, and formal proofs.
- **Mathematical style:** Formal theorem-proof exposition (`Definition`, `Lemma`, `Proposition`, `Theorem`, `Corollary`, `Remark`, `Example`).
- **Verification rule:** Every numerical table is code-generated (`tex/generated/`), every computational claim is covered by `pytest`, and core theorems are linked to Lean 4 proofs in `formal/`.
