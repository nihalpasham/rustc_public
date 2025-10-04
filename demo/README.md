# rustc_public Demo

This directory contains a demo tool that showcases how to use `rustc_public` to analyze Rust crates.

## Demo Scripts

There are two demo scripts available:

### 1. `run_demo.sh` - Simple Example

Analyzes `test_input.rs`, a simple Rust file that doesn't have external dependencies.

```bash
./run_demo.sh
```

This is the simplest way to see the demo in action. The demo will:
- Compile `test_input.rs`
- Analyze the crate and print information about its items
- Display the MIR (Mid-level Intermediate Representation) of the `main` function

### 2. `run_demo_self.sh` - Self-Analysis (Bootstrapping)

Analyzes `src/main.rs` (the demo tool itself), demonstrating a more complex bootstrapping scenario.

```bash
./run_demo_self.sh
```

This is more complex because `src/main.rs` depends on `rustc_public`, which requires:
- Providing library search paths for project dependencies
- Providing library search paths for `rustc_private` crates
- Explicitly specifying the `rustc_public` `.rlib` file location

## How It Works

The demo uses the `run!` macro from `rustc_public` to:
1. Invoke the Rust compiler (`rustc`) with the provided arguments
2. Run the analysis callback after compilation but before code generation
3. Access the compiler's internal representation (MIR) to analyze the code

### Key Differences

**`run_demo.sh`:**
- Simple invocation: `cargo run -- test_input.rs --crate-name test_input --edition 2021 -C panic=abort`
- No external dependencies needed
- Works out of the box

**`run_demo_self.sh`:**
- Complex invocation with additional flags:
  - `-L dependency=$DEPS_DIR` - Project dependencies location
  - `-L dependency=$RUSTLIB_DIR` - rustc_private crates location
  - `--extern rustc_public=$RUSTC_PUBLIC_RLIB` - Explicit rustc_public path
- Requires the project to be built first (`cargo build`)
- Demonstrates how to provide dependencies when using `rustc` directly

## Understanding the Output

Both scripts will output:
1. **Crate items**: All functions and items defined in the analyzed crate
2. **Instance analysis**: Detailed analysis of the entry function including:
   - Mangled name
   - Function ABI information
   - Types visited during analysis
   - Function calls made
3. **MIR dump**: The complete MIR representation of the analyzed function

## Technical Details

### Why does `run_demo_self.sh` need extra flags?

When the `run!` macro invokes `rustc` directly (not through `cargo`), it needs to know where to find all dependencies. For `src/main.rs`:

1. It depends on `rustc_public` crate
2. `rustc_public` depends on `rustc_private` crates (like `rustc_driver`, `rustc_interface`, etc.)
3. These dependencies must be provided via `-L` (library search path) and `--extern` flags

The `-L dependency=` flags tell `rustc` where to search:
- `$DEPS_DIR`: Contains compiled project dependencies (`.rlib` files)
- `$RUSTLIB_DIR`: Contains rustc's internal crates (part of the toolchain)

### Memory Note

As noted in the project's memory: "The rustc_public demo passes command line arguments directly to rustc (line 24), so external dependencies can be provided using --extern flags in the command line arguments."

This is exactly what `run_demo_self.sh` does - it provides the necessary `--extern` and `-L` flags to make the dependencies available to `rustc`.

