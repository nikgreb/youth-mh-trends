# ONS suicides in England and Wales: age-specific suicide rates per 100,000, ages 10-14 and 15-19, by sex, 1981-2025.
#
# Input: data/raw/gbr_ons_suicide/suicide2025.xlsx, Table_2 (see SOURCE.md there).
# Output: data/clean/gbr_ons_suicide.csv (shared layout).
# Rates are by year of registration (not year of death), for England, Wales and non-residents, as ONS publishes them.
# value = deaths / population x 100,000, unrounded. Rounded to 1 decimal this equals ONS's published rate in
# every cell ONS publishes. ONS suppresses the rate when there are fewer than 3 deaths (only ever ages 10-14);
# those cells are computed the same way and say so in the notes column, as do the rates ONS marks unreliable
# (fewer than 20 deaths).
# Run from the repository top folder: Rscript code/gbr_ons_suicide.R
source("code/setup.R"); suppressPackageStartupMessages(library(readxl))

x <- as.data.table(read_excel(file.path(RAW, "gbr_ons_suicide", "suicide2025.xlsx"), sheet = "Table_2", skip = 4, .name_repair = "minimal"))
setnames(x, c("year", "area_code", "area", "sex", "age", "deaths", "rate", "unreliable", "lcl", "ucl", "population"))
x <- x[area_code == "K04000001" & age %in% c("10 to 14", "15 to 19")]
out <- x[, .(country = "GBR", source_id = "gbr_ons_suicide", outcome_id = "suicide_rate", level = "L1",
             sex = c(Females = "F", Males = "M", Persons = "All")[sex],
             age_group = c("10 to 14" = "ages_10_14", "15 to 19" = "ages_15_19")[age],
             year = as.integer(year), value = as.numeric(deaths) / as.numeric(population) * 1e5, unit = "per_100k",
             ci_low = suppressWarnings(as.numeric(lcl)), ci_high = suppressWarnings(as.numeric(ucl)),
             n = as.integer(deaths), break_flag = 0L,
             notes = paste0("England and Wales, year of registration",
                            ifelse(rate == "[x]", "; ONS suppresses rates under 3 deaths, computed from its counts and population",
                            ifelse(!is.na(unreliable) & unreliable != "", "; unreliable (fewer than 20 deaths)", ""))))]
# check: the computed rate reproduces every rate ONS publishes
pub <- x[rate != "[x]"]; stopifnot(all(round(as.numeric(pub$deaths) / as.numeric(pub$population) * 1e5, 1) == as.numeric(pub$rate)))
stopifnot(!anyNA(out$sex), !anyNA(out$value))
fwrite(out[order(age_group, sex, year)], file.path(CLEAN, "gbr_ons_suicide.csv"))
cat("wrote", nrow(out), "rows\n")
