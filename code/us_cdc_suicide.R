# CDC WISQARS (fatal): suicide rates per 100,000 by sex and 5-year age group, US, 2001-2024, plus 2000 from CDC WONDER.
#
# Input: data/raw/us_cdc_suicide/fatal_suicide_<year>.json (see SOURCE.md there; downloaded by code/fetch_wisqars.R).
# Output: data/clean/us_cdc_suicide.csv (shared layout), every 5-year age group from 10 (ages_10_14, ages_15_19, ... ages_85_plus).
# value = WISQARS crude rate (deaths / population x 100,000, 2 decimals); n = number of deaths.
# WISQARS fatal data come from the National Vital Statistics System death certificates (underlying cause, ICD-10 X60-X84, Y87.0).
# Run from the repository top folder: Rscript code/us_cdc_suicide.R
source("code/setup.R"); library(jsonlite)
files <- Sys.glob(file.path(RAW, "us_cdc_suicide", "fatal_suicide_*.json"))
x <- rbindlist(lapply(files, function(f) {
  d <- as.data.table(fromJSON(f)); d[, year := as.integer(sub(".*_(\\d{4})\\.json$", "\\1", f))]; d
}))
x <- x[!agegp %in% c("Unknown", "00-04", "05-09") & Sexlbl %in% c("Males", "Females")]   # under 10: none or suppressed (under 10 deaths)
x[, age_group := paste0("ages_", sub("\\+$", "_plus", gsub("-", "_", sub("^0", "", sub("-0", "-", agegp)))))]
out <- x[, .(country = "USA", source_id = "us_cdc_suicide", outcome_id = "suicide_rate", level = "L1",
             sex = c(Females = "F", Males = "M")[Sexlbl], age_group, year, value = as.numeric(CrudeRate), unit = "per_100k",
             ci_low = NA, ci_high = NA, n = as.integer(deaths), break_flag = 0L,
             notes = ifelse(deaths < 20, "US, year of death; fewer than 20 deaths, rate unstable", "US, year of death"))]
stopifnot(!anyNA(out$sex), !anyNA(out$value), out[age_group == "ages_10_14", .N] == 48)   # before 2000 is added
# Check: the published rate equals deaths / population, to 2 decimals.
stopifnot(all(abs(x$CrudeRate - round(x$deaths / x$pop * 1e5, 2)) <= 0.011, na.rm = TRUE))
# 2000: WISQARS starts in 2001, so 2000 comes from CDC WONDER (Underlying Cause of Death 1999-2020, same death certificates).
# WONDER and WISQARS give identical counts, populations and rates for 2001 (checked 18 Dec 2026). 85+ is split in WONDER, so 2000 stops at 80-84.
w <- paste(readLines(file.path(RAW, "us_cdc_suicide", "wonder_d76_suicide_2000.xml"), warn = FALSE), collapse = "")
w <- regmatches(w, gregexpr("<r>.*?</r>", w))[[1]]
w <- rbindlist(lapply(w, function(r) as.list(sub('.*="(.*)"', "\\1", regmatches(r, gregexpr('<c (l|v)="[^"]*"', r))[[1]]))))
setnames(w, c("year", "age", "sex", "deaths", "pop", "rate"))
w <- w[grepl("^(1[0-9]|[2-7][0-9]|8[0-4])-", age)]
w[, `:=`(age_group = paste0("ages_", gsub("-", "_", sub(" years.*", "", age))), deaths = as.integer(gsub(",", "", deaths)))]
out <- rbind(out, w[, .(country = "USA", source_id = "us_cdc_suicide", outcome_id = "suicide_rate", level = "L1",
                        sex = c(Female = "F", Male = "M")[sex], age_group, year = as.integer(year), value = as.numeric(rate), unit = "per_100k",
                        ci_low = NA, ci_high = NA, n = deaths, break_flag = 0L,
                        notes = ifelse(deaths < 20, "US, year of death (CDC WONDER); fewer than 20 deaths, rate unstable", "US, year of death (CDC WONDER)"))])
stopifnot(!anyNA(out$value), out[year == 2000, .N] == 30)
fwrite(out[order(age_group, sex, year)], file.path(CLEAN, "us_cdc_suicide.csv"))
cat("wrote", nrow(out), "rows\n")
