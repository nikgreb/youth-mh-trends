# Schema checks and "reproduces the published numbers" checks.
# Run from the repository root: Rscript code/checks.R
suppressPackageStartupMessages(library(testthat))
source("code/setup.R"); source("code/change_table.R")
OUTCOMES <- read_yaml_utf8("notes/outcomes.yaml")
SOURCES <- sapply(read_yaml_utf8("notes/sources.yaml"), `[[`, "id")
processed <- function(src) fread(file.path(CLEAN, paste0(src, ".csv")))

test_that("processed files follow the shared layout", {
  for (src in c("us_mtf", "us_yrbs", "gbr_ons_suicide", "gbr_self_harm_admissions", "can_statcan_suicide", "gbr_mhcyp", "gbr_mhcyp_more", "us_cdc_suicide", "us_cdc_self_harm_ed", "can_cchs")) {
    d <- processed(src)
    expect_identical(names(d), SHARED_COLUMNS)
    expect_true(all(d$source_id %in% SOURCES))
    expect_true(all(d$outcome_id %in% names(OUTCOMES)))
    lv <- unique(d[, .(outcome_id, level)]); expect_true(all(mapply(function(o, l) OUTCOMES[[o]]$level == l, lv$outcome_id, lv$level)))
    expect_true(all(d$sex %in% c("F", "M", "All")) && all(d$value >= 0 & (d$unit != "pct" | d$value <= 100)))
    expect_false(any(duplicated(d[, .(source_id, outcome_id, sex, age_group, year)])))
  }
})

test_that("YRBS 2025 matches CDC's 2025 summary, Table 47", {
  d <- processed("us_yrbs")[year == 2025]
  cdc <- data.table(outcome_id = rep(c("persistent_sadness", "suicidal_ideation", "suicide_plan", "suicide_attempt"), each = 2),
                    sex = rep(c("F", "M"), 4), cdc = c(43, 24, 18, 11, 15, 10, 8, 5))
  m <- merge(d, cdc, by = c("outcome_id", "sex")); expect_equal(nrow(m), 8); expect_equal(round(m$value), m$cdc)
})

test_that("MTF change table matches the table sent in Dec 2026", {
  t <- change_table("us_mtf")
  g <- t[outcome_id == "depressive_symptoms" & Sex == "Girls"]; b <- t[outcome_id == "depressive_symptoms" & Sex == "Boys"]
  expect_equal(g[["2008-10"]], "16.01"); expect_equal(g[["% change 2008-10 to 2019"]], "+89.0%")
  expect_equal(g[["Abs change 2008-10 to 2019"]], "+14.3pp"); expect_equal(b[["2023-2025"]], "24.44")
  expect_equal(t[outcome_id == "self_satisfaction" & Sex == "Boys"][["Improvements started? When?"]], "No")
})

test_that("YRBS change table uses the 2009-11 baseline", {
  t <- change_table("us_yrbs")
  expect_equal(t[outcome_id == "persistent_sadness" & Sex == "Girls"][["2009-11"]], "34.9")
  expect_equal(t[outcome_id == "suicide_attempt" & Sex == "Boys"][["Improvements started? When?"]], "Yes, peaked in 2019")
})

test_that("CDC tables reproduce the Anglosphere doc's levels", {
  t <- change_table("us_cdc_suicide")
  b <- t[Age == "ages_10_14" & Sex == "Boys"]
  expect_equal(b[["2008-10"]], "1.58"); expect_equal(b[["2019"]], "3.11"); expect_equal(b[["2022-24"]], "2.56")
  expect_equal(b[["% change peak to 2024"]], "-29.8%")
  e <- change_table("us_cdc_self_harm_ed")
  g <- e[Age == "ages_15_19" & Sex == "Girls"]
  expect_equal(g[["2008-10"]], "415.77"); expect_equal(g[["2020-21"]], "722.60"); expect_equal(g[["% change 2008-10 to 2024"]], "+58.1%")
})
