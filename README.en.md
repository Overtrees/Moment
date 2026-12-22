<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="Moment">
</p>

<p align="center">
  <strong>Moment</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-black" alt="iOS 17+">
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment" alt="Last Commit"></a>
</p>

<p align="center">
  <a href="./docs/DOCS.md">Documentation index</a> · <a href="./README.md">中文版</a>
</p>

## What Moment is

Sometimes you just want to jot down one sentence, save a picture, or keep a link.
You don't want to pick a folder first, fight a wall of buttons, or create an account just to take a note.
**Moment** is built for exactly that: a native app for iPhone / iPad (iOS 17 and later), no templates to choose, open it and write, and your data stays yours.

Paste a music link and it becomes a card — the first of many small, thoughtful touches you'll notice as you use it.

- 🚇 An idea hits you on the subway and you want it down *now*
- 🎵 You hear a song and want a card to come back to
- 📋 Meeting points, todos, fragments of inspiration — without switching apps
- ✨ Everyday scraps, but laid out nicely

## Highlights

| | Typical note apps | Moment |
|---|---|---|
| **Organization** | Folders / tag trees / databases | Open and write; a time stream |
| **Account** | Sign-up required | No sign-in |
| **Look** | Function first | Native iOS feel (frosted glass, transitions, rounded corners) |

- **Integrated with the system**: notes are indexed in Spotlight search; App Intents let Shortcuts open and create notes; on-device Foundation Models provide note summaries on supported systems and devices, degrading gracefully — note-taking is unaffected — where unavailable.
- **Data stays on this device**: no sign-up, no cloud sync; moving devices goes through ZIP backups (see "Store" and "Privacy" under Features).
- **Layout follows the screen**: portrait phones keep the timeline list; wider screens switch the home to a multi-column card grid, and with enough width the editor becomes two-column.

## Features

### 📝 Write

- Paragraphs, headings, todos, quotes, bulleted and numbered lists, dividers, code blocks, and callout blocks
- Image-text cards, image cards, galleries, and file attachments (images render inline; PDFs, Word documents, etc. open via the system share sheet), plus music cards (paste a link or use the slash command; metadata is fetched through a proxy service and may be unavailable in some regions)
- Title capsule: centered text, tap to edit, stretches elastically from the center while you type
- Slash command palette: insert layout blocks with search and recently used items. Markdown syntax blocks use an edit/render dual state (tap elsewhere to commit the render; tap the render to edit again) — details in the [user guide](./docs/user/guide.en.md)
- Markdown auto-rendering (**bold**, *italic*, ~~strikethrough~~, `inline code`; in-app extras include ==highlight==, callouts, math, footnotes, superscript and subscript; [[wiki-links]] are tappable and jump to the linked note, and notes linking to the current one are computed automatically as backlinks)
- Adding or replacing images requires a long press to enter the card's edit state first (a guard against accidental changes; same for your avatar)
- Long-press a block to drag and reorder it; long-pressing a block you are editing selects text instead, never drags
- Export notes as Markdown, HTML, or PDF (generated in-app); multi-select on the home screen exports several notes as a ZIP or combined into one file

```md
> [!TIP]- Custom title
> This is a collapsible **callout body**.

Inline math $x^2 + y^2 = z^2$, a wiki-link [[Another note|custom text]], a footnote[^source], superscript ^(high 1)^, subscript ~(low 1)~.

$$
\frac{1}{2}
$$

[^source]: The footnote text goes here.
```

`> [!TIP]+ Title` starts expanded, `-` starts collapsed. `#tag` is the current tag syntax: it appears as blue text in the note body and as a capsule on cards. Legacy emoji shortcodes like `:smile:` and retired custom markers (such as `!!tip`, `$tag$`, `->center<-`) are shown verbatim and never converted or rewritten.

### 👀 Read

- Home is grouped by time, with pinning and expand/collapse for long groups in list view (grid view shows all), and full-text search at the top covers Chinese and English alike; swipe left on a card or list row to delete or pin, long-press for multi-select
- Portrait phones keep the timeline list; wider screens switch the home to a multi-column card grid, and with enough width the editor becomes two-column (optional independent column scrolling, left-to-right content order)
- Tap an image to open its image page at full size; double-tap or pinch to zoom, and GIFs play automatically
- Returning from the editor, the editor slides out to the right as home settles back with parallax

### 💾 Store

- Notes live only in the app's data area on this device — no sign-up, no cloud sync; note-taking works offline (network features such as weather and link/music card fetching excluded).
- Moving devices goes through the ZIP backup in Settings: export via the system share sheet, import via the system file picker (rules and risks: [Data safety](./docs/user/data-safety.en.md)); deleted notes land in the recycle bin first, can be restored, and are auto-cleaned after 30 days by default (can be turned off in Settings).

### 🎨 Tune

- **Font size**: follows the system font size by default; an in-app size can be chosen in Settings to override it.
- **Interface language**: Simplified Chinese, Traditional Chinese, English, Japanese, and Korean, or follow the system.
- **Note backgrounds**: a range of colors, an individual note can also use a background image.
- **Frosted glass**: the interface follows your system's light/dark appearance; controls and cards use frosted-glass styling that falls back to solid colors with the system's Reduce Transparency setting, keeping edges readable.
- **Avatar**: a dinosaur by default and customizable. Per-note avatars are included in ZIP backups; the home-screen profile avatar stays on this device and does not move with backups.
- **Weather**: home-screen weather needs network access (see Privacy for location handling); the Data section in Settings shows weather status and accepts your own weather service key.

### Screenshots

<details>
<summary>iPhone</summary>

**Home**

<p><img src="./screenshots/iphone-home.jpg?v=20261220" width="360" alt="iOS iPhone Home"></p>

**Settings**

<p><img src="./screenshots/iphone-settings.jpg?v=20261220" width="360" alt="iOS iPhone Settings"></p>

**Gesture Preview**

<p><img src="./screenshots/iphone-gestures.jpg?v=20261220" width="360" alt="iOS iPhone Gesture Preview"></p>

**Music cards**

<p><img src="./screenshots/iphone-music.jpg?v=20261220" width="360" alt="iOS iPhone Music cards"></p>

**Editor — Balcony Garden Notes**

<p><img src="./screenshots/iphone-editor-studio.jpg?v=20261220" width="360" alt="iOS iPhone Editor — Balcony Garden Notes"></p>

</details>

<details>
<summary>Duo</summary>

**Home**

![iOS Duo Home](./screenshots/duo-home.jpg?v=20261220)

**Settings**

![iOS Duo Settings](./screenshots/duo-settings.jpg?v=20261220)

**Gesture Preview**

![iOS Duo Gesture Preview](./screenshots/duo-gestures.jpg?v=20261220)

**Music cards**

![iOS Duo Music cards](./screenshots/duo-music.jpg?v=20261222)

**Editor — Balcony Garden Notes**

![iOS Duo Editor — Balcony Garden Notes](./screenshots/duo-editor-studio.jpg?v=20261220)

</details>

<details>
<summary>iPad</summary>

**Home**

<p><img src="./screenshots/ipad-home.jpg?v=20261220" width="520" alt="iOS iPad Home"></p>

**Settings**

<p><img src="./screenshots/ipad-settings.jpg?v=20261220" width="520" alt="iOS iPad Settings"></p>

**Gesture Preview**

<p><img src="./screenshots/ipad-gestures.jpg?v=20261220" width="520" alt="iOS iPad Gesture Preview"></p>

**Music cards**

<p><img src="./screenshots/ipad-music.jpg?v=20261222" width="520" alt="iOS iPad Music cards"></p>

**Editor — Balcony Garden Notes**

<p><img src="./screenshots/ipad-editor-studio.jpg?v=20261220" width="520" alt="iOS iPad Editor — Balcony Garden Notes"></p>

</details>

### Privacy

Storage and backup behavior is covered in "Store" above.

- Exported ZIP backups are currently not client-side encrypted: whoever holds the file can open it. See [Data safety](./docs/user/data-safety.en.md) for how to store backups.
- The weather feature first requests device location; if that is unavailable it falls back to coarse IP-based location, and sends the coordinates to a weather service to look up weather and city (HeFeng primary, Caiyun fallback). Denying location does not affect note-taking, but weather may still use IP-based location.
- Link metadata requests send the target URL to `mynote.overtrees.workers.dev`; that Worker's implementation is not in this repository, so its logging, forwarding, and retention policies cannot be confirmed from here.

## Quick start

- **Get it**: download the latest IPA from [GitHub Releases](https://github.com/Overtrees/Moment/releases) and install it on your iPhone / iPad after signing it yourself (iOS 17 or later required).
- **Build from source**: build and packaging process in [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) (in Chinese).
- **Get going**: [User guide](./docs/user/guide.en.md) (capture, find, and export day to day), [Data safety](./docs/user/data-safety.en.md) (backup and migration), [Troubleshooting](./docs/user/troubleshooting.en.md) (when it won't open, slows down, or renders oddly).

## Architecture and technical details

The iOS app is a SwiftUI interface calling a Rust core through UniFFI — the document model, storage, backup, and formulas all live in the core (bundle id `com.canopies.moment`, deployment target iOS 17.0).

- System structure and data flow: [`ARCHITECTURE.md`](./ARCHITECTURE.md) (in Chinese; repository layout in its section 2)
- One-page project status: [`CONTEXT.md`](./CONTEXT.md) (in Chinese)
- Build/verify/deploy process: [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) (in Chinese)
- Development rules and test matrix: [`DEVELOPMENT.md`](./DEVELOPMENT.md), [`TESTING.md`](./TESTING.md) (in Chinese)
- Platform governance: [`PLATFORM.md`](./PLATFORM.md) (in Chinese)
- Web version: [`docs/WEB.md`](./docs/WEB.md) (in Chinese).
