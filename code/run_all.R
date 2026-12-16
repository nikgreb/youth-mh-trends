# Rebuild everything from the raw files, in order. Run from the repository's top folder:
#   Rscript code/run_all.R
steps <- c("code/us_mtf.R", "code/us_yrbs.R", "code/combine.R",
           "code/change_table.R us_mtf", "code/change_table.R us_yrbs",
           "code/patterns.R us_mtf", "code/patterns.R us_yrbs",
           "code/us_mtf_graphs_by_grade.R", "code/us_mtf_graphs_girls_boys.R", "code/checks.R")
for (s in steps) {
  cat("==>", s, "\n")
  if (system(paste("Rscript", s), ignore.stdout = !grepl("checks", s)) != 0) stop("failed: ", s)
}
