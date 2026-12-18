# NHS England MHCYP survey, more measures by age group and sex: loneliness, sleep problems, self-harm,
# eating problems and disorders, and pessimism about the future. Uses the "All <age>" column of each table
# (everyone, whatever their mental health), with 95% confidence intervals.
#
# Input: data/raw/gbr_mhcyp/mhcyp_2023_tab.xlsx (see SOURCE.md there). Output: data/clean/gbr_mhcyp_more.csv.
# Suppressed cells ("u", low reliability) and cells not collected (":") are left out.
# Run from the repository top folder: Rscript code/gbr_mhcyp_more.R
source("code/setup.R"); suppressPackageStartupMessages(library(readxl))
FILE <- file.path(RAW, "gbr_mhcyp", "mhcyp_2023_tab.xlsx")
num <- function(v) suppressWarnings(as.numeric(v))
ff <- function(v) { v[v %in% c("", "\u00a0")] <- NA; for (i in seq_along(v)[-1]) if (is.na(v[i])) v[i] <- v[i - 1]; v }
age_id <- function(a) paste0("ages_", gsub(" to ", "_", sub(" year olds.*", "", trimws(a))))

# One table: rows hold sex blocks (All / Boys / Girls), then optional item headers, then response rows.
# spec: sheet, header rows (0-based as in the sheet: age, year, status; NA if absent), fixed age if no age row,
#       item = start of the item header (NA if none), response = row label to keep, outcome, level.
parse <- function(sp) {
  x <- as.matrix(read_excel(FILE, sheet = sp$sheet, range = "A1:CZ400", col_names = FALSE, .name_repair = "minimal", col_types = "text"))   # fixed range keeps sheet row numbers
  x[is.na(x)] <- ""
  r <- function(i) x[i + 1, ]                                   # sheet rows are counted from 0 below
  ci_start <- which(grepl("^Confidence", r(9)))[1]
  year <- ff(trimws(r(sp$year)))
  age <- if (is.na(sp$age)) rep(sp$fixed_age, ncol(x)) else ff(trimws(r(sp$age)))
  status <- if (is.na(sp$status)) rep("All", ncol(x)) else ff(trimws(r(sp$status)))
  bound <- (if (is.na(sp$status)) sp$year else sp$status) + 2   # the LCL/UCL row
  lu <- trimws(r(bound))
  lab <- trimws(gsub("\u00a0", " ", x[, 1])); base_row <- which(startsWith(lab, "Base") | startsWith(lab, "Source"))[1]
  sex <- NA_character_; item_ok <- is.na(sp$item); out <- list()
  for (i in seq(bound + 1, base_row - 1)) {
    l <- lab[i]
    if (grepl("^All$", l)) { sex <- "All"; item_ok <- is.na(sp$item); if (!isTRUE(sp$sex_rows)) next }
    if (grepl("^(Boys|Young men)", l)) { sex <- "M"; item_ok <- is.na(sp$item); if (!isTRUE(sp$sex_rows)) next }
    if (grepl("^(Girls|Young women)", l)) { sex <- "F"; item_ok <- is.na(sp$item); if (!isTRUE(sp$sex_rows)) next }
    is_header <- nchar(l) > 0 && all(trimws(x[i, 2:(ci_start - 1)]) %in% c("", "\u00a0"))   # item headers have no numbers
    if (!is.na(sp$item) && is_header) item_ok <- startsWith(l, sp$item)
    keep <- if (isTRUE(sp$sex_rows)) !is.na(sex) && l %in% c("All", "Boys/young men", "Girls/young women") else item_ok && l == sp$response
    if (!keep || is.na(sex)) next
    for (j in which(seq_len(ncol(x)) < ci_start & grepl("^All", status) & grepl("^20[0-9]{2}", year))) {
      ci <- which(seq_len(ncol(x)) >= ci_start & age == age[j] & year == year[j] & status == status[j])
      out[[length(out) + 1]] <- data.table(sex = sex, age_group = age_id(age[j]), year = as.integer(substr(year[j], 1, 4)),
        value = num(x[i, j]), ci_low = num(x[i, ci[lu[ci] == "LCL"][1]]), ci_high = num(x[i, ci[lu[ci] == "UCL"][1]]))
    }
  }
  if (!length(out)) return(data.table())
  d <- rbindlist(out)[!is.na(value)]
  d[, `:=`(outcome_id = sp$outcome, level = sp$level, table = sp$sheet)]
}

S <- list(
  list(sheet = "Table 2.1", age = 10, year = 11, status = 12, item = NA, response = "3 or more nights", outcome = "sleep_problems", level = "L3"),
  list(sheet = "Table 2.2a", age = NA, fixed_age = "11 to 16", year = 10, status = 11, item = NA, response = "Often or always", outcome = "loneliness", level = "L3"),
  list(sheet = "Table 2.2b", age = NA, fixed_age = "17 to 22", year = 10, status = 11, item = NA, response = "Often or always", outcome = "loneliness", level = "L3"),
  list(sheet = "Table 2.5a", age = 10, year = 11, status = 12, item = "In the last 4 weeks, child tried", response = "Yes", outcome = "self_harm_past_month", level = "L2"),
  list(sheet = "Table 2.5a", age = 10, year = 11, status = 12, item = "Over the whole of their lifetime", response = "Yes", outcome = "self_harm_lifetime", level = "L2"),
  list(sheet = "Table 2.5b", age = NA, fixed_age = "17 to 24", year = 11, status = 12, item = "In the last 4 weeks, tried", response = "Yes", outcome = "self_harm_past_month", level = "L2"),
  list(sheet = "Table 2.5b", age = NA, fixed_age = "17 to 24", year = 11, status = 12, item = "Over the whole of their lifetime", response = "Yes", outcome = "self_harm_lifetime", level = "L2"),
  list(sheet = "Table 4.6", age = NA, fixed_age = "17 to 23", year = 10, status = 11, item = "Job prospects", response = "Not very/not at all optimistic", outcome = "pessimism_jobs", level = "L3"),
  list(sheet = "Table 4.6", age = NA, fixed_age = "17 to 23", year = 10, status = 11, item = "Having enough money", response = "Not very/not at all optimistic", outcome = "pessimism_money", level = "L3"),
  list(sheet = "Table 4.6", age = NA, fixed_age = "17 to 23", year = 10, status = 11, item = "Having somewhere secure", response = "Not very/not at all optimistic", outcome = "pessimism_housing", level = "L3"),
  list(sheet = "Table 4.6", age = NA, fixed_age = "17 to 23", year = 10, status = 11, item = "Your health", response = "Not very/not at all optimistic", outcome = "pessimism_health", level = "L3"),
  list(sheet = "Table 5.2", age = 10, year = 11, status = NA, item = NA, response = NA, sex_rows = TRUE, outcome = "eating_problems_screen", level = "L2"),
  list(sheet = "Table 5.4", age = 10, year = 11, status = NA, item = NA, response = "Any eating disorder", outcome = "eating_disorder", level = "L2"))

d <- rbindlist(lapply(S, parse))
out <- d[, .(country = "GBR", source_id = "gbr_mhcyp", outcome_id, level, sex, age_group, year, value, unit = "pct",
             ci_low, ci_high, n = NA_integer_, break_flag = 0L, notes = paste0("England; MHCYP 2023 ", table))]
stopifnot(!anyDuplicated(out[, .(outcome_id, sex, age_group, year)]),
          all(is.na(out$ci_low) | (out$ci_low <= out$value & out$value <= out$ci_high)))
fwrite(out[order(outcome_id, age_group, sex, year)], file.path(CLEAN, "gbr_mhcyp_more.csv"))
cat("wrote", nrow(out), "rows\n"); print(out[, .N, by = .(outcome_id, age_group)])
