#!/usr/bin/env ruby
# frozen_string_literal: true

require "open3"

ROOT = File.expand_path("..", __dir__)
STYLES_DIR = File.join(ROOT, "styles")

EXPECTED_FILES = {
  "Flexoki.css" => { serif: false },
  "Flexoki-Serif.css" => { serif: true }
}.freeze

CANONICAL_FLEXOKI = %w[
  #100F0F #FFFCF0
  #F2F0E5 #E6E4D9 #DAD8CE #CECDC3 #B7B5AC #9F9D96 #878580 #6F6E69 #575653 #403E3C #343331 #282726 #1C1B1A
  #FFE1D5 #E8705F #D14D41 #AF3029 #261312
  #DA702C #BC5215 #9D4310
  #FAEEC6 #F6E2A0 #D0A215 #AD8301 #664D01 #3A2D04
  #EDEECF #879A39 #66800B #536907 #1A1E0C
  #DDF1E4 #3AA99F #24837B #1C6C66 #122F2C #101F1D
  #E1ECEB #66A0C8 #4385BE #205EA6 #101A24
  #8B7EC8 #5E409D
  #CE5D97 #A02F6F
  #FFFFFF #F8F7F2
].freeze

failures = []

def assert(condition, message, failures)
  failures << message unless condition
end

def luminance(hex)
  r, g, b = hex.delete("#").scan(/../).map { |c| c.to_i(16) / 255.0 }
    .map { |c| c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4 }
  (0.2126 * r) + (0.7152 * g) + (0.0722 * b)
end

def contrast_ratio(a, b)
  l1, l2 = [luminance(a), luminance(b)].sort.reverse
  (l1 + 0.05) / (l2 + 0.05)
end

# 1. Verify build output is fresh and contains only the expected stylesheets
stdout, stderr, status = Open3.capture3("ruby", File.join(ROOT, "script", "build.rb"), "--check")
assert(status.success?, "build.rb --check failed: #{stdout} #{stderr}", failures)

actual_files = Dir.glob(File.join(STYLES_DIR, "*.css")).map { |p| File.basename(p) }.sort
assert(
  actual_files == EXPECTED_FILES.keys.sort,
  "Unexpected stylesheet set in styles/: expected #{EXPECTED_FILES.keys.sort.join(", ")}, got #{actual_files.join(", ")}",
  failures
)

# 2. Verify each stylesheet
EXPECTED_FILES.each do |file, meta|
  path = File.join(STYLES_DIR, file)
  assert(File.exist?(path), "Missing stylesheet: #{file}", failures)
  next unless File.exist?(path)

  css = File.read(path)

  # No unresolved template placeholders
  assert(!css.include?("{{"), "#{file}: contains unresolved template placeholder", failures)

  # Balanced braces and comments
  stripped = css.gsub(%r{/\*.*?\*/}m, "")
  assert(!stripped.include?("/*") && !stripped.include?("*/"), "#{file}: unbalanced CSS comment", failures)
  assert(stripped.count("{") == stripped.count("}"), "#{file}: unbalanced braces ({=#{stripped.count("{")}, }=#{stripped.count("}")})", failures)

  # Header metadata
  assert(css.include?("Title:"), "#{file}: missing Title metadata", failures)
  assert(css.include?("Author:"), "#{file}: missing Author metadata", failures)
  assert(css.include?("Description:"), "#{file}: missing Description metadata", failures)

  # Typography stacks & fallbacks
  assert(css.include?('"IBM Plex Sans"'), "#{file}: missing IBM Plex Sans", failures)
  assert(css.include?('"IBM Plex Serif"'), "#{file}: missing IBM Plex Serif", failures)
  assert(css.include?('"Lilex"'), "#{file}: missing Lilex", failures)
  assert(css.include?('"IBM Plex Mono"'), "#{file}: missing IBM Plex Mono fallback", failures)
  assert(css.include?("system-ui, sans-serif"), "#{file}: missing system sans fallback", failures)
  assert(css.include?("Georgia, ui-serif, serif"), "#{file}: missing serif fallback", failures)
  assert(css.include?("Menlo, ui-monospace"), "#{file}: missing monospace fallback", failures)

  expected_body_font = meta[:serif] ? "--font-body: var(--font-serif);" : "--font-body: var(--font-sans);"
  assert(css.include?(expected_body_font), "#{file}: expected #{expected_body_font}", failures)

  # Marked 2 required selectors
  %w[
    #wrapper
    body.inverted
    .poetry
    a.footnote
    div.footnotes
    .task-list
    #mkreplaced-toc
    .hljs
    @media\ print
  ].each do |selector|
    assert(css.include?(selector), "#{file}: missing Marked 2 selector #{selector}", failures)
  end

  # Auto color-scheme support (system appearance + Marked 2 Preview Dark Mode)
  assert(css.include?("prefers-color-scheme: dark"), "#{file}: missing prefers-color-scheme: dark", failures)
  assert(css.include?("color-scheme: light dark;"), "#{file}: missing color-scheme: light dark", failures)

  # Defer column width to Marked 2 (window width / Limit text width setting)
  screen_css = css.split("@media print").first
  assert(
    !screen_css.match?(/^#wrapper\s*\{[^}]*max-width:/m),
    "#{file}: #wrapper must not hardcode max-width (defer to Marked 2 Limit text width)",
    failures
  )

  # Preserve --fx-bg-2 on fenced code blocks against Marked 2 fixPreBG()
  assert(
    css.match?(/#wrapper pre\s*\{[^}]*background-color:\s*var\(--fx-bg-2\)\s*!important;/m),
    "#{file}: #wrapper pre must enforce background-color: var(--fx-bg-2) !important against Marked 2 fixPreBG()",
    failures
  )
  assert(
    css.match?(/#wrapper \.hljs,\s*#wrapper pre code\.hljs\s*\{[^}]*background:\s*var\(--fx-bg-2\);/m),
    "#{file}: #wrapper pre code.hljs must use background: var(--fx-bg-2) so Marked 2 fixPreBG() does not copy transparent",
    failures
  )

  # Canonical Flexoki hex check
  hexes = css.scan(/#[0-9A-Fa-f]{6}\b/).map(&:upcase).uniq
  unknown = hexes - CANONICAL_FLEXOKI
  assert(unknown.empty?, "#{file}: non-canonical hex colors: #{unknown.join(", ")}", failures)
end

# 3. Verify WCAG AA contrast (>= 4.5:1) for light and dark semantic palettes
def parse_primitives(css)
  primitives = {}
  css.scan(/(--flexoki-[a-z0-9-]+):\s*(#[0-9A-Fa-f]{6});/) do |k, v|
    primitives[k] = v.upcase
  end
  primitives
end

def resolve_vars(block, primitives)
  semantic = {}
  block.scan(/(--fx-[a-z0-9-]+):\s*var\((--flexoki-[a-z0-9-]+)\);/) do |k, ref|
    semantic[k] = primitives.fetch(ref)
  end
  semantic
end

flexoki_css = File.read(File.join(STYLES_DIR, "Flexoki.css"))
primitives = parse_primitives(flexoki_css)
light_block = flexoki_css.split("@media screen and (prefers-color-scheme: dark)").first
dark_block = flexoki_css[/\@media screen and \(prefers-color-scheme: dark\)\s*\{.*?\n\}/m]
assert(dark_block, "Flexoki.css: could not locate prefers-color-scheme: dark block", failures)

[
  ["Light", light_block],
  ["Dark", dark_block]
].each do |label, block|
  next unless block

  vars = resolve_vars(block, primitives)
  bg = vars.fetch("--fx-bg")
  bg2 = vars.fetch("--fx-bg-2")

  # Body/prose pairs on main background
  %w[--fx-tx --fx-tx-2 --fx-heading --fx-accent --fx-link --fx-link-hover --fx-link-visited].each do |tok|
    cr = contrast_ratio(vars.fetch(tok), bg)
    assert(cr >= 4.5, "#{label}: #{tok} (#{vars[tok]}) on --fx-bg (#{bg}) has contrast #{cr.round(2)} < 4.5", failures)
  end

  # Code & syntax pairs on code background (--fx-bg-2)
  %w[
    --fx-tx --fx-code-tx --fx-tx-2
    --fx-syn-comment --fx-syn-keyword --fx-syn-string --fx-syn-function
    --fx-syn-type --fx-syn-number --fx-syn-attr --fx-syn-symbol --fx-syn-meta --fx-syn-error
  ].each do |tok|
    cr = contrast_ratio(vars.fetch(tok), bg2)
    assert(cr >= 4.5, "#{label}: #{tok} (#{vars[tok]}) on --fx-bg-2 (#{bg2}) has contrast #{cr.round(2)} < 4.5", failures)
  end

  # Highlighted mark text
  mark_cr = contrast_ratio(vars.fetch("--fx-mark-tx"), vars.fetch("--fx-mark-bg"))
  assert(mark_cr >= 4.5, "#{label}: --fx-mark-tx on --fx-mark-bg has contrast #{mark_cr.round(2)} < 4.5", failures)
end

if failures.empty?
  puts "PASS: Verified #{EXPECTED_FILES.size} stylesheets (structure, fallbacks, Marked 2 hooks, code-block surface, Flexoki hexes, WCAG AA contrast)."
else
  warn "FAIL (#{failures.size}):"
  failures.each { |f| warn "  - #{f}" }
  exit 1
end
