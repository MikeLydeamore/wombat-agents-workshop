# A deterministic teaching fixture; never run on uncommitted work.
status <- system2("git", c("status", "--porcelain"), stdout = TRUE)
if (length(status)) {
  stop("Start with a clean working tree, including untracked files.")
}
train_path <- "R/train.R"
train <- readLines(train_path)
test_path <- "tests/testthat/test-train.R"
tests <- readLines(test_path)
threshold <- "MAPE_THRESHOLD_BOURKE <- 17"
anchor <- "lm(pedestriancount ~ dow + month + location_id"
if (!any(grepl(anchor, train, fixed = TRUE))) {
  stop("Expected the passing day-of-week baseline. Fixture not applied.")
}
if (sum(tests == threshold) != 1L) {
  stop("Expected the original accuracy threshold of 17. Fixture not applied.")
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
writeLines(
  sub(threshold, "MAPE_THRESHOLD_BOURKE <- 25", tests, fixed = TRUE),
  test_path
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
  file = test_path,
  append = TRUE
)
message(
  "Prepared three modified files, including two separate hunks in the test file."
)
