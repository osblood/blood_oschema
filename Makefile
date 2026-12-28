# blood_oschema: the generator, and the planner that is made with it. `make` shows what it can do.
#
# The targets have the names of the standard Makefile of a Blood service (skill blood_makefile). It is
# not that file: this repo makes the generator that the standard one uses, and more than one program.
#
# `gen/` is not in git: it is written from the schemas by `oschema`, which is built first, so what is
# compiled always belongs to this generator and these schemas.
.DEFAULT_GOAL := help
# The shared libraries, from ../blood_lib into lib/: libs, libs-check, libs-pin (skill blood_lib).
include lib.mk

export PATH := $(HOME)/.local/blood:$(PATH)
NAME    := blood_planner
BIN     := target/bin
INSTALL := $(or $(PATH_BIN),$(HOME)/hero/bin)
PLANNER := services/hero_planner/oschemas hero_planner planner planner
CASES   := cases/oschemas cases cases cases
# The commit goes in only when all is committed: another name would be a lie.
COMMIT  := $(shell [ -z "$$(git status --porcelain 2>/dev/null)" ] && git rev-parse HEAD 2>/dev/null)

FILTER ?=
LINES  ?= 100
M      ?=
# `--dev` builds fast. `make release` takes it away.
MODE   ?= --dev

.PHONY: help generator gen gen-check stamp build release install lint check test test-integration test-compat \
        test-all memory run run-fg start stop restart status health logs info books push integration compat FORCE

help: ## Show this list
	@echo "blood_oschema: Hero services in Blood from their oschema, and the planner as the example"
	@awk 'BEGIN {FS = ":.*## "} \
	  /^##@ / {printf "\n%s\n", substr($$0, 5)} \
	  /^[a-z][a-z0-9-]*:.*## / {printf "  make %-17s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "Options: FILTER=<test>  LINES=<n>  ROWS=<n>  M='<message>'"

##@ Build
generator: libs stamp ## The generator, from its source
	@mkdir -p $(BIN)
	@blood build $(MODE) oschema.main -o $(BIN)/oschema

gen: generator ## Write gen/ of the planner and the cases from their schemas
	@$(BIN)/oschema gen $(PLANNER)
	@$(BIN)/oschema gen $(CASES)

stamp:
	@mkdir -p target
	@printf '/// Written by make: empty when something was not committed.\nnamespace planner\n\npub const COMMIT: str = "$(COMMIT)"\n' > target/stamp.new
	@cmp -s target/stamp.new planner/stamp.blood || cp target/stamp.new planner/stamp.blood

build: gen ## The planner, its checker and the test client, for debug: builds fast
	@$(MAKE) --no-print-directory -j 2 $(BIN)/planner $(BIN)/planner_check $(BIN)/compat

release: ## The same, optimized
	@$(MAKE) --no-print-directory build MODE=

install: release ## Build the planner and put it in ~/hero/bin, as blood_planner
	@install -D $(BIN)/planner $(INSTALL)/$(NAME)

# Blood knows itself what is new, so these are always asked for.
$(BIN)/planner $(BIN)/compat: FORCE
	@blood build $(MODE) $(notdir $@).main -o $@
$(BIN)/planner_check: FORCE
	@blood build $(MODE) planner.check.main -o $@
FORCE:

##@ Check and test
gen-check: generator ## Fails when gen/ or lib/ is not what it was made from
	@$(BIN)/oschema check $(PLANNER)
	@$(BIN)/oschema check $(CASES)
	@$(MAKE) --no-print-directory libs-check

lint: gen ## What the linter says of our own code: style, it stops nothing
	@blood lint 2>&1 | grep -E "lint\[" | grep -vE "^(lib/|.*/gen/)" || true

check: gen gen-check test ## What must be good before a push
	@blood check

test: gen ## Unit tests: they need no running service
	@blood test $(if $(FILTER),-k "$(FILTER)")

test-integration: ## The planner under hero_proc: all methods, many writers, a kill -9
	@$(MAKE) --no-print-directory -C integration_test

test-compat: ## Blood and Rust, both ways: the same answers, the same file
	@$(MAKE) --no-print-directory -C compatibility_test

test-all: check test-integration test-compat ## All of them

memory: release ## How much memory the planner uses under hero_proc, beside the Rust one
	@$(MAKE) --no-print-directory -C integration_test memory

# The names from before: other repos and their books use them.
integration: test-integration
compat: test-compat

##@ Run
run: install ## Build, install and restart the planner under hero_proc
	@$(INSTALL)/$(NAME) --restart

run-fg: ## Run the installed planner here, in the foreground (first: make stop)
	@$(INSTALL)/$(NAME) --server

start: ## Start it, through hero_proc
stop: ## Stop it
restart: ## Stop and start it
status: ## Does it run?
health: ## Does it answer, and is it well?
info: ## What the installed planner says it is
start stop restart status health info:
	@$(INSTALL)/$(NAME) --$@

logs: ## The last LINES lines
	@$(INSTALL)/$(NAME) --logs -n $(LINES)

##@ Repo
books: ## The manuals, into ~/Downloads
	@for b in docs/*/booklet.toml; do hdocs build $$(dirname $$b); done

push: libs ## Commit all and push this branch: make push M='why'. Push blood_lib first
	$(if $(M),@$(MAKE) --no-print-directory libs-pin)
	$(if $(M),lab repo push -m "$(M)" --no-dependents,$(error say why: make push M='...'))
