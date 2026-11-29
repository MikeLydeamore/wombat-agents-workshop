# Wombat Agents Workshop

Three-hour workshop: **specify → change → inspect → check → reproduce**.

## Public materials

- Notes: <https://www.michaellydeamore.com/wombat-agents-workshop/>
- Slides: <https://www.michaellydeamore.com/wombat-agents-workshop/slides/>
- Slide PDF: <https://www.michaellydeamore.com/wombat-agents-workshop/slides/workshop.pdf>
- Prepared exercises: <https://github.com/MikeLydeamore/wombat-agents-workshop-exercises>

`.github/workflows/publish.yml` renders and publishes the notes, slides and
PDF on pushes to `reproducibility-redesign`. GitHub Pages inherits the
account's existing website domain; this does not replace the main website.
The workflow can also be run manually from GitHub Actions.
The `github-pages` environment permits deployment only from
`reproducibility-redesign`; keep that rule and the workflow branch trigger
aligned if the publishing branch changes.

## Preview

```sh
quarto preview site
```

Render with `quarto render site`. Generated output and local R libraries
are ignored.

### Presentation slides

Run `quarto preview slides` for the presenter deck, or `quarto render slides`
and open `slides/_output/index.html`. The standalone Reveal.js deck follows
the same workshop sequence, with exercise holding slides and speaker notes.
See `slides/README.md` for style references and presentation controls.

Exercise numbers, titles and start/finish checkpoints are shared with the
notes through `activities.json`. Build both projects to use local exercise
links. QR codes and online links need the real delivery URL configured and
the matching notes published; see the delivery checklist in `slides/README.md`.

After committing source changes, run `python3 tools/test_quality_gates.py`
to smoke-test the staged-snapshot hook and review fixture in a disposable
participant repository. This instructor check requires Python, Git, R and
Air, but does not install R packages or alter the development repository.

## Checkpoints and repositories

The original materials are committed as `14babce` and tagged
`pre-reproducibility-redesign`. Inspect a separate checkout without
discarding your current work:

```sh
git worktree add ../wombat-before pre-reproducibility-redesign
```

The redesign and publication workflow are on `reproducibility-redesign`,
the website repository's default branch; `main` remains the original
checkpoint. Do not deploy the original `main` by mistake.

The outer repository tracks the example project's source files as ordinary
files, **not** a submodule. The pre-existing
`melb-pedestrian-forecasts/.git` is left intact; it has its own local
changes, and outer commits do not commit that inner history. Run workshop
maintenance Git commands from this directory. Participant exercises use
the standalone repository prepared below, not the nested development copy.

`tools/legacy-history.bundle` preserves the example's original branches and
tags for clones of this outer repository. It contains committed historical
exercise material; the outer checkpoint separately captures the original
uncommitted source/configuration changes.

## Prepare the participant repository

Commit the workshop source changes first, then choose a **new** destination:

```sh
bash tools/prepare_workshop.sh ../wombat-participant
git -C ../wombat-participant log --oneline -3
```

The script clones the historical bundle, overlays the example files from
the outer commit, commits the passing baseline on `main`, and tags it
`workshop-start`. It never rewrites the existing nested repository. It
does not publish anything.

Restore and verify before distributing it:

```sh
cd ../wombat-participant
Rscript -e 'renv::restore(prompt = FALSE)'
Rscript scripts/verify.R
```

The participant-facing analysis command is `source("run_pipeline.R")`
from R at the project root, or `Rscript run_pipeline.R` from a terminal.
It rebuilds the daily counts, evaluates the existing model and renders the
weekly report. Verification is separate: `scripts/verify.R` also checks
formatting/source conventions and tests. Make is optional; no live
exercise requires a Make command.

Publish that prepared repository to a chosen workshop remote and provide
its URL to participants. Review `.github/workflows/verify.yml`, configure
required checks and reviewer approval on the host, and test the setup on
the teaching machines. Action versions use release-major tags; pin them
to reviewed full commit SHAs for a hardened deployment.

The public exercise repository above contains the initial prepared
`workshop-start` baseline. Website deployment does **not** update it.
For later exercise changes, review and test a new prepared version before
publishing it; do not silently move a tag already used by participants.

## Reproduce the website build

Quarto 1.10.18, Node 22 and Python 3 are used for publication. From the
repository root:

```sh
npm ci --prefix tools
cd tools
npx playwright install chromium
cd ..
quarto render site
quarto render slides
python3 tools/check_activity_links.py
node tools/render_slides_pdf.cjs
python3 tools/assemble_site.py
```

The final command creates `_publish/` from rendered files only and checks
its internal links. It refuses to overwrite an existing directory; for a
later local build, pass `--output` with a new directory name. Assembly
replaces the deck's development-only notes paths with same-site links.
The original rendered layout retains working offline links.

### Instructor preparation

- Follow `site/setup/index.qmd` in a fresh participant clone.
- Open with the Thursday-night client question, what the observations
  measure, and the gap between an hourly request and the daily pipeline.
- Then use the retained rolling-average wording defect to illustrate a
  report that renders successfully but makes an unsupported claim.
- Rehearse both planted review problems and hook failure/recovery.
- Build/test the container beforehand; keep recorded metrics as fallback.
- Prepare a disposable hidden-helper demonstration.
- Allow model/render time within the 45-minute capstone; trim scope, not checks.
- Keep bisection, advanced history editing, local-model comparison and skill
  authoring as optional extensions.

`tools/build_history.sh` is the legacy destructive history generator.
Do **not** run it in an existing checkout; use the non-destructive
participant preparation script instead.
