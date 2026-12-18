# Shared setup: packages, folder locations and the column layout every clean table uses.
# Every script starts with source("code/setup.R"). Run scripts from the repository's top folder.
suppressPackageStartupMessages({library(data.table); library(yaml)})
ROOT    <- normalizePath(".")
RAW     <- file.path(ROOT, "data", "raw")       # files exactly as received (compressed)
CLEAN   <- file.path(ROOT, "data", "clean")     # one tidy table per source
RESULTS <- file.path(ROOT, "results")           # tables and graphs
NOTES   <- file.path(ROOT, "notes")             # source list, outcome list, methods, audits
MTF_DIR <- file.path(RAW, "us_mtf")
SHARED_COLUMNS <- c("country", "source_id", "outcome_id", "level", "sex", "age_group", "year",
                    "value", "unit", "ci_low", "ci_high", "n", "break_flag", "notes")
# Read a YAML file as UTF-8 whatever the computer's language settings
read_yaml_utf8 <- function(f) yaml.load(paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n"))
