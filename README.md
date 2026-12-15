# Youth mental health trends

Time trends in adolescent mental health and well-being across the Anglosphere, Europe and East Asia,
built from official data so every number can be traced back to its source.

Outcomes are grouped in three levels, all equally important:
- **L1**: fatal suicide
- **L2**: clinical disorders, self-harm and suicidal ideation
- **L3**: well-being

Builds on *Recent MH and WB Youth Trends: Anglosphere* (Greb, Rausch, Twenge and Haidt).

All code is in R (4.3 or later).

## How it is organised

```
catalog/sources.yaml      every source: coverage, level, ages, years, access, build status
catalog/outcomes.yaml     outcome dictionary: id, L1/L2/L3, survey wording
data/raw/<source>/        downloads as received (large files not in git) + MANIFEST.md (URL, date, checksum)
data/manual/us_mtf/       Nik Greb's hand-cleaned MTF files (not in git, read-only)
data/processed/<source>.csv   one tidy file per source, shared layout below
data/combined/trends_long.csv everything stacked
pipelines/<source>/       the R script that turns raw files into the processed file
analysis/change_table.R   the standard change table; rules in analysis/settings.yaml
analysis/patterns.R       pattern labels (DRAFT rules)
outputs/<source>/         change tables, pattern labels, graphs
docs/                     methods, audits, changelog
tests/                    schema checks and "reproduces the published numbers" checks
```

Shared layout of every processed file:

```
country,source_id,outcome_id,level,sex,age_group,year,value,unit,ci_low,ci_high,n,break_flag,notes
```

## Rebuilding

1. Copy `paths.example.yaml` to `paths.local.yaml` and point it at the large raw files.
2. In R: `install.packages(c("data.table", "yaml", "ggplot2", "scales", "testthat"))`
3. `./run_all.sh`

To change a baseline (for example 2010 to 2008-10), edit `analysis/settings.yaml` and rerun.

## Status

| Source | Status |
|---|---|
| Monitoring the Future (US) | done: rates, change table (2008-10 baseline), graphs, audit |
| YRBS (US) | done: rates 1991-2025 from CDC microdata, change table (2009-11 baseline) |
| 42 other sources | listed in `catalog/sources.yaml`, not started |
