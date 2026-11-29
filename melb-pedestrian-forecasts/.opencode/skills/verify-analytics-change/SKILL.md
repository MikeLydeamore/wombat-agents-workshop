---
name: verify-analytics-change
description: Verify an analytics code change against explicit criteria, tests, statistical risks, and reproducibility evidence without editing files
license: CC-BY-4.0
compatibility: opencode
metadata:
  audience: analytics teams
---
# Verify an analytics change

Use this procedure when asked to assess a branch, diff, commit, or proposed
analytics change. Verification is read-only: do not edit files or repair
problems during this procedure.

1. State the task and turn its requirements into observable acceptance
   criteria. If requirements are missing, report that limitation rather
   than inventing stakeholder intent.
2. Inspect `AGENTS.md`, the relevant diff, and the affected tests and data
   pipeline. Record the comparison point used for the diff.
3. Run the narrowest relevant checks, followed by `Rscript scripts/test.R` when the
   environment permits it. Record every command and its result.
4. Check statistical risks relevant to the change, including leakage,
   temporal splits, missing or zero observations, factor levels, changed
   thresholds, randomness, and undocumented changes to published metrics.
5. Separate these conclusions explicitly:
   - computational reproducibility: can the same process run again?
   - statistical validity: do the methods and evidence support the claim?
   - auditability: can another analyst reconstruct what happened?
6. Do not infer success from an agent's summary or from a clean test result
   alone. Inspect the changed code and connect evidence to each criterion.
7. Finish with:
   - acceptance criteria and pass/fail/unknown status;
   - commands run and results;
   - findings ordered by severity with file references;
   - checks not performed and why;
   - one verdict: accept, revise, or unable to verify.
