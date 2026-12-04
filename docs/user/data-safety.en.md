# Data Safety: Where Your Notes Live and How to Keep Them Safe

中文版：[数据安全](./data-safety.md)

In one sentence: **your notes live only on your own device by default — no account, no cloud sync, and nothing is uploaded anywhere automatically.** That makes privacy simple and direct, and it also means keeping your data safe is in your own hands — this page explains how storage works, how to back up, and which operations can lose data, all in one place. For how to use the app, see the [User Guide](./guide.en.md); when something goes wrong, see [Troubleshooting](./troubleshooting.en.md).

## Where Your Data Lives (each platform separately)

- **iOS app**: notes are stored in the app's own local database, and images and attachments are stored as files in the app's data area — all of it goes with the app: while the app is there, the data is there; uninstall the app, and the data is deleted with it.
- **Web app**: notes are stored in the local storage your browser keeps for this website (the database lives in your local browser), and attachments are stored as files in the same local storage. It goes with "this browser + this website", not with the device: open it in a different browser and you see an empty library; leave it unused for a long time or let the browser clear storage, and the data may be cleared too.
- In both cases the data is **local to this device**: switch devices or reinstall the system, and it does not follow automatically. Web and iOS data are independent of each other and never interflow; the only way to move across platforms is the ZIP backup below.

## No Cloud Sync

The current version offers no account and no cloud backup: what you write on your phone does not appear on your computer automatically, and vice versa. Moving data between devices is done manually with the ZIP backup below.

Two kinds of features do go online, but neither uploads note content:

- **Weather**: sends your location coordinates to the weather service to look up weather and city (declining location does not affect note-taking).
- **Link cards and the image proxy**: when generating music/link cards, the link address you pasted is sent to a proxy service to fetch the title, cover art, and similar info.

## ZIP Backup: How to Keep Your Data Safe

Both platforms export a backup from the Data section of Settings (on iOS the export is saved through the system share sheet; on Web it is a browser download), giving you a ZIP file containing:

- The full text of all notes
- The original files of all images and attachments
- Your avatar

**Pay special attention to how importing behaves**: an import first validates the whole package, and once validation passes it **replaces all data on the current device wholesale** — it is not a merge. So:

- Migrating to a new device: export on the old device → transfer the ZIP to the new device → import on the new device, and the data moves over as a whole.
- If you have already written things on the new device, export a copy of the new device's current state as a fallback first, then import the old device's ZIP.
- Build the habit: after big changes or a batch of new notes, export a ZIP and store it in the Files app, iCloud Drive, a computer, or your mailbox — anywhere is fine; the point is not to leave the only copy inside the app.

**The ZIP is currently not encrypted**: it is simply a package of directly openable files. It contains all your notes — keep it like a diary, and don't casually send it to unrelated people or upload it to public cloud drives.

## Deleting and the Recycle Bin: Ordinary Deletion Loses Nothing

Deleting a note from the home screen is not a real deletion: it moves into the **recycle bin** (Settings → Data), with the data still fully on the device, ready to be restored to the home screen at any time; notes in the recycle bin never expire automatically and are never permanently deleted on their own. Recycle-bin notes are still within the scope of ZIP backups — an export includes them, and after an import they are still in the recycle bin.

Only **permanent deletion** in the recycle bin truly erases a note (along with attachment files that only it referenced and nothing else uses). After permanent deletion there is no way to recover it on this device; the only exception is a ZIP you exported **before** it was permanently deleted — importing that ZIP returns everything wholesale to the state at export time (note that importing replaces everything and overwrites current data; see the next section).

## Operations That Lose Data (red lines, each platform separately)

**Risks on iOS:**

- **Uninstalling the app without a backup**: uninstalling deletes the local data with it, unrecoverably. Before switching phones, reinstalling, or deleting the app to free space, export a ZIP first.
- **Importing a backup**: an import replaces everything wholesale and overwrites current data; export a fallback copy of the current state before importing.

**Risks on Web:**

- **Clearing browser site data**: your notes live in the browser's site data — clearing it = losing all notes, unrecoverably. Before using any "clear website data / clear cache and data" operation in browser settings, make sure you have exported a ZIP.
- **Cleaner software / automatic browser cleanup**: if your browser or a cleaning tool periodically clears site data, Web notes risk being cleared automatically; for important data, rely on exported ZIPs rather than browser storage alone.
- **Writing in incognito/private mode**: the data is gone when the window closes — don't take notes in incognito mode.
- **Importing a backup**: same as iOS — wholesale replacement; leave a fallback copy first.

**Both platforms:**

- **Permanent deletion in the recycle bin**: ordinary deletion only moves a note into the recycle bin, where it can be restored at any time; only permanent deletion is real deletion, unrecoverable once done (unless you have a ZIP exported before the deletion). Double-check before batch permanent deletions especially.

One rule for both platforms: **the exported ZIP is your only "off-device backup"**. If the device is lost, broken, or wiped, as long as the ZIP survives, the data comes back wholesale; if the ZIP is gone too, there is no other way to get it back.

## Is Your Data Still There When Something Goes Wrong?

When the app won't open, shows a blank page, or gets stuck, don't panic and don't clear data first: in the vast majority of cases the data itself is intact — the app just didn't start. Follow the rescue steps in [Troubleshooting](./troubleshooting.en.md) — the "repair launch" there only resets the app cache and does not touch note data.
