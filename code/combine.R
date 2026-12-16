# Stack every data/clean/<source>.csv in the shared layout into data/clean/all_sources.csv.
# Usage (from the repository root): Rscript code/combine.R
source("code/setup.R")
files <- list.files(CLEAN, pattern = "\\.csv$", full.names = TRUE)
files <- files[!grepl("_by_grade\\.csv$|all_sources\\.csv$", files)]
d <- rbindlist(lapply(files, function(f) fread(f)[, ..SHARED_COLUMNS]))
fwrite(d, file.path(CLEAN, "all_sources.csv"))
cat(nrow(d), "rows from", length(files), "sources\n")
