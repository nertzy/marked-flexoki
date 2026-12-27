#!/usr/bin/env ruby
# frozen_string_literal: true

require "open3"

ROOT = File.expand_path("..", __dir__)
STYLES_DIR = File.join(ROOT, "styles")

EXPECTED_FILES = {
  "Flexoki.css" => { auto: true, default: :light, serif: false },
  "Flexoki-Light.css" => { auto: false, default: :light, serif: false },
  "Flexoki-Dark.css" => { auto: false, default: :dark, serif: false },
  "Flexoki-Serif.css" => { auto: true, default: :light, serif: true },
  "Flexoki-Serif-Light.css" => { auto: false, default: :light, serif: true },
  "Flexoki-Serif-Dark.css" => { auto: false, default: :dark, serif: true }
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

# 1. Verify build output is fresh
stdout, stderr, status = Open3.capture3("ruby", File.join(ROOT, "script", "build.rb"), "--check")
assert(status.success?, "build.rb --check failed: #{stdout} #{stderr}", failures)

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

  # Auto vs pinned color-scheme
  if meta[:auto]
    assert(css.include?("prefers-color-scheme: dark"), "#{file}: auto variant missing prefers-color-scheme: dark", failures)
    assert(css.include?("color-scheme: light dark;"), "#{file}: auto variant missing color-scheme: light dark", failures)
  else
    assert(!css.include?("prefers-color-scheme: dark"), "#{file}: pinned variant should not use prefers-color-scheme: dark", failures)
    expected_scheme = meta[:default] == :dark ? "color-scheme: dark;" : "color-scheme: light;"
    assert(css.include?(expected_scheme), "#{file}: pinned variant missing #{expected_scheme}", failures)
  end

  # Canonical Flexoki hex check
  hexes = css.scan(/#[0-9A-Fa-f]{6}\b/).map(&:upcase).uniq
  unknown = hexes - CANONICAL_FLEXOKI
  assert(unknown.empty?, "#{file}: non-canonical hex colors: #{unknown.join(", ")}", failures)
end

# 3. Verify WCAG AA contrast (>= 4.5:1) for light and dark semantic palettes
def resolve_vars(css)
  primitives = {}
  css.scan(/(--flexoki-[a-z0-9-]+):\s*(#[0-9A-Fa-f]{6});/) do |k, v|
    primitives[k] = v.upcase
  end
  semantic = {}
  css.scan(/(--fx-[a-z0-9-]+):\s*var\((--flexoki-[a-z0-9-]+)\);/) do |k, ref|
    semantic[k] = primitives.fetch(ref)
  end
  semantic
end

[
  ["Light", "Flexoki-Light.css"],
  ["Dark", "Flexoki-Dark.css"]
].each do |label, file|
  # Only read the :root block before EXTRA_THEME_BLOCKS so Light doesn't pick up body.inverted Dark vars
  root_block = File.read(File.join(STYLES_DIR, file)).split("/* Marked 2 Preview Dark Mode").first
  vars = resolve_vars(root_block)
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
  puts "PASS: Verified #{EXPECTED_FILES.size} stylesheets (structure, fallbacks, Marked 2 hooks, Flexoki hexes, WCAG AA contrast)."
else
  warn "FAIL (#{failures.size}):"
  failures.each { |f| warn "  - #{f}" }
  exit 1
end
