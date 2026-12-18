# Statistics Canada: suicide rates per 100,000, ages 10-14 and 15-19, by sex, 2000-2024 (table 13-10-0392-01).
#
# Input: data/raw/can_statcan_suicide/13100392-eng.zip (see SOURCE.md there), read inside the zip.
# Output: data/clean/can_statcan_suicide.csv (shared layout).
# value = Statistics Canada's published age-specific rate (1 decimal); n = number of deaths.
# Deaths are by year of death, for residents of Canada.
# 2024 is preliminary: Statistics Canada shortened that year's collection and says fewer deaths may have been
# captured, which matters for suicides (often registered late, after a coroner's inquiry). 2024 rows carry
# break_flag = 1, and the change table stops at 2023 (code/settings.yaml).
# Run from the repository top folder: Rscript code/can_statcan_suicide.R
source("code/setup.R")
zip <- file.path(RAW, "can_statcan_suicide", "13100392-eng.zip")
x <- fread(cmd = paste("unzip -p", shQuote(zip), "13100392.csv"), encoding = "UTF-8")
x <- x[`Cause of death (ICD-10)` == "Intentional self-harm (suicide) [X60-X84, Y87.0]" &
       `Age at time of death` %in% c("Age at time of death, 10 to 14 years", "Age at time of death, 15 to 19 years")]
x[, age_group := ifelse(grepl("10 to 14", `Age at time of death`), "ages_10_14", "ages_15_19")]
w <- dcast(x, REF_DATE + Sex + age_group ~ Characteristics, value.var = "VALUE")
setnames(w, c("Number of deaths", "Age-specific mortality rate per 100,000 population"), c("deaths", "rate"))
out <- w[, .(country = "CAN", source_id = "can_statcan_suicide", outcome_id = "suicide_rate", level = "L1",
             sex = c(Females = "F", Males = "M", "Both sexes" = "All")[Sex], age_group, year = as.integer(REF_DATE),
             value = as.numeric(rate), unit = "per_100k", ci_low = NA, ci_high = NA, n = as.integer(deaths), break_flag = as.integer(REF_DATE >= 2024),
             notes = ifelse(REF_DATE >= 2024, "Canada, year of death; preliminary, may undercount deaths", "Canada, year of death"))]
stopifnot(!anyNA(out$sex), !anyNA(out$value))
fwrite(out[order(age_group, sex, year)], file.path(CLEAN, "can_statcan_suicide.csv"))
cat("wrote", nrow(out), "rows\n")
