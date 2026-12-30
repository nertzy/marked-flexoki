# Marked Flexoki

[![CI](https://github.com/nertzy/marked-flexoki/actions/workflows/ci.yml/badge.svg)](https://github.com/nertzy/marked-flexoki/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/nertzy/marked-flexoki)](https://github.com/nertzy/marked-flexoki/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[Flexoki](https://stephango.com/flexoki) light and dark custom CSS themes for [Marked 2](https://marked2app.com), set in **IBM Plex** and **Lilex** with macOS system font fallbacks.

Includes two stylesheets: **`Flexoki.css`** (IBM Plex Sans) and **`Flexoki-Serif.css`** (IBM Plex Serif prose with IBM Plex Sans headings). Both use Lilex for code, follow macOS Appearance and Marked 2 Dark Mode (<kbd>⌥</kbd><kbd>⌘</kbd><kbd>I</kbd>), include WCAG AA-checked Flexoki syntax highlighting, and print in crisp light ink on paper.

## Previews

### Flexoki (Sans)

![Flexoki Sans Light preview](images/preview-light.png)

![Flexoki Sans Dark preview](images/preview-dark.png)

### Flexoki Serif

![Flexoki Serif Light preview](images/preview-serif-light.png)

![Flexoki Serif Dark preview](images/preview-serif-dark.png)

## Installation

### Download from GitHub Releases (recommended)

1. Download `Flexoki.css` and/or `Flexoki-Serif.css` from the [latest release](https://github.com/nertzy/marked-flexoki/releases/latest).
2. Save the `.css` file(s) in a permanent folder on your Mac — `~/Library/Application Support/Marked 2/Custom CSS/` is recommended (Marked 2 links to the file in place, so moving or deleting it later removes it from the style menu).
3. Open **Marked 2 → Settings → Style**, click **+** under **Custom Styles**, and select `Flexoki.css` (and/or `Flexoki-Serif.css`).
4. Choose **Flexoki** or **Flexoki Serif** from the Style menu at the bottom-left of any preview window (or <kbd>⌥</kbd><kbd>⌘</kbd><kbd>1</kbd>–<kbd>9</kbd>), or set one as your default in **Settings → Style**.
5. *(Optional)* Install the primary fonts with Homebrew (otherwise each stack falls back cleanly to built-in macOS fonts):

   ```sh
   brew install --cask font-ibm-plex-sans font-ibm-plex-serif font-lilex
   ```

### Alternative: Install with Make

```sh
git clone https://github.com/nertzy/marked-flexoki.git
cd marked-flexoki
make install
```

This builds both stylesheets and registers them directly in Marked 2 via `x-marked://addstyle`.

## Fonts & Fallbacks

Primary fonts: [IBM Plex Sans](https://github.com/IBM/plex), [IBM Plex Serif](https://github.com/IBM/plex), and [Lilex](https://github.com/mishamyrt/Lilex). If any font is not installed, each stack falls back to built-in macOS fonts:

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
