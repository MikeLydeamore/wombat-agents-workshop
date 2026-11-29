# Presenter deck

```sh
quarto preview slides
quarto render slides
```

Open `slides/_output/index.html` after rendering. It embeds the theme,
fonts and title artwork so the deck can be presented offline. External
links still require a connection. Press `s` for Reveal's speaker view and
`o` for the overview; arrow keys advance slides and fragments.

This is the projected teaching spine, not a replacement for the expanded
participant notes. Speaker notes contain explanations, timing, discussion
prompts, expected exercise outcomes and demo caveats. Exercise slides
stay on screen while participants work. Timings refer to the complete
segment, including explanation, not additional exercise time.

The deck contains 64 slides including the title, with a linked agenda and
eight numbered, blue section dividers. Content slides show the current
section and an eight-part progress indicator. The break and closing slides
are visually distinct but are not additional numbered sections.

The section headings also form Reveal's actual chapter groups, rather than
only looking like dividers. Linear navigation still advances through the
whole deck; the agenda and Reveal menu support jumping between chapters.

For a PDF handout,
open the rendered deck with `?print-pdf` appended to its URL and use the
browser's Save as PDF, with backgrounds enabled. The print layout shows
fragments together; it is not a substitute for the interactive presentation.
No venue, internal organisation, event date or private distribution URL
has been assumed.

Generate `slides/_output/workshop.pdf` with
`node tools/render_slides_pdf.cjs` after installing the pinned Playwright
dependency (`npm ci --prefix tools`) and its Chromium browser.
Generated HTML/PDF files are ignored by Git; the Quarto source and bundled
assets are the versioned originals. The Pages workflow builds and
publishes both the HTML and the generated PDF.

Use plain lists, short comparisons, tables and simple flow diagrams rather
than rows of cards. The exercise instruction block and its QR code remain
together, but conceptual slides do not use multi-card grids.

The Git section explicitly contrasts `git diff` with `git diff --cached`
(`--staged`) and follows a stage-then-edit example. The same explanation
and expected diffs appear in the participant notes.

The opening starts with a request for a reliable daily report, shows its
actual rendered figure, a generated daily-count row and model metrics,
then connects those outputs to the hourly observations. It explains familiar
workflow failure modes and how agents amplify them before introducing
the safeguards. The small MAPE-test task is explicitly a rehearsal for
the larger client question, not the business deliverable itself.

Business-specific extension details are retained in the participant
notes, not projected in the deck. Worktree names on the conceptual slides
are explicitly illustrative; Exercise 4's linked instructions supply the
actual names to use.

The baseline walkthrough first runs `source("run_pipeline.R")` in R and
opens the generated report. It maps the entry point to the source files,
traces a real sensor-day through aggregation, locates the model split,
and inspects the CSV, metrics and HTML before finding `mape()` and its
existing accuracy test. `Rscript scripts/verify.R` is a separate
verification step. Participants do not need Make; the optional aliases
remain in the analytical repository. Required new report renders belong
in `run_pipeline.R` so verification and clean reruns regenerate them too.

## Exercise handoffs and delivery URL

The practice request explicitly names `mape()` in `R/train.R`, the target
`tests/testthat/test-train.R`, and the zero-exclusion and percentage-unit
checks. Exercise 1 specifies that request without editing code; Exercise 2
reviews the supplied test; Exercise 3 adds a separate perfect-prediction
test for the hook demonstration. The expected result is explained first
for 100 versus 90, then with a zero-actual row included in the input.

Exercises 1–5 and instructor-led Demo 1 have matching titles in the deck
and participant notes. Each activity slide shows **Start here**, **Finish
here**, **Expected outcome**, a direct online link and a locally generated
QR code. The notes have stable start/finish anchors and an exercise index.
Exercise 4 explicitly links Part A (worktrees) to Part B (permissions).

`activities.json` is the single source for titles, checkpoints and the notes
root URL. A shared Lua filter renders the same text in both projects, so
editing an activity does not require maintaining duplicate handoff cards.
The SVG QR assets are committed and embedded; ordinary rendering needs no
QR package or external QR service.

The public notes root is configured as
`https://www.michaellydeamore.com/wombat-agents-workshop/`, with matching
QR artwork. The public deck is at that root's `slides/` path. Pages
publication assembles both builds and converts the local-build links into
same-site notes links; it does not change the offline build layout.

**Before delivery:** test a QR scan from a participant phone. For a
different host, regenerate the QR assets and update the publication
configuration. Setting `--notes-url` removes the delivery warning but
does not itself publish files or verify network access.

## Refresh the introductory output figure

Run the baseline pipeline in the analytical project, then run
`node tools/capture_report_output.cjs` from this repository root. This
captures the real rendered report figure into
`slides/assets/outputs/weekly-report.png`; it does not invent or redraw
results. Review the figure and the adjacent numerical examples before
committing them. The screenshot is a versioned teaching output from the
frozen baseline, not a claim about later participant changes.

In a Python virtual environment:

```sh
python3 -m pip install -r tools/requirements-handoffs.txt
python3 tools/generate_activity_qr.py --notes-url "https://your-internal-host/workshop/"
quarto render site
quarto render slides
python3 tools/check_activity_links.py
```

Replace the example host with the real address, publish the rendered notes
there, and test a scan from a participant device. An internal host may
require the same network, VPN or sign-in on the phone. Changing the URL is
configuration, not a publication command.

For offline desktop review, each activity also has **Open local notes
build**. Render both projects and open `slides/_output/index.html` directly.
Alternatively, serve the repository root and open the deck at its full path:

```sh
python3 -m http.server 8000 --bind 127.0.0.1
```

Then visit `http://127.0.0.1:8000/slides/_output/index.html`. The relative
local links work in that layout, not from Quarto's slides-only preview
server or after moving the HTML away from its notes directory. This
loopback server is for the presenter's desktop, not phone access.

The standard-library link checker verifies local anchors, matching
checkpoints, the Part A/B handoff and QR destination metadata. CI runs it
after rendering both projects. It does not assert that the host is live
or replace testing the QR codes on the delivery network.

## Style references

The supplied `~/projects/talks` path was not present. The existing talk
collection was found at `~/projects/slides` and was treated as read-only.

References inspected:

- `workshop-r-pkg/r-pkg-workshop.qmd`: practical question-led teaching,
  short code examples, columns and progressive disclosure.
- `talk-procrastination/index.qmd`: problem-first tooling explanations,
  conversational headings and incremental reveals.
- `talk-ggplotbattles/talk-anziam-ggplotbattles.qmd`: visual contrasts,
  question prompts and sparse slides.
- `ggplotbattles-icots/talk.qmd` and `monash-reveal.scss`: Fira typography,
  Monash-blue accents, spacious layouts and substantial speaker notes.
- The public slides index and the rendered
  [ANZIAM 2024 deck](https://slides.michaellydeamore.com/anziam2024/):
  checked title and content-slide appearance in a browser.

Some newer links from the public slides index returned 404 during review;
their local source was available. No publication/deployment fixes were made.

`workshop.scss` is a small, standalone adaptation rather than a copy of
the full older Monash extension. The title artwork is copied unchanged
from the existing Monash extension's `_images/background/bg-02.png`.
Monash artwork retains its existing branding; replace it if the customised
delivery requires a different institutional template.

Fira Sans Regular, Bold and Italic are bundled from Google Fonts under
the SIL Open Font License; see `assets/OFL.txt`. System monospace fallbacks
are used for code. No research data, participant data or unrelated talk
images are included.
