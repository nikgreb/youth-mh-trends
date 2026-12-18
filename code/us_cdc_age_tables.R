# Age-group tables for the CDC sources, as in the Anglosphere doc: early-2000s average vs 2019, and 2020-21 average vs 2024, by sex.
# Suicide: 2000-09 average (2000 from CDC WONDER, 2001-09 from WISQARS), 5-year age groups the doc shows.
# Self-harm ED visits: 2001-09 average (WISQARS nonfatal starts in 2001); wider bands explained below.
# Averages are means of the yearly rates. Writes results/us_cdc_suicide/age_table.csv and results/us_cdc_self_harm_ed/age_table.csv
# Run from the repository top folder: Rscript code/us_cdc_age_tables.R
source("code/setup.R"); library(jsonlite)
tab <- function(d, early) {
  r <- d[, .(early_avg = mean(value[year %in% early]), y2019 = value[year == 2019],
             avg_2020_21 = mean(value[year %in% 2020:2021]), y2024 = value[year == 2024]), by = .(sex, band)]
  r[, `:=`(pct_early_to_2019 = sprintf("%+.1f%%", (y2019 / early_avg - 1) * 100), pct_2020_21_to_2024 = sprintf("%+.1f%%", (y2024 / avg_2020_21 - 1) * 100))]
  r[, c("early_avg", "y2019", "avg_2020_21", "y2024") := lapply(.SD, round, 2), .SDcols = c("early_avg", "y2019", "avg_2020_21", "y2024")]
  r[, sex := c(F = "Female", M = "Male")[sex]]
  r[order(sex, band)]
}
# Suicide
s <- fread(file.path(CLEAN, "us_cdc_suicide.csv"))
s <- s[age_group %in% paste0("ages_", c("10_14", "15_19", "20_24", "30_34", "40_44", "50_54", "60_64", "70_74"))][, band := sub("ages_", "", age_group)]
st <- tab(s, 2000:2009); setnames(st, "early_avg", "avg_2000_09"); setnames(st, "pct_early_to_2019", "pct_2000_09_to_2019")
fwrite(st, file.path(RESULTS, "us_cdc_suicide", "age_table.csv"))
# Self-harm ED visits. As in the doc, a wider band's yearly rate is the simple mean of its 5-year groups' rates
# (25-34 = mean of 25-29 and 30-34, ..., 55-69 = mean of 55-59, 60-64, 65-69). A year where WISQARS suppresses any
# of those 5-year estimates (too few cases) gets no band rate, and the 2001-09 average uses the years left.
# WISQARS's own whole-band estimates (population-weighted, from custom age-range requests) are kept beside it as
# rate_wisqars_band, for comparison: they differ from the simple mean by up to about 3 per 100,000.
e5 <- fread(file.path(CLEAN, "us_cdc_self_harm_ed.csv"))
lo <- as.integer(substr(e5$age_group, 6, 7))
e5[, band := fcase(lo == 10, "10_14", lo == 15, "15_19", lo == 20, "20_24", lo %in% c(25, 30), "25_34", lo %in% c(35, 40), "35_44",
                   lo %in% c(45, 50), "45_54", lo %in% c(55, 60, 65), "55_69")]
need <- c("10_14" = 1, "15_19" = 1, "20_24" = 1, "25_34" = 2, "35_44" = 2, "45_54" = 2, "55_69" = 3)
e <- e5[!is.na(band), .(value = if (.N == need[[band[1]]]) mean(value) else NA_real_), by = .(sex, band, year)][!is.na(value)]
files <- Sys.glob(file.path(RAW, "us_cdc_self_harm_ed", "nonfatal_selfharm_ages*_*_*.json"))
ew <- rbindlist(lapply(files, function(f) {
  d <- as.data.table(fromJSON(f))[Sexlbl %in% c("Males", "Females")]
  m <- regmatches(basename(f), regexec("ages(\\d+)_(\\d+)_(\\d{4})", basename(f)))[[1]]
  d[, .(sex = substr(Sexlbl, 1, 1), band = paste0(m[2], "_", m[3]), year = as.integer(m[4]), value = as.numeric(CrudeRate))]
}))
et <- tab(e, 2001:2009); setnames(et, "early_avg", "avg_2001_09"); setnames(et, "pct_early_to_2019", "pct_2001_09_to_2019")
ewt <- tab(ew, 2001:2009)[, .(sex, band, wisqars_band_2001_09 = early_avg, wisqars_band_2019 = y2019, wisqars_band_2020_21 = avg_2020_21, wisqars_band_2024 = y2024)]
et <- merge(et, ewt, by = c("sex", "band"), all.x = TRUE, sort = FALSE)[order(sex, band)]
fwrite(et, file.path(RESULTS, "us_cdc_self_harm_ed", "age_table.csv"))
print(st); print(et)
