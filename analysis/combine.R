# Stack every data/processed/<source>.csv in the shared layout into data/combined/trends_long.csv.
# Usage (from the repository root): Rscript analysis/combine.R
source("config.R")
files <- list.files(PROCESSED, pattern = "\\.csv$", full.names = TRUE)
files <- files[!grepl("_rates\\.csv$", files)]
d <- rbindlist(lapply(files, function(f) fread(f)[, ..SHARED_COLUMNS]))
fwrite(d, file.path(ROOT, "data", "combined", "trends_long.csv"))
cat(nrow(d), "rows from", length(files), "sources\n")
