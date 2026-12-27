# Marked Flexoki

[![CI](https://github.com/nertzy/marked-flexoki/actions/workflows/ci.yml/badge.svg)](https://github.com/nertzy/marked-flexoki/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[Flexoki](https://stephango.com/flexoki) light and dark custom CSS themes for [Marked 2](https://marked2app.com), set in **IBM Plex** and **Lilex** with curated system font fallbacks.

All colors come from Steph Ango's canonical Flexoki palette and are checked against WCAG AA contrast (>= 4.5:1) for prose, links, tables, and syntax-highlighted code.

## Variants

| Stylesheet | Prose | Headings & UI | Code | Appearance |
| :--- | :--- | :--- | :--- | :--- |
| `styles/Flexoki.css` | IBM Plex Sans | IBM Plex Sans | Lilex | Auto (`prefers-color-scheme` + `body.inverted`) |
| `styles/Flexoki-Light.css` | IBM Plex Sans | IBM Plex Sans | Lilex | Light (supports `body.inverted`) |
| `styles/Flexoki-Dark.css` | IBM Plex Sans | IBM Plex Sans | Lilex | Dark |
| `styles/Flexoki-Serif.css` | IBM Plex Serif | IBM Plex Sans | Lilex | Auto (`prefers-color-scheme` + `body.inverted`) |
| `styles/Flexoki-Serif-Light.css` | IBM Plex Serif | IBM Plex Sans | Lilex | Light (supports `body.inverted`) |
| `styles/Flexoki-Serif-Dark.css` | IBM Plex Serif | IBM Plex Sans | Lilex | Dark |

All variants include built-in Flexoki `highlight.js` (`.hljs-*`) syntax colors, Marked 2 poetry mode, footnotes, task lists, TOC blocks, CriticMarkup, and crisp light-ink `@media print` styles for PDF export.

## Previews

### Sans — Light & Dark

![Flexoki Sans Light preview](images/preview-light.png)

![Flexoki Sans Dark preview](images/preview-dark.png)

### Serif — Light & Dark

![Flexoki Serif Light preview](images/preview-serif-light.png)

![Flexoki Serif Dark preview](images/preview-serif-dark.png)

## Installation

### Copy and register with Make

```sh
git clone https://github.com/nertzy/marked-flexoki.git
cd marked-flexoki
make install
```

This copies all six stylesheets into `~/Library/Application Support/Marked 2/Custom CSS/`.

To register them automatically via Marked 2's URL handler:

```sh
make register
```

Or add any `.css` file manually in **Marked 2 → Settings → Style → Custom Styles (+)**.

### Recommended Marked 2 settings

- **Dark mode:** `Flexoki.css` and `Flexoki-Serif.css` follow macOS Appearance automatically and also switch to Flexoki Dark when you toggle **Preview → Dark Mode** (<kbd>⌥</kbd><kbd>⌘</kbd><kbd>I</kbd>).
- **Syntax highlighting:** Marked 2's built-in syntax stylesheets load alongside custom CSS. If a built-in syntax theme overrides colors, choose a minimal syntax style or disable **Settings → Style → Syntax Highlighting → Theme** overrides as needed; Flexoki `.hljs-*` rules are scoped under `#wrapper` to take precedence cleanly.

## Fonts & Fallbacks

Install the primary fonts if you want the exact typography:

- [IBM Plex Sans](https://github.com/IBM/plex) and [IBM Plex Serif](https://github.com/IBM/plex) (Homebrew: `brew install --cask font-ibm-plex-sans font-ibm-plex-serif`)
- [Lilex](https://github.com/mishamyrt/Lilex) (Homebrew: `brew install --cask font-lilex`)

If any font is not installed, each stack falls back cleanly to standard macOS and cross-platform equivalents:

- **Sans:** `IBM Plex Sans` → `-apple-system`, `SF Pro Text`, `Inter`, `Helvetica Neue`, `Segoe UI`, `ui-sans-serif`, `system-ui`, `sans-serif`
- **Serif:** `IBM Plex Serif` → `Iowan Old Style`, `Charter`, `Source Serif 4`, `Newsreader`, `Georgia`, `ui-serif`, `serif`
- **Monospace:** `Lilex` → `IBM Plex Mono`, `SF Mono`, `JetBrains Mono`, `Fira Code`, `Menlo`, `ui-monospace`, `Cascadia Mono`, `Consolas`, `monospace`

## Development

Edit `src/base.css` or `script/build.rb`, then regenerate and verify:

```sh
make build
make check
make lint
```

See [Contributing](CONTRIBUTING.md) for visual verification notes.

## Credits & License

- Color palette: [Flexoki](https://stephango.com/flexoki) by Steph Ango (MIT).
- Marked 2 theme and generator: MIT License — see [LICENSE](LICENSE).
