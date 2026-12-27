#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# smoke.sh — packaging and extension smoke, run by CI's `ci-ok` job (`bun run --bun smoke`).
#
# 1. Builds and zips both browsers (`wxt zip` builds before packaging).
# 2. Audits the shipped manifests (scripts/verify-manifest.sh).
# 3. Lints the Firefox build with addons-linter.
# 4. Runs the Playwright extension suite (e2e/, Chromium) against .output/chrome-mv3.
# 5. Checks same-environment build determinism (scripts/verify-reproducible-build.sh).
#
# Needs Playwright's Chromium: `bunx --bun --no-install playwright install chromium` (CI adds --with-deps).
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

step() { printf '\n==> %s\n' "$*"; }

# verify-manifest.sh requires exactly one zip per kind; drop stale version-stamped zips.
rm -f .output/*.zip

step "zip (Chromium) + zip:firefox"
bun run --bun zip
bun run --bun zip:firefox

step "verify-manifest.sh"
bash scripts/verify-manifest.sh

step "lint:firefox (addons-linter)"
bun run --bun lint:firefox

step "Verify Firefox HTML lint warnings"
# A clean build alone cannot prove that Cheerio still finds scripts after parser upgrades.
(
  fixture="$(mktemp -d)"
  trap 'rm -rf "$fixture"' EXIT
  jq '{manifest_version, name, version, browser_specific_settings}' \
    .output/firefox-mv3/manifest.json > "$fixture/manifest.json"
  cat > "$fixture/probe.html" <<'HTML'
<script>void 0</script>
<script src="https://example.org/remote.js"></script>
<script src="local.js"></script>
HTML
  echo 'void 0' > "$fixture/local.js"
  bunx --bun --no-install addons-linter --output json "$fixture" |
    jq -e '([.warnings[] | select(.file == "probe.html") | .code] | sort) == ["INLINE_SCRIPT", "REMOTE_SCRIPT"]'
)

step "Playwright extension smoke (e2e/)"
bun run --bun test:e2e

step "verify-reproducible-build.sh"
bash scripts/verify-reproducible-build.sh

printf '\nOK: smoke passed.\n'
