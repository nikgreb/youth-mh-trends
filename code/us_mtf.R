# Monitoring the Future (US): weighted % by measure, sex, grade and year.
#
# Input: Nik Greb's hand-cleaned respondent files (12th grade forms 1-6, 8th/10th grade forms 1-4),
# read unchanged from data/raw/us_mtf/ (compressed copies of the files Nik uploaded).
# Output: data/clean/us_mtf_by_grade.csv (by grade) and data/clean/us_mtf.csv (shared layout).
#
# Rules (agreed with Nik, Dec 2026):
# - 12th grade weight ARCHIVE_WEIGHT; 8th/10th SAMPLING_WEIGHT.
# - Students who skip an item are excluded from that item's denominator.
# - Depression: Bentler 6 items (2 reversed), flagged when the mean is >= 3, students answering all 6 only.
#   2021 8th/10th uses the real data: four items went to a random ~37% subsample, the rest count as skipped.
# - "All grades" = simple mean of the grade rates.
# Run from the repository root: Rscript code/us_mtf.R
source("code/setup.R")

AG <- c("Disagree" = 1, "Mostly Disagree" = 2, "Neither" = 3, "Mostly Agree" = 4, "Agree" = 5)
ITEMS <- c("LIFE_MEANINGLESS", "I_ENJOY_LIFE", "FUTURE_HOPELESS", "I_DO_WRONG_THING", "MY_LIFE_NT_USEFL", "GOOD_TO_BE_ALIVE")
REV <- c("I_ENJOY_LIFE", "GOOD_TO_BE_ALIVE")
# Missing-value codes
PANDAS_NA <- c("", "NA")   # the way Nik's R code reads the files (readr::read_csv)
f12  <- function(i) file.path(MTF_DIR, sprintf("12thGrade_Form%d_Cleaned.csv.gz", i))
f810 <- function(i) file.path(MTF_DIR, sprintf("8th_10thGrade_Form%d_Cleaned.csv.gz", i))

load_form <- function(f, cols) {
  h <- names(fread(f, nrows = 0, check.names = FALSE))
  keep <- c("YEAR_OF_ADMIN", "R'S_SEX", h[grepl("WEIGHT", h) | h == "GRADE"], intersect(cols, h))
  d <- fread(f, select = keep, check.names = FALSE, colClasses = "character", na.strings = PANDAS_NA)
  d[, year := suppressWarnings(as.numeric(YEAR_OF_ADMIN))]
  d[year < 100, year := year + 1900]                 # some 12th grade files code 1976 as 76
  d[, w := as.numeric(get(h[grepl("WEIGHT", h)][1]))]
  d[, grade := if ("GRADE" %in% names(d)) GRADE else "12th"]
  d[, sex := c(Female = "Girls", Male = "Boys")[`R'S_SEX`]]
  d
}
agree_num <- function(x) unname(AG[x])
agree <- function(col) function(d) { s <- agree_num(d[[col]]); ifelse(is.na(s), NA_real_, as.numeric(s >= 4)) }
depression <- function(d) {
  m <- sapply(ITEMS, function(c) { v <- agree_num(d[[c]]); if (c %in% REV) 6 - v else v })
  m <- matrix(m, ncol = length(ITEMS))
  ifelse(rowSums(!is.na(m)) == 6, as.numeric(rowMeans(m) >= 3), NA_real_)
}
sleep <- function(d) unname(c("Every Day" = 0, "Nearly Every Day" = 0, "Most Days" = 0,
                              "Sometimes" = 1, "Seldom" = 1, "Never" = 1)[d$OFTN_7HRS_SLEEP])
think <- function(d) {
  x <- d[["#DA DFCT THINK"]]
  asked <- ave(!is.na(x), d$year, FUN = any)          # only years the item was asked
  x[is.na(x)] <- "None"                               # cleaned files blank out "None"
  ifelse(x != "Missing" & asked, as.numeric(x %in% c("10-19 Days", "20+ Days")), NA_real_)
}

# outcome_id = list(label, items, forms for 12th, forms for 8th/10th, function, definition)
SPEC <- list(
  depressive_symptoms = list("Depressive symptoms", ITEMS, 6, 2, depression, "Mean of 6 Bentler items at 3.0+, among students answering all 6"),
  short_sleep = list("Sleep less than 7 hours", "OFTN_7HRS_SLEEP", 2, 2, sleep, "Gets 7+ hours sleep only sometimes, seldom or never"),
  self_satisfaction = list("Satisfied with themselves", "SATISFD_W_MYSELF", 5, 2, agree("SATISFD_W_MYSELF"), "Agree or mostly agree"),
  loneliness = list("Loneliness", "OFTN_FEEL_LONELY", 5, 3, agree("OFTN_FEEL_LONELY"), "\"A lot of times I feel lonely\": agree or mostly agree"),
  meaninglessness = list("Meaninglessness", "LIFE_MEANINGLESS", 6, 2, agree("LIFE_MEANINGLESS"), "\"Life often seems meaningless\": agree or mostly agree"),
  uselessness = list("Uselessness", "MY_LIFE_NT_USEFL", 5, 2, agree("MY_LIFE_NT_USEFL"), "\"My life is not very useful\": agree or mostly agree"),
  no_chance_success = list("Not much chance at successful life", "PPL_LK_ME_-CHANC", 5, integer(0), agree("PPL_LK_ME_-CHANC"), "Agree or mostly agree (12th grade only)"),
  enjoy_risk = list("Enjoy risk taking", "LIKE_RISK_SOME_X", 2, 2, agree("LIKE_RISK_SOME_X"), "\"I like to take risks sometimes\": agree or mostly agree"),
  difficulty_concentrating = list("Difficulty thinking or concentrating", "#DA DFCT THINK", 1, integer(0), think, "10+ days in past 30 (12th grade only)")
)

build <- function() {
  out <- list()
  for (oid in names(SPEC)) {
    s <- SPEC[[oid]]
    files <- c(sapply(s[[3]], f12), if (length(s[[4]])) sapply(s[[4]], f810))
    d <- rbindlist(lapply(files, function(f) { x <- load_form(f, s[[2]]); x[, y := s[[5]](x)]; x[, .(year, grade, sex, w, y)] }))
    d <- d[!is.na(sex) & !is.na(y) & grade %in% c("8th", "10th", "12th")]
    g <- d[, .(pct = sum(w * y) / sum(w) * 100, n = .N), by = .(year, sex, grade)]
    g[, `:=`(outcome_id = oid, measure = s[[1]], definition = s[[6]])]
    out[[oid]] <- g
  }
  r <- rbindlist(out, use.names = TRUE)
  comb <- r[, .(pct = mean(pct), n = NA_integer_), by = .(outcome_id, measure, sex, year, definition)][, grade := "All grades (mean)"]
  r <- rbindlist(list(r, comb), use.names = TRUE)
  setcolorder(r, c("outcome_id", "measure", "sex", "grade", "year", "pct", "n", "definition"))
  r[order(outcome_id, sex, grade, year)]
}

to_shared <- function(r) {
  level <- ifelse(r$outcome_id == "depressive_symptoms", "L2", "L3")
  age <- c("8th" = "grade_8", "10th" = "grade_10", "12th" = "grade_12", "All grades (mean)" = "grades_8_10_12_mean")
  data.table(country = "USA", source_id = "us_mtf", outcome_id = r$outcome_id, level = level,
             sex = c(Girls = "F", Boys = "M")[r$sex], age_group = unname(age[r$grade]), year = as.integer(r$year),
             value = round(r$pct, 6), unit = "pct", ci_low = NA, ci_high = NA, n = r$n, break_flag = 0L, notes = "")
}

r <- build()
fwrite(r, file.path(CLEAN, "us_mtf_by_grade.csv"))
fwrite(to_shared(r), file.path(CLEAN, "us_mtf.csv"))
cat("wrote", nrow(r), "rows\n")
