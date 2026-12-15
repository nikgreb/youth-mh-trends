# Methods

## Change table (analysis/change_table.py)
- Baseline: mean of all survey years in the baseline range (MTF 2008-2010; YRBS 2009 and 2011).
- Peak: worst value from 2015 onward (lowest for outcomes where higher is better).
- Improvements started: last year more than 3% (relative) better than the peak, and the peak is not the last year.
- Closest earlier year: the year, from the start of the search range up to the year before the peak, whose rate is closest to the last year.
- If no improvement: change is measured from 2020 (MTF) or 2021 (YRBS) instead of the peak.
- Every setting is in analysis/settings.yaml.

## Monitoring the Future
See the docstring of pipelines/us_mtf/rates.py for forms, items and rules. Audit of December 2026: docs/audits/us_mtf_2026-12/.

## YRBS
CDC combined national high-school file, weighted with `weight`; estimates match CDC's published 2025 tables.
Confidence intervals are not yet computed (would need the stratum and PSU design variables, which the file has).

## Pattern labels (DRAFT)
See analysis/patterns.py. Thresholds await review.
