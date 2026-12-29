<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="Moment">
</p>

<p align="center">
  <strong>Moment</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/releases/tag/v2.2.0"><img src="https://img.shields.io/badge/Download%20iOS-2.2.0%20%28289%29-brightgreen?logo=apple&logoColor=white" alt="Download iOS"></a>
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

**Major release**: Moment leaps from a standalone notebook to one AI and plugins can call — paired AI reads and writes over an end-to-end encrypted channel, an official plugin store now carrying **42** all-official plugins, declared UI driving, an offline command queue with background continued processing, and shareable content cards; note locking lands on both platforms, extensions, settings, permissions, and the guide are rebuilt status-first, home groups by update time, and the editor gains in-page find. The download badge tracks the delivered package (build 285); source build 286 is being packaged; Host API phase 2 (plugin config and secrets, networking, system share, attachment handles) and phase 3 (slash command slots, trigger scheduling, in-app AI, author toolchain) are merged on main and shipped with build 276 — labeled separately below, not mixed into what the current package already installs.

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
- **Integrated with the system**: notes appear in system pull-down search and Spotlight; App Intents let Shortcuts open and create notes and run plugin triggers, and Siri creates and opens notes from natural phrasing in five languages; on-device Foundation Models provide summaries on supported systems and devices, degrading gracefully where unavailable.
- **Selection follows the system**: tap placement, double-tap word select, triple-tap paragraph select, select-all, and menus all follow native iOS behavior; card blocks long-press to pick up and drag, text blocks long-press to select text.
- **Extensions and plugins**: paired AI reaches your notes over an end-to-end encrypted channel, and a plugin can only use the intersection of what it declares and what you grant; the official store carries 42 plugins, the store handles installing, Installed handles updates and enable/disable, and run status and queue records each have their place.
- **Note locking**: lock a single note behind device authentication (platform authentication or a PIN on Web); leaving or backgrounding re-locks it, locked notes show only their title on cards, in search, and on system surfaces, and AI and plugins are refused. Locking is masking plus an authentication gate, not content encryption.
- **Data stays on this device by default**: no sign-up, no cloud sync; moving devices goes through ZIP backups, and network features appear only when you turn on extensions, weather, or link fetching (see "Store" and "Privacy").
- **Layout follows the screen**: portrait phones keep the timeline list; wider screens switch to a multi-column card grid (all cards in a group shown, never folded), and with enough width the editor becomes two-column.

## Features

Details live in the [user guide](./docs/user/guide.en.md); current behavior is specified in the [product spec](./docs/SPEC.md) (in Chinese).

### 📝 Write

- Paragraphs, headings, todos, quotes, lists, dividers, code blocks, callouts; image-text cards, image cards, galleries, file attachments, and music cards (paste a link or use the slash command)
- Slash command palette with search and recently used items; Markdown syntax blocks use an edit/render dual state — tap elsewhere to commit the render, tap the render to edit again
- Markdown auto-rendering: bold, italic, strikethrough, inline code, highlight, math, footnotes, super/subscript; `[[wiki-links]]` are tappable with automatic backlinks; `#tag` shows as blue text in the body and a capsule on cards
- Centered title capsule, tap to edit; adding or replacing images requires a long press into the card's edit state first (a guard against accidental changes; same for your avatar)
- Card blocks long-press to pick up and drag to reorder; text and Markdown blocks long-press for native text selection
- In-page find in the editor: "Find" in the more menu or Cmd/Ctrl+F, with match counts and previous/next jumping
- Export as Markdown, HTML, or PDF (generated in-app on iOS, via browser print on Web); home multi-select exports in bulk (ZIP or combined, via the system share sheet)

### 👀 Read

- Home grouped by update time, with pinning and full-text search (Chinese and English alike); swipe left to delete, pin, or lock, long-press for multi-select; locked notes match search by title only until unlocked for the session, when their body joins in
- Portrait phones keep the timeline list; wider screens switch to a multi-column grid; the editor's two-column mode is tiered by device size (the switch, including independent column scrolling, lives in the editor menu, not in Settings)
- Image page at full size, double-tap or pinch to zoom, GIFs play automatically

### 💾 Store

- Notes live only on this device — no sign-up, no cloud sync; note-taking works offline (network features such as weather, link-card fetching, and extension pairing excluded)
- ZIP backup migration: export via the system share sheet, import via the system file picker, with merge-preview or full-replace on import (rules and risks: [Data safety](./docs/user/data-safety.en.md)); deleted notes land in the recycle bin first, restorable, auto-cleaned after 30 days by default (can be turned off), and auto-cleanup skips locked notes
- **Locking**: lock a note from the editor menu (multi-select locks several with one authentication); first use explains that the title stays visible, leaving re-locks, and it is not encryption; export, share, full backup, and permanent deletion authenticate first when locked notes are involved, and the privacy shield appears only when a locked body is on screen as you background the app — never over Home or Settings

### 🔌 Extensions and plugins

- **Connection and grants**: the extensions home shows connection state and permissions on one page — four layers on iOS (view / modify / maintain / UI driving, adjusted per layer in a 2×2 grid); Web plugins run locally with no pairing and the first three layers, while the offline queue and UI driving are native-app only. Effective permission is always the intersection of a plugin's declarations and your grants, and install, pairing, revocation, config, and confirmation surfaces cannot be driven by UI automation
- **42 official store plugins**: auditing and cleanup (export check, tag audit, attachment heavyweights, backup freshness, index health, and more), templates and summaries (today's diary, weekly report, monthly review), connectors (Telegram, Threads, Weibo, WeChat Official Accounts, RSS subscriptions, web clipping), plus weather and music share cards — all officially signed; connectors currently prepare content to post or raise the system share sheet rather than posting directly
- **Host phase 2 (merged on main, ships with 276)**: plugin config is rendered natively by the host and secrets live only in on-device secure storage (iOS Keychain, never synced / encrypted locally on Web), with scripts seeing only handles and non-secret config; networking is an independent fifth grant dimension, off by default, requiring exact declared domains and methods with per-request confirmation; system share is on by default and can be turned off on the plugins page; attachment handles are injected on Web, with iOS injection not yet landed and reported as such. Locked notes are unreadable to plugins by default
- **Host phase 3 (merged on main, ships with 276)**: plugin commands join the editor's slash palette, rendered by the host and run on tap (the toolbar / note-menu / home slots are not open and are not claimed); triggers run on a schedule or from Shortcuts with a run ledger, and scheduled runs never pre-authorize sending or deleting; in-app AI is on-device first with bring-your-own-key as an option, under an independent grant that is off by default with an on-device usage ledger; the author toolchain initializes, simulates, and publishes plugins
- **Run status**: the offline command queue, background continued processing, automation, and records/diagnostics each have their place; push notifications are labeled by source, and the Live Activity / lock-screen progress switch is independent of system notification authorization

### 🎨 Tune

Settings has the same five groups on both platforms: **General** (appearance: theme, font size, language; editing: two-column, Live Activity and lock-screen progress; notifications) → **Extensions** (Moment extensions, plugins, and automation) → **Data** (backup and restore, recycle bin, storage usage) → **Permissions** (app-permission summary and ungranted items; AI and plugin grants are managed only on the extensions page) → **Other** (user guide, diagnostic logs, about and version, contact). The old Advanced page is retired, weather, automation, and extension diagnostics no longer repeat inside Settings, and wide screens lay Settings out in two columns.

- **Font size**: iOS follows the system font size or an in-app size you pick to override it; Web switches directly between three sizes
- **Interface language**: Simplified Chinese, Traditional Chinese, English, Japanese, and Korean, or follow the system; language rows carry lowercase code-letter icons (zh / tw / us / jp / kr in a single flag-derived color, no badge wrap), follow-system keeps the globe, the extensions entry carries a hub-shaped icon, and the puzzle piece belongs to plugins only
- **Backgrounds and frosted glass**: 8 background colors and per-note background images (iOS); Web theme is follow-system / light / dark in three steps while iOS follows the system appearance; Reduce Transparency falls back to solid colors
- **Avatar**: a dinosaur by default and customizable; per-note avatars move with backups, the home profile avatar stays on this device
- **Weather**: home-screen weather needs network access and lives in the plugins segment of the extensions page; iOS shows status and accepts your own weather service key, Web has no weather setting
- **User guide**: reached directly from Settings → Other, in four groups (editing and layout / export and share / Moment extensions / shortcuts and gestures) plus search and FAQs, with gesture help folded in
- **Diagnostic logs**: one log engine, two entries — Settings → Other opens the app view, the extensions advanced segment opens the extension view; filter by five categories (all / app / extensions / warnings including errors / errors), the daily summary and preview follow the same category, and exporting all logs is always the full set regardless of the filter; library status (note and attachment counts) and rescue actions share the page

### Screenshots

<details>
<summary>iPhone / Duo / iPad / Web screenshot sets</summary>

**iPhone**: [Home](./screenshots/iphone-home.jpg?v=20261220) · [Settings](./screenshots/iphone-settings.jpg?v=20261220) · [Gesture Preview](./screenshots/iphone-gestures.jpg?v=20261220) · [Music cards](./screenshots/iphone-music.jpg?v=20261220) · [Editor](./screenshots/iphone-editor-studio.jpg?v=20261220)

**Duo**: [Home](./screenshots/duo-home.jpg?v=20261220) · [Settings](./screenshots/duo-settings.jpg?v=20261220) · [Gesture Preview](./screenshots/duo-gestures.jpg?v=20261220) · [Music cards](./screenshots/duo-music.jpg?v=20261222) · [Editor](./screenshots/duo-editor-studio.jpg?v=20261220)

**iPad**: [Home](./screenshots/ipad-home.jpg?v=20261220) · [Settings](./screenshots/ipad-settings.jpg?v=20261220) · [Gesture Preview](./screenshots/ipad-gestures.jpg?v=20261220) · [Music cards](./screenshots/ipad-music.jpg?v=20261222) · [Editor](./screenshots/ipad-editor-studio.jpg?v=20261220)

**Web**: [Home](./screenshots/web-home.jpg) · [Settings](./screenshots/web-settings.jpg) · [Gesture Preview](./screenshots/web-gestures.jpg) · [Music cards](./screenshots/web-music.jpg) · [Editor](./screenshots/web-editor-studio.jpg)

</details>

### Privacy

Notes stay on this device by default and are never uploaded. Every network feature is one you turn on: weather (location-based lookup), link-card fetching (the link you paste goes to a proxy service), paired AI reading and writing over an end-to-end encrypted channel after you pair an extension (the relay cannot read note bodies), and plugin network requests you grant item by item (off by default, confirmed per request). ZIP backups are currently not client-side encrypted, and note locking is an authentication gate with masking, not content encryption — treat backup files as plaintext. Details: [Data safety](./docs/user/data-safety.en.md).

## Quick start

- **Install iOS**: download the latest IPA from [GitHub Releases](https://github.com/Overtrees/Moment/releases/tag/v2.2.0) and install after signing it yourself (iOS 17 or later).
- **Open Web**: [canopies-moment.pages.dev](https://canopies-moment.pages.dev) in the browser, addable to the home screen; the two platforms' data are independent, move between them with ZIP backups.
- **Get going**: [User guide](./docs/user/guide.en.md), [Data safety](./docs/user/data-safety.en.md), [Troubleshooting](./docs/user/troubleshooting.en.md).

## For developers

The iOS app is a SwiftUI interface calling a Rust core through UniFFI (document model, storage, backup, and formulas live in the core); the Web version compiles the same core to WASM. Start by scenario and read only what the task needs: [documentation index and scenario routing](./docs/DOCS.md) (in Chinese); product decisions in the [decision log](./docs/DECISIONS.md), current behavior in the [spec](./docs/SPEC.md). Plugins and the Host API follow the [Host API upgrade plan](./docs/HOST-API-UPGRADE.md) and the contracts in `bridge/contract/` (in Chinese); the official plugin index is `bridge/plugins/index.json`, and the author toolchain lives at `bridge/plugins/plugin-cli.mjs` (init / simulate / publish).
