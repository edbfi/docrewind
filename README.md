<!-- SPDX-License-Identifier: AGPL-3.0-or-later -->

<p align="center">
  <img src="public/icon/docrewind.svg" alt="docrewind logo" width="160" height="160">
</p>

<h1 align="center">docrewind</h1>

<p align="center">
  <strong>Replay Google Docs revision history locally in your browser</strong>
</p>

<p align="center">
  <a href="https://github.com/edbfi/docrewind/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/edbfi/docrewind/ci.yml?branch=main&amp;event=push&amp;label=CI&amp;style=flat" alt="CI"></a>
  <a href="https://github.com/oven-sh/bun"><img src="https://img.shields.io/badge/Bun-000000?style=flat&amp;logo=bun&amp;logoColor=white" alt="Bun"></a>
  <a href="https://github.com/microsoft/TypeScript"><img src="https://img.shields.io/badge/TypeScript-3178C6?style=flat&amp;logo=typescript&amp;logoColor=white" alt="TypeScript"></a>
  <a href="https://github.com/sveltejs/svelte"><img src="https://img.shields.io/badge/Svelte-FF3E00?style=flat&amp;logo=svelte&amp;logoColor=white" alt="Svelte"></a>
  <a href="https://github.com/wxt-dev/wxt"><img src="https://img.shields.io/badge/WXT-67D55E?style=flat" alt="WXT"></a>
  <br>
  <a href="https://github.com/edbfi/docrewind/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0--or--later-blue?style=flat" alt="License: AGPL-3.0-or-later"></a>
</p>

A browser extension that plays back how a Google Doc was written, edit by edit. It also works with Sheets and Slides, and from student work in Google Classroom.

<p align="center">
  <img src="docs/replay.gif" alt="DocRewind replaying a short document: a heading, a paragraph and a list are typed, then a sentence is rewritten, while the timeline moves through 88 revisions" width="720">
</p>

## Quick start

There is no packaged release yet, so you build it yourself. You need [Bun](https://bun.sh).

```sh
git clone https://github.com/edbfi/docrewind
cd docrewind
bun install --frozen-lockfile
bun run --bun build            # Chromium
bun run --bun build:firefox    # Firefox
```

Then load it:

- **Chromium:** open `chrome://extensions`, turn on **Developer mode**, select **Load unpacked** and choose `.output/chrome-mv3`.
- **Firefox:** open `about:debugging#/runtime/this-firefox`, select **Load Temporary Add-on…** and choose `manifest.json` in `.output/firefox-mv3`. Firefox removes it when you close the browser.

Open or reload a document you can edit, and select **Replay revisions** at the top. The replay opens in a new tab.

The replay is a reconstruction: formatting is approximate, and images appear as labels.

## Privacy

- **Local.** There is no backend, account or telemetry. DocRewind contacts only `docs.google.com`, using your existing sign-in.
- **On request.** It fetches a document's history only when you ask for a replay.
- **Stored on your device.** The history, including document text, stays in your browser until you clear it. To do that, select the toolbar icon, then **Options** and **Clear all documents**.
- **Names.** Contributors' names, and their email addresses if Google shows them to you, are kept only for the browser session. Turn off **Show real author names** in the options to see "Author 1" instead.

## Development

[Development notes](docs/development.md) cover Git hooks, dependency overrides and the extension icon.

## License

[AGPL-3.0-or-later](LICENSE). Third-party code keeps its own terms, including the Harvard VPAL MIT notices in [`decode.ts`](lib/core/docs/decoder/decode.ts) and [`types.ts`](lib/core/docs/decoder/types.ts).
