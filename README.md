# In Her Own Write

A private Mac app for turning photos of handwritten journal pages into an encrypted, searchable
library. The name nods to *In His Own Write*, John Lennon's 1964 book of stories and drawings.

## Start

1. Download `In-Her-Own-Write.zip` from the repository's latest release
   (`https://github.com/PeterBrownie/InHerOwnWrite/releases/latest/download/In-Her-Own-Write.zip`), or have
   someone AirDrop you the app. Unzip it if needed and move the app into Applications.
2. The first time, macOS blocks it because it isn't from the App Store. Open **System Settings → Privacy &
   Security**, scroll down, and click **Open Anyway**. Updates after that open without asking.
3. Choose a password and write down the recovery key.
4. Paste an Anthropic API key from [console.anthropic.com](https://console.anthropic.com).

On a Mac that has the code, double-clicking `Start In Her Own Write.command` builds the app instead and
installs it in `~/Applications`.

The app works on Apple silicon Macs running macOS 15 or later. Journals live in that Mac's
Application Support folder, not inside the app, so replacing the app with a newer one keeps them.

## Updates

The app keeps itself current. Each time it opens, it checks GitHub. If there is a newer version, a bar says
**There has been an update.** with **Update & Restart** and **Ignore**. Meanwhile, with the app still open
and usable, the new version is made ready in the background. Update & Restart waits for it if it isn't
done, then quits, swaps the new copy in, and reopens, which takes a few seconds. Ignore hides the bar until
the next launch. **In Her Own Write → Check for Updates…** checks right away.

Where the new version comes from depends on how the app was installed:

- **Downloaded or AirDropped.** Every push to `main` is built by GitHub (`.github/workflows/release.yml`),
  which runs the offline checks and publishes the app as the latest release. The app downloads it, checks
  that it is this app, unchanged since it was signed, and matches GitHub's checksum, then swaps it in. The
  app has to be somewhere it can replace itself, such as Applications; one opened straight from Downloads
  asks to be moved first.
- **Built from the code.** An app built with `Start In Her Own Write.command` from a clone of the
  repository pulls the new commits and builds them on that Mac, which takes about a minute. To set this
  up: install Apple's Command Line Tools (`xcode-select --install`), clone the repository, and
  double-click `Start In Her Own Write.command` once. If that clone or the tools go away, the app falls back
  to downloading releases.

Updates only move forward: a copy built from commits GitHub doesn't have, or newer than the latest release,
keeps its current version. The app never asks for a password and never touches the keychain. If anything
fails, the installed version stays, and the details are in `~/Library/Logs/In Her Own Write/update.log`.
A copy installed before releases existed doesn't know where to download from; replace it once with a
download.

Anyone who can push to the repository can change the app that opens her journal, so keep it to accounts
you trust, with two-factor sign-in. The repository's `.gitignore` keeps photos and databases out of it.

## Adding a page

Press **+** or ⌘N and drop in a photo. With no journals yet, the sheet first asks for the first
journal's name. Drop several photos at once (or choose several) to add them one after another, in the order
they were taken; **Skip** leaves one out.

- **Going back.** **Back to Last Photo** returns to the photo before, framed as it was saved, to fix its
  frame, fold line, or page number. Saving it again asks before replacing the pages saved from it.
- **One page or both.** Each new photo is checked for a second page: when its writing parts at a fold near
  the middle, **Photo shows** switches to **Both pages** by itself, and back for a single page; you can
  still change it. Under **Photo shows**, choose **Both pages** for a photo of the open journal. The
  app finds the fold and draws a dashed line on it; drag the line to move the split. Saving makes two pages:
  the left one gets the page number, the right one the next number. A page number printed on either page
  fills it in.
- **Which way up.** A sideways or upside-down photo is turned upright on its own, from the direction the
  writing runs. With both pages, a slightly tilted photo is also levelled, so the split follows the fold.

- **Crop.** The app finds the page being added and darkens everything else: the table, and any strip of
  the facing page past the fold. Drag the edges or corners to adjust it, or drag inside to move it. Only
  the bright part is saved and read.
- **Turn.** The rotate buttons turn a sideways photo a quarter turn and look for the page again;
  **Straighten** levels a tilted page by up to 15°.
- **Flatten curved pages.** On by default. Lines of writing that bend toward the fold or slope across the
  photo are straightened before the page is saved. **Result** shows exactly what will be saved and read.
- **Page number.** A number printed or written alone at the top or bottom of the page fills in the page
  number. Typing a number replaces it.

- **Pages already saved.** The same photo dropped twice is left out of the batch. Each new photo is also
  read on the Mac with Vision and compared with the pages already saved; when it looks like one of them,
  the sheet says which page, and **Skip This Photo** moves on. After reading, a page whose text nearly
  repeats another page's says so at the top, with a button to open the other page.

The page is encrypted and saved first, then read in the background, so you can move straight to the next
page. A page that can't be read keeps its photo and can be retried.

## Reading and analysis

- **Pages or entries.** Each page is split into entries wherever a date line starts one, so an entry can be
  part of a page or run across several. A date written without a year takes its year from nearby entries.
  Editing a date line in the text updates the entry, or click **Change Date…** above an entry to pick a
  date and time; that rewrites the entry's date line, or adds one. A line that is only a time ("9:30 pm"),
  first on a page or after a blank line, starts a new entry on the same day as the one before.
- **Sorting and stars.** Above the entries, sort by date or by length (in words), either way round. Star an
  entry with the star beside its date, or right-click it in the list; **Starred** lists starred entries from
  every journal together.
- **Merging continued entries.** An entry continues onto the next page only when the page numbers follow on,
  so after a skipped page (one torn out, say) the next page starts "Continued from an earlier page". Its
  **⋯** button has **Merge with Previous Entry**, which joins it to the entry before; the merged entry's
  **⋯** has **Split at Page N** to undo it.
- **Hide Entry Text.** The eye button in the toolbar (⇧⌘H) blurs what you wrote everywhere it's shown, and
  covers page text and photos, so you can show someone Analysis: counts, charts, top words, and names stay
  readable. It needs no password; it's for showing your screen, not a lock.
- **Color.** Settings has five colors for buttons, links, and charts: Clay (the original), Green, Blue,
  Plum, and Slate.
- **Reading controls.** Show or hide the photo, show one page or two, and flip with ⌘[ and ⌘]. Accurate
  Line Breaks (View menu or Settings) shows lines as written; turn it off to read flowing paragraphs. Text
  can be edited either way; with line breaks off, each change is made to the text as written.
- **Analysis.** Choose journals and page ranges, and if you like a range of dates (**Only entries dated**;
  entries without a full date are left out while it's on), see top words (hide any you don't want), the names Claude
  found, and how often any word or name appears over time. Click a word, or type a word, name, or phrase, to look it up (a phrase is found even where the handwriting
  wraps between its words): below the chart,
  **Where it appears** lists each place with its date, page, journal (when there's more than one), and two
  lines around it; click one to open the page. A page or entries opened from Analysis have **‹ Analysis** at
  the top left, which goes back to Analysis exactly as you left it, scrolled to the same place. ⌘-click more words, or type them separated by commas, to
  compare them in one chart, each in its own color. **Entries** counts the entries, charts them per
  month or per week, averages both over the whole span from the first dated entry to the last, and shows
  the longest gap between two entries, the longest and current streaks of days in a row, and which days of
  the week have the most entries. From the times written in date headings, it shows the usual time of
  writing and a chart of entries by time of day. Click the average per month or week, or the usual time, to
  see how it changed: **Rolling** averages over the last 3, 6, or 12 months (or 4, 8, or 12 weeks) at each
  point, **Since the Start** over everything up to then; the average tiles also show the latest rolling
  figure. Click a month or week in the entries chart, a day of the week, a time of day, or the longest gap
  or streak, to list just those entries; clear the label above the list, or pick a journal, to see them
  all again. On a stat's chart, click a bar to narrow **Where it was found** to it. Words in **Top
  words** are numbered by rank. A plain click on a word or name goes back to the top of the page to show it.
  **Words written** shows the average words per entry and per week, a line of the average length of the
  last 5 entries at each entry, and a line of words per week (**Rolling** over 4, 8, or 12 weeks, or
  **Since the Start**); click a point to list the entries behind it.
- **Word of the Week.** Under Analysis in the sidebar, a calendar with each week's most used word written
  across its seven days, Monday to Sunday. Common words like "the" and words you've hidden from Top words
  are left out, and a word has to come up at least twice. The middle column lists the months you wrote in,
  with their words. Click a day to read its entries, or a word to read the entries that use it; Control-click
  a word to look it up in Analysis or hide it. **‹ Word of the Week** goes back from an entry opened there.
- **Your stats.** **New Stat…** in Analysis counts something you describe in your own words, such as "How
  many times did I cry?". Claude suggests a name ("Cry Count"), what counts as one, and the words that show
  it, from the question alone. Choose **Words** to count those words on the Mac, instantly, or **Claude
  Reading** to have Claude read each page's text and quote every instance: older pages are sent as text,
  never photos, a few pages at a time with the page before for context, and every page read by Claude
  after that is counted in the same request that reads it. A stat shows its total, the entries and pages
  it appears in, a chart over time, and where each instance was found. A page edited after it was counted
  is counted again when you ask. Each place it was found has a **⋯** menu: **Exclude** leaves that entry
  out, and **Exclude with Reason…** also keeps why ("Sam is my brother"). For a stat Claude counts, the
  reason becomes a note Claude is given from then on, with an offer to count every page again; notes can
  also be edited with the stat. **Left out** lists what you excluded, each with **Include Again**.

## Reading on this Mac (experimental)

Choose **This Mac** under **Read with** when adding a page, or click **Read on This Mac** under a page that
hasn't been read. For a page that's already read, it's **Read Again on This Mac** in the page's **⋯** menu. The
page is read without leaving the Mac, and the **Reading on This Mac** window (⌥⌘R) shows the work live.

1. The page is straightened, and Apple's Vision framework, built into macOS, reads it in overlapping strips
   about one line tall. Asked about a whole page of handwriting on ruled paper, Vision skips lines and
   merges neighbors; asked about a strip, it reads the line in it. The overlapping strips read each line
   more than once, and the differences become options for the model. Each word is split into letters at
   the faintest columns of ink. A page number is left out of the text.
2. A decision model, [MiniCPM-OCR-Jev](https://huggingface.co/openbmb/MiniCPM-OCR-Jev-gguf) (2B parameters),
   answers one question at a time: does this text match this crop of handwriting? Comparing the answers picks
   between look-alike spellings of a word, and then between look-alike letters (a/o/u, n/m/rn, l/t, and
   so on). **Quick** checks letters only where the word was a close call (under 60%). **Careful** checks
   them everywhere except words the model is already sure of (90% or more). The model compares shapes, not
   meaning, so it is held back: it never turns a real word into a non-word, needs strong evidence to swap
   one real word for another, and needs the least to turn a non-word into a real word ("tbe" into "the").
   A word the model changes is checked again on four other crops of it (tighter, wider, shifted left and
   right), against Vision's reading and **Something else**. Something else wins when neither spelling
   matches as well as a quarter of a typical good match on the page; then Vision's reading stays, marked
   as a close call.
   Contractions Vision read without their apostrophe ("didnt") are offered with it. Writing scribbled out
   with solid ink is found from the ink itself and becomes "###", as in readings from Claude.
3. The text is saved to the page like any other reading. Date lines become entries, but names aren't found.

**Fixing words.** In the page text, words the model wasn't sure of are highlighted green, and words it
changed are underlined (**View → Show Reading Confidence** turns this off). Click one to see what Vision
first read, pick another spelling, keep it, or type a correction. In the reading window, any word already
decided can be clicked and fixed while the rest of the page is still being read; the fixes are saved with
the page.

It needs llama.cpp, installed with [Homebrew](https://brew.sh) (`brew install llama.cpp`), and a one-time
2.7 GB model download from Hugging Face. Without llama.cpp, the app says what to install and leaves pages
waiting to be read with Claude. On an M3 Pro, finding the lines takes about 5 seconds and each decision about 170 ms. **Quick** reads a short
invented page in about 45 seconds; **Careful** takes longer. While reading, the model
uses about 3 GB of memory, which is freed 3 minutes after the last page. The model runs in a private
process on 127.0.0.1 that stops when the app quits or locks.

`swift run WriteCheck --local` reads an invented page with the real model and compares it with Vision alone
(add `--thorough` for Careful mode).

## What is protected

- Journal names, page numbers, photos, transcriptions, entry dates, names, hidden words, starred entries, and the API key
  are encrypted with AES-256-GCM before they reach the database.
- The encryption key comes from the user's password through PBKDF2-HMAC-SHA256 with 2,000,000 iterations.
- The app locks after 10 idle minutes, and when the Mac sleeps or the screen locks.
- **Settings → Unlock with Touch ID** (or Apple Watch) opens the journal without the password. A key kept
  in the Mac's Secure Enclave, usable only after Touch ID or a nearby unlocked Apple Watch, wraps a copy of
  the journal's key. That copy works only on this Mac, and turning the setting off deletes it.
- Location and camera details are removed from each photo before it is stored or sent.

## What to know

- **Each photo leaves the Mac.** It goes over HTTPS directly to Anthropic to be read, and the returned
  text is stored encrypted. Anthropic's data handling is covered by its
  [commercial terms and privacy policy](https://www.anthropic.com/legal).
- **A lost password and a lost recovery key mean the journals are gone.** Nobody can recover them.
- **Original photos are not touched.** Delete them from Photos, Downloads, or iCloud if they should
  live only in the vault.
- **The password can't protect an unlocked app.** Anyone using the Mac while it is unlocked can read it.
- **The database shows how many pages exist and their rough sizes**, but not what or whose they are.

## Data and backups

The vault is one file: `~/Library/Application Support/In Her Own Write/journal.vault`. Copying it is a
complete backup, and it stays encrypted in Time Machine or anywhere else.

## Checks

`swift run WriteCheck` tests the encryption, database, photo cleanup, and API handling with synthetic
pages and a stubbed network. It sends nothing to Anthropic. With `ANTHROPIC_API_KEY` set,
`swift run WriteCheck --live` reads one invented handwritten page through the real API.

## For developers

`CLAUDE.md` covers building, the checks, where things are, and the rules for this public repository.
`docs/EXPERIMENTS.md` records what has been tried for reading on the Mac, what was kept and why, and the
lists of future ideas and known issues.
