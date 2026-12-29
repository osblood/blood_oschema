# Blood against Rust: both write the OpenRPC documents of the same schemas. README.md says more.
# The make of macOS (3.81) knows no .SHELLFLAGS and no .ONESHELL: the options are here, and in what must be
# one shell every line ends with a backslash.
SHELL := /usr/bin/env bash -eu -o pipefail
BIN := ../target/bin
OUT := ../target/compat
CARGO_DIR := $(shell lab builder target-dir)
RUST := $(CARGO_DIR)/release

.DEFAULT_GOAL := meta
.PHONY: meta build-meta
build-meta:
	@cd meta && CARGO_TARGET_DIR=$(CARGO_DIR) cargo build --release -q

# A schema for the constructs that the others do not have is in meta/oschemas.
meta: build-meta ## the OpenRPC documents: the same as from Rust, word for word
	@mkdir -p $(OUT); \
	docs() { $(BIN)/oschema docs $$1 $$2 > $(OUT)/docs_$$2.json; $(RUST)/meta_test docs $$1 $$2 $(OUT)/docs_$$2.json; }; \
	docs ../services/hero_proc/oschemas hero_proc; \
	docs ../cases/oschemas cases; \
	docs meta/oschemas more
