# Rebuild everything from the raw files, in order. Run from the repository's top folder:
#   Rscript code/run_all.R
sources <- c("us_mtf", "us_yrbs", "us_cdc_suicide", "us_cdc_self_harm_ed", "gbr_ons_suicide", "gbr_self_harm_admissions", "can_statcan_suicide")
steps <- c(paste0("code/", c(sources, "gbr_mhcyp", "gbr_mhcyp_more", "can_cchs"), ".R"), "code/combine.R",   # gbr_mhcyp, can_cchs: data only for now
           paste("code/change_table.R", sources), paste("code/patterns.R", sources),
           "code/us_mtf_graphs_by_grade.R", "code/us_mtf_graphs_girls_boys.R",
           "code/us_cdc_age_tables.R",
           paste("code/graphs_girls_boys.R", c("us_cdc_suicide", "us_cdc_self_harm_ed", "gbr_ons_suicide", "gbr_self_harm_admissions", "can_statcan_suicide")),
           "code/checks.R")
for (s in steps) {
  cat("==>", s, "\n")
  if (system(paste("Rscript", s), ignore.stdout = !grepl("checks", s)) != 0) stop("failed: ", s)
}
