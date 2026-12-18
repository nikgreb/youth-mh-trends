# Youth mental health trends

Time trends in adolescent mental health and well-being across the Anglosphere, Europe and East Asia,
built from official data so every number can be traced back to the file it came from.
It builds on *Recent MH and WB Youth Trends: Anglosphere* (Greb, Rausch, Twenge and Haidt).

Outcomes are grouped in three levels, all equally important:
**L1** fatal suicide · **L2** clinical disorders, self-harm and suicidal ideation · **L3** well-being.

Sources so far: Monitoring the Future (US), the Youth Risk Behavior Survey (US) ONS suicide rates (England and Wales) hospital admissions for self-harm (England), NHS England's children's mental health survey and Statistics Canada suicide rates. The full list of planned
sources is in `notes/sources.yaml`.

## What is in each folder

The work flows from left to right: **raw data → code → clean data → results**.

| Folder | What it holds |
|---|---|
| `data/raw/` | The original files exactly as received, one folder per source, compressed to fit on GitHub. Each folder has a `SOURCE.md` saying where the files came from and when. Nothing here is ever edited. |
| `data/raw/us_mtf/` | Nik's hand-cleaned MTF files: 12th grade forms 1-6 and 8th/10th grade forms 1-4. |
| `data/raw/us_yrbs/` | CDC's national YRBS file, 1991-2025, plus CDC's layout files. |
| `data/raw/us_cdc_suicide/` | CDC suicide deaths and rates by age and sex, 2000-2024 (WISQARS; 2000 from CDC WONDER). |
| `data/raw/us_cdc_self_harm_ed/` | CDC emergency department visits for self-harm by age and sex, 2001-2024 (WISQARS Nonfatal). |
| `data/raw/gbr_ons_suicide/` | ONS's suicide reference tables for England and Wales, 1981-2025. |
| `data/raw/can_statcan_suicide/` | Statistics Canada's deaths-by-cause table, 2000-2024. |
| `data/raw/can_cchs/` | Statistics Canada's Canadian Community Health Survey tables: youth 12-19 (2003-2014) and 12-17 (2015-2022). |
| `data/raw/gbr_mhcyp/` | NHS England's 2023 children's mental health survey tables (probable mental disorder, 2017-2023). |
| `data/raw/gbr_self_harm_admissions/` | OHID Fingertips self-harm admissions, ages 10-24, England, 2011/12-2023/24. |
| `data/clean/` | One tidy table per source, all with the same columns, plus `all_sources.csv` with everything stacked. `us_mtf_by_grade.csv` is the MTF table with each grade separate. |
| `code/` | All the R code (list below). |
| `results/` | The finished tables and graphs, one folder per source. |
| `notes/` | The source list, outcome list (with each outcome's L1/L2/L3 level), methods, the changelog, and `doc_checks.md` (where the Anglosphere doc's numbers match the rebuilt ones and where they don't). |

## The code, in the order it runs

| Script | What it does |
|---|---|
| `code/setup.R` | Loads packages and names the folders. Every other script starts by running it. |
| `code/us_mtf.R` | Reads the raw MTF files and computes weighted percentages by measure, sex, grade and year. |
| `code/us_yrbs.R` | Reads CDC's YRBS file and computes weighted percentages by measure, sex and year. |
| `code/fetch_wisqars.R` | Downloads the CDC WISQARS files again (not run by run_all.R; the downloaded files are kept). |
| `code/us_cdc_suicide.R` | Reads the CDC files and keeps suicide rates by sex and 5-year age group. |
| `code/us_cdc_self_harm_ed.R` | Reads the CDC files and keeps self-harm ED visit rates by sex and 5-year age group. |
| `code/gbr_ons_suicide.R` | Reads the ONS tables and keeps suicide rates for ages 10-14 and 15-19 by sex. |
| `code/gbr_self_harm_admissions.R` | Reads the Fingertips file and keeps England's self-harm admission rates by sex. |
| `code/can_statcan_suicide.R` | Reads the Statistics Canada table and keeps suicide rates for ages 10-14 and 15-19 by sex. |
| `code/can_cchs.R` | Reads the CCHS tables and keeps youth mood and anxiety disorder, self-rated mental health, life satisfaction and stress by sex. |
| `code/gbr_mhcyp.R` | Reads the survey tables and keeps probable mental disorder by age group and sex. |
| `code/gbr_mhcyp_more.R` | Reads more measures from the same survey: loneliness, sleep, self-harm, eating problems and disorders, and pessimism about the future. |
| `code/combine.R` | Stacks every clean table into `data/clean/all_sources.csv`. |
| `code/change_table.R` | Builds the standard change table (baseline, peak, change since baseline, and so on) for one source. |
| `code/settings.yaml` | The change-table rules for each source, such as the baseline years. Change them here, not in the code. |
| `code/patterns.R` | Labels each trend (worsening, plateauing, partial, full or beyond COVID recovery). Draft rules, awaiting review. |
| `code/us_cdc_age_tables.R` | The CDC age-group tables (early 2000s vs 2019, 2020-21 vs 2024), as in the Anglosphere doc. |
| `code/us_mtf_graphs_*.R` | The MTF graphs: girls vs boys, and by grade. |
| `code/graphs_girls_boys.R` | Girls vs boys graphs for the CDC, UK and Canadian sources, one per age group (`Rscript code/graphs_girls_boys.R gbr_ons_suicide`). |
| `code/checks.R` | Checks that the clean tables have the right columns and still reproduce published numbers. |
| `code/run_all.R` | Runs all of the above in order. |

## Rebuilding everything

1. Install R (4.3 or later) and, once: `install.packages(c("data.table", "R.utils", "yaml", "ggplot2", "scales", "testthat", "readxl", "jsonlite"))`
2. From this folder: `Rscript code/run_all.R`

## Columns of every clean table

`country, source_id, outcome_id, level, sex, age_group, year, value, unit, ci_low, ci_high, n, break_flag, notes`

`value` is a percentage of students (unit `pct`) or a rate per 100,000 (unit `per_100k`); `n` is the number of students answering, or of deaths; `level` is L1, L2 or L3.
