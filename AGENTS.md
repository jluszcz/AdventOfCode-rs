# AGENTS.md

## Project Overview

`aoc_util` is a **library-only** crate of shared utilities for solving [Advent of Code](https://adventofcode.com/)
puzzles in Rust: CLI setup, logging, input loading, and grid/math data structures.

There is no `[[bin]]` and no `src/main.rs`. Nothing here runs on its own — the crate is consumed by per-year puzzle
repos via a path dependency (`aoc_util = { path = "../AdventOfCode-rs" }`). Two consequences worth holding onto:

- **The CLI is never exercised by this repo's own tests.** `init()` calls `Args::parse()` (`src/lib.rs`), which only
  runs inside a consumer's binary. A change to the argument surface compiles and tests clean here while breaking
  every downstream puzzle binary.
- **Input paths are relative to the consumer's working directory**, not to this repo: `input/input` for real input
  and `input/example` for the example (`INPUT_PATH` / `TEST_INPUT_PATH` in `src/lib.rs`).

An example run logs at `Debug` and a real one at `Info`, before `--verbose`: the level follows the input type
(`src/lib.rs`), so an example run is chattier without asking.

## Development Commands

- `cargo build` — build
- `cargo test` — run all tests
- `cargo fmt` / `cargo fmt --check` — format / check formatting
- `cargo clippy --all-targets -- -D warnings` — lint
- `pre-commit run --all-files` — the repo's commit gate (`.pre-commit-config.yaml`; includes `cargo fmt --check`)

CI's steps live in the shared `jluszcz/github-utils` Rust workflow, not in this repo; they are the commands above.

## Conventions

- **`anyhow::Result` for every fallible API.** `anyhow::Context` is already a dependency; use it when an error would
  otherwise lose the detail that identifies the cause (a missing input file, an unparseable line).
- **Tests live inline** in `#[cfg(test)] mod tests` at the bottom of each module.
- **`Point` is generic** — `Point<T = usize>`. The default keeps grid code terse, but signed instantiations are real
  and tested; don't narrow the parameter to `usize`.
- **The README is the public API reference**, and it is compiled. `src/lib.rs` starts with
  `#![doc = include_str!("../README.md")]`, so every ```` ```rust ```` block in it is a doc-test that `cargo test`
  runs. A public signature change that the README does not reflect fails the build.
- Blocks that are illustrations rather than code (type declarations, pseudo-signatures) are fenced as ```` ```text ````;
  examples that would touch argv or the filesystem are `no_run`. Prefer making an example genuinely compile over
  marking it `ignore`.
