# Changelog

## 2026-12-15: repository created (phase 1)
- MTF: corrected depression method (skipped items excluded), real 2021 8th/10th data, 2008-10 baseline change table.
- YRBS: rebuilt from CDC's official combined national file; 2009-11 baseline change table.
- Shared change-table builder, source catalog (44 sources), outcome dictionary, draft pattern rules, tests.

## 2026-12-15: all code rewritten in R
- Every script (pipelines, change table, patterns, graphs, audit, tests) is now R; outputs are identical to the earlier version.
- Audit correction: see docs/audits/us_mtf_2026-12/README.md ("None" answers).

## 2026-12-16: simpler layout
- Five folders: data (raw and clean), code, results, notes. The raw MTF and YRBS files are now in the repository, compressed.
- No local settings file; every script runs from the top folder. Every output is unchanged.

## 2026-12-18: UK suicide rates (ONS)
- England and Wales suicide rates, ages 10-14 and 15-19, by sex, 1981-2025; change table on a 2008-10 baseline; graphs.
- Change tables can now hold several age groups and units other than percentage points.

## 2026-12-18: UK self-harm admissions (OHID Fingertips)
- England, ages 10-24, by sex, 2011/12-2023/24; 2011-13 baseline (no earlier years); 2022/23 on flagged for a recording change.
- One shared girls-vs-boys graph script for the UK sources (code/graphs_girls_boys.R).

## 2026-12-18: Canada suicide rates (Statistics Canada)
- Ages 10-14 and 15-19 by sex, 2000-2024; change table on 2008-10, ending 2023 because 2024 is preliminary.

## 2026-12-18: NHS England children's mental health survey
- Probable mental disorder (SDQ) by age group and sex, 2017 and 2020-2023, with confidence intervals. Data only: no baseline years.
- More MHCYP measures (code/gbr_mhcyp_more.R): loneliness, sleep problems, self-harm, eating problems and disorders, pessimism about the future.

## 2026-12-18: US CDC suicide rates and self-harm ED visits (WISQARS)
- Suicide rates by sex and 5-year age group, 2000-2024 (2001-2024 from WISQARS Fatal, 2000 from CDC WONDER); ED visits for nonfatal self-harm, 2001-2024 (WISQARS Nonfatal).
- Change tables on a 2008-10 baseline to 2024 (peak searched from 2020, as in the Anglosphere doc), age tables (2000-09 or 2001-09 vs 2019; 2020-21 vs 2024), girls/boys graphs.
- Replicates the Anglosphere doc's CDC tables; the few differences are listed in notes/doc_checks.md.

## 2026-12-18: Canadian Community Health Survey (data only)
- Youth mood disorder, anxiety disorder, self-rated mental health, life satisfaction and stress by sex: ages 12-19 for 2003-2014, ages 12-17 for 2015-2022.
- No change table yet: the baseline and how to handle the 2015 and 2022 breaks are open questions for Nik.
