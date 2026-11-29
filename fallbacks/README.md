# Worktree exercise: prepared changes

Use these patches instead of the two live agent requests if you do not have
agent access. They supply the same proposed tests; you still review, verify,
stage and commit the changes yourself.

Use either the agent or its prepared patch for each task, not both.

## Place the files

Unzip `worktree-fallbacks.zip` into the directory containing your original
participant checkout. Keep this folder outside every Git checkout:

```text
projects/
  melb-pedestrian-forecasts/   original checkout
  check-inputs/              first task worktree
  check-metric/              second task worktree
  fallbacks/                 this folder
```

This works with the published `workshop-start-v3` baseline and the prepared
`workshop-start-v4` source. The patches are
also compatible with the two MAPE tests added in the earlier exercises;
there is no need to merge or remove those tests.

## Input-validation task

From the `check-inputs` worktree:

```sh
git apply ../fallbacks/input-validation.patch
Rscript scripts/verify.R
```

This adds one test to `tests/testthat/test-ingest.R`. It sets a fixture's
first pedestrian count to `NA_integer_` and checks that `validate_hourly()`
raises an error.

## Metric-calculation task

From the `check-metric` worktree:

```sh
git apply ../fallbacks/metric-calculation.patch
Rscript scripts/verify.R
```

This adds one test to `tests/testthat/test-train.R`. The individual errors
are 10% and 20%, so their mean is 15%.

## Continue the workshop

Inspect `git diff`, compare each change with its request, check the actual
verification output, then use the slide's review-and-commit instructions.
The patches do not modify production code, inputs, dependencies or existing
tests. Applying a patch does not stage or commit it.

If `git apply` reports a conflict, stop and inspect the file: the test might
already be present or an agent might have edited it. Do not force the patch
or discard your work. `git apply --check PATH_TO_PATCH` can check whether a
patch applies without changing files.
