# Redesign verification

This records successive checks, newest first. Historical results describe
the source and environment named in their section, not a guarantee about
later versions.

## Participant release v3 — simpler teaching hook

Prepared `workshop-start-v3` at
`beca83cf65327134ba4f69c6a753165b04802203` from workshop source `26b5e61`.
The executable `.githooks/pre-commit` contains only the shell shebang and
`air format --check R tests scripts run_pipeline.R`. Deleted
`scripts/check-staged.sh`; the hook checks working files directly.

- The on-screen lesson shows the entire hook and a fail/format/stage/commit
  exercise. Removed the staged-snapshot prediction task. The clone slide
  and setup instructions select v3 so participants receive the matching hook.
- Disposable-repository checks exercised actual rejected and successful
  commits, verified the unchanged commit identifier after rejection, and
  checked that the corrected staged file commits with a clean final tree.
- Broader raw-data and large-file checks passed through the CI diff checker;
  the native-pipe policy passed through the separate source checker.
- The exact export file-set check confirms the removed wrapper is absent
  and the executable hook is preserved. The prepared baseline passes full
  verification: 17 assertions with no failures, warnings or skips.
- The v3 container builds and passes the same 17 baseline assertions;
  its JSON metrics equal the host's. Local image ID:
  `sha256:ab514804a843b84fd03c9d1b8c433595026c9ed6ca6b14e3d9045269cc4f550d`.
  The `melb-pedestrian` alias now selects this v3 image.
- Both Quarto projects, slide/notes checks, the 44-page PDF and publication
  assembly passed. The new clone slide and simplified hook slides were
  visually checked. Earlier release tags are retained unchanged.

## Participant release v2 — 29 November 2026

Published `workshop-start-v2` in the standalone exercise repository:
<https://github.com/MikeLydeamore/wombat-agents-workshop-exercises/releases/tag/workshop-start-v2>.
The tag resolves to `b7aab5ab998db25bc329d12a3ff5e1e50b687fde`, prepared from
the analytical snapshot in workshop source commit `7f37535`. Public `main`
was advanced normally from its existing head. The original `workshop-start`
tag and both legacy branches were checked and remain unchanged.

- The export is an exact match for the tracked analytical source, including
  the report-window helper and tests. Removed files, including
  `scripts/install-hooks.sh`, are absent. The hook retains mode `100755`.
- A fresh clone from the public HTTPS URL at `workshop-start-v2` restored
  the recorded R library and passed `scripts/verify.R`: 17 assertions,
  no failures, warnings or skips, and a clean final working tree.
- Rehearsed the prepared review response, retaining only its requested
  MAPE test. Verified hook rejection, formatting without restaging still
  failing, and successful commit after restaging.
- Rehearsed the two slide worktree tasks, reviewed and committed their
  tests, merged them and passed full verification. A fresh clone of that
  integrated result passed 21 assertions and regenerated identical metrics.
- Built the supplied Dockerfile from the clean release checkout and ran
  its analysis, report and tests: 17 assertions, no warnings or skips.
  Container metrics exactly matched the host JSON at its recorded precision.
  Local image `wombat-workshop:workshop-start-v2` (also tagged
  `melb-pedestrian` for the slide commands) has image ID
  `sha256:41f7ff97d907bf91c656fce58646eab7404f1d57cc76d5a770919089f64f23a7`.
  This image is prepared locally, not published to a registry.
- Updated setup clone/check commands to use the new immutable version.
  Package preparation accepts a release tag and an optional base repository,
  allowing a fast-forward public release without replacing history.
- Both Quarto projects, the slide/notes checker, the 43-page PDF and local
  publication assembly passed. The slides now have four practical lessons,
  self-contained tasks and a tools check, with no notes links or QR handoffs.

The report's retained rolling-average wording is still a deliberate
analytical-review example. Model-provider authentication is participant
configuration; the tools slide includes a short connectivity check.

## Concrete outputs in the introduction

The opening now shows the actual figure from a fresh baseline report,
a generated daily-count row and all three sensor MAPE values before
discussing workflow weaknesses. The diagram-only introduction was
replaced; the later repository walkthrough explains how these outputs
are produced. The unhelpful tooling reassurance was removed.

The baseline pipeline was rerun successfully. The plot was captured
directly from the rendered HTML using `tools/capture_report_output.cjs`,
not recreated from an illustration. The numerical examples match the
generated CSV/JSON; one-decimal MAPE values are explicitly labelled as
rounded. Matching introductory notes distinguish observed counts, model
evaluation and the report's fitted smoother.

Inspection of the introductory plot also identified a 231-day absence
of sensor-1 rows (2025-11-11 through 2026-06-29). Other sensors have
observations on those dates. The report's latest 84 available sensor
days span 315 calendar days, despite its “last 12 weeks” label, and its
smoother bridges the missing period. The slide and notes explicitly
label this limitation; no outage cause is asserted and no raw data or
pipeline calculation was altered.

Both Quarto builds, all six activity handoffs and assembled internal
links passed. All 64 slides, including the image and gap label, fit the
three established viewport sizes. The output slides were inspected
visually and the 64-page PDF was regenerated.

## Guided repository walkthrough

The baseline section now maps the existing entry point to its source
files, traces a real sensor-day through aggregation and feature creation,
explains model inputs and the holdout split, opens all three outputs,
and locates `mape()` beside the existing accuracy guard before introducing
the requested unit test. Participant notes provide matching read-only R
commands and expected results.

- Executed the example against the frozen snapshot: sensor 1 on
  2024-08-23 has 24 distinct hourly observations summing to 22,449.
  The generated daily CSV agrees. Feature construction produces Friday,
  August and `train` for the same row.
- Both Quarto projects rendered; six activity handoffs and assembled
  internal links passed. All 63 slides fit 1280×720, 1440×900 and
  1024×768. Representative walkthrough slides were inspected visually;
  the 63-page PDF was regenerated.
- No analytical source or published exercise tag changed. The baseline
  segment retains its 20-minute allocation, with an explicit 8/6/6-minute
  guide for orientation, explanation/checks and participant criteria.
  This is not a classroom timing validation.

## Extension naming correction

The current deck uses the existing daily-report scenario and contains
no weekday-specific exercise or extension references, including its
speaker notes and worktree names. Participant notes call the worked
scenario an extension; its task branches/checkouts are consistently
`task-a` and `task-b`. No weekday-specific names remain in participant
chapter sources. Historical verification entries below retain the
wording applicable to their original revisions.

Both projects rendered, all six handoffs and assembled links passed,
and all 59 slides fit the three checked viewports. The PDF was rebuilt.

## Public-site publishing setup

The configured public root is
`https://www.michaellydeamore.com/wombat-agents-workshop/`.
GitHub Pages inherits the account website's custom domain; the main
website and DNS settings were not changed. Public GitHub repositories
were created for the workshop source and a separate prepared exercise
project.

The Pages workflow builds the notes and deck, generates the slide PDF
with pinned Playwright/Chromium, checks activity handoffs, and assembles
only rendered public files. Assembly converts development notes links
to same-site links and checks internal files, assets and anchors.
Exercise QR codes were regenerated for the public HTTPS address.

Local publication checks passed: both Quarto builds, all six activity
handoffs, a 59-page PDF, and all assembled internal links.

### Live publication: 29 November 2026

- Website source:
  <https://github.com/MikeLydeamore/wombat-agents-workshop>.
  Default/deployment branch: `reproducibility-redesign`. The original
  `main` and `pre-reproducibility-redesign` tag were also pushed unchanged.
- Exercises:
  <https://github.com/MikeLydeamore/wombat-agents-workshop-exercises>.
  The annotated `workshop-start` tag resolves to
  `3130bd0e6e2fdeb841832814171ca0f6b0db54de`; historical exercise branches
  and the `renv-pinned` tag were preserved. This is a separately prepared
  repository, not the nested development `.git`.
- The Pages build/deployment passed in Actions run `46216683285`,
  attempt 2. The initial attempt built successfully but GitHub's newly
  created environment allowed only `main`. Its single deployment rule
  was changed to `reproducibility-redesign` and deployment rerun.
- Workshop checks passed in run `46216683290`; exercise-repository
  analytics passed in run `46216762081`.
- Public HTTPS checks retrieved the notes root, all six activity pages
  with their required anchors, slides, the 59-page PDF and the exact
  setup-script download. The published deck has same-site notes links
  and no unconfigured-delivery warning.
- Chromium loaded the live notes and deck without runtime/resource
  errors, confirmed 59 slides and six same-site handoffs, opened the
  first exercise, and checked its phone-width layout.
- A fresh clone from the public exercise URL at `workshop-start`
  restored its recorded library and passed nine assertions through
  `Rscript scripts/verify.R`.
- Existing Cloudflare hosting rejected Python's default urllib requests;
  ordinary curl downloads and Chromium browsing succeeded. No
  Cloudflare, DNS or account-wide website settings were changed.

## R-first analysis entry points

`run_pipeline.R` is now the participant-facing analysis entry point:
`source("run_pipeline.R")` in R or `Rscript run_pipeline.R` from the
project root. It rebuilds daily counts, fits/evaluates the existing
daily model and renders the report. `scripts/verify.R` separately adds
pinned formatting, source checks and tests; `scripts/test.R` rebuilds
the daily input and runs the tests. Make remains optional aliases.

Slides, shared checkpoints, notes, project instructions, setup checks,
agent allowlists and both CI workflows use the R-first route. The
capstone's notebook render belongs in `run_pipeline.R`, so every
analysis/verification route includes it. The root entry point is
included in staged formatting and source checks.

- Direct `Rscript` analysis/verification and R `source()` execution
  passed. A source run with stale global pipeline helpers also passed.
- Verification and the standalone test runner passed nine assertions.
  Daily input remained 5,601 rows; JSON metrics retained Bourke Mall North
  MAPE 15.6283, 4,974 training rows and 627 holdout rows.
- A disposable participant-shaped working snapshot was restored and
  cloned again. Fresh-clone verification rebuilt ignored outputs and
  reproduced the complete metrics JSON. A failing Make shim confirmed
  that analysis and verification do not invoke Make. Package restoration
  was checked separately: renv may probe platform build tools.
- The staged hook accepted the clean root entry point, rejected an
  unformatted staged version, still rejected it after repairing only the
  working copy, and passed after restaging.
- All three entry points failed with a project-root diagnostic when
  deliberately run from the wrong directory.
- Both Quarto projects rendered, internal notes links/fragments and all
  six activity handoffs passed. All 59 slides fit the three established
  viewport sizes; ten notes pages fit desktop and phone widths. The new
  analysis slide was inspected visually and the 59-page PDF regenerated.
- The default test environment lacked Air/Pandoc on PATH. Testing used a
  checksum-verified Air 0.12.0 binary in the approved temporary directory
  and Quarto's existing Pandoc; no system installation was changed.
- The Dockerfile now invokes the same R analysis entry point and test
  suite directly. The container was **not rerun** for this revision:
  the Docker daemon was unavailable. Earlier container results below
  describe earlier source versions, not verification of this change.

## Participant-notes clarity review

Reviewed all ten notes chapters against the revised slide narrative,
checking motivation, named tasks, prerequisites, commands, expected
results, repository state and live-versus-reference boundaries.

Changes include an exercise journey table, explicit entry/exit states,
an explanation of the unit-test syntax, known-fixture cleanup steps,
labelled read-only and implementation prompts, and a clear capstone
sequence from local task commit to branch review to integration.
The clean-rerun demo now states which branch/version is being compared.
Setup distinguishes downloading, inspecting and executing a saved script
and explains the consistent Windows/WSL environment requirement.

The optional bare-store example now attaches its checkouts to the store
it describes. Recovery uses a named rescue branch. Fixup uses a controlled
two-commit example. Rerere uses a deterministic text conflict rather than
historical analytical changes that obscure the Git mechanism.

- The three MAPE examples were executed against the existing function:
  positive-only percentage, zero exclusion and perfect predictions passed.
- Disposable Git repositories checked bare-store attachment, reflog
  recovery, fixup/autosquash and the exact rerere command blocks, including
  replay of the saved resolution and a clean final status.
- OpenCode permission and reviewer explanations were checked against
  the current official permissions and agents documentation.
- All ten notes pages rendered; internal links/fragments and the six
  shared slide/notes activity handoffs passed their checks.
- Desktop (1440×900) and phone-width (390×844) checks found wide reference
  tables escaping four pages. A mobile-only table scrolling rule fixed
  page-level overflow; all ten pages passed the repeated check.
- No analytical source, exercise fixtures, dependencies or live timing
  requirements were changed. These are documentation checks, not a
  classroom comprehension or timing validation.

## Staging walkthrough

The former command-only “Stage a decision” slide is now three slides:
decide what belongs, select the formatted test, then inspect/check/commit.
Matching notes explain the motivation, actions and expected Git status.
Both Quarto projects and all six activity handoff checks passed.
Chromium checked all 58 slides at 1280×720, 1440×900 and 1024×768
without detected content overflow; the PDF was regenerated.

## Explicit practice-test request

The slides, preface, baseline lesson, Git review and shared exercise
checkpoints now name `mape()` and `tests/testthat/test-train.R`. The worked
example explains 100 versus 90 before adding the zero-actual observation.
Exercise 1 specifies the test without editing code; Exercise 2 reviews
the supplied test; Exercise 3 retains it and adds a separate
perfect-prediction test for the hook demonstration.

Both Quarto projects rendered and all six activity handoffs passed.
Chromium checked all 56 slides (55 speaker-note blocks) at 1280×720,
1440×900 and 1024×768 without detected content overflow. The 56-page PDF
was regenerated; no browser runtime errors were recorded.

## Context-first opening

The opening now establishes the Thursday-night client question, what the
hourly observations measure, and the gap in the existing daily pipeline
before discussing fragile workflows and the effects of agents. The
MAPE-test exercise is explicitly a small rehearsal for reviewing changes;
the capstone returns to the original client question. The preface,
baseline lesson and capstone introduction carry the same narrative.

- Both Quarto projects rendered, and all six activity handoffs passed.
- All ten notes pages passed the local HTML link/fragment check.
- Chromium checked 55 slides at 1280×720, 1440×900 and 1024×768: 54
  speaker-note blocks, eight dividers, six handoffs, no conceptual card
  grids and no detected content overflow.
- Representative opening and exercise-transition slides were inspected
  visually. Offline rendering made no HTTP requests and raised no browser
  runtime errors; the 55-page PDF was regenerated.
- The original three-hour schedule and 15-minute opening were retained.
  The opening has an explicit presenter timing guide, not a classroom
  timing validation.

Browser checks used the existing Node 22 installation because the default
Homebrew Node executable failed to load its simdjson library. No system
installation or library links were changed.

## Plain layouts and cached comparisons

The conceptual card grids were replaced with plain lists, short prose,
tables and a simple Git flow. The exercise/QR handoff layout remains.
Two new Git slides explain `git diff` versus `git diff --cached`, its
`--staged` synonym, and a stage-then-edit example. The participant notes
contain the same worked example and expected differences.

- Both projects rendered; all six activity handoffs passed their checks.
- Chromium checked the 52-slide deck at 1280×720, 1440×900 and 1024×768:
  no detected overflow, no conceptual card grids, eight dividers, six
  activity handoffs and 51 speaker-note blocks.
- Offline slide rendering produced no HTTP requests or runtime errors.
  Representative simplified and cached-comparison slides were inspected.
- A disposable Git repository verified the example: the cached diff
  showed `Draft` to `Reviewed`, the ordinary diff showed `Reviewed` to
  `Final`, and committing recorded `Reviewed`. `--staged` matched
  `--cached`. The workshop example repository was not changed by this test.
- The 52-page PDF was regenerated.

## Slide-to-notes handoffs

Exercises 1–5 and instructor-led Demo 1 now share titles, start/finish
instructions and expected outcomes from `activities.json`, rendered by a
common Lua filter. Stable anchors and explicit completion checkpoints were
added to the notes, including the two-part Exercise 4 handoff.

- Both Quarto projects rendered successfully.
- `python3 tools/check_activity_links.py` passed for all six activities:
  matching titles/checkpoints, start and finish anchors, online/local link
  targets, continuation anchors and QR destination metadata.
- All ten notes pages passed a local HTML link/fragment check.
- All six local notes links were clicked from the offline rendered deck
  and opened the expected page and activity fragment.
- All six QR codes were decoded independently from projected-size browser
  screenshots using ZXing, matching the complete intended URL and anchor.
  Segno 1.6.6 generated the committed SVG artwork; generation/decoding tools
  were installed in an isolated temporary environment.
- The 50-slide deck retained its 49 speaker-note blocks. Layout checks at
  1280×720, 1440×900 and 1024×768 found no overflow after the handoff cards
  and delivery-URL warnings were added. The 50-page PDF was regenerated.
- URL reconfiguration and QR regeneration were tested in an isolated copy
  with an example intranet path; invalid URL roots were rejected without
  changing the real configuration.
- CI now checks the local activity handoffs after rendering. Hosted CI
  has not been executed.

**Delivery limitation:** the default intended public workshop URL returned
404. No notes have been published and no real internal URL was supplied.
The slides visibly warn that their online address is not configured for
this delivery. Configure the actual URL, regenerate the QR assets, publish
the matching notes and test phone/network access before using the codes
live. Local notes links work from the rendered file layout or a server at
the repository root; they are not phone links.

## Presenter deck

The standalone deck in `slides/` was compared with the local talk sources
and the public ANZIAM 2024 presentation. The existing talk collection was
found at `~/projects/slides`, rather than the requested `~/projects/talks`;
those sources were not modified.

- `quarto render slides` and `quarto render site`: both completed.
- Chromium/Reveal validation after the structure pass: 50 slides, with
  speaker notes on all 49 non-title slides. Eight numbered chapter dividers
  create eight intentional Reveal stacks; layout panels create no
  unintended nested sections.
- All eight agenda links were clicked and checked against their target
  chapters. The current-section footer was checked throughout the deck;
  it is hidden on the title, agenda, dividers, break and closing slides.
- Layout checked at 1280×720, 1440×900 and 1024×768 with fragments shown:
  no detected slide-content overflow.
- Representative title, concept, code/exercise and capstone slides were
  inspected visually.
- Offline rendering: embedded Fira Sans faces loaded; no HTTP resource
  requests or browser runtime errors were observed.
- A 50-page PDF was generated from Reveal's print layout in
  `slides/_output/workshop.pdf`. Generated outputs are ignored by Git.
- Slide rendering was added to the existing CI workflow; hosted CI has
  not been run or published.

These checks assess rendering and layout, not a rehearsal with the
customised internal audience. Event-specific details and timing still
need presenter review.

## Participant-facing lesson expansion

The preface, setup and seven core lessons were expanded without changing
the three-hour schedule or executable example. The additions explain
mechanisms before commands, interpret expected results, distinguish live
activities from background, and provide troubleshooting and transfer
questions.

Checks after this expansion:

- `quarto render site`: all ten chapters rendered.
- Local HTML links and fragment targets: checked across all ten pages.
- Example syntax in the nine revised pages: 41 shell blocks checked with
  `bash -n`, three R blocks parsed without execution, and one JSON block
  parsed successfully.
- `git diff --check`: passed.

These are rendering, link and syntax checks, not a new execution of every
example or a classroom timing trial. The computational verification below
still applies to the unchanged executable example.

## Completed checks

- `quarto render site`: all ten chapters rendered successfully.
- Local HTML links and fragment targets: checked across all ten pages.
- `python3 tools/test_quality_gates.py`: passed in a disposable participant
  repository, including:
  - clean staged snapshot;
  - formatting rejection;
  - formatted working copy still rejected when the index is unformatted;
  - successful restaging;
  - frozen-input and oversized-file rejection;
  - native-pipe policy;
  - review fixture scope and refusal to overwrite a dirty tree.
- `tools/prepare_workshop.sh`: produced a standalone repository with
  `main`, `workshop-start`, `renv-pinned` and historical exercise branches;
  the existing nested Git history was not changed.
- Fresh participant repository:
  `renv::restore(prompt = FALSE)` and `renv::status()` completed with the
  library synchronized and no consistency issues.
- Fresh participant `make verify`: formatting, parsing/pipes, data/model
  rebuilding, nine test assertions and report rendering passed.
- The existing EDA notebook also rendered non-interactively with its
  explicit package imports.
- Full review-fixture rehearsal: planted model change failed the existing
  accuracy guard (19.0% versus the 17% threshold); retaining only the
  intended MAPE unit test and formatting it yielded ten passing assertions.
- Shell syntax checks and `git diff --check`: passed.

Host metrics (the JSON's recorded precision):

| Quantity | Value |
|---|---:|
| Bourke Mall North MAPE (%) | 15.6283 |
| Southbank MAPE (%) | 39.9879 |
| Lygon MAPE (%) | 37.1865 |
| Training rows | 4974 |
| Holdout rows | 627 |

## Container check

The first container run exposed an undeclared `library(tidyverse)` in the
report. It was replaced with imports of the specific already-locked
packages, as was the same import in the existing EDA notebook. No package
versions or frozen inputs were changed.

The corrected clean-checkout container built successfully, restoring 71
locked packages from source. `make model test report` passed inside it:
nine assertions, no test warnings or skips, and a rendered report. All
five metrics above matched the host JSON at its recorded precision.

Tested image manifest:
`sha256:3e69c496bfe4e70ce6828528e959ba03869ecf5e5ad16746092860c1eef7e985`.
The build used cached base/system layers; it was not a fully uncached or
offline build. Report HTML was not compared byte-for-byte.

## Limits

- Hosted GitHub Actions has not been run: nothing has been published.
  Required-status and approval rules must be configured on the chosen host.
- The interactive OpenCode exercise and 45-minute capstone have not been
  rehearsed with a class. Model latency and participant experience need
  instructor judgement.
- Windows/Linux host setup has not been exercised here.
- The report's existing “7-day rolling average” wording does not match
  `geom_smooth()`. This is explicitly identified in the baseline chapter
  as an opening analytical-review example, not silently accepted as valid.
- Passing checks do not validate forecast specifications, accuracy
  thresholds, dropout assumptions or business conclusions.
