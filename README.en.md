<p align="center">
  <a href="https://canopies-moment.pages.dev"><img src="./rust/apps/web/Mynoteicon.png" width="80" alt="Moment"></a>
</p>

<p align="center">
  <strong>Moment</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/App-Live%20Demo-brightgreen" alt="App"></a>
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment" alt="Last Commit"></a>
</p>

<p align="center">
  <a href="./docs/DOCS.md">Documentation index</a>
</p>

Sometimes you just want to jot down one sentence, save a picture, or keep a link.
You don't want to pick a folder first, fight a wall of buttons, or create an account just to take a note.
**Moment** is built for exactly that: no templates to choose, open it and write, and your data stays yours.

Paste a music link and it becomes a card — the first of many small, thoughtful touches you'll notice as you use it.

> Moment comes in two versions: the **Web app** ([canopies-moment.pages.dev](https://canopies-moment.pages.dev) — nothing to install) and a **native iOS app** for iPhone / iPad.

## What problem does it solve?

Not "the most powerful note system" — just a capture tool you'll actually open every day.

Moments like these:

- 🚇 An idea hits you on the subway and you want it down *now*
- 🎵 You hear a song and want a card to come back to
- 📋 Meeting points, todos, fragments of inspiration — without switching apps
- ✨ Everyday scraps, but laid out nicely

---

## Start here

- [User guide](./docs/user/guide.md) (in Chinese): how to capture, find, and export day to day — up and running in one page.
- [Data safety](./docs/user/data-safety.md) (in Chinese): where notes live, how to back up, how to move to a new device, and which actions can lose data.
- [Troubleshooting](./docs/user/troubleshooting.md) (in Chinese): when it won't open, slows down, or renders oddly, try these steps first.
- 中文版：[README in Chinese](./README.md).

---

## Features you'll use daily

### 📝 Write
- Paragraphs, headings, todos, quotes, bulleted and numbered lists, dividers, code blocks, and callout blocks
- Image-text cards, image cards, galleries, and file attachments (images render inline; PDFs, Word documents, etc. open via the system share sheet), plus music cards (paste a link or use the slash command; metadata is fetched through a Cloudflare Worker and may be unavailable in some regions)
- Title capsule: centered text, tap to edit, stretches elastically from the center while you type
- Slash command palette: 22 layout commands, with search and recently used
- Markdown auto-rendering (**bold**, *italic*, ~~strikethrough~~, `inline code`; in-app extras include ==highlight==, callouts, math, footnotes, superscript and subscript; [[wiki-links]] are tappable and jump to the linked note, and notes linking to the current one are computed automatically as backlinks)
- Adding or replacing images requires a long press to enter the card's edit state first — a deliberate guard against accidental changes; the same applies to changing your avatar
- Long-press a block to drag and reorder it; long-pressing a block you are editing selects text instead, never drags
- Long-press any note in the list to enter multi-select: export several notes at once (as a bundle or merged into one file) or delete them in batch (via the recycle bin, undoable)
- Export a single note as Markdown, HTML, or PDF: Markdown keeps semantic content and representable media links; HTML/PDF preserve the editor's card structure and styling

```md
> [!TIP]- Custom title
> This is a collapsible **callout body**.

Inline math $x^2 + y^2 = z^2$, a wiki-link [[Another note|custom text]], a footnote[^source], superscript ^(high 1)^, subscript ~(low 1)~.

$$
\frac{1}{2}
$$

[^source]: The footnote text goes here.
```

`> [!TIP]+ Title` starts expanded, `-` starts collapsed. Legacy emoji shortcodes like `:smile:` and retired custom markers (such as `!!tip`, `#tag`, `$tag$`, `->center<-`) are shown verbatim and never converted or rewritten.

### 👀 Read
- Home is grouped by time, with pinning and expand/collapse for long groups, and full-text search at the top covers Chinese and English alike
- Portrait phones keep the timeline list; on landscape, tablets, and wide desktops the home becomes a multi-column card grid (three columns, four from 1280px up) and the editor two-column: each column is an independent container you can edit, scroll, and mix blocks in separately — no block ever spans both columns; saving, undo/redo, and export preserve the left-to-right content order. Narrow landscape phones stay single-column
- Tap an image to open its image page at full size; double-tap or pinch to zoom, and GIFs play automatically
- Image-text cards detect file types automatically: images show the original, other files open on tap
- Returning from the editor, the home view slides in following from the right

### 💾 Store
- Local by default: notes live only on your device (in the browser's local storage on Web, in the app's own data area on iOS), and the two platforms' data is independent — nothing syncs automatically
- ZIP export/import (includes all images, attachments, and your avatar) from Settings → Data → Backup; imports are validated as a whole package first, then either replace everything or merge in (identical notes kept, conflicts saved as copies)
- Multi-tab: if the app is already open in another tab of the same browser, a new tab can open read-only (no editing, no overwriting each other) or export a backup of the current mirror
- Recycle bin: deleted notes land in the recycle bin (Settings → Data) first, where any of them can be restored; permanent deletion happens only there. On iOS, entries kept longer than 30 days are permanently deleted automatically (on by default, can be turned off in the recycle bin); on Web nothing expires automatically
- Works offline: after the first visit, the app is pre-cached by a Service Worker, so you can open, edit, and save notes with no connection (network features such as weather and link/music card fetching excluded)

### 🎨 Tune
- Font size is adjustable in Settings (each platform handles it its own way — see the [user guide](./docs/user/guide.md))
- Interface language: five choices — Simplified Chinese, Traditional Chinese, English, Japanese, and Korean — or follow the system
- Note background colors (8 choices, with the header gradient adapting automatically)
- Weather appears on the home screen; it needs location and network, and denying location never affects note-taking
- Avatar (a dinosaur by default; customizable, and included in ZIP backups)
- The interface follows your system's light/dark appearance; frosted-glass styling falls back gracefully based on transparency preference and browser capability while keeping readable edges

---

## How it differs from typical note apps

| | Typical note apps | Moment |
|---|---|---|
| **Organization** | Folders / tag trees / databases | Open and write; a time stream |
| **Account** | Sign-up required | No sign-in |
| **Look** | Function first | Native iOS feel (frosted glass, transitions, rounded corners) |

---

## Screenshots

**Home**

![Home](./screenshots/list-view.jpg?v=20261202)

**Editor**

![Editor](./screenshots/editor-view.jpg?v=20261202)

**Settings**

![Settings](./screenshots/settings-view.jpg?v=20261202)

**Backup**

![Backup](./screenshots/backup-view.jpg?v=20261202)

**Music card**

![Music card](./screenshots/music-card.jpg?v=20261202)

---

## Privacy

- By default, notes and attachments are stored locally on your device; nothing is uploaded to any account, and there is no cloud backup — notes only move between your device and ZIP files you export yourself. Exported ZIP backups are currently not client-side encrypted.
- The weather feature automatically requests browser geolocation; if that is unavailable it falls back to IP-based location, and sends the coordinates to a weather service to look up weather and city (HeFeng primary, Caiyun fallback).
- Link metadata and image proxy requests send the target URL to `mynote.overtrees.workers.dev`; that Worker's implementation is not in this repository, so its logging, forwarding, and retention policies cannot be confirmed from here.

---

## For developers

One line on the architecture: the Web and iOS apps share a single Rust core — the document model, storage, backup, and formulas all live in the core. The Web app uses Dioxus to compile that core to WebAssembly and runs it in the browser; the iOS app is a SwiftUI interface calling the same core through UniFFI. System structure and data flow are in [`ARCHITECTURE.md`](./ARCHITECTURE.md) (in Chinese); a one-page overview of the project's current state, including the directory map, is in [`CONTEXT.md`](./CONTEXT.md) (in Chinese).

In production the Web app is Rust (Dioxus 0.7 DOM Web + Rust Core) compiled to WebAssembly; all static assets ship inside the repository with no runtime CDN dependency, and a Service Worker pre-caches local assets so editing works offline after the first cache.

### By platform

| | Web | iOS |
|---|---|---|
| Build | `bash rust/apps/web/build.sh` (builds into `dist/`) | On the build machine, run `rust/apps/ios/app/build-app2.sh` |
| Verify | `bash scripts/verify_rustweb.sh` (static consistency checks); `bash tests/run_all_tests.sh` (full browser regression) | `rust/apps/ios/app/smoke_ios.sh` (full smoke, including the static gate `verify_ios.sh` and core tests) |
| Deploy / distribution | The Web build is deployed to Cloudflare Pages | The iOS app is distributed as an installable .ipa |
| Process details | [`CONTEXT.md`](./CONTEXT.md) — "构建 / 验证 / 部署（一行版）" — and [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) (both in Chinese) | Same as left; packaging discipline is in [`DEVELOPMENT.md`](./DEVELOPMENT.md) (in Chinese) |

### Three places the platforms implement differently (same effect, different approach)

- **Local storage**: on Web, SQLite in the browser (OPFS SAHPool, with storage moved into a Worker) as the primary store plus an IndexedDB mirror in dual-write (dual-write observation counting from the 2026-12-03 deployment, exit decided by a counter criterion — at least 14 days and 30 cold-start reconciliations all equal); attachments are stored as files. On iOS, a single SQLite store inside the app. Write paths, migration, and reconciliation rules are in [`DEVELOPMENT.md`](./DEVELOPMENT.md) (in Chinese).
- **Math**: on Web, the Rust core renders formulas to MathML in pure Rust, with no KaTeX JavaScript runtime; on iOS, MathJax renders to SVG inside JavaScriptCore.
- **Splash**: the Web splash lasts 1.5 seconds in total (including the readiness wait); iOS uses a native splash — the two duration figures intentionally differ.

Pushing to GitHub follows the classic-PAT keyring flow in [`PUSH.md`](./PUSH.md) (in Chinese). The test matrix is in [`TESTING.md`](./TESTING.md) (in Chinese).

The iOS app calls the core through the UniFFI surface (`rust/crates/ffi`), bundle id `com.canopies.moment`, currently at 0.9.102 (build 129).

Weather lookup, link metadata, and the image proxy are network services (Cloudflare Workers) and are unavailable offline; local note editing and storage are unaffected. The original implementation (React 18 UMD) has been fully retired and is no longer what runs in production; specifications follow the design spec (the legacy specs have been demoted to the evidence layer, see `docs/reports/engineering-notes.md` and related files).

### Repository layout

As it actually is:

- `rust/crates/core` (`moment-core`: document model, migration, backup ZIP, MathML formulas), `rust/crates/storage` (`moment-storage`: SQLite/FTS5), `rust/crates/ffi` (`moment-ffi`: the UniFFI surface)
- `rust/apps/web` (the Dioxus Web app), `rust/apps/storage-worker` (the storage Worker), `rust/apps/ios` (the SwiftUI app and its build/smoke scripts), `rust/apps/sqlite-spike` (retired; only `SPIKE_REPORT.md` remains)
- `docs/` (workflow, legacy specs, and `reports/` process reports), `scripts/` (static gates and checks), `tests/` (browser regression probes), `screenshots/` (UI preview images)

---

## Platform differences

The feature overview above applies to both versions; the settled overview of how the two platforms differ is in [`PLATFORM.md`](./PLATFORM.md) (in Chinese), and per-platform how-to detail is in the [user guide](./docs/user/guide.md) (in Chinese).

---

