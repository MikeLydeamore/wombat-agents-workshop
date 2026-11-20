# Read NUL-delimited Git paths so spaces in filenames remain safe.
input <- file("stdin", "rb")
args <- commandArgs(trailingOnly = TRUE)
ref <- if (length(args)) args[[1]] else ""
bytes <- readBin(input, "raw", n = 10000000L)
close(input)
ends <- which(bytes == as.raw(0))
start <- 1L
for (end in ends) {
  path <- rawToChar(bytes[seq.int(start, end - 1L)])
  size <- system2(
    "git",
    c("cat-file", "-s", shQuote(paste0(ref, ":", path))),
    stdout = TRUE
  )
  if (as.numeric(size) > 5 * 1024^2) {
    stop("Staged file exceeds 5 MiB: ", path)
  }
  start <- end + 1L
}
