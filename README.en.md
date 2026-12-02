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

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-02
> 定位：英文门面：与中文 README 同结构、按现行事实写。
> 事实源：与中文版同构，事实以中文版与 CONTEXT 为准；更新触发：中文版结构或事实变化时同步。


<p align="center">
  <a href="./README.md">中文</a> · English
</p>

Sometimes you just want to jot down one sentence, save a picture, or keep a link.
You don't want to pick a folder first, fight a wall of buttons, or create an account just to take a note.
**Moment** is built for exactly that: no templates to choose, open it and write, and your data stays yours.

Paste a music link and it becomes a card; tap the title to rename it; the header gradient adapts to your background color — small touches you may only notice after using it for a while.

> Production runs the Rust rebuild: the Web app is Rust Core + Dioxus Web, live at [canopies-moment.pages.dev](https://canopies-moment.pages.dev); there is also a native iOS app (SwiftUI + UniFFI on the same Rust Core), currently at version 0.9.102 (build 129). The original implementation has been fully retired and moved out of this repository (kept as a read-only archive elsewhere); its behavior specifications live on in the design spec and the two legacy spec documents under `docs/`. For a one-page project overview see [`CONTEXT.md`](./CONTEXT.md); all documentation is indexed at the end of this page.
>
> User guides (in Chinese): [使用说明](./docs/user/guide.md) · [数据安全](./docs/user/data-safety.md) · [故障自救](./docs/user/troubleshooting.md).

## What problem does it solve?

Not "the most powerful note system" — just a capture tool you'll actually open every day.

Moments like these:

- 🚇 A idea hits you on the subway and you want it down *now*
- 🎵 You hear a song and want a card to come back to
- 📋 Meeting points, todos, fragments of inspiration — without switching apps
- ✨ Everyday scraps, but laid out nicely

---

## Features you'll use daily

### 📝 Write
- Paragraphs, headings, todos, quotes, dividers, code blocks, and callout blocks
- Image-text cards, image cards, and file attachments (images render inline; PDFs, Word documents, etc. open via the system share sheet), plus music cards (paste a link or use the slash command; metadata is fetched through a Cloudflare Worker and may be unavailable in some regions)
- Title capsule: centered text, tap to edit, stretches elastically from the center while you type
- Slash command palette: 22 layout commands, with search and recently used
- Markdown auto-rendering (**bold**, *italic*, ~~strikethrough~~, `inline code`; in-app extras include ==highlight==, callouts, math, wiki-links, footnotes, superscript and subscript)
- Export a single note as Markdown, HTML, or PDF: Markdown keeps semantic content and representable media links; HTML/PDF preserve the editor's card structure and styling. The only platform difference is how the PDF is made — the Web app goes through browser printing ("Save as PDF"), while the iOS app generates the PDF file in-app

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
- Home is grouped by time, so everything is findable at a glance
- Portrait phones keep the timeline list; landscape phones and tablets use a three-column card grid; wide desktops (1280px and up) use four columns
- Pin notes, expand/collapse long groups
- Image-text cards detect file types automatically: images show the original, other files open on tap
- On tablets and desktops the editor is two-column: each column is an independent container you can edit, scroll, and mix blocks in separately — no block ever spans both columns; saving, undo/redo, and export preserve the left-to-right content order. Narrow landscape phones stay single-column
- Returning from the editor, the home view slides in following from the right

### 💾 Store
- Local by default, with the storage home differing by platform: on Web, SQLite is the primary store with an IndexedDB mirror, both inside your browser on your device (the dual-write observation period runs until 2026-12-12, after which reconciliation results decide the switch); on iOS, notes live in the app's own local database and attachments as files in the app's data area. The two platforms' data is independent and never syncs automatically
- ZIP export/import (includes all images, attachments, and your avatar) from Settings → Data → Backup on both platforms; imports are validated as a whole package, then replace everything. Saving the file differs: iOS exports through the system share sheet, Web exports as a browser download
- Local notes, single-note export, and ZIP backup all work with no account or sign-in

### 🎨 Tune
- Font size, handled per platform: the iOS app follows the system Dynamic Type size by default and can be overridden with an in-app size; the Web app offers three sizes (small / medium / large) in Settings and does not follow the system
- Note background colors (8 choices, with the header gradient adapting automatically)
- Weather appears on the home screen on both platforms; only the iOS app has a Weather item in Settings (status and your own API key) — on Web, weather is configured at deploy time
- Avatar (a dinosaur by default; customizable, and included in ZIP backups)
- Frosted-glass styling that falls back gracefully based on light/dark theme, transparency preference, and browser capability while keeping readable edges

---

## How it differs from typical note apps

| | Typical note apps | Moment |
|---|---|---|
| **Organization** | Folders / tag trees / databases | Open and write; a time stream |
| **Account** | Sign-up required | No sign-in |
| **Data** | Stored on their servers by default | Stored locally by default; ZIP backups are yours to keep |
| **Look** | Function first | Native iOS feel (frosted glass, transitions, rounded corners) |

---

## Screenshots

<details>
<summary>Click to expand</summary>

### Home
Retake in progress: the list is longer than one printed page, and pagination would split entries, so a full-page capture is being prepared instead of a cropped one.

### Editor
![Editor](./screenshots/editor-view.jpg)

### Settings
![Settings](./screenshots/settings-view.jpg)

### Backup
![Backup](./screenshots/backup-view.jpg)

### Music card
Retake in progress: the note holding the music cards spans two printed pages, and pagination would split a card, so a full-page capture is being prepared instead of a cropped one.

</details>

---

## Quick start

```bash
bash rust/apps/web/build.sh        # Build the Rust web app into dist/
bash scripts/verify_rustweb.sh     # Static consistency checks
bash tests/run_all_tests.sh        # Full browser regression (see CONTEXT.md for the test setup)
```

Deployment and pushing follow gated procedures and are not covered here: the Web app is deployed as a full build to Cloudflare Pages (production: [canopies-moment.pages.dev](https://canopies-moment.pages.dev)) and the live site must be verified against the archive after each deploy; iOS builds run on the tree cloud machine first with the local machine as fallback (see `rust/apps/ios/app/build-app2.sh` and `smoke_ios.sh`). The full picture is in [`CONTEXT.md`](./CONTEXT.md), and push details in [`PUSH.md`](./PUSH.md).

---

## Privacy

- By default, notes and attachments are stored in your browser's local storage (SQLite + IndexedDB); exported ZIP backups are currently not client-side encrypted.
- The weather feature automatically requests browser geolocation; if that is unavailable it falls back to IP-based location, and sends the coordinates to a weather service to look up weather and city (HeFeng primary, Caiyun fallback). This needs network access and API configuration injected at deploy time.
- Link metadata and image proxy requests send the target URL to `mynote.overtrees.workers.dev`; that Worker's implementation is not in this repository, so its logging, forwarding, and retention policies cannot be confirmed from here.
- This version offers no cloud backup: notes only move between your device and ZIP files you export yourself; nothing is uploaded to any account.
- Your custom avatar is stored locally (and included in ZIP backups); the browser itself also sends necessary requests to the weather service and the Worker.

---

## Technical overview

- Production: the Web app is Rust (Dioxus 0.7 DOM Web + Rust Core) compiled to WebAssembly; all static assets ship inside the repository with no runtime CDN dependency; a Service Worker pre-caches local assets so editing works offline after the first cache. System structure and data flow are in [`ARCHITECTURE.md`](./ARCHITECTURE.md) (in Chinese).
- Native iOS app: SwiftUI over the same Rust Core via UniFFI (`rust/crates/ffi`), bundle id `com.canopies.moment`, currently 0.9.102 (build 129); distributed with test signing (TEST SIGNING, Team ZP7KP7TN22) — the reseller-signing route was closed on 2026-11-28, and capabilities such as iCloud and production push will be set up together once a personal Developer account is ready. Builds run on the tree cloud machine first, local machine as fallback.
- Local storage: SQLite (OPFS SAHPool, storage moved into a Worker) as the primary write path plus an IndexedDB mirror (dual-write observation until 2026-12-12); attachments are stored as files. Write paths, migration, and reconciliation rules are in [`DEVELOPMENT.md`](./DEVELOPMENT.md) (in Chinese).
- Math: on Web, the Rust Core renders formulas to MathML in pure Rust, with no KaTeX JavaScript runtime; the iOS app intentionally differs and renders MathJax to SVG inside JavaScriptCore.
- Weather lookup, link metadata, and the image proxy are network services (Cloudflare Workers) and are unavailable offline; local note editing and storage are unaffected.
- The original implementation (React 18 UMD) has been fully retired and is no longer what runs in production; specifications follow the design spec (the legacy specs have been demoted to the evidence layer, see `docs/reports/engineering-notes.md` and related files); the directory map is in [`CONTEXT.md`](./CONTEXT.md). The Rust regression matrix is in [`TESTING.md`](./TESTING.md).

Repository layout (as it actually is):

- `rust/crates/core` (`moment-core`: document model, migration, backup ZIP, MathML formulas), `rust/crates/storage` (`moment-storage`: SQLite/FTS5), `rust/crates/ffi` (`moment-ffi`: the UniFFI surface)
- `rust/apps/web` (the Dioxus Web app), `rust/apps/storage-worker` (the storage Worker), `rust/apps/ios` (the SwiftUI app and its build/smoke scripts), `rust/apps/sqlite-spike` (retired; only `SPIKE_REPORT.md` remains)
- `docs/` (workflow, legacy specs, and `reports/` process reports), `scripts/` (static gates and checks), `tests/` (browser regression probes), `screenshots/` (UI preview images)

---

## Documentation index

This repository keeps each topic in exactly one home document; the READMEs are entry points only and do not duplicate details.

| Document | Read it when |
|---|---|
| [使用说明](./docs/user/guide.md) (in Chinese) | You use the app: writing, cards, search, dual columns, export, settings |
| [数据安全](./docs/user/data-safety.md) (in Chinese) | You want to know where notes live, how ZIP backup works, and what can lose data |
| [故障自救](./docs/user/troubleshooting.md) (in Chinese) | The app won't open, shows a blank page, or feels slow — rescue steps that never touch your notes |
| [`CONTEXT.md`](./CONTEXT.md) | First read for contributors: project status, URLs, architecture map, red lines at a glance |
| [`docs/retrospect-2026-11-21-27.md`](./docs/retrospect-2026-11-21-27.md) | The 2026-11-21→27 phase retrospective: Web/iOS improvements, root causes, mechanisms, and a reports index |
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | System structure, module responsibilities, and data flow |
| [`DEVELOPMENT.md`](./DEVELOPMENT.md) | Before touching code: engineering red lines, data and storage rules, test and deploy rules |
| [`DESIGN.md`](./DESIGN.md) | Before touching UI: settled UI/UX decisions and where each came from |
| [`DEVELOPMENT.md`](./DEVELOPMENT.md) (lessons chapter) | Debugging and review: proven pitfalls (symptom → root cause → rule) and verification discipline (the former standalone lessons file has been merged into this chapter) |
| [`CHANGELOG.md`](./CHANGELOG.md) | Version history: Rust production milestones plus the original 2.x history |
| [`TESTING.md`](./TESTING.md) | Running regression: the current test matrix and gate checklist |
| [`PUSH.md`](./PUSH.md) | Pushing to GitHub: the classic-PAT keyring flow and verification criteria |
| Process reports (`docs/reports/`, indexed in [`docs/DOCS.md`](./docs/DOCS.md)) | Historical audits and diagnosis records, kept as-is; consult them to trace the original evidence behind a decision |

The legacy engineering and visual specs have been demoted to the evidence layer ([`engineering-notes.md`](./docs/reports/engineering-notes.md), [`moment-visual-language.md`](./docs/reports/moment-visual-language.md); the visual spec's current content has been merged into the design spec). Where they conflict with Rust-era rules, [`DESIGN.md`](./DESIGN.md) and [`DEVELOPMENT.md`](./DEVELOPMENT.md) win.
