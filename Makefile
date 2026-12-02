# Makefile for aimless-summary-table-extraction
# Run `make help` for a list of targets.

SHELL          := /bin/bash
BATS           ?= bats
KCOV           ?= kcov
SHELLCHECK     ?= shellcheck

SOURCES        := summary.sh summary-rename-dir.sh merge-summary.sh merge-summary-rename-dir.sh
UNIT_DIR       := tests/unit
INTEGRATION_DIR := tests/integration
COVERAGE_DIR   := coverage
COVERAGE_MIN   := 90

.DEFAULT_GOAL := help

.PHONY: help test test-unit test-integration coverage coverage-html coverage-check lint clean install-test-deps

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "  %-20s %s\n", $$1, $$2}'

test: ## Run all of the tests
	$(BATS) $(UNIT_DIR) $(INTEGRATION_DIR)

test-unit: ## Run the unit tests only
	$(BATS) $(UNIT_DIR)

test-integration: ## Run the integration tests only
	$(BATS) $(INTEGRATION_DIR)

coverage: ## Run all of the tests under kcov and print the line coverage
	@rm -rf $(COVERAGE_DIR)
	$(KCOV) --bash-dont-parse-binary-dir --include-path=$(CURDIR) --exclude-path=$(CURDIR)/tests $(COVERAGE_DIR) $(BATS) $(UNIT_DIR) $(INTEGRATION_DIR)
	@pct=$$(grep -h -o '"percent_covered": *"[0-9.]*"' $(COVERAGE_DIR)/*/coverage.json | head -n 1 | grep -o '[0-9.]*'); \
	echo "Line coverage: $$pct%"

coverage-html: coverage ## Build the HTML coverage report and print its location
	@echo "HTML report: $(COVERAGE_DIR)/index.html"

coverage-check: coverage ## Fail if the line coverage is below 90%
	@pct=$$(grep -h -o '"percent_covered": *"[0-9.]*"' $(COVERAGE_DIR)/*/coverage.json | head -n 1 | grep -o '[0-9.]*'); \
	if [ -z "$$pct" ]; then echo "Could not read the coverage from $(COVERAGE_DIR)"; exit 1; fi; \
	if awk -v p="$$pct" -v m=$(COVERAGE_MIN) 'BEGIN {exit !(p >= m)}'; then \
		echo "Coverage $$pct% meets the $(COVERAGE_MIN)% threshold"; \
	else \
		echo "Coverage $$pct% is below the $(COVERAGE_MIN)% threshold"; exit 1; \
	fi

lint: ## Check the syntax of the sources and run shellcheck when it is installed
	@for f in $(SOURCES) tests/test_helper.bash; do bash -n $$f || exit 1; done; echo "bash -n: OK"
	@if command -v $(SHELLCHECK) >/dev/null 2>&1; then \
		$(SHELLCHECK) --shell=bash --exclude=SC2016 $(SOURCES); echo "shellcheck: OK"; \
	else \
		echo "shellcheck is not installed. Run make install-test-deps."; \
	fi

clean: ## Remove the coverage reports
	rm -rf $(COVERAGE_DIR)

install-test-deps: ## Install bats-core, kcov, and shellcheck with Homebrew
	brew install bats-core kcov shellcheck