#!/bin/sh
# Rebuild everything from the raw files. Set paths in paths.local.yaml first.
set -e
cd "$(dirname "$0")"
Rscript pipelines/us_mtf/rates.R
Rscript pipelines/us_yrbs/rates.R
Rscript analysis/combine.R
for s in us_mtf us_yrbs; do Rscript analysis/change_table.R $s > /dev/null; Rscript analysis/patterns.R $s > /dev/null; done
Rscript pipelines/us_mtf/plot_by_grade.R
Rscript pipelines/us_mtf/plot_girls_boys.R
Rscript tests/test_repo.R
