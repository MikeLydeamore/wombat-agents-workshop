# Presenter deck

```sh
quarto preview slides
quarto render slides
```

Open `slides/_output/index.html` after rendering. The deck embeds its theme,
fonts and title artwork for offline presentation. Press `s` for speaker
view and `o` for the overview. Quarto copy buttons are enabled for commands
and agent prompts.

The slides are self-contained. Participant tasks include their goal,
starting state, commands or agent prompt, working time and finish condition.
There are no links or QR codes to the participant notes. The notes remain
a separate reference and are not synchronised with the live slide sequence.

## Teaching sequence

| Time | Block |
|---|---|
| 0:00–0:05 | Overview |
| 0:05–0:25 | Pipeline, output and motivating change |
| 0:25–1:05 | Git review and hunks |
| 1:05–1:35 | Hooks |
| 1:35–1:45 | Break |
| 1:45–2:25 | Worktrees and bounded agent tasks |
| Timing to be set | Expanded Docker lecture and fresh-run comparison |
| After Docker | Debrief |

The Docker section now includes the postgraduate week 11 lecture. Its
length and delivery time are left for Michael to manage; the earlier
three-hour total is no longer assumed.

Each practical lesson uses a short explanation and worked demonstration,
then a “Your turn” task. Four numbered section dividers and the agenda
provide navigation. The opening uses the existing pedestrian pipeline as
an example of data → analysis → report, without a forecasting lecture.
There is no capstone. After the agenda, a setup slide gives the exact
repository URL, versioned clone command, package restoration and expected
tag. The tools check follows inside that checkout. The first analysis
exercise explicitly starts from this prepared directory.

Air is introduced with a before-and-after R example before the first
formatting command in the Git lesson. The hook lesson later adds `--check`.
The two parallel worktree prompts share one slide, with a tab for each task.
The PDF shows both prompts side by side.
A following slide supplies an alternative route using the two patches in
`../fallbacks/`. Its download link supplies `worktree-fallbacks.zip`;
participants extract `fallbacks/` beside their checkout, outside Git. This
works with the v3 baseline and the prepared v4 source and needs no model
account. The
patch route uses the same eight-minute task period, not extra session time.

## Instructor preparation

Use a separate instructor checkout of the prepared analytical project.
Participants need Git, R, the restored project library, Air 0.12.0, Pandoc
and OpenCode available before the session. The project root contains
`run_pipeline.R`; it is not this website repository's root.

1. Verify a clean baseline with `Rscript scripts/verify.R` and open its
   generated report and metrics. Confirm the seed-review fixture applies.
2. Rehearse reviewing the three-file fixture and retaining just its MAPE
   test. The hook exercise adds a separate perfect-prediction test and demonstrates
   a formatting failure followed by a successful commit.
3. Create the worktrees from the completed `practice-mape-test` branch,
   preserving both practice tests. Tasks add a missing-count rejection
   test and a two-observation MAPE test in different files.
4. Prepare a clean clone for the container demonstration.
   Run host verification and build the
   Docker image there. Building uses current files, not automatically HEAD.
5. Have the built image and actual run results ready before teaching.
   The container runs the analysis and tests; it does not install Air or
   execute the host's full verification command. Compare metrics at their
   stored precision, using the same clean source checkout for both runs.

Participants do not need Docker. Their fallback is a clean-clone rerun
and inspection of the Dockerfile. If package restoration takes too long,
they explain the supplied recipe and record the rerun as incomplete.
Do not claim a successful container run when only a host rerun occurred.

Activity times are participant working time, included in the block budget.
Speaker notes contain demonstration details, expected results and recovery
advice. A worktree separates working files but is not a security sandbox.

## Rendering and validation

```sh
quarto render slides
quarto render site
python3 tools/check_activity_links.py
node tools/render_slides_pdf.cjs
```

The checker validates the self-contained slides separately from the
legacy participant-note checkpoints. It checks slide navigation and
rejects notes links and QR handoffs. The PDF renderer requires the pinned
Playwright dependency in `tools/` and its Chromium browser. It writes
`slides/_output/workshop.pdf`, with one page per slide, and packages the
fallback patches as `slides/_output/worktree-fallbacks.zip`. Publication
includes that ZIP beside the deck. The HTML link works locally and on the
published site; the PDF link uses the public download URL.

Generated HTML, PDF and QA images are ignored by Git. The site publication
workflow still publishes the rendered deck and PDF alongside the notes.

## Visual design

The existing Monash title artwork, blue dividers, Fira typography, sparse
content layouts and four-part section footer are retained. Task instructions
are authored directly in Quarto rather than generated from `activities.json`.
That manifest continues to serve the separate written notes.

The existing style references were Michael's local talks in
`~/projects/slides`, including `workshop-r-pkg/r-pkg-workshop.qmd`,
`talk-procrastination/index.qmd` and the ggplotbattles talks. The title
artwork and font licences remain unchanged.

The report image is an actual baseline output. To deliberately refresh it,
run the analysis and then `node tools/capture_report_output.cjs` from this
repository root. Review it against the current report before committing.

## Expanded Docker lecture

Docker material was imported from `~/teaching/rcp/week11/index.qmd`, leaving
the teaching repository unchanged. Its substantive sequence is retained:
why Docker, running containers, images and Dockerfiles, storage and mounts,
Compose, reproducible workflows, registries, a workshop worked example,
and practical advice. The course cover, opening photo and assessment slide
are omitted; the recap is adapted to this workshop. The analysis examples
use the workshop project throughout: its R 4.6.1
image, `renv.lock`, `run_pipeline.R` and R Markdown report. The penguins
example and its Quarto installer/`targets` Dockerfiles are removed.

The workshop Dockerfile is explained in short sections. The longer Compose
example is divided across consecutive slides. Docker Desktop screenshots are copied into
`assets/docker/`; they are embedded for offline use. The existing workshop
fonts, colours and navigation remain in use. Docker topic dividers stay
inside the fourth numbered lesson.

The existing workshop Dockerfile is introduced in short pieces, then used
for the worked example. The output example mounts only the existing
`reports/` folder at `/work/reports`; the image's R library stays available
under `/work/renv/library`. The metrics comparison and clean-clone exercise
remain at the end.

## Revised Git teaching sequence

Unit-test syntax and the project verification script are introduced before
use. The review fixture adds a separate unrequested `17` → `25` threshold
hunk in the same file as the requested MAPE test. Participants select `n`
for the threshold and `y` for the new test, inspect the staged diff, restore
rejected working edits from the index, verify and commit. Worktree and merge
options are explained before their exercises; discussion prompts use
concrete changes and expected outputs.

The v4 clone instructions require a new prepared participant release after
these changes are committed. The existing published v3 tag is unchanged.
