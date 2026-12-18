# CDC emergency department visits for nonfatal self-harm, US

- Files: nonfatal_selfharm_<year>.json (5-year age groups) and nonfatal_selfharm_ages<from>_<to>_<year>.json
  (WISQARS custom age ranges 25-34, 35-44, 45-54, 55-69), 2001-2024, from CDC WISQARS Nonfatal Injury Reports
  (https://wisqars.cdc.gov/explore/nonfatal/). No documented public API; these are the responses to the same requests its
  Explore page sends (POST https://wisqars.cdc.gov/api/nonfatal-age-sex). Exact requests: code/fetch_wisqars.R
  (the custom-range requests use agebuttn "custom" with c_age1/c_age2).
  Selections: intent = self-harm, all mechanisms, all dispositions (treated and released, hospitalised, transferred, observed), both sexes.
- Downloaded: 2026-12-18
- Underlying data: NEISS-AIP (National Electronic Injury Surveillance System - All Injury Program), a national probability sample of
  about 66 hospital emergency departments; WISQARS gives the national estimate, its 95% interval, the coefficient of variation and the
  number of sample cases. Estimates with fewer than 20 cases or a CV over 30% are flagged as unstable.
- sha256 of the 2024 file: 614fdb6ed803d0e0a118734f58d420c008868b84fd39ff9660ee5d752095e340
- Processing: code/us_cdc_self_harm_ed.R, code/us_cdc_age_tables.R
- Public domain (US government data).
