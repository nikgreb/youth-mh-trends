# Independent MTF series for auditing the hand-built graphs (December 2026).
# Variants per measure:
#   nik      = replicated original rules (forms as in the doc, original missing-data handling)
#   den_only = original forms, non-responders dropped (depression: >=5 of 6 items answered)
#   audit    = every form carrying the item pooled, non-responders dropped
# Grade-level weighted %; "All grades" = mean of grade rates (same as original).
# Run from the repository root: Rscript docs/audits/us_mtf_2026-12/audit_mtf.R
source("config.R")
H <- file.path(ROOT, "docs/audits/us_mtf_2026-12")
AG <- c("Disagree" = 1, "Mostly Disagree" = 2, "Neither" = 3, "Mostly Agree" = 4, "Agree" = 5)
ITEMS <- c("LIFE_MEANINGLESS", "I_ENJOY_LIFE", "FUTURE_HOPELESS", "I_DO_WRONG_THING", "MY_LIFE_NT_USEFL", "GOOD_TO_BE_ALIVE")
REV <- c("I_ENJOY_LIFE", "GOOD_TO_BE_ALIVE")
NA_CODES <- c("", "NA")   # read the way Nik's R code reads the files (readr::read_csv)
cache <- list()
load_form <- function(g, i) {
  k <- paste(g, i)
  if (is.null(cache[[k]])) {
    f <- if (g == 12) file.path(MTF_12_DIR, sprintf("12thGrade_Form%d_Cleaned.csv", i)) else file.path(MTF_810_DIR, sprintf("8th_10thGrade_Form%d_Cleaned.csv", i))
    d <- fread(f, colClasses = "character", na.strings = NA_CODES, check.names = FALSE)
    d[, year := as.numeric(YEAR_OF_ADMIN)][year < 100, year := year + 1900]
    d[, w := as.numeric(get(grep("WEIGHT", names(d), value = TRUE)[1]))]
    d[, grade := if ("GRADE" %in% names(d)) GRADE else "12th"]
    d[, sex := c(Female = "Girls", Male = "Boys")[`R'S_SEX`]]
    cache[[k]] <<- d
  }
  cache[[k]]
}
num <- function(x) unname(AG[x])
agree <- function(c) function(mode) function(d) { s <- num(d[[c]]); ifelse(is.na(s), NA_real_, as.numeric(s >= 4)) }
dep <- function(mode) function(d) {
  if (!all(ITEMS %in% names(d))) return(NULL)
  m <- matrix(sapply(ITEMS, function(c) { v <- num(d[[c]]); if (c %in% REV) 6 - v else v }), ncol = 6)
  n <- rowSums(!is.na(m)); mu <- rowMeans(m, na.rm = TRUE)
  if (mode == "nik") as.numeric(!is.na(mu) & mu >= 3 & n == 6) else ifelse(n >= 5, as.numeric(mu >= 3), NA_real_)
}
sleep <- function(mode) function(d) unname(c("Every Day" = 0, "Nearly Every Day" = 0, "Most Days" = 0, "Sometimes" = 1, "Seldom" = 1, "Never" = 1)[d$OFTN_7HRS_SLEEP])
think <- function(mode) function(d) {
  x <- d[["#DA DFCT THINK"]]; asked <- ave(!is.na(x), d$year, FUN = any); x[is.na(x)] <- "None"
  ifelse(x != "Missing" & asked, as.numeric(x %in% c("10-19 Days", "20+ Days")), NA_real_)
}
# measure = list(function(mode), original forms, all forms carrying the item); forms as list(`12` = ..., `810` = ...)
M <- list(
  "Depressive symptoms" = list(dep, list(`12` = 6, `810` = 2), list(`12` = c(5, 6), `810` = c(2, 4))),
  "Sleep less than 7 hours" = list(sleep, list(`12` = 2, `810` = 2), list(`12` = c(2, 5), `810` = 2)),
  "Satisfied with themselves" = list(agree("SATISFD_W_MYSELF"), list(`12` = 5, `810` = 2), list(`12` = c(2, 5, 6), `810` = 2)),
  "Loneliness" = list(agree("OFTN_FEEL_LONELY"), list(`12` = 5, `810` = 3), list(`12` = 5, `810` = c(1, 3))),
  "Meaninglessness" = list(agree("LIFE_MEANINGLESS"), list(`12` = 6, `810` = 2), list(`12` = c(5, 6), `810` = c(2, 4))),
  "Uselessness" = list(agree("MY_LIFE_NT_USEFL"), list(`12` = 5, `810` = 2), list(`12` = c(2, 5, 6), `810` = c(2, 4))),
  "Not much chance at successful life" = list(agree("PPL_LK_ME_-CHANC"), list(`12` = 5), list(`12` = 5)),
  "Enjoy risk taking" = list(agree("LIKE_RISK_SOME_X"), list(`12` = 2, `810` = 2), list(`12` = c(2, 5, 6), `810` = 1:4)),
  "Difficulty thinking or concentrating" = list(think, list(`12` = 1), list(`12` = 1)))
series <- function(fn, forms) {
  x <- rbindlist(unlist(lapply(names(forms), function(g) lapply(forms[[g]], function(i) {
    d <- load_form(as.numeric(g), i); y <- fn(d); if (is.null(y)) return(NULL)
    d[, .(year, grade, sex, w, y = y)] })), recursive = FALSE))
  x[!is.na(sex) & !is.na(y) & grade %in% c("8th", "10th", "12th"), .(pct = sum(w * y) / sum(w) * 100, n = .N), by = .(year, sex, grade)]
}
r <- rbindlist(lapply(names(M), function(m) rbindlist(lapply(list(c("nik", "nik", 2), c("den_only", "audit", 2), c("audit", "audit", 3)), function(v)
  series(M[[m]][[1]](v[2]), M[[m]][[as.integer(v[3])]])[, `:=`(measure = m, variant = v[1])]))))
# original 2021 rule for depression: 8th/10th 2021 = mean(2020, 2022)
r[measure == "Depressive symptoms" & variant == "nik" & grade %in% c("8th", "10th"),
  pct := ifelse(year == 2021, (pct[year == 2020] + pct[year == 2022]) / 2, pct), by = .(sex, grade)]
# grade average only where every grade carrying the item has data
need <- sapply(M, function(x) if (identical(names(x[[2]]), "12")) 1L else 3L)
avg <- r[, if (.N == need[[measure]]) .(pct = mean(pct)), by = .(measure, variant, sex, year)][, grade := "All grades"]
out <- rbindlist(list(r, avg), fill = TRUE)
fwrite(out, file.path(H, "audit_series.csv")); cat("done", nrow(out), "\n")
