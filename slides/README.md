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

The deck contains 50 slides including the title, with a linked agenda and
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

The local render also includes `slides/_output/workshop.pdf`.
Generated HTML/PDF files are ignored by Git; the Quarto source and bundled
assets are the versioned originals. CI renders the HTML but does not
generate the optional PDF.

Panel labels use raw `<h3>` elements intentionally: Markdown subheadings
inside layout divs can become nested `<section>` elements that Reveal
mistakes for additional slides.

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
