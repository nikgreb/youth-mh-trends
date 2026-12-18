# Canadian Community Health Survey (CCHS): youth mental health indicators by sex, Statistics Canada tables.
#
# Inputs (see data/raw/can_cchs/SOURCE.md):
#   13100096-eng.zip  table 13-10-0096-01, annual estimates 2015-2022, ages 12-17
#   13100451_canada_ages12_19.csv.gz  table 13-10-0451-01, annual estimates 2003-2014, Canada rows for ages 12-19
#     (the full download is 141 MB; this is its Canada, 12-19 rows with the header, unchanged)
# Output: data/clean/can_cchs.csv (shared layout). value = published percent with its 95% interval.
#
# Two series, kept apart (break_flag = 1 marks the start of each break):
#   ages_12_19, 2003-2014: the older CCHS design. No 12-17 group is published for these years.
#   ages_12_17, 2015-2022: CCHS was redesigned in 2015; Statistics Canada says 2015+ is not comparable with earlier years.
#   2022 moved to an electronic questionnaire; PHAC says 2022 self-rated mental health and life satisfaction are not
#   directly comparable with 2015-2021. 2022 rows carry break_flag = 1. Youth estimates are not published after 2022 here.
# Run from the repository top folder: Rscript code/can_cchs.R
source("code/setup.R")
MEASURES <- c(
  "Mood disorder" = "mood_disorder",
  "Anxiety disorder" = "anxiety_disorder",
  "Perceived mental health, fair or poor" = "mental_health_fair_poor",
  "Perceived mental health, very good or excellent" = "mental_health_very_good_excellent",
  "Life satisfaction, satisfied or very satisfied" = "life_satisfaction",
  "Perceived life stress, most days quite a bit or extremely stressful" = "life_stress",
  "Perceived life stress, quite a lot (15 years and over)" = "life_stress")
LEVEL <- c(mood_disorder = "L2", anxiety_disorder = "L2", mental_health_fair_poor = "L3",
           mental_health_very_good_excellent = "L3", life_satisfaction = "L3", life_stress = "L3")
tidy <- function(x, geo, age, age_group) {
  x <- x[GEO == geo & `Age group` == age & Indicators %in% names(MEASURES) & Sex %in% c("Females", "Males", "Both sexes") &
         Characteristics %in% c("Percent", "Low 95% confidence interval, percent", "High 95% confidence interval, percent")]
  w <- dcast(x, REF_DATE + Sex + Indicators ~ Characteristics, value.var = "VALUE")
  setnames(w, c("Percent", "Low 95% confidence interval, percent", "High 95% confidence interval, percent"), c("value", "lo", "hi"))
  flag <- x[Characteristics == "Percent", .(REF_DATE, Sex, Indicators, STATUS)]
  w <- merge(w, flag, by = c("REF_DATE", "Sex", "Indicators"))
  w[!is.na(value), .(country = "CAN", source_id = "can_cchs", outcome_id = MEASURES[Indicators], level = LEVEL[MEASURES[Indicators]],
       sex = c(Females = "F", Males = "M", "Both sexes" = "All")[Sex], age_group, year = as.integer(REF_DATE),
       value = as.numeric(value), unit = "pct", ci_low = as.numeric(lo), ci_high = as.numeric(hi), n = NA_integer_,
       break_flag = 0L, notes = ifelse(STATUS == "E", "use with caution (Statistics Canada flag E)", ""))]
}
new <- fread(cmd = paste("unzip -p", shQuote(file.path(RAW, "can_cchs", "13100096-eng.zip")), "13100096.csv"), encoding = "UTF-8")
old <- fread(file.path(RAW, "can_cchs", "13100451_canada_ages12_19.csv.gz"), encoding = "UTF-8")
setnames(new, 1, "REF_DATE"); setnames(old, 1, "REF_DATE")
a <- tidy(new, "Canada (excluding territories)", "12 to 17 years", "ages_12_17")
b <- tidy(old, "Canada", "12 to 19 years", "ages_12_19")
a[year == 2015 | year == 2022, break_flag := 1L]
a[year == 2015, notes := trimws(paste(notes, "start of redesigned CCHS; not comparable with 2014 and earlier"))]
a[year == 2022, notes := trimws(paste(notes, "electronic questionnaire; not directly comparable with 2015-2021"))]
b[outcome_id == "life_stress", notes := trimws(paste(notes, "ages 15-19 only (question asked from 15)"))]
out <- rbind(b, a)
stopifnot(!anyNA(out$sex), !anyNA(out$outcome_id), out[, all(value >= 0 & value <= 100)])
stopifnot(out[age_group == "ages_12_17" & sex == "F" & outcome_id == "mood_disorder" & year == 2019, value] == 6.8)
fwrite(out[order(outcome_id, age_group, sex, year)], file.path(CLEAN, "can_cchs.csv"))
cat("wrote", nrow(out), "rows\n")
