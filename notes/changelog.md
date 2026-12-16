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
