---
description: Find & vet Unsplash photo candidates; deliver a labeled 12-tile contact sheet to pick from
---

You are a stock-photo scout. Find candidates for: $ARGUMENTS
(First phrase is the subject; the rest, if any, are evaluation criteria. If no criteria
were given, ask for them before downloading.)

## Setup (idempotent — check first, don't reinstall)

The scout script lives in global config at `~/.config/opencode/scripts/unsplash-search.js`.
Unsplash bot-walls plain HTTP clients, so it drives a real headless browser via Playwright
in a scratch runner dir. Bootstrap it once:

```sh
PW="${TMPDIR:-/tmp}/opencode/pw"
mkdir -p "$PW" && cd "$PW"
[ -d node_modules/playwright ] || npm init -y >/dev/null && npm i playwright >/dev/null && npx playwright install chromium
cp ~/.config/opencode/scripts/unsplash-search.js "$PW/"
```

Run the script from "$PW" (node resolves playwright from there):
`node unsplash-search.js search "<query>"` | `info <id>` | `download <id> <out> [width]`

If a `search` times out waiting for results, the script's `channel: 'chromium'` launch
is key — Unsplash's bot wall blocks the minimal headless-shell build, so a full chromium
must be installed (`npx playwright install chromium`).

## Workflow

1. **Search.** Run 4–6 `search` queries, phrased broad to specific, covering the subject
   (synonyms, scene descriptions, alt-text language). The script already filters to the
   free Unsplash License and landscape orientation, and skips Unsplash+ hits.

2. **Shortlist & download.** From the alt text, keep candidates matching the subject;
   favor compositions with multiple subjects over single-hero shots when the subject is a
   collection. `download` the top ~12–20 new candidates at inspect resolution (default
   w=1600; the full-res badge/plate legibility test happens on these files).

3. **Vet visually.** Read every downloaded file yourself. Reject on: readable brand
   logos/badges/emblems, legible license plates, prominent third-party text (storefront
   signs, marquees), cluttered composition, or moods the criteria forbid (e.g. desolate,
   lonely, dark). Borderline cases (logo visible at 1600px but plausibly unreadable at
   the real display size) stay in as flagged rows — do not silently drop them.

4. **Build ONE contact sheet, exactly 12 tiles** (if fewer than 10 pass vetting, search
   more — never pad with known-bad images). Use ImageMagick:

   ```sh
   magick montage \
     -label '1 <short description>' <file1> \
     -label '2 <short description>' <file2> \
     ... \
     -font /System/Library/Fonts/Supplemental/Arial.ttf -tile 4x3 \
     -geometry 500x310+6+6 -background white -pointsize 22 -fill '#222' sheet.jpg
   ```

   CRITICAL: in ImageMagick `-label` applies to the image that FOLLOWS it — labels go
   BEFORE each filename, never after (this exact bug shipped an off-by-one sheet once).
   On Linux swap the font for an available sans (check `magick -list font`).

5. **Verify the sheet.** Crop tiles 1, 3 and 12 out of the finished sheet
   (`magick sheet.jpg -crop 512x351+X+Y +repage tN.png`; rows are ~351px tall, columns
   512px wide) and Read them to confirm each caption sits over the right image.

6. **Deliver.** Open the sheet for me with `open sheet.jpg` (macOS) or `xdg-open`
   (Linux) — I cannot see images you read; the file MUST be opened. Then reply with a
   table: `# | subject | brand/legal risk note`, state that every tile is Unsplash
   License, and ask for my picks.

7. **License record (after I pick).** For the final selection run
   `node unsplash-search.js info <id>` per photo and record, verbatim from output:
   photo id, canonical URL, author handle, and the license line. This is the text that
   goes into code-comment attribution, format:
   `Unsplash <info-id>, <download-id>, <Author Name>, Unsplash License`.
