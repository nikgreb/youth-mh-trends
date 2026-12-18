# Checks of the Anglosphere doc against the rebuilt numbers

Each section compares a table in "Recent Adolescent Mental Health and Well-Being Trends Across the Anglosphere" with the
same numbers rebuilt here from the raw files. Differences of 0.01 from rounding are not listed.

## CDC suicide rates, ages 10-14 and 15-19 (doc pp. 9-13), checked 18 Dec 2026

Rebuilt: results/us_cdc_suicide/change_table.csv and age_table.csv. Every level (2008-10, 2019, 2020-21, 2022-24, 2024) matches.

| Row | Doc | Rebuilt | Why |
|---|---|---|---|
| Boys 10-14, earlier year with the closest rate to 2024 (2.38) | 2013 (2.32) | 2015 (2.39) | 2015 is closer |
| Boys 15-19, peak | 2020 | 2021 | 2021 (16.14) is higher than 2020 (15.34) |
| Boys 15-19, % change peak to 2024 | -15.5% | -17.7% (from 2021); -13.4% from 2020 | The doc's figure is the change from the 2020-21 average (15.74), not from a single peak year |
| Boys 15-19, abs change peak to 2024 | -2.06 | -2.86 (from 2021) | The doc's figure is from 2020 |
| Girls 10-14, 2020-21 | 2.12 | 2.11 | rounding: (1.93 + 2.30) / 2 = 2.115 |

Age table (2000-09 vs 2019, 2020-21 vs 2024): every row matches to rounding (largest gap 0.01 in a level, 0.1 point in a % change).
The 2000-09 average includes 2000 from CDC WONDER; WISQARS's own data start in 2001.

## CDC ED visits for self-harm, ages 10-14 and 15-19 (doc pp. 14-18), checked 18 Dec 2026

Rebuilt: results/us_cdc_self_harm_ed/change_table.csv and age_table.csv. Every level and % change matches.

| Row | Doc | Rebuilt | Why |
|---|---|---|---|
| Boys 15-19, earlier year with the closest rate to 2024 (263.53) | 2020 (269.06) | 2021 (264.91) | 2021 is closer |
| Girls 10-14, 2022-24 | 587.26 | 587.29 | rounding |
| Female 55-69, 2001-09 average | 48.75 (+29.9% to 2019) | 48.20 (+31.4%) | Not reproduced. WISQARS suppresses some 5-year estimates for 60-64 and 65-69 in 2001-09, and the doc's way of handling those years is unknown. Here a year counts only if all three 5-year groups have an estimate. |

The doc's wider adult bands (25-34, 35-44, 45-54, 55-69) are the simple mean of the 5-year group rates. WISQARS's own estimate for the whole band
(population-weighted) differs by up to about 3 per 100,000; both are in age_table.csv. The doc's statement that "female 10-14 2024 = 543.89" is
consistent with its 2022-24 average of 587: 2022 and 2023 were higher (625.07, 592.90).
