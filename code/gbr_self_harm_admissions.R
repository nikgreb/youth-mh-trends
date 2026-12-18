# Hospital admissions for self-harm, ages 10-24, England, by sex, 2011/12 to 2023/24 (OHID Fingertips indicator 90813).
#
# Input: data/raw/gbr_self_harm_admissions/fingertips_90813_england.csv (see SOURCE.md there).
# Output: data/clean/gbr_self_harm_admissions.csv (shared layout).
# value = directly age-standardised admissions per 100,000 aged 10-24, as OHID publishes it.
# Years are financial years (April to March); `year` holds the first one, so 2019 means April 2019 to March 2020.
# Break: in 2023 NHS England changed how same day emergency care is recorded in Hospital Episode Statistics, which
# OHID says may reduce the admissions reported from 2022/23 on. Those years carry break_flag = 1, so the fall after
# 2021/22 is partly a recording change, not only a real decline.
# Run from the repository top folder: Rscript code/gbr_self_harm_admissions.R
source("code/setup.R")
x <- fread(file.path(RAW, "gbr_self_harm_admissions", "fingertips_90813_england.csv"))
x <- unique(x[`Area Code` == "E92000001" & (is.na(`Category Type`) | `Category Type` == "")],
            by = c("Sex", "Time period"))                       # the file repeats rows once per Fingertips profile
out <- x[, .(country = "GBR", source_id = "gbr_self_harm_admissions", outcome_id = "self_harm_admissions", level = "L2",
             sex = c(Female = "F", Male = "M", Persons = "All")[Sex], age_group = "ages_10_24",
             year = as.integer(substr(`Time period`, 1, 4)), value = Value, unit = "per_100k",
             ci_low = `Lower CI 95.0 limit`, ci_high = `Upper CI 95.0 limit`, n = as.integer(Count), break_flag = as.integer(substr(`Time period`, 1, 4) >= "2022"),
             notes = paste0("England, financial year ", `Time period`, ", age-standardised",
                            ifelse(substr(`Time period`, 1, 4) >= "2022", "; same day emergency care recording change may lower counts", "")))]
stopifnot(!anyNA(out$sex), !anyNA(out$value), !anyDuplicated(out[, .(sex, year)]))
fwrite(out[order(sex, year)], file.path(CLEAN, "gbr_self_harm_admissions.csv"))
cat("wrote", nrow(out), "rows\n")
