# NHS England MHCYP survey: % with a probable mental disorder (SDQ), by age group and sex, 2017 and 2020-2023.
#
# Input: data/raw/gbr_mhcyp/mhcyp_2023_tab.xlsx, Table 1.2 (see SOURCE.md there).
# Output: data/clean/gbr_mhcyp.csv (shared layout).
# Five survey years only, so there is no 2008-10 baseline and no change table for this source.
# 20-23 year olds were not surveyed in 2017 and 2020 (":" in the table) and are left out for those years.
# Run from the repository top folder: Rscript code/gbr_mhcyp.R
source("code/setup.R"); suppressPackageStartupMessages(library(readxl))
x <- as.matrix(read_excel(file.path(RAW, "gbr_mhcyp", "mhcyp_2023_tab.xlsx"), sheet = "Table 1.2", col_names = FALSE, .name_repair = "minimal"))
ages <- c("ages_8_10", "ages_11_16", "ages_8_16", "ages_17_19", "ages_20_23"); years <- c(2017, 2020, 2021, 2022, 2023)
find_row <- function(label, after) { r <- which(startsWith(trimws(x[, 1]), label)); r[r > after][1] }
num <- function(v) suppressWarnings(as.numeric(v))
out <- list()
for (sx in list(c("All", "All"), c("Boys", "M"), c("Girls", "F"))) {
  head <- find_row(sx[1], 13); prob <- find_row("Probable", head)
  base <- find_row(sx[1], find_row("Base", 13) - 1)
  for (i in seq_along(ages)) for (j in seq_along(years)) {
    k <- (i - 1) * 5 + j                         # value columns 2-26, CI columns 29 onwards in sheet order (LCL, UCL pairs)
    out[[length(out) + 1]] <- data.table(sex = sx[2], age_group = ages[i], year = years[j],
      value = num(x[prob, 1 + k]), ci_low = num(x[prob, 29 + 2 * (k - 1)]), ci_high = num(x[prob, 30 + 2 * (k - 1)]),
      n = round(num(x[base, 1 + k])))
  }
}
out <- rbindlist(out)[!is.na(value)]
out <- out[, .(country = "GBR", source_id = "gbr_mhcyp", outcome_id = "probable_mental_disorder", level = "L2", sex, age_group,
               year = as.integer(year), value, unit = "pct", ci_low, ci_high, n = as.integer(n), break_flag = 0L,
               notes = "England; SDQ probable disorder; n = unweighted base")]
stopifnot(nrow(out) == 3 * (5 * 5 - 2), all(out$ci_low < out$value & out$value < out$ci_high))
fwrite(out[order(age_group, sex, year)], file.path(CLEAN, "gbr_mhcyp.csv"))
cat("wrote", nrow(out), "rows\n")
