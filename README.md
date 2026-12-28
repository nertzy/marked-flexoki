# Marked Flexoki

[![CI](https://github.com/nertzy/marked-flexoki/actions/workflows/ci.yml/badge.svg)](https://github.com/nertzy/marked-flexoki/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/nertzy/marked-flexoki)](https://github.com/nertzy/marked-flexoki/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[Flexoki](https://stephango.com/flexoki) light and dark custom CSS themes for [Marked 2](https://marked2app.com), set in **IBM Plex** and **Lilex** with macOS system font fallbacks.

All colors come from Steph Ango's canonical Flexoki palette and are checked against WCAG AA contrast (>= 4.5:1) for prose, links, tables, and syntax-highlighted code.

## Variants

| Stylesheet | Prose | Headings & UI | Code | Appearance |
| :--- | :--- | :--- | :--- | :--- |
| `styles/Flexoki.css` | IBM Plex Sans | IBM Plex Sans | Lilex | Auto (`prefers-color-scheme` + `body.inverted`) |
| `styles/Flexoki-Serif.css` | IBM Plex Serif | IBM Plex Sans | Lilex | Auto (`prefers-color-scheme` + `body.inverted`) |

Both variants include built-in Flexoki `highlight.js` (`.hljs-*`) syntax colors, Marked 2 poetry mode, footnotes, task lists, TOC blocks, CriticMarkup, and crisp light-ink `@media print` styles for PDF export.

## Previews

### Sans — Light & Dark

![Flexoki Sans Light preview](images/preview-light.png)

![Flexoki Sans Dark preview](images/preview-dark.png)

### Serif — Light & Dark

![Flexoki Serif Light preview](images/preview-serif-light.png)

![Flexoki Serif Dark preview](images/preview-serif-dark.png)

## Installation

### Download from GitHub Releases (recommended)

1. Download `Flexoki.css` and/or `Flexoki-Serif.css` from the [latest release](https://github.com/nertzy/marked-flexoki/releases/latest) (or open either file under [`styles/`](styles/) and save the raw CSS).
2. Save the `.css` file(s) in a permanent folder on your Mac — `~/Library/Application Support/Marked 2/Custom CSS/` is recommended (Marked 2 links to the file in place, so moving or deleting it later removes it from the style menu).
3. Open **Marked 2 → Settings → Style**, click **+** under **Custom Styles**, and select `Flexoki.css` (and/or `Flexoki-Serif.css`).
4. Choose **Flexoki** or **Flexoki Serif** from the Style menu at the bottom-left of any preview window (custom styles also appear under <kbd>⌥</kbd><kbd>⌘</kbd><kbd>1</kbd>–<kbd>9</kbd>), or set one as your default in **Settings → Style**.
5. *(Optional)* Install the primary fonts with Homebrew (otherwise the theme falls back cleanly to built-in macOS fonts; see [Fonts & Fallbacks](#fonts--fallbacks)):

   ```sh
   brew install --cask font-ibm-plex-sans font-ibm-plex-serif font-lilex
   ```

### Alternative: Install from a local clone with Make

If you prefer installing from a local checkout:

```sh
git clone https://github.com/nertzy/marked-flexoki.git
cd marked-flexoki
make install
```

This builds both stylesheets and installs them directly into Marked 2 via its `x-marked://addstyle` URL handler (no manual file copying required). To remove them later, delete them in **Marked 2 → Settings → Style → Custom Styles**.

### Recommended Marked 2 settings

- **Dark mode:** Both `Flexoki.css` and `Flexoki-Serif.css` follow macOS Appearance automatically and switch to Flexoki Dark when you toggle **Preview → Dark Mode** (<kbd>⌥</kbd><kbd>⌘</kbd><kbd>I</kbd>).
- **Syntax highlighting:** Marked 2's built-in syntax stylesheets load alongside custom CSS. Flexoki `.hljs-*` rules are scoped under `#wrapper` and preserve the Flexoki `bg-2` code block surface even when Marked 2 applies its built-in highlight theme.

## Fonts & Fallbacks

Install the primary fonts if you want the exact typography:

- [IBM Plex Sans](https://github.com/IBM/plex) and [IBM Plex Serif](https://github.com/IBM/plex) (`font-ibm-plex-sans`, `font-ibm-plex-serif`)
- [Lilex](https://github.com/mishamyrt/Lilex) (`font-lilex`)

```sh
brew install --cask font-ibm-plex-sans font-ibm-plex-serif font-lilex
```

If any font is not installed, each stack falls back cleanly to built-in macOS fonts:

- **Sans:** `IBM Plex Sans` → `-apple-system`, `SF Pro Text`, `Helvetica Neue`, `ui-sans-serif`, `system-ui`, `sans-serif`
- **Serif:** `IBM Plex Serif` → `Iowan Old Style`, `Charter`, `Georgia`, `ui-serif`, `serif`
- **Monospace:** `Lilex` → `IBM Plex Mono`, `SF Mono`, `Menlo`, `ui-monospace`, `monospace`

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
