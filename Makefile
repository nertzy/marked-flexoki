PREFIX ?= $(HOME)/Library/Application Support/Marked 2/Custom CSS
STYLES := Flexoki.css Flexoki-Serif.css
LEGACY_STYLES := Flexoki-Light.css Flexoki-Dark.css Flexoki-Serif-Light.css Flexoki-Serif-Dark.css

.PHONY: all build check test lint install register uninstall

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
	mkdir -p "$(PREFIX)"
	for f in $(STYLES); do \
		cp "styles/$$f" "$(PREFIX)/$$f"; \
	done
	@echo "Installed $(words $(STYLES)) Flexoki stylesheets to $(PREFIX)"
	@echo "Run 'make register' or add them in Marked 2 -> Settings -> Style -> Custom Styles."

register: install
	@for f in $(STYLES); do \
		encoded=$$(ruby -ruri -e 'puts URI.encode_www_form_component(ARGV[0])' "$(PREFIX)/$$f"); \
		open -g "x-marked://addstyle?file=$$encoded"; \
		sleep 0.3; \
	done
	@echo "Sent x-marked://addstyle registration requests to Marked 2."

uninstall:
	for f in $(STYLES) $(LEGACY_STYLES); do \
		rm -f "$(PREFIX)/$$f"; \
	done
	@echo "Removed Flexoki stylesheets from $(PREFIX)"
