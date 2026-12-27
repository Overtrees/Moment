# Troubleshooting: Won't Open, Blank Page, or Slowing Down

中文版：[故障自救](./troubleshooting.md)

First, remember one red line: **do not clear browser site data** (Web app) — your notes live there, and clearing it wipes them all (see [Data Safety](./data-safety.en.md)). None of the steps below touches your note data, so feel free to try them in order.

## Step One: Try the Simple Things First

- Close the app/page and reopen it, or refresh the page once.
- On a slow network, give it a little longer: the first open has to download the app itself, and on a weak connection that can take ten-plus seconds.
- Make sure you didn't open it in a second tab: the Web app allows editing in only one tab at a time, and another tab will say it is already open elsewhere — close the extra tab and try again.

## Web App: The Rescue Panel (for won't-open, blank, or stuck)

> This section is Web only. The iOS app has no rescue URL; its in-app self-help and diagnostics path is in the next section.

The Web app has a built-in rescue layer that does not depend on the app itself, made exactly for "the app won't start" situations:

- **Appears automatically**: if the app still hasn't started 12 seconds after opening, a banner appears at the bottom of the page: "The app seems unresponsive · Tap to repair". Tap it to open the rescue panel.
- **Open it manually**: add `?rescue=1` to the URL (for example `https://canopies-moment.pages.dev/?rescue=1`) and press Enter to open the rescue panel directly.

The rescue panel lets you do three things:

- **Export diagnostics**: packages the app's run logs and a snapshot of the current state into a text file, sent out via system share or download. This is for the developer to locate the problem; it contains no note text.
- **Repair launch (keeps all notes)**: resets only the app's cache and background service process, then reloads. **It does not touch note data** — notes and attachments live in the device database, outside what it cleans. If repair launch doesn't fix it, the panel also offers "Launch in compatibility mode (storage)" to try next.
- **Close**: closes the panel and returns to the original page.

If it still won't open after a repair launch: first **export diagnostics** in the rescue panel and keep the file, then contact the developer (below). Do not go clear site data.

## iOS App: Crashing or Won't Open

- Swipe the app away from the background and reopen it. The iOS app has no rescue URL like the Web app; restarting the app itself is the way.
- If it keeps crashing, don't uninstall first — uninstalling deletes the local data with it. Think back to whether you have exported a ZIP backup recently; if not, all the more reason not to uninstall.
- When it does open, go to **Settings → Other group → Diagnostics log** to export a diagnostics file and send it to the developer together with the information below; if you can't even get into Settings, note when the crash happens (right at open, or only when opening a particular note) and tell the developer.

## Slowing Down, Stuttering

- Fully close the app first, then reopen it once.
- With very many notes and images, the home screen loading a little slowly is normal; if it is slow to the point of being unusable, export diagnostics using the method above, send it to the developer, and mention roughly how many notes you have and how large the images are in total.

## Contacting the Developer: Bring These Along

With the following in hand, locating the problem goes much faster:

1. **The diagnostics export file**: the export path differs by platform — on Web, export from the rescue panel (when the app won't start) or from Settings → Other group → Diagnostics log (when it opens normally); on iOS, export from Settings → Other group → Diagnostics log.
2. **What you did**: what you tapped before the problem, which note you opened, what file you imported — the more specific, the better.
3. **Device information**: phone/computer model, system version, and which browser (Web app).
4. **Screenshots or screen recordings**: if there is an error message or something looks wrong on screen, capture it and send it along.

For everyday usage questions, check the [User Guide](./guide.en.md); for backup and migration, check [Data Safety](./data-safety.en.md).
