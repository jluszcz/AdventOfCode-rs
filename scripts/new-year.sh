#!/usr/bin/env bash
# Create the AdventOfCode<year> puzzle repo next to this one, locally and on
# GitHub. Usage: new-year.sh [-n] [-h] [year]
set -euo pipefail

prog="$(basename "$0")"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
parent="$(dirname "$root")"
templates="$root/templates/puzzle-repo"
new_repo="$parent/github-utils/scripts/new-repo.sh"
guidance="../AdventOfCode-rs/docs/puzzle-repo-agents.md"

usage() {
  echo "Usage: $prog [-n] [-h] [year]"
  echo
  echo "Create AdventOfCode<year> next to this repo, push it to GitHub and configure"
  echo "it with github-utils, which must be checked out next to this repo too."
  echo "The year defaults to the current one."
  echo
  echo "  -n  only create and check the local repo; don't touch GitHub"
}

die() {
  echo "$prog: $*" >&2
  exit 1
}

local_only=false
while getopts ":nh" opt; do
  case "$opt" in
    n) local_only=true ;;
    h)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))
if (($# > 1)); then
  usage >&2
  exit 2
fi

year="${1:-$(date +%Y)}"
if [[ ! "$year" =~ ^20[0-9]{2}$ ]]; then
  echo "$prog: invalid year '$year'" >&2
  exit 2
fi

name="AdventOfCode$year"
repo="jluszcz/$name"
dest="$parent/$name"

# new-repo.sh configures GH_REPO, if set, instead of the checkout's own repo.
unset GH_REPO

[[ ! -e "$dest" ]] || die "$dest already exists"
[[ -f "$parent/${guidance#../}" ]] ||
  die "$parent/${guidance#../} not found; AGENTS.md would be a broken link"
if [[ "$local_only" == false ]]; then
  [[ -x "$new_repo" ]] || die "$new_repo not found; clone github-utils next to this repo"
  gh auth status >/dev/null || die "gh is not logged in"
  # new-repo.sh only warns about this, but the ruleset requires the lockfile check.
  gh actions-lock --help >/dev/null 2>&1 ||
    die "gh-actions-lock is not installed; run 'gh extension install github/gh-actions-lock --pin v0.4.1'"
  if gh repo view "$repo" --json name >/dev/null 2>&1; then
    die "$repo already exists on GitHub"
  fi
fi

echo "==> Creating $dest"
mkdir "$dest"
cd "$dest"
git init -q -b main

cp "$templates/.gitignore" "$templates/.pre-commit-config.yaml" .
cp -R "$templates/.github" .
sed "s/^Copyright (c) [0-9]*/Copyright (c) $year/" "$root/LICENSE" >LICENSE
echo "# [Advent of Code $year](https://adventofcode.com/$year)" >README.md
ln -s "$guidance" AGENTS.md

# The manifests are generated rather than kept as templates because Cargo scans
# a git dependency for every Cargo.toml, and puzzle repos depend on this repo.
members=""
for day in day{01,02,03,04,05,06,07,08,09,10,11,12}; do
  members+="    \"$day\","$'\n'
  cp -R "$templates/day" "$day"
  cat >"$day/Cargo.toml" <<EOF
[package]
name = "$day"
version = "0.1.0"
edition = "2024"

[dependencies]
anyhow = { workspace = true }
aoc_util = { workspace = true }
log = { workspace = true }

[dev-dependencies]
rstest = { workspace = true }
EOF
done
cat >Cargo.toml <<EOF
[workspace]
members = [
$members]

resolver = "2"

[workspace.dependencies]
anyhow = "1.*"
aoc_util = { git = "https://github.com/jluszcz/AdventOfCode-rs" }
log = "*"
rstest = "0.29"
EOF

echo "==> Checking"
cargo fmt --all --check
cargo clippy --quiet --all-targets -- -D warnings
cargo test --quiet >/dev/null

if [[ "$local_only" == true ]]; then
  echo "Created $dest. To publish, delete it and re-run without -n."
  exit 0
fi

# A re-run would refuse the existing directory, so say how to finish by hand.
trap 'cat >&2 <<EOF
$prog: setup stopped partway. Fix the error, then finish from $dest
with whichever of these steps have not run:
  gh repo create $repo --public --description "Advent of Code $year" --source . --remote origin
  $new_repo -C -l rust
  git add -A && git commit -m "Initial commit" && git push -u origin main
  $new_repo -C -l rust
EOF' ERR

echo "==> Creating $repo"
gh repo create "$repo" --public --description "Advent of Code $year" --source . --remote origin

"$new_repo" -C -l rust

echo "==> Pushing the initial commit"
git add -A
git commit -q -m "Initial commit"
git push -q -u origin main

# new-repo.sh can't add the ruleset until main exists.
"$new_repo" -C -l rust

if command -v pre-commit >/dev/null; then
  pre-commit install
fi

# new-repo.sh skips the ruleset without failing if it can't see main.
has_ruleset="$(gh api "repos/$repo/rulesets" --jq 'any(.[]; .name == "main")')"
[[ "$has_ruleset" == true ]] ||
  die "$repo has no 'main' ruleset; run '$new_repo -C -l rust' from $dest"

echo
echo "$repo is ready in $dest"
