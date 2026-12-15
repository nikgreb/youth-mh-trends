# Shared settings and paths. Machine-specific paths go in paths.local.yaml (not committed).
# Every script sources this file with: source(file.path(repo_root(), "config.R"))
suppressPackageStartupMessages({library(data.table); library(yaml)})
ROOT <- normalizePath(Sys.getenv("MH_REPO_ROOT", unset = "."))
.local <- file.path(ROOT, "paths.local.yaml")
.paths <- if (file.exists(.local)) read_yaml(.local) else list()
path_setting <- function(key, default) {
  p <- if (!is.null(.paths[[key]])) .paths[[key]] else default
  if (startsWith(p, "/")) p else file.path(ROOT, p)
}
DATA_RAW  <- path_setting("raw", "data/raw")
MTF_12_DIR  <- path_setting("mtf_12", "data/manual/us_mtf/12th")
MTF_810_DIR <- path_setting("mtf_810", "data/manual/us_mtf/8th_10th")
PROCESSED <- file.path(ROOT, "data", "processed")
OUTPUTS   <- file.path(ROOT, "outputs")
SHARED_COLUMNS <- c("country", "source_id", "outcome_id", "level", "sex", "age_group", "year",
                    "value", "unit", "ci_low", "ci_high", "n", "break_flag", "notes")
