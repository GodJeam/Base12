# Contributing to Base12

Thank you for contributing to **Base12**. Because this repository combines a formal
LaTeX treatise, web documentation, computational verification in Python, and
machine-checked proofs in Lean 4, all contributions must follow a consistent
editorial and verification workflow.

## 1. Mathematical & Editorial Conventions

Before editing any document or source file, read [CONVENTIONS.md](CONVENTIONS.md).
In particular:

- Write all treatise prose, documentation, comments, and commit messages in **English**.
- Use the defined notational macros (`\dek`, `\el`, `\radixsep`, `\bTwelve{...}`, `\bTen{...}`)
  in LaTeX and MathJax rather than hardcoding glyphs.
- Do not use long dashes (em-dashes or en-dashes) in prose; use colons, parentheses,
  or separate sentences instead.
- Never hand-write numerical tables in `tex/chapters/`; generate them via Python into
  `tex/generated/`.

## 2. Commit Messages (Conventional Commits)

This repository uses [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<scope>): <short imperative summary>
```

### Allowed Types

- `feat`: new mathematical content, theorems, proofs, algorithms, or documentation chapters
- `fix`: corrections to proofs, calculations, notation, LaTeX, or build configuration
- `docs`: updates to `docs/`, `README.md`, `CONVENTIONS.md`, or `CONTRIBUTING.md`
- `test`: additions or improvements to Python tests in `tests/`
- `refactor`: restructuring code or proofs without changing mathematical results
- `ci`: changes to `.github/workflows/`
- `chore`: repository maintenance, dependencies, or tooling updates

### Recommended Scopes

Use the repository layer affected by the change: `tex`, `formal`, `python`, `docs`, `ci`, `conventions`, or `repo`.

### Examples

```text
feat(formal): prove base-12 divisibility criterion for eleven
feat(tex): add Chapter 2 on congruences and divisibility
test(python): add unit tests for base-12 multiplication tables
docs(chapters): add Chapter 2 reference table
fix(tex): correct cross-reference label in Chapter 1
```

## 3. Synchronization Across Layers

When adding a new theorem or chapter, keep all relevant layers aligned:

1. **Formal proof (`formal/`):** formalize the theorem in Lean 4 without `sorry`.
2. **Computational verification (`src/base12/`, `tests/`):** implement exact algorithms,
   add `pytest` coverage, and regenerate any tables in `tex/generated/`.
3. **Formal treatise (`tex/`):** write the definition, statement, and proof with a
   `\leanref{...}` reference pointing to the Lean declaration.
4. **Web reference (`docs/`):** update the corresponding summary page and verification status.

## 4. Local Verification Before Pushing

Run the available local checks before committing or opening a pull request:

```bash
# Python tests
.venv/bin/pytest -v

# LaTeX treatise PDF
(cd tex && latexmk -pdf -interaction=nonstopmode -halt-on-error main.tex)

# MkDocs site with staged PDF
cp tex/main.pdf docs/pdf/base12.pdf
.venv/bin/mkdocs build --strict

# Lean 4 build (when elan/lake is installed locally)
(cd formal && lake exe cache get && lake build)
```

## 5. Pull Requests & CI

All automated jobs in `.github/workflows/ci.yml` (Python tests, LaTeX PDF compilation,
MkDocs strict build, and Lean 4 formal build) must pass with zero `sorry`s before merging
into `main`.
