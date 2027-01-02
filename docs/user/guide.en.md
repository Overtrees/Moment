# User Guide

中文版：[使用说明](./guide.md)

Moment is a note-taking tool you can start writing in the moment you open it: no folders to create first, no account to sign up for, and what you write lives only on your own device by default. This page covers everyday use; for where your data lives and how to back it up, see [Data Safety](./data-safety.en.md), and for what to do when it won't open or slows down, see [Troubleshooting](./troubleshooting.en.md).

Moment comes in two forms: the **Web app** (opened in a browser at canopies-moment.pages.dev) and the **iOS app** (on iPhone / iPad). The two work the same way with only minor differences; each section below says whether it applies to both or differs, and spells out the differences platform by platform where there are any.

## Start Writing (mostly the same on both platforms)

- Open the app and the home screen shows your notes as a stream ordered by time; tap the New button (or the edit entry on any note) to start writing.
- A note is made of "blocks": paragraphs, headings, to-dos, quotes, bulleted lists, numbered lists, dividers, code blocks, callouts, and various cards. Press Enter at the end of a paragraph and you get a fresh block — no manual formatting needed.
- Typing `/` opens the command panel, where you can insert layout blocks, with search and recently used items. On both platforms, Markdown syntax blocks (headings, lists, todos, quotes, code, dividers, callouts, inline/block math; cards/media excluded) use an edit/render dual state: insert shows the edit skeleton first, moving focus out of the block (tapping elsewhere) commits the render, and tapping the render returns to editing; todos, lists, code and math continue on Enter (Enter on an empty item / blank line commits), other blocks commit on Enter, and Shift+Enter only breaks the line without committing; dividers first show `---`, then render once committed. On Web, tapping a todo checkbox in preview toggles it without leaving preview; tapping the text enters edit.
- You can also just write in Markdown: `**bold**`, `*italic*`, `~~strikethrough~~`, and inline code render automatically; highlights (==like this==), math formulas, [[wiki links]], footnotes, and superscripts/subscripts are supported too.
- The title sits in the capsule at the top of the note — tap it to edit; while you edit, a long title widens elastically from the center, so it never feels cramped no matter how long it gets.
- Saving is automatic: the editor shows no permanent "Saved" label; returning home shows a bottom toast with a check, the note title, and the time.

## Cards: Images, Music, Attachments (same on both platforms)

- **Image cards / image-and-text cards / galleries**: organize images into cards. Tap an image to open the image page and view the original; double-tap or pinch to zoom, and GIFs play automatically.
- **Adding or replacing an image takes a long press first**: to prevent accidental changes, tapping an image in normal view only views it; long-press the card to enter the card editing state, and only then can you add, replace, or delete images. Changing your avatar works the same way — long-press the avatar to enter the editing state, then change it.
- **Music / link cards**: paste a link (or insert a music card with the slash command) and a card with cover art and info is generated automatically; pasting share text with a song name and attribution keeps only the link. Fetching needs network access and may be restricted in some regions; if a card fails to load, tap retry on the card.
- **Card styles**: the default top-image form needs no plugin; Classic row, Compact, Overlay, Square, and Wide are official style plugins. After installing one under Moment Extensions → Plugins, tap Set as Current Style in its detail page to apply it — installing alone changes nothing. Restore the default from the current style's detail page; disabling or uninstalling it also reverts. On wide or landscape screens, compare previews side by side.
- **Attachments**: you can put files into a note; image attachments display directly, and other files open or share through the system when tapped.
- **Moving card blocks**: long-press a card block to drag it somewhere else; long-pressing text or Markdown blocks selects text instead.

## Reading and Finding (same on both platforms; layout triggers differ)

- The home screen groups notes by date, most recent first; long groups can be collapsed, and important notes can be pinned to the top.
- The search at the top finds notes by full text — Chinese and English alike.
- The layout follows screen width: narrow screens get a single-column timeline, medium widths three columns of square cards, wider screens four, and extra-wide screens five — the Web app follows the browser window width, the iOS app follows the device and its orientation.
- **Swipe (iOS only)**: on the home screen, swipe left on a card or list row to delete or pin it directly; long-press enters multi-select.
- **Two-column editing**: the independent-scroll toggle sits in the first row of the editor more menu. 6.1-inch phones in landscape keep the toggle, off by default and enabled manually; phones under 6.1 inches stay off in landscape and hide the toggle, as do narrow portrait screens; Duo keeps the toggle when unfolded and hides it, off by default, when folded; iPad can enable it by default. On iOS the two-column default can also be changed in the editor card under Settings → Appearance.

## Exporting Notes (one difference)

Any note can be exported on its own as Markdown, HTML, or PDF (from that note's export menu); long-press on the home screen to enter multi-select and export several notes either as a ZIP with one file per note or combined into a single file.

- **Markdown**: written in standard Markdown, so exported files open and render in other Markdown apps — good for further editing and moving elsewhere. Moment-specific blocks become their closest standard equivalents (for example, callouts become standard alert-style quotes and inline quotes become quoted text), leaving no Moment-only markers behind; formulas are kept in `$...$` form for tools that support math rendering.
- **HTML**: preserves the laid-out appearance of cards and callouts as far as possible, including callout icons (single-line callouts with only a title keep their icon too) — good for viewing in a browser or sharing.
- **PDF**: keeps the same layout as HTML; long notes are set as one continuous long page, split between blocks only when too long — good for sharing and printing.

- **The only difference is how the PDF is produced**: the Web app generates it through the browser's print flow (the print dialog opens; choose "Save as PDF"); the iOS app generates the PDF file directly in the app. Both preserve content and layout as far as possible, and PDF page breaks may differ from the on-screen layout.

## Deleting and the Recycle Bin (same on both platforms)

- Deleting a note does not erase it outright: it first lands in the **recycle bin** (Settings data card → Recycle Bin; the entry shows how many notes are inside).
- In the recycle bin you can **restore** any note back to the home screen; and if you regret a deletion right after doing it, the banner on the home screen lets you undo it directly.
- When you are sure you don't want a note, **delete it permanently** in the recycle bin (multi-select batch deletion is supported). Permanent deletion also removes attachment files that only that note referenced and nothing else uses — once done, this cannot be undone.
- Notes pending deletion for more than 30 days are **permanently deleted automatically** at launch (on by default, and can be turned off in the recycle bin); you can also restore or permanently delete them by hand before then.
- Backups exclude the recycle bin: a ZIP export carries only undeleted notes, attachments, and avatars. For backup and data details, see [Data Safety](./data-safety.en.md).

## What You Can Adjust in Settings

Settings is card-based on both platforms (appearance and language, extensions, data, guide and version, and so on) with no group titles. Item-by-item differences:

- **Font size (differs)**: the iOS app follows the system font size by default (adjust it in the system's Display & Brightness or Accessibility settings), or you can pick an in-app size in Settings to override the system; the Web app switches directly among three sizes (Small / Medium / Large) in Settings and does not follow the system.
- **Language (same)**: five languages — Simplified Chinese, Traditional Chinese, English, Japanese, and Korean — or follow the system.
- **Note background (mostly the same)**: 8 background colors to choose from; the gradient at the top adapts to the background color automatically. On iOS, an individual note can also use a background image.
- **Avatar (same)**: a dinosaur avatar by default; you can replace it with your own image (long-press to enter the editing state, then change it). Per-note avatars move with ZIP backups; the home-screen profile avatar stays on this device and does not move with backups.
- **Weather (same)**: Weather is an official plugin, configured only from the single Plugins entry; there is no separate weather page. Open Moment Extensions → Plugins → Weather and set the location and save; the preview and home weather card refresh automatically. You can also use your current location. The home weather card follows the plugin settings; when unconfigured it uses the built-in source.
- **User guide (same)**: the guide lives in a Settings card and includes card styles. Gesture notes are part of the guide.
- **Permissions (separate faces)**: app permissions live under the Extensions item in the Settings extensions card. AI and plugin grants are managed in Moment Extensions across four layers — view, edit, maintain, and UI control; granted layers show a green check badge, ungranted ones a grey hollow mark, and locked notes and confirmation surfaces are excluded.
- **Diagnostics (categorized)**: the diagnostics log lives only in Records & Diagnostics under Background Tasks in Moment Extensions, filterable by all / app / extension / warning / error.

## Backup and Migration (same entry point; how you handle the file differs)

On both platforms you export/import ZIP backups under **Settings data card → Backup & restore**: one ZIP contains undeleted notes, images, attachments, and per-note avatars, excluding the recycle bin; the home-screen profile avatar stays on this device and does not move with backups. When switching devices, export on the old device and import on the new one.

- **Saving the export**: on iOS, the export goes through the system share sheet — save it to Files, AirDrop it, or send it to yourself; on Web, the export is a browser download that lands in your browser's download folder.
- **Picking the file to import**: on iOS you choose the ZIP with the system file picker; on Web you click Import and pick a local file. Both platforms validate the whole package before importing.
- **Note**: after validation, you can choose to **merge** (preview additions first, skip identical content, and bring conflicts in as copies) or **replace all** data on the current device. Before choosing full replacement, export a copy of your current content as a fallback. Details in [Data Safety](./data-safety.en.md).

## Moment Extensions and Plugins (form differs by platform)

- **iOS**: after you turn on "Moment Extensions" in the Settings extensions card and pair, only AI assistants and plugins you trust can access your notes. Extension grants come in four layers — view, edit, maintain, and UI control — and a plugin can use only the overlap of what it declares and what you grant; note bodies are end-to-end encrypted and the relay cannot read them. The notification toggle lives under Background Tasks in Extensions and pushes name their source; the Dynamic Island appears only while a task actually runs, disappears shortly after completion, and stays away when idle, with its switch under Background Tasks in Extensions. Recent notes, pinned notes, today's to-dos, and weather widgets (small/medium/large) can be added to the Home Screen and Lock Screen; Siri understands "Open Moment and create a note". Run and Uninstall sit at the end of a plugin detail page and scroll with it; install-and-go plugins have no Run button.
- **Web**: extensions cover both local plugins and AI pairing, with the same four grant layers — view, edit, maintain, and UI control; the offline queue runs when you return to the page, and Web has no Dynamic Island or Shortcuts.
- **Current connector boundary**: connector plugins currently only prepare content to send or open the system share sheet; they do not post to external platforms for you. Plugin network access and AI generation each need separate permission and are off by default: sends ask first, and AI is on-device first with your own key for cloud. Timed runs never pre-authorize sending or deleting; they skip or wait for your confirmation in the foreground. The Extensions section of the in-app guide walks through each step.

## Two Small Notes

- **Web only**: you can edit in only one browser tab at a time. Opening a second tab shows "already open in another tab" — close the first tab before continuing; the iOS app has no such limit.
- **Web only**: you can add Moment to your home screen (via "Add to Home Screen" in the browser menu); after that, tapping the home-screen icon opens it as a full-screen app, no need to open the browser and type the address each time.
- **Both platforms**: notes live only on the local device and do not sync to other devices automatically; moving between devices is done manually via ZIP export/import. Web and iOS data are also independent of each other, and moving across platforms likewise goes through ZIP.
