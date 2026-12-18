# CDC WISQARS (nonfatal): emergency department visits for self-harm per 100,000 by sex and 5-year age group, US, 2001-2024.
#
# Input: data/raw/us_cdc_self_harm_ed/nonfatal_selfharm_<year>.json (see SOURCE.md there; downloaded by code/fetch_wisqars.R).
# Output: data/clean/us_cdc_self_harm_ed.csv (shared layout).
# value = WISQARS crude rate (national estimate of ED visits / population x 100,000); n = sample records (cases seen in the sample hospitals).
# ci_low / ci_high = WISQARS's 95% interval for the estimated visits, turned into rates (/ population x 100,000).
# The estimates come from NEISS-AIP, a national sample of about 66 hospital emergency departments, so single years move with sampling error.
# Run from the repository top folder: Rscript code/us_cdc_self_harm_ed.R
source("code/setup.R"); library(jsonlite)
files <- Sys.glob(file.path(RAW, "us_cdc_self_harm_ed", "nonfatal_selfharm_*.json"))
x <- rbindlist(lapply(files, function(f) {
  d <- as.data.table(fromJSON(f)); d[, year := as.integer(sub(".*_(\\d{4})\\.json$", "\\1", f))]; d
}), fill = TRUE)
x <- x[agegp != "Unknown" & Sexlbl %in% c("Males", "Females") & !is.na(CrudeRate)]
x[, age_group := paste0("ages_", sub("\\+$", "_plus", gsub("-", "_", sub("^0", "", sub("-0", "-", agegp)))))]
out <- x[, .(country = "USA", source_id = "us_cdc_self_harm_ed", outcome_id = "self_harm_ed_visits", level = "L2",
             sex = c(Females = "F", Males = "M")[Sexlbl], age_group, year, value = as.numeric(CrudeRate), unit = "per_100k",
             ci_low = round(lower / pop * 1e5, 2), ci_high = round(upper / pop * 1e5, 2), n = as.integer(records), break_flag = 0L,
             notes = ifelse(cv > 0.3 | records < 20, "US national estimate (NEISS-AIP); unstable (CV over 30% or under 20 cases)",
                            "US national estimate (NEISS-AIP)"))]
stopifnot(!anyNA(out$sex), out[age_group %in% c("ages_10_14", "ages_15_19"), .N] == 96)
fwrite(out[order(age_group, sex, year)], file.path(CLEAN, "us_cdc_self_harm_ed.csv"))
cat("wrote", nrow(out), "rows\n")
