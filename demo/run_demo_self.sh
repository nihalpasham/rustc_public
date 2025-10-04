#!/usr/bin/env bash
# Builds and run the demo driver against itself (src/main.rs).
# I.e.: This bootstrap itself.
#
# This is more complex than run_demo.sh because src/main.rs depends on rustc_public,
# which requires providing library search paths for both the project dependencies
# and the rustc_private crates.

set -e

REPO_DIR=$(git rev-parse --show-toplevel)
DEMO_DIR="${REPO_DIR}/demo"

cd "${DEMO_DIR}"

# Get the sysroot for rustc_private crates
SYSROOT=$(rustc --print sysroot)
RUSTLIB_DIR="$SYSROOT/lib/rustlib/$(rustc -vV | grep host | cut -d' ' -f2)/lib"

# Find the rustc_public rlib in the target directory
DEPS_DIR="${REPO_DIR}/target/debug/deps"
RUSTC_PUBLIC_RLIB=$(find "$DEPS_DIR" -name "librustc_public-*.rlib" -type f | head -1)

if [ -z "$RUSTC_PUBLIC_RLIB" ]; then
    echo "Error: Could not find rustc_public rlib in $DEPS_DIR"
    echo "Make sure you've built the project first with 'cargo build'"
    exit 1
fi

echo "Using rustc_public: $RUSTC_PUBLIC_RLIB"

# Run the demo with proper library search paths
# The -L flags tell rustc where to find dependencies:
#   - dependency=$DEPS_DIR: Project dependencies (rustc_public, serde, etc.)
#   - dependency=$RUSTLIB_DIR: rustc_private crates (rustc_driver, rustc_interface, etc.)
cargo run -- src/main.rs --crate-name demo --edition 2021 -C panic=abort \
    -L "dependency=$DEPS_DIR" \
    -L "dependency=$RUSTLIB_DIR" \
    --extern "rustc_public=$RUSTC_PUBLIC_RLIB"
