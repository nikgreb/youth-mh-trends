# Compare the audit variants year by year and summarise per measure and sex.
# Run from the repository root after audit_mtf.R: Rscript docs/audits/us_mtf_2026-12/compare.R
source("config.R")
H <- file.path(ROOT, "docs/audits/us_mtf_2026-12")
s <- fread(file.path(H, "audit_series.csv"))
p <- dcast(s, measure + sex + grade + year ~ variant, value.var = "pct")
p[, `:=`(diff_den = den_only - nik, diff_audit = audit - nik)]
fwrite(p, file.path(H, "audit_year_by_year.csv"))
# sanity: nik variant vs the doc's published values (replication_check.csv)
doc <- fread(file.path(H, "replication_check.csv")); a <- p[grade == "All grades"]
periods <- list("2010" = 2010, "2019" = 2019, "2020-21" = 2020:2021, "2023-25" = 2023:2025)
doc[, nik_again := mapply(function(m, sx, pp) a[measure == m & sex == sx & year %in% periods[[pp]], mean(nik)], measure, sex, as.character(period))]
cat("max |nik variant - doc|:", round(max(abs(doc$nik_again - doc$doc)), 3), "\n")
S <- a[order(year), {
  chg <- function(x) (tail(x, 1) / x[year == 2010] - 1) * 100
  pk <- function(x) { k <- year >= 2015; yy <- year[k]; xx <- x[k]
    if (measure %in% c("Satisfied with themselves", "Enjoy risk taking")) yy[which.min(xx)] else yy[which.max(xx)] }
  .(orig_2010 = nik[year == 2010], audit_2010 = audit[year == 2010], orig_2025 = tail(nik, 1), audit_2025 = tail(audit, 1),
    orig_chg = chg(nik), audit_chg = chg(audit), orig_peak = pk(nik), audit_peak = pk(audit),
    max_abs_diff_any_year = max(abs(diff_audit), na.rm = TRUE), mean_abs_diff = mean(abs(diff_audit), na.rm = TRUE),
    den_effect_mean = mean(diff_den, na.rm = TRUE)) }, by = .(measure, sex)]
num <- names(S)[sapply(S, is.numeric)]; S[, (num) := lapply(.SD, round, 2), .SDcols = num]
fwrite(S, file.path(H, "audit_summary.csv")); print(S)
g <- p[grade != "All grades"]; big <- g[abs(diff_audit) > 1]
cat("\ngrade-level year cells with |audit-orig|>1pt:", nrow(big), "of", sum(!is.na(g$diff_audit)), "\n"); print(big[, .N, by = measure])
