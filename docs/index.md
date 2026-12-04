# Base12

A formal reformulation of the definitions, rules, and theorems of elementary arithmetic in the **base-12** (duodecimal) positional numeral system.

!!! info "Treatise PDF"
    The complete typeset LaTeX treatise is automatically built and published alongside this site:

    **[Download `base12.pdf`](pdf/base12.pdf)**

## Project Architecture

The project is organized around four synchronized layers:

| Layer | Location | Role |
| :--- | :--- | :--- |
| **Formal Treatise (LaTeX)** | `tex/` | Full definitions, theorems, proofs, and auto-generated tables compiled into `base12.pdf`. |
| **Web Reference (GitHub Pages)** | `docs/` | Fast searchable index of statements, verification status, and direct links to proofs and PDFs. |
| **Computational Verification (Python)** | `src/base12/`, `tests/` | Exact base-12 integer/rational arithmetic, table generation (`tex/generated/`), and automated `pytest` checks. |
| **Formal Verification (Lean 4)** | `formal/` | Machine-checked proofs built on Lean 4 + Mathlib. |

## Scope

The work explicitly separates:

- **Base-invariant results** rooted in the algebraic structure of $\mathbb{N}$, $\mathbb{Z}$, and $\mathbb{Q}$ (ring laws, Euclidean division, GCD/LCM, unique prime factorization).
- **Representation-dependent results** shaped by $12 = 2^2 \cdot 3$ (divisibility criteria, casting out elevens, prime and quadratic residues modulo $12$, terminating vs. periodic duodecimal expansions, and positional algorithms).
