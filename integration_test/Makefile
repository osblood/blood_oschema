# The Blood planner as a real service: hero_proc runs it, hero_router says who calls, and a client in
# Blood asks everything. `make` runs all of it; README.md says what each part shows.
SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.ONESHELL:
BIN := $(abspath ../target/bin)
CARGO_DIR := $(shell lab builder target-dir)
SERVICE := test_hero_planner_blood
DATA := $(HOME)/hero/var/$(SERVICE)
SOCKET := $(HOME)/hero/var/sockets/local/$(SERVICE)/rpc_bin.sock
# Every run has a file of its own.
NR := $(shell date +%Y%m%d_%H%M%S)
FILE := $(DATA)/$(NR)_integration.sqlite
ROWS ?= 4000

.PHONY: all build run start stop restart status logs
all: ## everything, on a release build
	@$(MAKE) --no-print-directory build
	$(MAKE) --no-print-directory run

build:
	@$(MAKE) --no-print-directory -C .. build MODE=

start: ## put the server under hero_proc and wait until it answers
	@mkdir -p $(DATA)
	hero_proc -q service add $(SERVICE) --description "test of blood_oschema, taken out after it"
	hero_proc -q service add-job $(SERVICE) server --exec "exec $(BIN)/planner $(SERVICE) $(FILE)" --restart on-failure --restart-delay 100
	hero_proc -q service start $(SERVICE)
	for i in $$(seq 100); do [ -S $(SOCKET) ] && break; sleep 0.05; done
	[ -S $(SOCKET) ] || { hero_proc service logs $(SERVICE) -n 30; exit 1; }

stop: ## stop it and take it out of hero_proc
	@if hero_proc service status $(SERVICE) > /dev/null 2>&1; then
		hero_proc -q service stop $(SERVICE)
		hero_proc -q service remove $(SERVICE)
	fi

restart: ## stop it and start it again
	@hero_proc -q service restart $(SERVICE)

status: ## what hero_proc says of it
	@hero_proc service status $(SERVICE)

logs: ## what it printed
	@hero_proc service logs $(SERVICE) -n 50

run: ## start, every step, many writers, a killed server, a checked file, stop
	@trap '$(MAKE) -s stop' EXIT
	t0=$$(date +%s%N)
	took() { local t=$$(date +%s%N); echo "   $$1: $$(( (t - t0) / 1000000 )) ms"; t0=$$t; }
	echo "1. hero_proc starts the server"
	$(MAKE) -s start NR=$(NR); took "started"
	echo "2. every step of the client"
	$(BIN)/compat run $(SERVICE) > ../target/integration.txt || { grep WRONG ../target/integration.txt; exit 1; }
	took "steps"
	$(BIN)/compat large $(SERVICE); took "a large call"
	echo "3. $(ROWS) rows by many writers"
	$(BIN)/compat fill $(SERVICE) $(ROWS); took "rows"
	echo "4. the server is killed while it writes, and hero_proc starts it again"
	( sleep 2; kill -9 $$(pgrep -xf "$(BIN)/planner $(SERVICE) $(FILE)") ) &
	$(BIN)/compat crash $(SERVICE); took "killed and back"
	echo "5. the file"
	$(MAKE) -s stop
	[ ! -e $(SOCKET) ] || { echo "the server did not stop by itself: its socket is still there"; exit 1; }
	took "stopped"
	$(BIN)/planner_check $(FILE); took "checked by Blood"
	J=$(CARGO_DIR)/release/planner_judge
	if [ -x $$J ]; then $$J check $(FILE); took "checked by the SQLite of C"; fi
