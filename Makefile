# blood_oschema: the generator. `make` shows what it can do.
#
# The targets have the names of the standard Makefile of a Blood service (skill blood_makefile). It is
# not that file: this repo makes the generator that the standard one uses, and no service.
#
# `gen/` is not in git: it is written from the schemas by `oschema`, which is built first, so what is
# compiled always belongs to this generator and these schemas.
.DEFAULT_GOAL := help
# The shared libraries, from ../blood_lib into lib/: libs, libs-check, libs-pushed (skill blood_lib).
include lib.mk

export PATH := $(HOME)/.local/blood:$(PATH)
# With $(BLOOD), its full path: the make of macOS (3.81) looks for a plain name in the PATH it began with.
BLOOD   ?= $(HOME)/.local/blood/blood
ifeq ($(shell command -v clang >/dev/null 2>&1 || echo no),no)
  ifneq ($(wildcard $(HOME)/.local/blood-ui/bin/ui-clang),)
    export BLOOD_CC ?= $(HOME)/.local/blood-ui/bin/ui-clang
  endif
endif
BIN     := target/bin
CASES   := cases/oschemas cases cases cases
FILTER ?=
M      ?=
# `--dev` builds fast. `make release` takes it away.
MODE   ?= --dev

.PHONY: help install generator gen gen-check build release lint check test test-compat test-all books push

help: ## Show this list
	@echo "blood_oschema: makes Hero services in Blood from their oschema"
	@awk 'BEGIN {FS = ":.*## "} \
	  /^##@ / {printf "\n%s\n", substr($$0, 5)} \
	  /^[a-z][a-z0-9-]*:.*## / {printf "  make %-17s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "Options: FILTER=<test>  M='<message>'"

##@ Build
# Blood loads a whole workspace, and this one is not whole without the gen/ that the generator writes. So
# the generator is built in a workspace of its own, a mirror in target/: a fresh clone has no gen/ yet.
ALONE := target/generator
generator: libs ## The generator, from its source
	@mkdir -p $(BIN) $(ALONE)/lib
	@$(BLOOD_LIB)/scripts/mirror.py oschema_generator $(ALONE)/oschema_generator lib/rpcbin $(ALONE)/lib/rpcbin
	@printf 'Workspace {\n    toolchain: "%s"\n    members: ["lib/rpcbin", "oschema_generator"]\n}\n' "$$(sed -n 's/.*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)" > $(ALONE)/workspace.new
	@cmp -s $(ALONE)/workspace.new $(ALONE)/workspace.blood || { cp $(ALONE)/workspace.new $(ALONE)/workspace.blood; cd $(ALONE) && blood pkg lock > /dev/null; }
	@cd $(ALONE) && $(BLOOD) build $(MODE) oschema.main -o ../../$(BIN)/oschema

gen: generator ## Write gen/ of the cases from their schemas
	@$(BIN)/oschema gen $(CASES)

build: gen ## The generator, and gen/ of the cases

release: ## The generator, optimized
	@$(MAKE) --no-print-directory build MODE=
	@cp $(BIN)/oschema $(BIN)/hoschema # the name it is installed and downloaded by

install: ## The generator, optimized, in ~/hero/bin as hoschema
	@$(MAKE) --no-print-directory generator MODE=
	@to=$${PATH_BIN:-$(HOME)/hero/bin}; mkdir -p $$to && cp $(BIN)/oschema $$to/hoschema.new && mv -f $$to/hoschema.new $$to/hoschema

##@ Check and test
gen-check: generator ## Fails when gen/ or lib/ is not what it was made from
	@$(BIN)/oschema check $(CASES)
	@$(MAKE) --no-print-directory libs-check

lint: gen ## What the linter says of our own code: style, it stops nothing
	@$(BLOOD) lint 2>&1 | grep -E "lint\[" | grep -vE "^(lib/|.*/gen/)" || true

check: gen gen-check test ## What must be good before a push
	@$(BLOOD) check

test: gen ## Unit tests: they need no running service
	@$(BLOOD) test $(if $(FILTER),-k "$(FILTER)")

test-compat: gen ## Blood and Rust write the same OpenRPC documents. With a real service: blood_planner
	@$(MAKE) --no-print-directory -C compatibility_test

test-all: check test-compat ## All of them

##@ Repo
books: ## The manual, into ~/Downloads
	@for b in docs/*/booklet.toml; do hdocs build $$(dirname $$b); done

push: libs ## Commit all and push this branch: make push M='why'. Push blood_lib first
	$(if $(M),@$(MAKE) --no-print-directory libs-pushed)
	$(if $(M),lab repo push -m "$(M)" --no-dependents,$(error say why: make push M='...'))
