# Statistics Canada: Canadian Community Health Survey (CCHS) health indicator tables

- 13100096-eng.zip: table 13-10-0096-01 "Health characteristics, annual estimates, inactive" (2015-2022), full CSV download.
  URL: https://www150.statcan.gc.ca/n1/tbl/csv/13100096-eng.zip (table page https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1310009601)
  sha256: b9e2a0ea95e7c7bd03b6740d0d4eccbb508099eb50021a6266412ce62d991c40
- 13100451_canada_ages12_19.csv.gz: the header and every row with GEO "Canada" and age group "12 to 19 years" from table
  13-10-0451-01 "Health indicators, annual estimates, 2003-2014" (full download https://www150.statcan.gc.ca/n1/tbl/csv/13100451-eng.zip,
  141 MB, sha256 a97da20677b30b250d03b94b663d9a13031a71f630e29cd01bb2d4f6cfed78e5). Rows are unchanged; the full file is too big for GitHub.
  Made with: unzip -p 13100451-eng.zip 13100451.csv | awk -F'","' '$2=="Canada" && $4=="12 to 19 years"' (plus the header line), then gzip.
  sha256 of the extract: ecb73363b0b7c68747644bf4fafd4e36b3d60179601b4ab78f6064d5490c0b67
- Downloaded: 2026-12-18
- Note: table 13-10-0905-01 (2015-2025) covers adults 18 and over only, so it has no youth estimates.
- Processing: code/can_cchs.R
- Licence: Statistics Canada Open Licence
