# Download the raw CDC WISQARS files (fatal suicides and nonfatal self-harm ED visits), one JSON file per year.
# WISQARS has no documented public API; these are the same requests its Explore pages send (wisqars.cdc.gov/api/...).
# Not part of run_all.R: the downloaded files are kept in data/raw, and run_all.R works from them.
# Run from the repository top folder: Rscript code/fetch_wisqars.R
source("code/setup.R")
post <- function(endpoint, body, out) {
  status <- system2("curl", c("-s", "--max-time", "120", "-X", "POST", paste0("https://wisqars.cdc.gov/api/", endpoint),
                              "-H", shQuote("Content-Type: application/json"), "-d", shQuote(body), "-o", shQuote(out)))
  if (status != 0 || !startsWith(readLines(out, n = 1, warn = FALSE), "[")) stop("download failed: ", out)
}
for (y in 2001:2024) {
  # Fatal: intent 2 = suicide, mech 20810 = all mechanisms, whole US (state 00), all races and ethnicities, 5-year age groups.
  post("fatal-age-sex", sprintf('{"parameters":{"agebuttn":"5Yr","c_age1":"0","c_age2":"199","ethnicty":"0","fiveyr1":"0","fiveyr2":"199","groupby1":"AGEGP","intent":"2","mech":"20810","race":"0","sex":"1,2","state":"00","tbi":"0","urbrul":"0","year1":"%d","year2":"%d","ypllage":"65","race_yr":"0"}}', y, y),
       file.path(RAW, "us_cdc_suicide", sprintf("fatal_suicide_%d.json", y)))
  # Nonfatal: intent 2 = self-harm, mech 3000 = all mechanisms, dispositions 1,2,4,5 = all (treated and released, hospitalised, transferred, observed/other).
  post("nonfatal-age-sex", sprintf('{"parameters":{"agebuttn":"5Yr","c_age1":"0","c_age2":"199","disp":"1,2,4,5","fiveyr1":"0","fiveyr2":"199","groupby1":"AGEGP","intent":"2","mech":"3000","racethn":"0","race":"0","ethnicty":"0","sex":"1,2,3","traffic":"0","year1":"%d","year2":"%d"}}', y, y),
       file.path(RAW, "us_cdc_self_harm_ed", sprintf("nonfatal_selfharm_%d.json", y)))
}
