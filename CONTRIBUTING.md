# Contributing

Thanks for helping improve `marked-flexoki`.

## Source of truth

Both stylesheets under `styles/` (`Flexoki.css` and `Flexoki-Serif.css`) are generated from `src/base.css` by `script/build.rb`. Edit `src/base.css` or `script/build.rb`, then regenerate:

```sh
make build
```

## Verification

Run the build freshness, selector, fallback, and WCAG AA contrast checks before opening a pull request:

```sh
make check
make lint
```

## Visual checks

When changing typography, spacing, or colors, open `samples/specimen.md` in Marked 2 and verify:

1. Light mode, dark mode (`prefers-color-scheme: dark`), and Marked 2 Dark Mode (`Option-Command-I`, `body.inverted`).
2. Both Sans (`Flexoki.css`) and Serif (`Flexoki-Serif.css`) variants.
3. Print / PDF export preview (`@media print` always uses light ink on a white page).

## Pull requests

Keep pull requests focused on one change, include before/after screenshots for visual changes, and ensure CI is green.
