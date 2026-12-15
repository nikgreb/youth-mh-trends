# YRBS (US, national high school): weighted % by sex and year, 1991-2025.
#
# Input: CDC's combined national file data/raw/us_yrbs/sadc_2025_national.dat (see MANIFEST.md),
# column positions from CDC's 2025-SADC-SAS-Input-Program.sas.
# Output: data/processed/us_yrbs.csv (shared layout).
# Check: 2025 by sex matches CDC's 2025 YRBS summary Table 47 to the integer.
# Run from the repository root: Rscript pipelines/us_yrbs/rates.R [path to .dat]
source("config.R")

COLS <- list(year = c(114, 121), weight = c(125, 134), sex = c(162, 164),
             qn26 = c(381, 383), qn27 = c(384, 386), qn28 = c(387, 389), qn29 = c(390, 392))   # 1-based, inclusive
OUTCOMES <- list(qn26 = c("persistent_sadness", "L2"), qn27 = c("suicidal_ideation", "L2"),
                 qn28 = c("suicide_plan", "L2"), qn29 = c("suicide_attempt", "L2"))

build <- function(src) {
  lines <- readLines(src)
  df <- as.data.table(lapply(COLS, function(p) suppressWarnings(as.numeric(trimws(substr(lines, p[1], p[2]))))))
  df <- df[!is.na(sex) & !is.na(weight)]
  rbindlist(lapply(names(OUTCOMES), function(q) {
    df[!is.na(get(q)), .(value = round(100 * sum(weight[get(q) == 1]) / sum(weight), 6), n = .N), by = .(year, sex)][,
      .(country = "USA", source_id = "us_yrbs", outcome_id = OUTCOMES[[q]][1], level = OUTCOMES[[q]][2],
        sex = ifelse(sex == 1, "F", "M"), age_group = "grades_9_12", year = as.integer(year), value, unit = "pct",
        ci_low = NA, ci_high = NA, n, break_flag = 0L, notes = "")]
  }))[order(outcome_id, sex, year)]
}

args <- commandArgs(TRUE)
src <- if (length(args)) args[1] else file.path(DATA_RAW, "us_yrbs", "sadc_2025_national.dat")
t <- build(src)
fwrite(t, file.path(PROCESSED, "us_yrbs.csv"))
cat("wrote", nrow(t), "rows\n")
