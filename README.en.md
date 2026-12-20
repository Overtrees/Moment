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

> Moment comes in two versions: the **Web app** ([canopies-moment.pages.dev](https://canopies-moment.pages.dev) — nothing to install) and a **native iOS app** for iPhone / iPad (iOS 17 and later).

## What problem does it solve?

- 🚇 An idea hits you on the subway and you want it down *now*
- 🎵 You hear a song and want a card to come back to
- 📋 Meeting points, todos, fragments of inspiration — without switching apps
- ✨ Everyday scraps, but laid out nicely

---

## Start here

- [User guide](./docs/user/guide.en.md): how to capture, find, and export day to day — up and running in one page.
- [Data safety](./docs/user/data-safety.en.md): where notes live, how to back up, how to move to a new device, and which actions can lose data.
- [Troubleshooting](./docs/user/troubleshooting.en.md): when it won't open, slows down, or renders oddly, try these steps first.
- 中文版：[README in Chinese](./README.md).

---

## Features you'll use daily

### 📝 Write
- Paragraphs, headings, todos, quotes, bulleted and numbered lists, dividers, code blocks, and callout blocks
- Image-text cards, image cards, galleries, and file attachments (images render inline; PDFs, Word documents, etc. open via the system share sheet), plus music cards (paste a link or use the slash command; metadata is fetched through a proxy service and may be unavailable in some regions)
- Title capsule: centered text, tap to edit, stretches elastically from the center while you type
- Slash command palette: insert layout blocks with search and recently used items. Markdown syntax blocks use an edit/render dual state (tap elsewhere to commit the render; tap the render to edit again) — details in the [user guide](./docs/user/guide.en.md)
- Markdown auto-rendering (**bold**, *italic*, ~~strikethrough~~, `inline code`; in-app extras include ==highlight==, callouts, math, footnotes, superscript and subscript; [[wiki-links]] are tappable and jump to the linked note, and notes linking to the current one are computed automatically as backlinks)
- Adding or replacing images requires a long press to enter the card's edit state first (a guard against accidental changes; same for your avatar)
- Long-press a block to drag and reorder it; long-pressing a block you are editing selects text instead, never drags
- Export notes as Markdown, HTML, or PDF; multi-select on the home screen exports several notes as a ZIP or combined into one file

```md
> [!TIP]- Custom title
> This is a collapsible **callout body**.

Inline math $x^2 + y^2 = z^2$, a wiki-link [[Another note|custom text]], a footnote[^source], superscript ^(high 1)^, subscript ~(low 1)~.

$$
\frac{1}{2}
$$

[^source]: The footnote text goes here.
```

`> [!TIP]+ Title` starts expanded, `-` starts collapsed. `#tag` is the current tag syntax: on iOS it appears as blue text in the note body and as a capsule on cards; on Web it appears in the body as a capsule that includes the `#`. Legacy emoji shortcodes like `:smile:` and retired custom markers (such as `!!tip`, `$tag$`, `->center<-`) are shown verbatim and never converted or rewritten.

### 👀 Read
- Home is grouped by time, with pinning and expand/collapse for long groups, and full-text search at the top covers Chinese and English alike
- Portrait phones keep the timeline list; wider screens switch the home to a multi-column card grid, and with enough width the editor becomes two-column (independent columns, left-to-right content order)
- Tap an image to open its image page at full size; double-tap or pinch to zoom, and GIFs play automatically
- Returning from the editor, the home view slides in following from the right
- On iOS, Moment integrates with the system: notes are indexed in Spotlight search; App Intents let Shortcuts open and create notes; on-device Foundation Models provide summaries, title, and tag suggestions on supported systems and devices, degrading gracefully — note-taking is unaffected — where unavailable

### 💾 Store
- Notes live only on this device (browser local storage on Web, the app's data area on iOS) — no sign-up, no cloud sync.
- Moving devices goes through the ZIP backup in Settings (import/export rules and risks: [Data safety](./docs/user/data-safety.en.md)); deleted notes land in the recycle bin first and can be restored.
- On Web, the app works offline after the first visit (network features such as weather and link/music card fetching excluded).

### 🎨 Tune
- **Font size**: adjustable to taste (each platform handles it its own way — see the [user guide](./docs/user/guide.en.md)).
- **Interface language**: five choices — Simplified Chinese, Traditional Chinese, English, Japanese, and Korean — or follow the system.
- **Note backgrounds**: 8 colors, with the header gradient adapting automatically; on iOS, an individual note can also use a background image.
- **Frosted glass**: the interface follows your system's light/dark appearance; controls and cards use frosted-glass styling that falls back to solid colors based on transparency preference and browser capability, keeping edges readable.
- **Avatar**: a dinosaur by default and customizable. Per-note avatars are included in ZIP backups; the home-screen profile avatar stays on this device and does not move with backups.
- **Weather**: home-screen weather needs network access (see Privacy for location handling).

---

## How it differs from typical note apps

| | Typical note apps | Moment |
|---|---|---|
| **Organization** | Folders / tag trees / databases | Open and write; a time stream |
| **Account** | Sign-up required | No sign-in |
| **Look** | Function first | Native iOS feel (frosted glass, transitions, rounded corners) |

---

## Screenshots

Captured on 2026-12-20: Web from the production build (`62e4449dcc`), iOS from the current build on the iOS 27.2 simulator. The editor shows the same seed note, “阳台小花园手记” (Balcony Garden Journal), in every group. The Settings and Music card shots are carried over from the previous set.

<details>
<summary>Web (7 scenes)</summary>

**Home (light / dark)**

<p><img src="./screenshots/web-home-light.jpg?v=20261220" width="410" alt="Web home, light"> <img src="./screenshots/web-home-dark.jpg?v=20261220" width="410" alt="Web home, dark"></p>

**Editor — Balcony Garden Journal (two columns)**

![Web editor](./screenshots/web-editor-studio.jpg?v=20261220)

**Export panel (Markdown, light / dark)**

<p><img src="./screenshots/web-export-md-light.jpg?v=20261220" width="360" alt="Web export panel, light"> <img src="./screenshots/web-export-md-dark.jpg?v=20261220" width="360" alt="Web export panel, dark"></p>

**Settings**

![Settings](./screenshots/settings-view.jpg?v=20261202)

**Music card**

![Music card](./screenshots/music-card.jpg?v=20261202)

</details>

<details>
<summary>iOS iPhone (6 scenes)</summary>

**Home (light / dark)**

<p><img src="./screenshots/iphone-home-light.jpg?v=20261220" width="360" alt="iPhone home, light"> <img src="./screenshots/iphone-home-dark.jpg?v=20261220" width="360" alt="iPhone home, dark"></p>

**Editor — Balcony Garden Journal (portrait)**

<p><img src="./screenshots/iphone-editor-studio.jpg?v=20261220" width="360" alt="iPhone editor, portrait"></p>

**Editor — Balcony Garden Journal (landscape)**

![iPhone editor, landscape](./screenshots/iphone-editor-studio-landscape.jpg?v=20261220)

**Export panel (Markdown, light / dark)**

<p><img src="./screenshots/iphone-export-md-light.jpg?v=20261220" width="360" alt="iPhone export panel, light"> <img src="./screenshots/iphone-export-md-dark.jpg?v=20261220" width="360" alt="iPhone export panel, dark"></p>

</details>

<details>
<summary>iOS Duo (7 scenes)</summary>

**Folded home (light / dark)**

<p><img src="./screenshots/duo-folded-home.jpg?v=20261220" width="360" alt="Duo folded home, light"> <img src="./screenshots/duo-folded-home-dark.jpg?v=20261220" width="360" alt="Duo folded home, dark"></p>

**Folded editor — Balcony Garden Journal**

<p><img src="./screenshots/duo-folded-editor-studio.jpg?v=20261220" width="360" alt="Duo folded editor"></p>

**Unfolded home (landscape)**

![Duo unfolded home, landscape](./screenshots/duo-unfolded-home.jpg?v=20261220)

**Unfolded editor — Balcony Garden Journal (portrait)**

<p><img src="./screenshots/duo-unfolded-editor-studio.jpg?v=20261220" width="520" alt="Duo unfolded editor, portrait"></p>

**Unfolded editor — Balcony Garden Journal (landscape)**

![Duo unfolded editor, landscape](./screenshots/duo-unfolded-land-editor-studio.jpg?v=20261220)

**Search (unfolded)**

<p><img src="./screenshots/search-duo.jpg?v=20261219" width="520" alt="Duo unfolded search"></p>

</details>

<details>
<summary>iOS iPad (6 scenes)</summary>

**Home (portrait, light / dark)**

<p><img src="./screenshots/ipad-home.jpg?v=20261220" width="410" alt="iPad home portrait, light"> <img src="./screenshots/ipad-home-dark.jpg?v=20261220" width="410" alt="iPad home portrait, dark"></p>

**Editor — Balcony Garden Journal (portrait)**

<p><img src="./screenshots/ipad-editor-studio.jpg?v=20261220" width="520" alt="iPad editor, portrait"></p>

**Home (landscape)**

![iPad home, landscape](./screenshots/ipad-home-landscape.jpg?v=20261220)

**Editor — Balcony Garden Journal (landscape)**

![iPad editor, landscape](./screenshots/ipad-editor-studio-landscape.jpg?v=20261220)

**Settings (portrait)**

<p><img src="./screenshots/ipad-settings.jpg?v=20261220" width="520" alt="iPad settings, portrait"></p>

</details>

---

## Privacy

Storage and backup behavior is covered in "Store" above.

- Exported ZIP backups are currently not client-side encrypted: whoever holds the file can open it. See the data safety page for how to store backups.
- The weather feature first requests device/browser location; if that is unavailable it falls back to coarse IP-based location, and sends the coordinates to a weather service to look up weather and city (HeFeng primary, Caiyun fallback). Denying location does not affect note-taking, but weather may still use IP-based location.
- Link metadata and image proxy requests send the target URL to `mynote.overtrees.workers.dev`; that Worker's implementation is not in this repository, so its logging, forwarding, and retention policies cannot be confirmed from here.

---

## For developers

One line on the architecture: the Web and iOS apps share a single Rust core — the document model, storage, backup, and formulas all live in the core. The Web app uses Dioxus 0.7 to compile that core to WebAssembly and runs it in the browser; the iOS app is a SwiftUI interface calling the same core through UniFFI (bundle id `com.canopies.moment`, deployment target iOS 17.0). All Web static assets ship inside the repository with no runtime CDN dependency.

- System structure and data flow: [`ARCHITECTURE.md`](./ARCHITECTURE.md) (in Chinese; repository layout in its section 2)
- One-page project status: [`CONTEXT.md`](./CONTEXT.md) (in Chinese)
- Build/verify/deploy process: [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) (in Chinese)
- Development rules and test matrix: [`DEVELOPMENT.md`](./DEVELOPMENT.md), [`TESTING.md`](./TESTING.md) (in Chinese)
- Platform implementation differences: [`PLATFORM.md`](./PLATFORM.md) (in Chinese; the feature overview above applies to both versions)

---

