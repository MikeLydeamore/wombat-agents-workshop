# Wombat Agents Workshop

Three-hour workshop: **specify → change → inspect → check → reproduce**.

## Public materials

- Notes: <https://www.michaellydeamore.com/wombat-agents-workshop/>
- Slides: <https://www.michaellydeamore.com/wombat-agents-workshop/slides/>
- Slide PDF: <https://www.michaellydeamore.com/wombat-agents-workshop/slides/workshop.pdf>
- Prepared exercises: <https://github.com/MikeLydeamore/wombat-agents-workshop-exercises>

`.github/workflows/publish.yml` renders and publishes the notes, slides and
PDF on pushes to `main`. GitHub Pages inherits the
account's existing website domain; this does not replace the main website.
The workflow can also be run manually from GitHub Actions.
The `github-pages` environment permits deployment from `main` (and the
former `reproducibility-redesign`); keep that rule and the workflow branch trigger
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

The deck contains self-contained “Your turn” tasks for Git review, hooks,
worktrees and containers. The written notes remain a separate, longer
reference; their legacy checkpoints are maintained through `activities.json`.
The slides do not link to the notes or use QR handoffs.

After committing source changes, run `python3 tools/test_quality_gates.py`
to smoke-test the formatting hook and review fixture in a disposable
participant repository. This instructor check requires Python, Git, R and
Air, but does not install R packages or alter the development repository.

## Checkpoints and repositories

The original materials are committed as `14babce` and tagged
`pre-reproducibility-redesign`. Inspect a separate checkout without
discarding your current work:

```sh
git worktree add ../wombat-before pre-reproducibility-redesign
```

The publication workflow is on `main`, the website repository's default
branch. It now holds the Codex release; the OpenCode version is the
final `reproducibility-redesign` commit and the `workshop-start-v4`
exercises tag. The original pre-redesign checkpoint is the
`pre-reproducibility-redesign` tag.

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

**Codex cohorts (`codex-cohort` branch).** This branch replaces the
OpenCode configuration with Codex equivalents: `.codex/config.toml`
(read-only sandbox, ask on request, no web search),
`.codex/rules/workshop.rules`, `.codex/agents/stats-reviewer.toml` and the
skill in `.agents/skills/`. Its participant pages and slides expect a
`workshop-start-v5` release built from this branch; `workshop-start-v4`
remains the OpenCode release. Test the rules with
`codex execpolicy check --rules melb-pedestrian-forecasts/.codex/rules/workshop.rules -- git push`.

The current participant release is [`workshop-start-v5`](https://github.com/MikeLydeamore/wombat-agents-workshop-exercises/releases/tag/workshop-start-v5),
the Codex release with Air 0.13.0. Its baseline commit is
`0317d288c21cba12e2e5d1d0df6c114880559e35`. The OpenCode release
[`workshop-start-v4`](https://github.com/MikeLydeamore/wombat-agents-workshop-exercises/releases/tag/workshop-start-v4)
(baseline `ed8ce95d262c924a4f04176d684772e3d4cd7fee`, Air 0.12.0) and the
v3 baseline remain unchanged.

Commit the workshop source changes first, then choose a **new** destination:

```sh
bash tools/prepare_workshop.sh ../wombat-participant workshop-start-v5
git -C ../wombat-participant log --oneline -3
```

The script clones the historical bundle, replaces its tracked files with
the example snapshot from the outer commit, commits the baseline on `main`
and tags it `workshop-start-v5`. Removing the previous tracked snapshot
ensures deleted helpers do not remain in the export. It never rewrites
the nested development repository and does not publish anything.

For a later public release, use the existing participant remote as the
third argument and a new tag as the second. This preserves published
history and allows a normal fast-forward update to `main`:

```sh
bash tools/prepare_workshop.sh ../wombat-release workshop-start-v6 \
  https://github.com/MikeLydeamore/wombat-agents-workshop-exercises.git
```

Choose a new destination and unused version tag each time. The script
refuses to reuse an existing tag.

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

Participants use the versioned `workshop-start-v5` baseline. The earlier
`workshop-start`, `workshop-start-v2`, `workshop-start-v3` and `workshop-start-v4` tags remain available for their
materials. Website deployment does **not** update the exercise repository. Test each new
prepared release before publishing it; never move an existing release tag.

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
later local build, pass `--output` with a new directory name. The
self-contained deck embeds its assets and can also be presented offline.

### Instructor preparation

- Follow `site/setup/index.qmd` in a fresh public clone at `workshop-start-v5`.
- Rehearse the slide sequence: baseline, selective Git review, hook failure
  and correction, then two bounded test changes in separate worktrees.
- Build the container before teaching and record its source commit and
  metrics. Docker remains optional for participants.
- Compare a clean-clone rebuild with the accepted source run. Record
  incomplete checks rather than claiming success.
- Use the longer participant notes for optional extension material.

`tools/build_history.sh` is the legacy destructive history generator.
Do **not** run it in an existing checkout; use the non-destructive
participant preparation script instead.
