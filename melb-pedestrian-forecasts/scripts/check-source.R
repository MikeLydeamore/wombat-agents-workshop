# A deliberately narrow source check, not a substitute for lintr or review.
files <- c(
  "run_pipeline.R",
  unlist(lapply(c("R", "tests", "scripts"), function(path) {
    list.files(path, pattern = "\\.[Rr]$", recursive = TRUE, full.names = TRUE)
  }))
)
for (file in files) {
  parsed <- parse(file, keep.source = TRUE)
  tokens <- getParseData(parsed)
  if (any(tokens$token == "SPECIAL" & tokens$text == "%>%")) {
    stop(file, ": use the native pipe |> instead of %>%")
  }
}
message("Parsed ", length(files), " R files; native-pipe check passed.")
