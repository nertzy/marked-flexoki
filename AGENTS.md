# Agent Guide

See [Contributing](CONTRIBUTING.md).

## Layout

- `src/base.css` — single source CSS template shared by both stylesheets (`Flexoki.css` and `Flexoki-Serif.css`).
- `script/build.rb` — generates `styles/Flexoki*.css` (and validates freshness with `--check`).
- `styles/` — generated Marked 2 custom CSS files (checked in so users can download or install them directly).
- `test/verify_styles.rb` — verifies build freshness, expected stylesheet set, balanced CSS syntax, font fallback stacks, Marked 2 hooks (`#wrapper`, `body.inverted`, `.poetry`, footnotes, task lists, `.hljs`, `@media print`), code-block `bg-2` persistence against Marked 2's `fixPreBG()`, canonical Flexoki hex values, and WCAG AA contrast (>= 4.5:1).
- `samples/specimen.md` — Markdown specimen covering prose, headings, code, tables, footnotes, blockquotes, and task lists.

## Commands

- `make build` — regenerate `styles/*.css` from `src/base.css` and `script/build.rb`.
- `make check` — run `script/build.rb --check` and `test/verify_styles.rb`.
- `make lint` — run `markdownlint-cli2` and `jactionlint` when installed.

## Rules

- Edit `src/base.css` or `script/build.rb`, never hand-edit generated files under `styles/` without updating the generator.
- Keep every color grounded in the canonical Flexoki palette (`stephango.com/flexoki`) and preserve WCAG AA (>= 4.5:1) contrast on both `--fx-bg` and `--fx-bg-2`.
- Keep all files, docs, and commits maintainer-agnostic with no personal filesystem paths or private context.
