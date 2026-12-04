# User Guide

中文版：[使用说明](./guide.md)

Moment is a note-taking tool you can start writing in the moment you open it: no folders to create first, no account to sign up for, and what you write lives only on your own device by default. This page covers everyday use; for where your data lives and how to back it up, see [Data Safety](./data-safety.en.md), and for what to do when it won't open or slows down, see [Troubleshooting](./troubleshooting.en.md).

Moment comes in two forms: the **Web app** (opened in a browser at canopies-moment.pages.dev) and the **iOS app** (on iPhone / iPad). The two work the same way with only minor differences; each section below says whether it applies to both or differs, and spells out the differences platform by platform where there are any.

## Start Writing (same on both platforms)

- Open the app and the home screen shows your notes as a stream ordered by time; tap the New button (or the edit entry on any note) to start writing.
- A note is made of "blocks": paragraphs, headings, to-dos, quotes, bulleted lists, numbered lists, dividers, code blocks, callouts, and various cards. Press Enter at the end of a paragraph and you get a fresh block — no manual formatting needed.
- Typing `/` opens the command panel, where you can insert 22 kinds of layout blocks, with search and recently used items.
- You can also just write in Markdown: `**bold**`, `*italic*`, `~~strikethrough~~`, and inline code render automatically; highlights (==like this==), math formulas, [[wiki links]], footnotes, and superscripts/subscripts are supported too.
- The title sits in the capsule at the top of the note — tap it to edit; while you edit, a long title widens elastically from the center, so it never feels cramped no matter how long it gets.

## Cards: Images, Music, Attachments (same on both platforms)

- **Image cards / image-and-text cards / galleries**: organize images into cards. Tap an image to open the image page and view the original; double-tap or pinch to zoom, and GIFs play automatically.
- **Adding or replacing an image takes a long press first**: to prevent accidental changes, tapping an image in normal view only views it; long-press the card to enter the card editing state, and only then can you add, replace, or delete images. Changing your avatar works the same way — long-press the avatar to enter the editing state, then change it.
- **Music cards**: paste a music link (or insert one with the slash command) and a card with cover art and track info is generated automatically. This step fetches information online, and may be restricted in some regions.
- **Attachments**: you can put files into a note; image attachments display directly, and other files open or share through the system when tapped.
- **Moving blocks**: long-press a block to drag it somewhere else (long-pressing a block you are editing selects text instead, and does not start a drag).

## Reading and Finding (same on both platforms; layout triggers differ)

- The home screen groups notes by date, most recent first; long groups can be collapsed, and important notes can be pinned to the top.
- The search at the top finds notes by full text — Chinese and English alike.
- The layout follows screen width: narrow screens get a timeline list, landscape/tablet gets three columns of square cards, and wide screens get four — the Web app follows the browser window width, the iOS app follows the device and its orientation.
- **Two-column editing**: on wide screens the editor splits into two columns — the left and right columns are independent areas where you can write different content and scroll separately, without affecting each other. The Web app shows this in a wide desktop browser window; the iOS app shows it on iPad; on phones, both are single-column.

## Exporting a Single Note (one difference)

Any note can be exported on its own as Markdown, HTML, or PDF (from that note's export menu). Markdown suits further editing and moving elsewhere; HTML/PDF keep the cards' laid-out appearance, suiting sharing and printing.

- **The only difference is how the PDF is produced**: the Web app generates it through the browser's print flow (the print dialog opens; choose "Save as PDF"); the iOS app generates the PDF file directly in the app. The exported content and layout are the same on both.

## Deleting and the Recycle Bin (same on both platforms)

- Deleting a note does not erase it outright: it first lands in the **recycle bin** (Settings → Data → Recycle Bin; the entry shows how many notes are inside).
- In the recycle bin you can **restore** any note back to the home screen; and if you regret a deletion right after doing it, the banner on the home screen lets you undo it directly.
- When you are sure you don't want a note, **delete it permanently** in the recycle bin (multi-select batch deletion is supported). Permanent deletion also removes attachment files that only that note referenced and nothing else uses — once done, this cannot be undone.
- Notes in the recycle bin **never expire automatically** and are never permanently deleted on their own; they stay there until you restore or permanently delete them by hand.
- Notes in the recycle bin are still part of your backups: a ZIP export includes them, and after an import they are still sitting in the recycle bin. For backup and data details, see [Data Safety](./data-safety.en.md).

## What You Can Adjust in Settings

The Settings page has the same structure on both platforms: Appearance → Data → Tips → About. Item-by-item differences:

- **Font size (differs)**: the iOS app follows the system font size by default (adjust it in the system's Display & Brightness or Accessibility settings), or you can pick an in-app size in Settings to override the system; the Web app switches directly among three sizes (Small / Medium / Large) in Settings and does not follow the system.
- **Language (same)**: five languages — Simplified Chinese, Traditional Chinese, English, Japanese, and Korean — or follow the system.
- **Note background color (same)**: 8 colors to choose from; the gradient at the top adapts to the background color automatically.
- **Avatar (same)**: a dinosaur avatar by default; you can replace it with your own image (long-press to enter the editing state, then change it).
- **Weather (differs)**: both platforms show weather on the home screen, and both need location access (declining location does not affect note-taking; you just get no weather info). The difference is in Settings: the iOS app has a "Weather" item in the Data section of Settings, where you can check its status and enter your own weather service key; the Web app has no weather setting — the weather service is configured at deployment time and needs nothing from you.
- **Gesture overview (same)**: the "Tips" section of Settings has a gesture preview page where you can look through operations like long press and drag before using them.

## Backup and Migration (same entry point; how you handle the file differs)

On both platforms you export/import ZIP backups under **Settings → Data → Backup**: one ZIP contains all your notes, images, attachments, and avatar. When switching devices, export on the old device and import on the new one.

- **Saving the export**: on iOS, the export goes through the system share sheet — save it to Files, AirDrop it, or send it to yourself; on Web, the export is a browser download that lands in your browser's download folder.
- **Picking the file to import**: on iOS you choose the ZIP with the system file picker; on Web you click Import and pick a local file. Both platforms validate the whole package before importing.
- **Note**: importing replaces **all** data on the current device wholesale (it is not a merge). Before importing, export a copy of your current content as a fallback. Details in [Data Safety](./data-safety.en.md).

## Two Small Notes

- **Web only**: you can edit in only one browser tab at a time. Opening a second tab shows "already open in another tab" — close the first tab before continuing; the iOS app has no such limit.
- **Web only**: you can add Moment to your home screen (via "Add to Home Screen" in the browser menu); after that, tapping the home-screen icon opens it as a full-screen app, no need to open the browser and type the address each time.
- **Both platforms**: notes live only on the local device and do not sync to other devices automatically; moving between devices is done manually via ZIP export/import. Web and iOS data are also independent of each other, and moving across platforms likewise goes through ZIP.
