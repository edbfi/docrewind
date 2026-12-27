#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# check-coverage-gate-disjoint.sh — durable guard for the Phase 6 coverage gate
# (Decision D1), enforcing the ONE static invariant that keeps the gate honest.
#
# The gated tier is defined POSITIVELY by the path args of the `test:coverage`
# script in package.json (currently `./lib/core/docs/decoder ./lib/core/docs/reconstruction`) and the
# per-file floor is shaped NEGATIVELY by `coveragePathIgnorePatterns` in
# bunfig.toml (which drops transitively-loaded non-gated modules from the report).
# These two lists are NOT complements of each other — the ignore list mirrors the
# gated tests' runtime import graph, not "test:logic minus gated" — so they cannot
# be derived from one another statically, and asserting complement-equality would
# wrongly fail the correct config. See the bunfig.toml [test] comment for the full
# transitive-import semantics.
#
# A whole-directory exclusion for a gated directory or any ancestor up to
# `lib` removes those files from the per-file floor even when their tests pass.
# For example, `**/lib/core/docs/**` hides both decoder and reconstruction.
# This guard checks literal directory paths. Single-file exemptions such as
# `**/lib/core/docs/decoder/thin-adapter.ts` are permitted.
#
# Exits non-zero and names each affected gated directory.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

# Gated paths: the positional path args of the `test:coverage` script, dropping the
# `bun test --coverage` prefix flags. Normalized to bare dir names (strip ./ and
# trailing /) for matching against the ignore globs.
# Capture each parser's status before mapfile, which would mask process-substitution failures.
if ! gated_dirs=$(
  jq -r '.scripts["test:coverage"]' package.json \
    | tr ' ' '\n' \
    | grep -E '^\./lib/' \
    | sed -E 's#^\./##; s#/$##'
); then
  echo "FAIL: could not parse any ./lib/* gated paths from package.json test:coverage." >&2
  exit 1
fi
mapfile -t gated <<< "$gated_dirs"

# Extract `lib` or a directory beneath it from whole-directory ignore rules.
# Requiring a trailing `/**` keeps single-file exemptions out of the comparison.
ignored_dirs=$(
  # Inherited uv preferences can conflict with managed Python, and active environments take priority.
  unset UV_PYTHON_PREFERENCE UV_NO_MANAGED_PYTHON VIRTUAL_ENV CONDA_PREFIX
  UV_MANAGED_PYTHON=1 uv run --isolated --no-project --python 3.15 python -I - <<'PY'
import re, tomllib
with open("bunfig.toml", "rb") as fh:
    cfg = tomllib.load(fh)
for pat in cfg.get("test", {}).get("coveragePathIgnorePatterns", []):
    # Capture lib itself or a nested directory, starting at a path boundary.
    m = re.search(r'(?:^|/)(lib(?:/[^/*]+)*)/\*\*$', pat)
    if m:
        print(m.group(1))
PY
)
ignored=()
if [ -n "$ignored_dirs" ]; then
  mapfile -t ignored <<< "$ignored_dirs"
fi

# Ignoring a gated directory or any of its ancestors suppresses the whole tier.
status=0
for g in "${gated[@]}"; do
  for i in "${ignored[@]}"; do
    if [[ "$g" == "$i" || "$g" == "$i/"* ]]; then
      echo "FAIL: '$g' is gated by test:coverage AND ignored by coveragePathIgnorePatterns." >&2
      echo "       A gated dir that is also ignored makes the coverage gate VACUOUS" >&2
      echo "       (its files load but are suppressed from the per-file floor)." >&2
      echo "       Remove the ignore rule for '$i' from bunfig.toml, or drop ./$g from test:coverage." >&2
      status=1
    fi
  done
done

if [ "$status" -eq 0 ]; then
  echo "OK: coverage-gated dirs (${gated[*]}) are disjoint from the ignore list (${ignored[*]})."
fi
exit "$status"
