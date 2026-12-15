# Static + data check of Nik's R chunks. For each single-variable flag chunk, find
# (a) values present in the data that the case_when does not list (they become NA), and
# (b) per year, the share of the denominator (rows kept by the filters) whose flag is NA,
#     which the R code counts as "not flagged" because total sums all kept rows.
# Files are read the way Nik's code reads them (readr::read_csv: only "" and "NA" are missing).
# Usage (from the repository root): Rscript docs/audits/us_mtf_2026-12/rcode/check_rmd.R "<path to Rmd>"
source("config.R")
FILES <- c(setNames(file.path(MTF_12_DIR, sprintf("12thGrade_Form%d_Cleaned.csv", 1:6)), sprintf("form%d_12th", 1:6)),
           setNames(file.path(MTF_810_DIR, sprintf("8th_10thGrade_Form%d_Cleaned.csv", 1:4)), sprintf("form%d_8th_10th", 1:4)))
cache <- list()
load_form <- function(k) {
  if (is.null(cache[[k]])) {
    d <- fread(FILES[[k]], colClasses = "character", na.strings = c("", "NA"), check.names = FALSE)
    d[, year := as.numeric(YEAR_OF_ADMIN)][year < 100, year := year + 1900]
    d[, w := as.numeric(get(grep("WEIGHT", names(d), value = TRUE)[1]))]
    cache[[k]] <<- d
  }
  cache[[k]]
}
clist <- function(s) regmatches(s, gregexpr('"([^"]*)"', s))[[1]] |> gsub(pattern = '"', replacement = "")
rx <- function(p, s) regmatches(s, gregexpr(p, s, perl = TRUE))[[1]]
out <- list()
for (fn in commandArgs(TRUE)) {
  t <- paste(readLines(fn, warn = FALSE), collapse = "\n")
  st <- c(gregexpr("\n\\w+ <- form\\d_\\w+ %>%", t)[[1]], nchar(t) + 1)
  for (i in seq_len(length(st) - 1)) {
    blk <- substr(t, st[i], st[i + 1] - 1)
    line <- lengths(regmatches(substr(t, 1, st[i]), gregexpr("\n", substr(t, 1, st[i])))) + 1
    m <- regmatches(blk, regexec("^\n(\\w+) <- (form\\d_\\w+)", blk))[[1]]; name <- m[2]; src <- m[3]
    fl <- regmatches(blk, regexec("(\\w+_flag) = case_when\\(([\\s\\S]*?)\n\\s*\\)\\)", blk, perl = TRUE))[[1]]
    row <- list(file = basename(fn), line = line, chunk = name)
    if (!length(fl)) { out[[length(out) + 1]] <- c(row, status = "not auto-checked (multi-item or numeric scale)"); next }
    flag <- fl[2]; body <- fl[3]
    conds <- regmatches(body, gregexpr("`([^`]+)` %in% c\\(([^)]*)\\)\\s*~\\s*(\\S+)", body))[[1]]
    parts <- lapply(conds, function(c) regmatches(c, regexec("`([^`]+)` %in% c\\(([^)]*)\\)\\s*~\\s*(\\S+)", c))[[1]])
    vars <- unique(sapply(parts, `[`, 2))
    if (length(vars) != 1 || grepl("TRUE", body)) { out[[length(out) + 1]] <- c(row, flag = flag, status = "not auto-checked (multi-variable flag)"); next }
    var <- vars
    listed <- unique(unlist(lapply(parts, function(p) clist(p[3]))))
    d <- load_form(src)
    if (!var %in% names(d)) { out[[length(out) + 1]] <- c(row, flag = flag, var = var, status = "VARIABLE NOT IN FILE"); next }
    x <- d
    g <- regmatches(blk, regexec('filter\\(GRADE == "(\\w+)"\\)', blk))[[1]]
    if (length(g)) x <- x[GRADE == g[2]]
    for (f in rx('filter\\(!`[^`]+` %in% (c\\([^)]*\\)|"[^"]*")\\)', blk)) {
      p <- regmatches(f, regexec('`([^`]+)` %in% (.*)\\)$', f))[[1]]
      x <- x[!(get(p[2]) %in% clist(p[3]))]                      # NA %in% c(...) is FALSE, so NA rows are kept
    }
    for (f in rx('filter\\(`[^`]+` %in% (c\\([^)]*\\)|"[^"]*")\\)', blk)) {
      p <- regmatches(f, regexec('`([^`]+)` %in% (.*)\\)$', f))[[1]]
      if (p[2] %in% names(x)) x <- x[get(p[2]) %in% clist(p[3])]
    }
    v <- x[[var]]; ok <- v %in% listed
    unl <- table(ifelse(is.na(v), "<blank>", v)[!ok]); unl <- head(sort(unl, decreasing = TRUE), 4)
    by_year <- x[, .(na_share = sum(w * !(get(var) %in% listed)) / sum(w), asked = mean(get(var) %in% listed)), by = year]
    bad <- by_year[asked > 0.05 & na_share > 0.005][order(-na_share)]
    out[[length(out) + 1]] <- c(row, flag = flag, var = var,
      grade = if (length(g)) g[2] else if (grepl("12th", src)) "12th" else "8th+10th",
      unlisted_values = paste(sprintf("%s: %d", names(unl), as.integer(unl)), collapse = "; "),
      years_affected = nrow(bad),
      worst = paste(sprintf("%d: %.0f%%", as.integer(head(bad$year, 4)), 100 * head(bad$na_share, 4)), collapse = ", "),
      status = if (nrow(bad)) "DENOMINATOR INCLUDES UNFLAGGED ROWS" else "ok")
  }
}
r <- rbindlist(out, fill = TRUE)
fwrite(r, file.path(ROOT, "docs/audits/us_mtf_2026-12/rcode/rmd_chunk_check.csv"))
print(r[, .(line, chunk, var, grade, status, years_affected, worst, unlisted_values)], nrows = 200)
