# A deterministic teaching fixture; never run on uncommitted work.
status <- system2("git", c("status", "--porcelain"), stdout = TRUE)
if (length(status)) {
  stop("Start with a clean working tree, including untracked files.")
}
train_path <- "R/train.R"
train <- readLines(train_path)
anchor <- "lm(pedestriancount ~ dow + month + location_id"
if (!any(grepl(anchor, train, fixed = TRUE))) {
  stop("Expected the passing day-of-week baseline. Fixture not applied.")
}
writeLines(
  sub(
    anchor,
    "lm(pedestriancount ~ is_weekend + month + location_id",
    train,
    fixed = TRUE
  ),
  train_path
)
cat(
  '\n# A speculative enhancement unrelated to the requested test.\n',
  'Consider replacing the baseline with a neural network.\n',
  file = "README.md",
  append = TRUE
)
cat(
  '\ntest_that("MAPE excludes zero actuals and reports percentages",{\n',
  'expect_equal(mape(c(0,100),c(999,90)),10)\n',
  '})\n',
  file = "tests/testthat/test-train.R",
  append = TRUE
)
message("Prepared a flawed proposed change. Inspect all three modified files.")
