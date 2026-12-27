# Flexoki for Marked 2

Flexoki is an inky color scheme inspired by analog printing inks and warm shades of paper[^1]. This specimen exercises headings, prose, inline code like `prefers-color-scheme: dark`, keyboard shortcuts (<kbd>⌥</kbd><kbd>⌘</kbd><kbd>I</kbd>), ==highlighted text==, and [hyperlinks](https://stephango.com/flexoki).

> Good reading typography stays quiet until you need structure. Warm paper and soft charcoal reduce glare across long review sessions.

## Typography & Code

Prose uses **IBM Plex Sans** (or **IBM Plex Serif** in the serif variant) with curated system fallbacks. Code blocks use **Lilex** with contextual ligatures (`->`, `=>`, `!==`, `>=`) and fall back gracefully to **IBM Plex Mono**, **SF Mono**, and **Menlo**.

```ruby
# Flexoki syntax highlighting specimen
module Flexoki
  PAPER = "#FFFCF0"
  BLACK = "#100F0F"

  def self.contrast_ok?(ratio, threshold: 4.5)
    return true if ratio >= threshold

    warn "Contrast #{ratio.round(2)}:1 is below #{threshold}:1"
    false
  end
end
```

## Palette Summary

| Role | Light (Paper) | Dark (Black) | Usage |
| :--- | :--- | :--- | :--- |
| Canvas | `#FFFCF0` | `#100F0F` | Primary reading background |
| Surface | `#F2F0E5` | `#1C1B1A` | Code blocks, callouts, table headers |
| Primary Ink | `#100F0F` | `#CECDC3` | Body copy and primary prose |
| Link Accent | `#1C6C66` | `#3AA99F` | Links and interactive highlights |

## Checklist

- [x] Automatic macOS light and dark mode (`prefers-color-scheme`)
- [x] Marked 2 Dark Mode toggle (`body.inverted`)
- [x] Crisp light-ink print and PDF export (`@media print`)
- [ ] Optional: try the `Flexoki-Serif` variant for long-form essays

[^1]: Designed by [Steph Ango](https://stephango.com/flexoki) under the MIT license.
