#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"

ROOT = File.expand_path("..", __dir__)
BASE_CSS = File.read(File.join(ROOT, "src", "base.css"))
OUT_DIR = File.join(ROOT, "styles")

LIGHT_VARS = <<~CSS.chomp
  --fx-bg: var(--flexoki-paper);
  --fx-bg-2: var(--flexoki-50);
  --fx-ui: var(--flexoki-100);
  --fx-ui-2: var(--flexoki-150);
  --fx-ui-3: var(--flexoki-200);
  --fx-tx: var(--flexoki-black);
  --fx-tx-2: var(--flexoki-700);
  --fx-tx-3: var(--flexoki-600);
  --fx-heading: var(--flexoki-black);
  --fx-accent: var(--flexoki-blue-600);
  --fx-link: var(--flexoki-cyan-700);
  --fx-link-hover: var(--flexoki-blue-600);
  --fx-link-visited: var(--flexoki-purple-600);
  --fx-link-underline: rgba(28, 108, 102, 0.38);
  --fx-code-tx: var(--flexoki-black);
  --fx-quote-bg: var(--flexoki-50);
  --fx-quote-border: var(--flexoki-blue-600);
  --fx-table-stripe: rgba(242, 240, 229, 0.55);
  --fx-selection-bg: var(--flexoki-cyan-50);
  --fx-mark-bg: var(--flexoki-yellow-100);
  --fx-mark-tx: var(--flexoki-black);
  --fx-diff-add-bg: var(--flexoki-green-50);
  --fx-diff-del-bg: var(--flexoki-red-50);
  --fx-syn-comment: var(--flexoki-700);
  --fx-syn-keyword: var(--flexoki-green-700);
  --fx-syn-string: var(--flexoki-cyan-700);
  --fx-syn-function: var(--flexoki-orange-700);
  --fx-syn-type: var(--flexoki-yellow-800);
  --fx-syn-number: var(--flexoki-purple-600);
  --fx-syn-attr: var(--flexoki-blue-600);
  --fx-syn-symbol: var(--flexoki-magenta-600);
  --fx-syn-meta: var(--flexoki-700);
  --fx-syn-error: var(--flexoki-red-600);
CSS

DARK_VARS = <<~CSS.chomp
  --fx-bg: var(--flexoki-black);
  --fx-bg-2: var(--flexoki-950);
  --fx-ui: var(--flexoki-900);
  --fx-ui-2: var(--flexoki-850);
  --fx-ui-3: var(--flexoki-800);
  --fx-tx: var(--flexoki-200);
  --fx-tx-2: var(--flexoki-400);
  --fx-tx-3: var(--flexoki-500);
  --fx-heading: var(--flexoki-100);
  --fx-accent: var(--flexoki-blue-300);
  --fx-link: var(--flexoki-cyan-400);
  --fx-link-hover: var(--flexoki-blue-300);
  --fx-link-visited: var(--flexoki-purple-400);
  --fx-link-underline: rgba(58, 169, 159, 0.42);
  --fx-code-tx: var(--flexoki-100);
  --fx-quote-bg: var(--flexoki-950);
  --fx-quote-border: var(--flexoki-blue-400);
  --fx-table-stripe: rgba(28, 27, 26, 0.65);
  --fx-selection-bg: var(--flexoki-cyan-900);
  --fx-mark-bg: var(--flexoki-yellow-900);
  --fx-mark-tx: var(--flexoki-100);
  --fx-diff-add-bg: var(--flexoki-green-950);
  --fx-diff-del-bg: var(--flexoki-red-950);
  --fx-syn-comment: var(--flexoki-500);
  --fx-syn-keyword: var(--flexoki-green-400);
  --fx-syn-string: var(--flexoki-cyan-400);
  --fx-syn-function: var(--flexoki-orange-400);
  --fx-syn-type: var(--flexoki-yellow-400);
  --fx-syn-number: var(--flexoki-purple-400);
  --fx-syn-attr: var(--flexoki-blue-300);
  --fx-syn-symbol: var(--flexoki-magenta-400);
  --fx-syn-meta: var(--flexoki-400);
  --fx-syn-error: var(--flexoki-red-300);
CSS

def indent(text, spaces)
  prefix = " " * spaces
  text.lines.map { |line| line.strip.empty? ? line : "#{prefix}#{line}" }.join
end

AUTO_EXTRA = <<~CSS.chomp
  @media screen and (prefers-color-scheme: dark) {
    :root {
      color-scheme: dark;
  #{indent(DARK_VARS, 4)}
    }
  }

  /* Marked 2 Preview Dark Mode (Option-Command-I) */
  @media screen {
    :root:has(body.inverted),
    body.inverted {
      color-scheme: dark;
  #{indent(DARK_VARS, 4)}
    }

    body.inverted,
    body.inverted #wrapper {
      background-color: var(--fx-bg);
      color: var(--fx-tx);
    }
  }
CSS

LIGHT_EXTRA = <<~CSS.chomp
  /* Marked 2 Preview Dark Mode (Option-Command-I) */
  @media screen {
    :root:has(body.inverted),
    body.inverted {
      color-scheme: dark;
  #{indent(DARK_VARS, 4)}
    }

    body.inverted,
    body.inverted #wrapper {
      background-color: var(--fx-bg);
      color: var(--fx-tx);
    }
  }
CSS

DARK_EXTRA = <<~CSS.chomp
  /* Ensure Marked 2 Preview Dark Mode keeps the Flexoki Dark palette */
  @media screen {
    body.inverted,
    body.inverted #wrapper {
      background-color: var(--fx-bg);
      color: var(--fx-tx);
    }
  }
CSS

VARIANTS = [
  {
    file: "Flexoki.css",
    title: "Flexoki",
    description: "Flexoki light and dark theme (auto) using IBM Plex Sans and Lilex.",
    font_body: "var(--font-sans)",
    font_heading: "var(--font-sans)",
    body_font_size: "1rem",
    body_line_height: "1.65",
    color_scheme: "light dark",
    default_vars: LIGHT_VARS,
    extra_blocks: AUTO_EXTRA
  },
  {
    file: "Flexoki-Light.css",
    title: "Flexoki Light",
    description: "Flexoki light theme using IBM Plex Sans and Lilex.",
    font_body: "var(--font-sans)",
    font_heading: "var(--font-sans)",
    body_font_size: "1rem",
    body_line_height: "1.65",
    color_scheme: "light",
    default_vars: LIGHT_VARS,
    extra_blocks: LIGHT_EXTRA
  },
  {
    file: "Flexoki-Dark.css",
    title: "Flexoki Dark",
    description: "Flexoki dark theme using IBM Plex Sans and Lilex.",
    font_body: "var(--font-sans)",
    font_heading: "var(--font-sans)",
    body_font_size: "1rem",
    body_line_height: "1.65",
    color_scheme: "dark",
    default_vars: DARK_VARS,
    extra_blocks: DARK_EXTRA
  },
  {
    file: "Flexoki-Serif.css",
    title: "Flexoki Serif",
    description: "Flexoki light and dark theme (auto) using IBM Plex Serif, IBM Plex Sans, and Lilex.",
    font_body: "var(--font-serif)",
    font_heading: "var(--font-sans)",
    body_font_size: "1.05rem",
    body_line_height: "1.7",
    color_scheme: "light dark",
    default_vars: LIGHT_VARS,
    extra_blocks: AUTO_EXTRA
  },
  {
    file: "Flexoki-Serif-Light.css",
    title: "Flexoki Serif Light",
    description: "Flexoki light theme using IBM Plex Serif, IBM Plex Sans, and Lilex.",
    font_body: "var(--font-serif)",
    font_heading: "var(--font-sans)",
    body_font_size: "1.05rem",
    body_line_height: "1.7",
    color_scheme: "light",
    default_vars: LIGHT_VARS,
    extra_blocks: LIGHT_EXTRA
  },
  {
    file: "Flexoki-Serif-Dark.css",
    title: "Flexoki Serif Dark",
    description: "Flexoki dark theme using IBM Plex Serif, IBM Plex Sans, and Lilex.",
    font_body: "var(--font-serif)",
    font_heading: "var(--font-sans)",
    body_font_size: "1.05rem",
    body_line_height: "1.7",
    color_scheme: "dark",
    default_vars: DARK_VARS,
    extra_blocks: DARK_EXTRA
  }
].freeze

def render_variant(v)
  replacements = {
    "{{TITLE}}" => v[:title],
    "{{DESCRIPTION}}" => v[:description],
    "{{FONT_BODY}}" => v[:font_body],
    "{{FONT_HEADING}}" => v[:font_heading],
    "{{BODY_FONT_SIZE}}" => v[:body_font_size],
    "{{BODY_LINE_HEIGHT}}" => v[:body_line_height],
    "{{COLOR_SCHEME}}" => v[:color_scheme],
    "{{DEFAULT_THEME_VARS}}" => indent(v[:default_vars], 2),
    "{{EXTRA_THEME_BLOCKS}}" => v[:extra_blocks]
  }
  out = BASE_CSS.dup
  replacements.each { |k, val| out.gsub!(k, val) }
  out
end

if __FILE__ == $PROGRAM_NAME
  check_only = ARGV.include?("--check")
  FileUtils.mkdir_p(OUT_DIR)
  stale = []

  VARIANTS.each do |v|
    path = File.join(OUT_DIR, v[:file])
    rendered = render_variant(v)
    if check_only
      if !File.exist?(path) || File.read(path) != rendered
        stale << v[:file]
      end
    else
      File.write(path, rendered)
      puts "Generated styles/#{v[:file]}"
    end
  end

  if check_only
    if stale.empty?
      puts "All #{VARIANTS.size} stylesheets are up to date."
    else
      warn "Out-of-date stylesheets: #{stale.join(", ")} (run script/build.rb)"
      exit 1
    end
  end
end
