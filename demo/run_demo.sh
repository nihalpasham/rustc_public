#!/usr/bin/env bash
# Builds and run the demo driver against test_input.rs
# This is a simple example that doesn't require external dependencies.

REPO_DIR=$(git rev-parse --show-toplevel)
DEMO_DIR="${REPO_DIR}/demo"

cd "${DEMO_DIR}"
cargo run -- test_input.rs --crate-name test_input --edition 2021 -C panic=abort

