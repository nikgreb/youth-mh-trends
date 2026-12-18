# The standard change table, built from any processed file in the shared layout.
# Usage (from the repository root): Rscript code/change_table.R us_mtf
# Writes results/<source>/change_table.csv. All rules are in code/settings.yaml.
source("code/setup.R")

yrs_label <- function(a, b) {
  if (a == b) return(as.character(a))
  if (substr(a, 1, 2) == substr(b, 1, 2) && b - a < 10) paste0(a, "-", substr(b, 3, 4)) else paste0(a, "-", b)
}
sgn <- function(x, d, suffix) paste0(ifelse(round(x, d) >= 0, "+", "-"), formatC(abs(x), format = "f", digits = d), suffix)

change_table <- function(source, settings = NULL, data = NULL) {
  S <- if (is.null(settings)) read_yaml_utf8(file.path(ROOT, "code", "settings.yaml"))[[source]] else settings
  d <- if (is.null(data)) fread(file.path(CLEAN, paste0(source, ".csv"))) else data
  if (length(S$age_group) > 1) {   # one block of rows per age group, with an Age column
    return(rbindlist(lapply(S$age_group, function(a) {
      S1 <- S; S1$age_group <- a
      cbind(Age = a, change_table(source, S1, d))
    })))
  }
  d <- d[age_group == S$age_group]
  b0 <- S$baseline[1]; b1 <- S$baseline[2]; bl <- yrs_label(b0, b1); dec <- S$decimals; last <- S$last_year
  au <- if (is.null(S$abs_unit)) "pp" else S$abs_unit            # unit of the absolute changes
  ad <- if (is.null(S$abs_decimals)) 1 else S$abs_decimals
  rows <- list()
  for (oid in S$order) for (sx in c("F", "M")) {
    s <- d[outcome_id == oid & sex == sx][order(year)]; v <- setNames(s$value, s$year); y <- s$year
    worse <- if (oid %in% S$better_when_higher) -1 else 1
    base <- mean(v[y >= b0 & y <= b1]); y19 <- v[["2019"]]; end <- v[[as.character(last)]]
    rec <- v[y >= S$peak_from]
    pk <- as.integer(names(rec)[if (worse > 0) which.max(rec) else which.min(rec)])
    pv <- v[[as.character(pk)]]
    improved <- pk != last && (end - pv) * worse < 0 && abs(end / pv - 1) > S$improvement_margin
    if (improved) {
      pre <- v[y >= S$closest_from & y <= pk - 1]
      closest <- names(pre)[which.min(abs(pre - end))]
      ref <- pv; started <- sprintf("Yes, %s in %d", if (worse > 0) "peaked" else "troughed", pk)
    } else {
      closest <- "--"; ref <- v[[as.character(S$no_improvement_ref)]]; started <- "No"
    }
    row <- list(outcome_id = oid, Sex = if (sx == "F") "Girls" else "Boys", started, closest,
                sgn((y19 / base - 1) * 100, 1, "%"), sgn((end / ref - 1) * 100, 1, "%"),
                sgn(y19 - base, ad, au), sgn(end - ref, ad, au),
                sgn((end / base - 1) * 100, S$total_change_decimals, "%"),
                formatC(base, format = "f", digits = dec))
    names(row)[3:10] <- c("Improvements started? When?", paste("Earlier year with the closest rate to", last),
                          paste("% change", bl, "to 2019"), paste("% change peak to", last),
                          paste("Abs change", bl, "to 2019"), paste("Abs change peak to", last),
                          paste("% change", bl, "to", last), bl)
    for (lab in names(S$levels)) {
      ab <- S$levels[[lab]]; row[[lab]] <- formatC(mean(v[y >= ab[1] & y <= ab[2]]), format = "f", digits = dec)
    }
    rows[[length(rows) + 1]] <- row
  }
  rbindlist(rows)
}

if (sys.nframe() == 0) {
  src <- commandArgs(TRUE)[1]
  t <- change_table(src)
  dir.create(file.path(RESULTS, src), showWarnings = FALSE, recursive = TRUE)
  fwrite(t, file.path(RESULTS, src, "change_table.csv"))
  print(t)
}
