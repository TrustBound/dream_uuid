# dream_uuid Makefile

.PHONY: test build build-javascript format check check-snippets check-standards docs clean

# Run the tests on the BEAM with line coverage (fails below 100%).
test:
	@gleam test

build:
	@gleam build

# Compile `src` for JavaScript. The tests run on the BEAM only.
build-javascript:
	@gleam docs build --target javascript

format:
	@gleam format src test dev

# Run everything CI runs: format check, build, tests, docs build, the
# JavaScript build and the snippet check
check:
	@gleam format --check src test dev
	@gleam build
	@gleam test
	@gleam docs build
	@gleam docs build --target javascript
	@gleam run -m dream_snippets

	@$(MAKE) check-standards

check-standards:
	@gleam run -m our_standards -- check --all --exceptions $(if $(BASE),--base=$(BASE))

check-snippets:
	@gleam run -m dream_snippets

docs:
	@gleam docs build

clean:
	@gleam clean
	@rm -f erl_crash.dump
