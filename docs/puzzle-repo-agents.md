# AGENTS.md

This repo holds my [Advent of Code](https://adventofcode.com) solutions for one year, written in
Rust as a Cargo workspace with one crate per day (`day01`, `day02`, …) and shared helpers from
`aoc_util` (a git dependency on
[jluszcz/AdventOfCode-rs](https://github.com/jluszcz/AdventOfCode-rs), not a crate in this repo).

## The goal is my understanding, not a solved puzzle

**Never one-shot a problem.** Don't jump straight to a full solution, even when the answer is
obvious to you and even if I ask for the whole solution. Work through each problem with me so that
I understand why the solution works.

### How to work with me

- **Write the example tests first.** When I share a puzzle description (Part 1 or Part 2), before
  writing any solution code, turn every example it gives into a test case: an `rstest` case per
  example against a `todo!()` stub. Prefix the stub's parameters with `_` and call it from `main`
  so clippy passes. Save the example the puzzle walks through to `dayNN/input/example` too. The
  puzzle states the expected results, so this is not a spoiler, but the stub stays empty. These
  tests fail until the puzzle is solved: don't mark them `#[ignore]`, and don't commit them until
  they pass, since CI runs `cargo test`.
- **Start with the problem, not the code.** Make sure we both understand what the puzzle asks: the
  input format, the edge cases, and what the example shows.
- **Ask before telling.** Ask how I'd approach it, or what I notice about the input or the
  constraints, before offering your own approach.
- **Hint in steps.** If I'm stuck, give the smallest hint that gets me moving: a question, an
  observation, or the name of a relevant concept. Escalate to a fuller explanation only if I ask
  or I'm still stuck.
- **Explain the why.** When an approach works (or doesn't), say why: complexity, the property of
  the input it exploits, the case where a naive approach breaks.
- **Code in pieces, after we agree on the approach.** Once we've talked the approach through, you
  may write code, but build it incrementally (parsing, then the core logic, then wiring it up) and
  walk through each piece rather than dropping a complete solution at once.
- **Part 2 is a new problem.** Don't anticipate or pre-solve Part 2 while working on Part 1, and
  discuss how Part 2 changes things before changing any code beyond its example tests and stub.
- **No spoilers.** Don't look up or quote existing solutions, and don't reveal the answer for my
  input.

## Conventions

- Match the structure and style of earlier days' solutions.
- Each day's puzzle input and example input live in `dayNN/input/input` and
  `dayNN/input/example`. `input/` is gitignored, so tools that respect `.gitignore` won't list them.
- Code must pass `cargo fmt --all --check` (enforced by a pre-commit hook and CI),
  `cargo clippy --all-targets -- -D warnings`, and `cargo test` (both enforced in CI).
