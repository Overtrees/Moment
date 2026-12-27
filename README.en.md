<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="Moment">
</p>

<p align="center">
  <strong>Moment</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/releases/tag/v2.2.0"><img src="https://img.shields.io/badge/Download%20iOS-2.2.0%20%28273%29-brightgreen?logo=apple&logoColor=white" alt="Download iOS"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/Open-Web%20version-blue?logo=safari&logoColor=white" alt="Open the Web version"></a>
  <a href="./docs/user/guide.en.md"><img src="https://img.shields.io/badge/User-guide-blue?logo=readthedocs&logoColor=white" alt="User guide"></a>
  <a href="./README.md"><img src="https://img.shields.io/badge/Language-%E4%B8%AD%E6%96%87%E7%89%88-blue?logo=googletranslate&logoColor=white" alt="中文版"></a>
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue?logo=opensourceinitiative&logoColor=white" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-black?logo=apple&logoColor=white" alt="iOS 17+">
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment?logo=github&logoColor=white" alt="Last Commit"></a>
</p>

## What Moment is

Sometimes you just want to jot down one sentence, save a picture, or keep a link.
You don't want to pick a folder first, fight a wall of buttons, or create an account just to take a note.
**Moment** is built for exactly that: a native iPhone / iPad app (iOS 17 and later) plus a Web version, open it and write, and your data stays yours. Copy and paste between the two keeps block structure — headings, todos, quotes, lists, and cards arrive as they were, not flattened into plain text.

Paste a music link and it becomes a card — the first of many small, thoughtful touches you'll notice as you use it.

**Major release**: Moment leaps from a standalone notebook to one AI and plugins can call — paired AI reads and writes over an encrypted channel, an official plugin ecosystem, declared UI driving, an offline command queue with background continued processing, and shareable content cards; extensions, settings, permissions, and the guide are rebuilt status-first, home groups by update time, and the editor gains in-page find.

- 🚇 An idea hits you on the subway and you want it down *now*
- 🎵 You hear a song and want a card to come back to
- 📋 Meeting points, todos, fragments of inspiration — without switching apps
- ✨ Everyday scraps, but laid out nicely

<p align="center">
  <img src="./screenshots/iphone-home.jpg?v=20261220" width="240" alt="iPhone Home">
  <img src="./screenshots/duo-home.jpg?v=20261220" width="360" alt="Duo Home">
  <img src="./screenshots/web-home.jpg" width="360" alt="Web Home">
</p>

## Highlights

- **Organization**: no folders, tag trees, or databases — open and write, a time stream.
- **Account**: no sign-up required, no sign-in.
- **Look**: more than function first — a native iOS feel (frosted glass, transitions, rounded corners).
- **Two platforms, one behavior**: iOS and Web share the same editing rules, and cross-platform paste preserves block structure; the Web version runs in the browser and can be added to the home screen as an app.
- **Integrated with the system**: notes appear in system pull-down search and Spotlight; App Intents let Shortcuts open and create notes, and Siri phrases create them too; on-device Foundation Models provide summaries on supported systems and devices, degrading gracefully where unavailable.
- **Selection follows the system**: tap placement, double-tap word select, triple-tap paragraph select, select-all, and menus all follow native iOS behavior; card blocks long-press to pick up and drag, text blocks long-press to select text.
- **Data stays on this device**: no sign-up, no cloud sync; moving devices goes through ZIP backups (see "Store" and "Privacy").
- **Layout follows the screen**: portrait phones keep the timeline list; wider screens switch to a multi-column card grid (all cards in a group shown, never folded), and with enough width the editor becomes two-column.

## Features

Details live in the [user guide](./docs/user/guide.en.md); current behavior is specified in the [product spec](./docs/SPEC.md) (in Chinese).

### 📝 Write

- Paragraphs, headings, todos, quotes, lists, dividers, code blocks, callouts; image-text cards, image cards, galleries, file attachments, and music cards (paste a link or use the slash command)
- Slash command palette with search and recently used items; Markdown syntax blocks use an edit/render dual state — tap elsewhere to commit the render, tap the render to edit again
- Markdown auto-rendering: bold, italic, strikethrough, inline code, highlight, math, footnotes, super/subscript; `[[wiki-links]]` are tappable with automatic backlinks; `#tag` shows as blue text in the body and a capsule on cards
- Centered title capsule, tap to edit; adding or replacing images requires a long press into the card's edit state first (a guard against accidental changes; same for your avatar)
- Card blocks long-press to pick up and drag to reorder; text and Markdown blocks long-press for native text selection
- Export as Markdown, HTML, or PDF (generated in-app); home multi-select exports in bulk (ZIP or combined, via the system share sheet)

### 👀 Read

- Home grouped by time, with pinning and full-text search (Chinese and English alike); swipe left to delete or pin, long-press for multi-select
- Portrait phones keep the timeline list; wider screens switch to a multi-column grid; the editor becomes two-column when wide (optional independent column scrolling)
- Image page at full size, double-tap or pinch to zoom, GIFs play automatically

### 💾 Store

- Notes live only on this device — no sign-up, no cloud sync; note-taking works offline (network features such as weather and link-card fetching excluded)
- ZIP backup migration: export via the system share sheet, import via the system file picker (rules and risks: [Data safety](./docs/user/data-safety.en.md)); deleted notes land in the recycle bin first, restorable, auto-cleaned after 30 days by default (can be turned off)

### 🎨 Tune

- **Font size**: follows the system font size, or pick an in-app size in Settings to override it
- **Interface language**: Simplified Chinese, Traditional Chinese, English, Japanese, and Korean, or follow the system
- **Backgrounds and frosted glass**: a range of colors and per-note background images; follows system light/dark, falling back to solid colors with Reduce Transparency
- **Avatar**: a dinosaur by default and customizable; per-note avatars move with backups, the home profile avatar stays on this device
- **Weather**: home-screen weather needs network access; the General group in Settings shows status and accepts your own weather service key

### Screenshots

<details>
<summary>iPhone / Duo / iPad / Web screenshot sets</summary>

**iPhone**: [Home](./screenshots/iphone-home.jpg?v=20261220) · [Settings](./screenshots/iphone-settings.jpg?v=20261220) · [Gesture Preview](./screenshots/iphone-gestures.jpg?v=20261220) · [Music cards](./screenshots/iphone-music.jpg?v=20261220) · [Editor](./screenshots/iphone-editor-studio.jpg?v=20261220)

**Duo**: [Home](./screenshots/duo-home.jpg?v=20261220) · [Settings](./screenshots/duo-settings.jpg?v=20261220) · [Gesture Preview](./screenshots/duo-gestures.jpg?v=20261220) · [Music cards](./screenshots/duo-music.jpg?v=20261222) · [Editor](./screenshots/duo-editor-studio.jpg?v=20261220)

**iPad**: [Home](./screenshots/ipad-home.jpg?v=20261220) · [Settings](./screenshots/ipad-settings.jpg?v=20261220) · [Gesture Preview](./screenshots/ipad-gestures.jpg?v=20261220) · [Music cards](./screenshots/ipad-music.jpg?v=20261222) · [Editor](./screenshots/ipad-editor-studio.jpg?v=20261220)

**Web**: [Home](./screenshots/web-home.jpg) · [Settings](./screenshots/web-settings.jpg) · [Gesture Preview](./screenshots/web-gestures.jpg) · [Music cards](./screenshots/web-music.jpg) · [Editor](./screenshots/web-editor-studio.jpg)

</details>

### Privacy

Notes stay on this device and are never uploaded; the only network features are weather (location-based lookup) and link-card fetching (the link you paste goes to a proxy service), and ZIP backups are currently not client-side encrypted. Details: [Data safety](./docs/user/data-safety.en.md).

## Quick start

- **Install iOS**: download the latest IPA from [GitHub Releases](https://github.com/Overtrees/Moment/releases/tag/v2.2.0) and install after signing it yourself (iOS 17 or later).
- **Open Web**: [canopies-moment.pages.dev](https://canopies-moment.pages.dev) in the browser, addable to the home screen; the two platforms' data are independent, move between them with ZIP backups.
- **Get going**: [User guide](./docs/user/guide.en.md), [Data safety](./docs/user/data-safety.en.md), [Troubleshooting](./docs/user/troubleshooting.en.md).

## For developers

The iOS app is a SwiftUI interface calling a Rust core through UniFFI (document model, storage, backup, and formulas live in the core); the Web version compiles the same core to WASM. Start by scenario and read only what the task needs: [documentation index and scenario routing](./docs/DOCS.md) (in Chinese); product decisions in the [decision log](./docs/DECISIONS.md), current behavior in the [spec](./docs/SPEC.md).
