TUIST := mise x -- tuist
WORKSPACE := App.xcworkspace
SCHEME := App
PROJECT_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

.DEFAULT_GOAL := help
# Clean, install, and generate share state. Keep combos serial even with make -j.
.NOTPARALLEL:
.PHONY: help setup init install generate generate-open generate-no-cache generate-clean
.PHONY: build test cache clean install-clean graph archive archive-clean
.PHONY: s i ins g gen o gn c ic gc b t ca gr ar ig go bt rebuild

# Show the common commands without changing anything.
help:
	@printf '%s\n' \
		'make s        First-time setup: install tools and dependencies, then generate' \
		'make i / g    Install dependencies / generate the workspace' \
		'make ig       Install and generate' \
		'make o        Generate and open in Xcode' \
		'make b / t    Build for iOS Simulator / run tests' \
		'make go / bt  Install, generate, build / build, test' \
		'make gn       Generate without binary caching' \
		'make ca / gr  Warm the binary cache / show the dependency graph' \
		'make c        Remove only this checkout’s Tuist/.build' \
		'make ic / gc  Clean and reinstall / clean, reinstall, and generate' \
		'make rebuild  Clean, reinstall, generate, and build' \
		'make ar       Clean, reinstall, generate from source, and archive'

# Install mise if needed (requires Homebrew), then install pinned tools.
init:
	@command -v mise >/dev/null 2>&1 || brew install mise
	mise install

# Bootstrap a fresh checkout.
setup: init
	$(MAKE) install generate

# Resolve Swift package dependencies.
install:
	$(TUIST) install

# Generate the Xcode workspace without opening it.
generate:
	$(TUIST) generate --no-open

# Generate the workspace and open it in Xcode.
generate-open:
	$(TUIST) generate --open

# Generate using sources rather than prebuilt frameworks.
generate-no-cache:
	$(TUIST) generate --no-open --cache-profile none

# Build the generated App scheme for iOS Simulator.
build:
	$(TUIST) xcodebuild build -workspace "$(WORKSPACE)" -scheme "$(SCHEME)" -destination 'generic/platform=iOS Simulator'

# Run the project's tests.
test:
	$(TUIST) test

# Warm the binary cache.
cache:
	$(TUIST) cache warm

# Remove only this checkout's dependency artifacts; leave shared caches and DerivedData alone.
clean:
	@if [ -L "$(PROJECT_ROOT)/Tuist" ]; then \
		printf '%s\n' 'Refusing to clean through a symlinked Tuist directory.' >&2; \
		exit 1; \
	fi
	rm -rf "$(PROJECT_ROOT)/Tuist/.build"

# Visualize the dependency graph without external dependencies.
graph:
	$(TUIST) graph --skip-external-dependencies

# Archive the current workspace generation in Release configuration.
archive:
	$(TUIST) xcodebuild archive \
		-workspace "$(WORKSPACE)" \
		-scheme "$(SCHEME)" \
		-configuration Release \
		-destination 'generic/platform=iOS' \
		-allowProvisioningUpdates

# Reinstall local dependencies after cleaning.
install-clean:
	$(MAKE) clean install

# Regenerate after cleaning and reinstalling local dependencies.
generate-clean:
	$(MAKE) clean install generate

# Archive from source: cached frameworks can omit dSYMs Crashlytics needs.
archive-clean:
	$(MAKE) clean install generate-no-cache archive

s: setup
i ins: install
g gen: generate
o: generate-open
gn: generate-no-cache
c: clean
ic: install-clean
gc: generate-clean
b: build
t: test
ca: cache
gr: graph
ar: archive-clean

# Install dependencies and generate the workspace.
ig:
	$(MAKE) install generate

# Install dependencies, generate, and build.
go:
	$(MAKE) install generate build

# Build and then run tests.
bt:
	$(MAKE) build test

# Reinstall this checkout's dependencies, regenerate, and build.
rebuild:
	$(MAKE) clean install generate build
