# blood_oschema: `make` builds everything from the schemas. `make help` says the rest.
#
# `gen/` is not in git: it is written from the schemas by `oschema`, which is built first, so what is
# compiled always belongs to this generator and these schemas.
export PATH := $(HOME)/.local/blood:$(PATH)
BIN := target/bin
PLANNER := services/hero_planner/oschemas hero_planner planner planner
CASES := cases/oschemas cases cases cases
MODE ?= --dev

.PHONY: all help generator gen gen-check check lint test build start stop restart status logs compat command-line integration books
all: check build ## generate, check and build everything

help: ## this list
	@grep -hE '^[a-z -]+:.*## ' $(MAKEFILE_LIST) | sed 's/:.*## /\t/' | expand -t 34

generator: ## build the generator from its source
	@mkdir -p $(BIN)
	@blood build $(MODE) oschema.main -o $(BIN)/oschema

gen: generator ## write gen/ of every service from its schema
	@$(BIN)/oschema gen $(PLANNER)
	@$(BIN)/oschema gen $(CASES)

gen-check: generator ## fail when gen/ is not what the schemas say
	@$(BIN)/oschema check $(PLANNER)
	@$(BIN)/oschema check $(CASES)

check: gen ## types and ownership of all packages
	@blood check

lint: gen ## style
	@blood lint

test: gen ## the tests of the packages; nothing has to run
	@blood test

build: gen ## the programs: planner, its checker, the test client. MODE= builds for release
	@$(MAKE) --no-print-directory -j 2 $(BIN)/planner $(BIN)/planner_check $(BIN)/compat

# Blood knows itself what is new, so these are always asked for.
$(BIN)/planner $(BIN)/compat: FORCE
	@blood build $(MODE) $(notdir $@).main -o $@
$(BIN)/planner_check: FORCE
	@blood build $(MODE) planner.check.main -o $@
FORCE:

# The planner under hero_proc, as `test_hero_planner_blood`: beside a real hero_planner, not in its place.
start stop restart status logs: ## the Blood planner under hero_proc (build it first)
	@$(MAKE) --no-print-directory -C integration_test $@ FILE=$(HOME)/hero/var/test_hero_planner_blood/planner.sqlite

compat: ## Blood and Rust, both ways: see compatibility_test/README.md
	@$(MAKE) --no-print-directory -C compatibility_test

command-line: ## the standard command line with a real program: under hero_proc and in screen
	@mkdir -p $(BIN)
	@blood build $(MODE) command_line_demo.main -o $(BIN)/command_line_demo
	@integration_test/command_line/run.sh

integration: command-line ## a full test of the server under hero_proc: see integration_test/README.md
	@$(MAKE) --no-print-directory -C integration_test

books: ## the manuals, into ~/Downloads
	@for b in docs/*/booklet.toml; do hdocs build $$(dirname $$b); done
