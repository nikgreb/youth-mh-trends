# CDC suicide deaths and rates by age and sex, US

- Files 2001-2024: fatal_suicide_<year>.json, one per year, from CDC WISQARS Fatal Injury Reports (https://wisqars.cdc.gov/explore/fatal/).
  WISQARS has no documented public API; these are the responses to the same requests its Explore page sends
  (POST https://wisqars.cdc.gov/api/fatal-age-sex). The exact requests are in code/fetch_wisqars.R.
  Selections: intent = suicide, all mechanisms, whole US, both sexes, all races and ethnicities, 5-year age groups, one year at a time.
- File 2000: wonder_d76_suicide_2000.xml, from the CDC WONDER API, dataset D76 "Underlying Cause of Death, 1999-2020"
  (https://wonder.cdc.gov/controller/datarequest/D76), injury intent = suicide, by 5-year age group and sex.
  The request sent is wonder_d76_suicide_2000_request.xml. WISQARS's Explore data start in 2001; the Anglosphere doc's
  age tables use a 2000-09 average, so 2000 comes from WONDER. For 2001, WONDER and WISQARS give the same deaths, populations and rates.
- Downloaded: 2026-12-18
- Underlying data: National Vital Statistics System death certificates (NCHS), ICD-10 X60-X84, Y87.0; populations are Census bridged-race / single-race estimates as used by WISQARS.
- sha256 of the 2024 file: 2901f17b3760d231dbbcd2830566da01338725074472fc5dbf7999510910979a; of the WONDER file: 34268cd8a7b87e1f6ca4b8fe3bcc7534ca83c498c57c4106ef2a10c8eb9eefe4
- Processing: code/us_cdc_suicide.R
- Public domain (US government data). WONDER's data use terms (no attempt to identify people; cite NCHS) apply.
