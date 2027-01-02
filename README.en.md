<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="Moment">
</p>

<h1 align="center">Moment</h1>

<p align="center">Open it and write — your data stays yours.</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/releases/tag/v2.2.0"><img src="https://img.shields.io/badge/Download%20iOS-2.2.0%20%28326%29-brightgreen?logo=apple&logoColor=white" alt="Download iOS"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/Open-Web%20version-blue?logo=safari&logoColor=white" alt="Open the Web version"></a>
  <a href="./docs/user/guide.en.md"><img src="https://img.shields.io/badge/User-guide-blue?logo=readthedocs&logoColor=white" alt="User guide"></a>
  <a href="./README.md"><img src="https://img.shields.io/badge/Language-%E4%B8%AD%E6%96%87%E7%89%88-blue?logo=googletranslate&logoColor=white" alt="中文版"></a>
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue?logo=opensourceinitiative&logoColor=white" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-blue?logo=apple&logoColor=white" alt="iOS 17+">
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment?logo=github&logoColor=white" alt="Last Commit"></a>
</p>

## What Moment is

Sometimes you just want to jot down one sentence, save a picture, or keep a link.
You don't want to pick a folder first, fight a wall of buttons, or create an account just to take a note.
**Moment** is built for exactly that: a native iPhone / iPad app (iOS 17 and later) plus a Web version. Copy and paste between the two keeps block structure — headings, todos, quotes, lists, and cards arrive as they were, not flattened into plain text.

Paste a music link and it becomes a card — the first of many small, thoughtful touches you'll notice as you use it.

**More than notes**: Moment can also be called by AI and plugins — paired AI reads and writes over an end-to-end encrypted channel, and the official plugin store carries **61** all-official plugins.

- **On the subway**: an idea hits and you want it down *now*
- **A song you just heard**: keep a card to come back to
- **Meetings and todos**: points and fragments of inspiration, without switching apps
- **Everyday scraps**: captured, and laid out nicely

<p align="center">
  <img src="./screenshots/iphone-home.jpg?v=20261220" width="240" alt="iPhone Home">
  <img src="./screenshots/duo-home.jpg?v=20261220" width="360" alt="Duo Home">
  <img src="./screenshots/web-home.jpg" width="360" alt="Web Home">
</p>

## Highlights

- **Organization and account**: no folders, tag trees, or databases — open and write, a time stream; no sign-up or sign-in required.
- **Two platforms, one behavior**: iOS and Web share the same editing rules and cross-platform paste preserves block structure; the Web version runs in the browser and can be added to the home screen.
- **Integrated with the system**: notes appear in system pull-down search and Spotlight; Shortcuts and Siri (five languages) create and open notes and run plugin triggers; on-device Foundation Models provide summaries where supported, degrading gracefully elsewhere.
- **Selection follows the system**: tap placement, double-tap word select, triple-tap paragraph select, select-all, and menus follow native iOS behavior; card blocks long-press to drag, text blocks long-press to select.
- **Extensions and plugins**: paired AI reaches your notes over an end-to-end encrypted channel, and a plugin can only use the intersection of what it declares and what you grant; the official store is all officially signed.
- **Locking and data**: lock a single note (an authentication gate with masking, not encryption) — locked notes show only their title and AI and plugins are refused; data stays on this device by default with no cloud sync, ZIP backups move it between devices, and network features appear only when you turn on extensions, weather, or link fetching.
- **Layout follows the screen**: portrait phones keep the timeline list, wider screens switch to a multi-column card grid, and the editor becomes two-column with enough width.

## Features

### Write

- **Block types**: paragraphs, headings, todos, quotes, lists, dividers, code blocks, callouts; image-text cards, image cards, galleries, file attachments, and music cards (paste a link or use the slash command)
- **Slash commands**: palette with search and recently used items; Markdown syntax blocks use an edit/render dual state — tap elsewhere to commit the render, tap the render to edit again
- **Markdown rendering**: bold, italic, strikethrough, inline code, highlight, math, footnotes, super/subscript; `[[wiki-links]]` are tappable with automatic backlinks; `#tag` shows as blue text in the body and a capsule on cards
- **Title and images**: centered title capsule, tap to edit; adding or replacing images requires a long press into the card's edit state first (a guard against accidental changes; same for your avatar)
- **Drag and selection**: card blocks long-press to pick up and drag to reorder; text and Markdown blocks long-press for native text selection
- **In-page find**: "Find" in the more menu or Cmd/Ctrl+F, with match counts and previous/next jumping
- **Export**: Markdown, HTML, or PDF (generated in-app on iOS, via browser print on Web); home multi-select exports in bulk (ZIP or combined, via the system share sheet)

### Read

- **Home and search**: grouped by update time, with pinning and full-text search (Chinese and English alike); swipe left to delete, pin, or lock, long-press for multi-select; locked notes match search by title only until unlocked for the session, when their body joins in
- **Layout by form**: portrait phones keep the timeline list; wider screens switch to a multi-column grid; the editor's two-column mode is tiered by device size (the switch, including independent column scrolling, lives in the editor menu, not in Settings)
- **Images**: full-size image page, double-tap or pinch to zoom, GIFs play automatically

### Store

- **On-device only**: notes live only on this device — no sign-up, no cloud sync; note-taking works offline (network features such as weather, link-card fetching, and extension pairing excluded)
- **ZIP backups**: export via the system share sheet, import via the system file picker, with merge-preview or full-replace on import (rules and risks: [Data safety](./docs/user/data-safety.en.md)); deleted notes land in the recycle bin first, restorable, auto-cleaned after 30 days by default (can be turned off), and auto-cleanup skips locked notes
- **Locking**: lock a note from the editor menu (multi-select locks several with one authentication); first use explains that the title stays visible, leaving re-locks, and it is not encryption; export, share, full backup, and permanent deletion authenticate first when locked notes are involved, and the privacy shield appears only when a locked body is on screen as you background the app — never over Home or Settings

### Extensions and plugins

- **Connection and grants**: the extensions home shows connection state and permissions on one page (four layers on iOS: view / modify / maintain / UI driving; Web plugins run locally with no pairing and the first three layers); effective permission is always the intersection of a plugin's declarations and your grants, and install, pairing, revocation, config, and confirmation surfaces cannot be driven by UI automation.
- **61 official store plugins**: auditing and cleanup, templates and summaries, connectors (Telegram, Threads, Weibo, WeChat Official Accounts, RSS, web clipping), plus weather and music share cards — all officially signed; connectors currently prepare content to post or raise the system share sheet rather than posting directly. The offline command queue, background continued processing, and run records each have their place.
- **Plugin capabilities**: plugin config is rendered natively by the host and secrets live only in on-device secure storage, with scripts seeing only handles; networking is an independent grant, off by default, with exact declared domains and methods and per-request confirmation; plugin commands in four slots (slash / toolbar / note-menu / home), trigger scheduling, in-app AI (on-device first, independent grant off by default), and the author toolchain. Locked notes are unreadable to plugins by default.

### Tune

Settings is the same on both platforms, laid out in two columns on wide screens.

- **Font and language**: iOS follows the system font size or an in-app override, Web switches between three sizes; interface language in Simplified Chinese, Traditional Chinese, English, Japanese, and Korean, or follow the system.
- **Backgrounds and avatar**: 8 background colors and per-note background images (iOS), Web theme in three steps while iOS follows the system appearance, Reduce Transparency falls back to solid colors; a customizable dinosaur avatar by default, per-note avatars move with backups.
- **Weather and guide**: home-screen weather lives in the plugins segment of the extensions page, multiple weather sources switch automatically and the active source is shown; the user guide has four groups plus search and FAQs.
- **Diagnostic logs**: one log engine, two entries (the app view in Settings, the extension view in the extensions advanced segment), five filter categories, exports always the full set; library status and rescue actions share the page.

## Screenshots

<details>
<summary><strong>iPhone / Duo / iPad / Web screenshot sets</strong></summary>

| Form | Home | Settings | Gesture Preview | Music cards | Editor |
|---|---|---|---|---|---|
| **iPhone** | <img src="./screenshots/iphone-home.jpg?v=20261220" width="160" alt="iPhone Home"> | <img src="./screenshots/iphone-settings.jpg?v=20261220" width="160" alt="iPhone Settings"> | <img src="./screenshots/iphone-gestures.jpg?v=20261220" width="160" alt="iPhone Gesture Preview"> | <img src="./screenshots/iphone-music.jpg?v=20261220" width="160" alt="iPhone Music cards"> | <img src="./screenshots/iphone-editor-studio.jpg?v=20261220" width="160" alt="iPhone Editor"> |
| **Duo** | <img src="./screenshots/duo-home.jpg?v=20261220" width="160" alt="Duo Home"> | <img src="./screenshots/duo-settings.jpg?v=20261220" width="160" alt="Duo Settings"> | <img src="./screenshots/duo-gestures.jpg?v=20261220" width="160" alt="Duo Gesture Preview"> | <img src="./screenshots/duo-music.jpg?v=20261222" width="160" alt="Duo Music cards"> | <img src="./screenshots/duo-editor-studio.jpg?v=20261220" width="160" alt="Duo Editor"> |
| **iPad** | <img src="./screenshots/ipad-home.jpg?v=20261220" width="160" alt="iPad Home"> | <img src="./screenshots/ipad-settings.jpg?v=20261220" width="160" alt="iPad Settings"> | <img src="./screenshots/ipad-gestures.jpg?v=20261220" width="160" alt="iPad Gesture Preview"> | <img src="./screenshots/ipad-music.jpg?v=20261222" width="160" alt="iPad Music cards"> | <img src="./screenshots/ipad-editor-studio.jpg?v=20261220" width="160" alt="iPad Editor"> |
| **Web** | <img src="./screenshots/web-home.jpg" width="160" alt="Web Home"> | <img src="./screenshots/web-settings.jpg" width="160" alt="Web Settings"> | <img src="./screenshots/web-gestures.jpg" width="160" alt="Web Gesture Preview"> | <img src="./screenshots/web-music.jpg" width="160" alt="Web Music cards"> | <img src="./screenshots/web-editor-studio.jpg" width="160" alt="Web Editor"> |

</details>

## Privacy

- **On-device only**: notes are never uploaded by default.
- **Network is opt-in**: weather (location lookup), link-card fetching (via a proxy), paired AI read/write (end-to-end encrypted; the relay cannot read note bodies), plugin network (granted per item, off by default, confirmed per request).
- **Treat backups as plaintext**: ZIP backups have no client-side encryption; note locking is an authentication gate with masking, not content encryption.
- Details: [Data safety](./docs/user/data-safety.en.md).

## Quick start

```bash
git clone https://github.com/Overtrees/Moment.git
cd Moment

# Rust core regression (run first when touching the core)
cd rust && cargo test && cd ..

# Web build (output: rust/apps/web/dist) + static gate
bash rust/apps/web/build.sh
bash scripts/verify_rustweb.sh

# Deploy Web to Cloudflare Pages (use your own project name)
python3 scripts/deploy_api.py rust/apps/web/dist <pages-project>

# iOS static assertions + IPA build (needs a local iOS toolchain; see docs/WORKFLOW.md ch. 2)
bash rust/apps/ios/app/verify_ios.sh
bash rust/apps/ios/build-ipa.sh

# Docs gate (after editing docs)
bash scripts/verify_docs.sh

# Plugin development: scaffold / simulate / publish
node bridge/plugins/plugin-cli.mjs init <dir>
node bridge/plugins/plugin-cli.mjs simulate <plugin.mplugin>
node bridge/plugins/plugin-cli.mjs publish <plugin.mplugin>
```

> **Just want to use it, no building**: download the IPA from [GitHub Releases](https://github.com/Overtrees/Moment/releases/tag/v2.2.0) and sign it yourself (iOS 17+), or open [canopies-moment.pages.dev](https://canopies-moment.pages.dev) in the browser and add it to the home screen. Data is independent per platform with no cloud sync; migrate via ZIP backups. See the [User guide](./docs/user/guide.en.md), [Data safety](./docs/user/data-safety.en.md), and [Troubleshooting](./docs/user/troubleshooting.en.md).

## Project details

- **Architecture**: the iOS app is a SwiftUI interface calling a Rust core through UniFFI (document model, storage, backup, and formulas live in the core); the Web version compiles the same core to WASM.
- **Documentation**: read only what the task needs, by scenario — see the [documentation index and scenario routing](./docs/DOCS.md) (in Chinese); product decisions in the [decision log](./docs/DECISIONS.md), current behavior in the [spec](./docs/SPEC.md).
- **Extensions**: plugins and the Host API follow the [Host API upgrade plan](./docs/HOST-API-UPGRADE.md) and the contracts in `bridge/contract/` (in Chinese); the official plugin index is `bridge/plugins/index.json`, and the author toolchain lives at `bridge/plugins/plugin-cli.mjs` (init / simulate / publish).
