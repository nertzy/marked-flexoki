STYLES := Flexoki.css Flexoki-Serif.css

.PHONY: all build check test lint install

all: build

build:
	ruby script/build.rb

check:
	ruby script/build.rb --check
	ruby test/verify_styles.rb

test: check

lint:
	@if command -v markdownlint-cli2 >/dev/null; then markdownlint-cli2 "**/*.md"; else echo "markdownlint-cli2 not installed; skipping"; fi
	@if command -v arbitre >/dev/null; then arbitre --strict-exit; else echo "arbitre not installed; skipping"; fi

install: build
	@for f in $(STYLES); do \
		name="$${f%.css}"; \
		url=$$(ruby -ruri -e 'name, path = ARGV; css = URI.encode_www_form_component(File.read(path)).gsub("+", "%20"); puts "x-marked://addstyle?name=#{URI.encode_www_form_component(name).gsub("+", "%20")}&css=#{css}"' "$$name" "styles/$$f"); \
		open -g "$$url"; \
		sleep 0.3; \
	done
	@echo "Installed $(words $(STYLES)) Flexoki stylesheets in Marked 2 via x-marked://addstyle."
