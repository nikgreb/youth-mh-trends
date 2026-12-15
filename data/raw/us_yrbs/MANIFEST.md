# YRBS national raw data

- File: sadc_2025_national.dat (CDC YRBS Combined Datasets, high school, national, 1991-2025)
- URL: https://www.cdc.gov/yrbs/files/sadc_2025/sadc_2025_national.dat
- Layout: 2025-SADC-SAS-Input-Program.sas and 2025-SADC-SAS-Formats-Program.sas (same folder, same URL path)
- Downloaded: 2026-12-15
- sha256 sadc_2025_national.dat: 2366e88a164cd627011325bd4e95768d8c16a1a2c3192b10a05b02cacdb4621d
- Processing: yrbs/yrbs_rates_from_sadc.py (weighted %, variable `weight`, sex 1=female 2=male; qn26-qn29 yes=1)
- Check: 2025 by sex matches CDC 2025 YRBS data summary Table 47 to the integer; 2009 and 2011 match CDC data.cdc.gov dataset svam-8dhg.
