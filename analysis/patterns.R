# DRAFT pattern labels (the five possibilities in the Anglosphere doc). Thresholds await Nik's review.
#
# For each source x outcome x sex x age group, "worse" means higher (or lower for better_when_higher outcomes):
#   margin = 3% of the value (relative), set in MARGIN.
#   peak   = worst value from 2020 onward (the COVID-era peak), compared with the last year.
#   1. beyond COVID recovery : last year better than 2019 by more than the margin
#   2. full COVID recovery   : last year within the margin of 2019
#   3. partial COVID recovery: last year worse than 2019 by more than the margin, and better than the peak by more than the margin
#   4. plateauing            : not better than the peak, and within the margin of the previous survey wave
#   5. worsening             : not better than the peak, and worse than the previous survey wave by more than the margin
# Usage (from the repository root): Rscript analysis/patterns.R us_mtf
source("config.R")
MARGIN <- 0.03; PRE_COVID_YEAR <- 2019; PEAK_FROM <- 2020

pattern_label <- function(year, value, worse = 1, margin = MARGIN) {
  o <- order(year); year <- year[o]; value <- value[o]
  last <- tail(value, 1); rel <- function(a, b) (a - b) / b * worse      # > 0 means a is worse than b
  pk <- value[year >= PEAK_FROM]; peak <- if (worse > 0) max(pk) else min(pk)
  v19 <- value[year == PRE_COVID_YEAR]
  if (rel(last, v19) < -margin) return("beyond COVID recovery")
  if (abs(rel(last, v19)) <= margin) return("full COVID recovery")
  if (rel(last, peak) < -margin) return("partial COVID recovery")
  if (rel(last, value[length(value) - 1]) <= margin) "plateauing" else "worsening"
}

patterns <- function(source) {
  d <- fread(file.path(PROCESSED, paste0(source, ".csv")))[!is.na(value)]
  oc <- read_yaml(file.path(ROOT, "catalog", "outcomes.yaml"))
  better <- names(oc)[sapply(oc, function(x) isTRUE(x$better_when_higher))]
  d[, if (PRE_COVID_YEAR %in% year && max(year) > PEAK_FROM)
        .(source_id = source, last_year = max(year), pattern = pattern_label(year, value, if (outcome_id %in% better) -1 else 1)),
    by = .(outcome_id, sex, age_group)][, .(source_id, outcome_id, sex, age_group, last_year, pattern)][order(outcome_id, sex, age_group)]
}

if (sys.nframe() == 0) {
  src <- commandArgs(TRUE)[1]; t <- patterns(src)
  dir.create(file.path(OUTPUTS, src), showWarnings = FALSE, recursive = TRUE)
  fwrite(t, file.path(OUTPUTS, src, "patterns_DRAFT.csv")); print(t)
}
