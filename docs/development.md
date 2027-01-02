<!-- SPDX-License-Identifier: AGPL-3.0-or-later -->

# Development

To build and load the extension, see the [quick start](../README.md#quick-start).

## Git hooks

You need [prek](https://prek.j178.dev/) 0.5.0 or later, [uv](https://docs.astral.sh/uv/) and jq on your PATH. Then run:

```sh
bun run --bun hooks:install
```

The coverage guard and privileged workflow check use Python 3.15 from uv. Before working offline, run `uv python install 3.15` and `prek run privileged-jobs --all-files` once to cache what they need.

## Dependency overrides

Some build tools still request parse5 7 and domutils 3: Cheerio in Firefox's add-ons linter, and WXT through LinkeDOM and htmlparser2. Overrides in `package.json` select fixed releases instead. A patch restores the `isTag` export in domutils that cheerio-select 2 and css-select 5 expect.

- **Upgrading domutils:** change the override, the `patchedDependencies` key and the patch file together, or Bun won't apply the patch.
- **Removing an override:** do so once its dependencies use fixed releases directly. Drop the patch when the selectors no longer need it.

Check either change with `bun audit --audit-level=high` and `bun run --bun smoke`. The smoke test needs Playwright's Chromium: `bunx --bun --no-install playwright install chromium`.

## Extension icon

The icon is `public/icon/docrewind.svg`. The PNGs next to it are committed so that builds stay reproducible. Recreate them only when the SVG changes. This needs librsvg or ImageMagick:

```sh
./scripts/generate-icons.sh
```
