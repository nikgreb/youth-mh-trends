# Girls vs boys, one graph per outcome and age group, in the Anglosphere doc's style, for any source
# whose graph text is set in GRAPHS below. Labels show the change from the baseline in code/settings.yaml.
# Writes results/<source>/graphs.pdf and png/*.png
# Run from the repository top folder: Rscript code/graphs_girls_boys.R gbr_ons_suicide
source("code/setup.R"); suppressPackageStartupMessages(library(ggplot2))
GRAPHS <- list(
  gbr_ons_suicide = list(title = "Suicide Rate (England and Wales, Ages %s)", y = "Deaths per 100,000",
    note = "Suicide deaths per 100,000, by year of registration, England and Wales (residents and non-residents). Grey band = 2010-2015. Source: ONS, Suicides in England and Wales, 2025 registrations.",
    small = c(ages_10_14 = " Based on very few deaths (often under 10 a year per sex), so single years jump around; read the trend, not the year-to-year changes.")),
  gbr_self_harm_admissions = list(title = "Hospital Admissions for Self-Harm (England, Ages %s)", y = "Admissions per 100,000",
    note = "Emergency hospital admissions for intentional self-harm per 100,000, age-standardised, by financial year (2019 = April 2019 to March 2020). Grey band = 2010-2015. From 2022/23 a change in how same day emergency care is recorded may lower the counts, so part of the recent fall is a recording change. Source: OHID Fingertips, indicator 90813.",
    small = c()),
  can_statcan_suicide = list(title = "Suicide Rate (Canada, Ages %s)", y = "Deaths per 100,000",
    note = "Suicide deaths per 100,000, by year of death, Canada. Grey band = 2010-2015. 2024 is preliminary and not shown. Source: Statistics Canada, table 13-10-0392-01.",
    small = c(ages_10_14 = " Based on few deaths (about 10-25 a year per sex), so single years jump around.")),
  us_cdc_suicide = list(title = "Suicide Rate (USA, Ages %s)", y = "Deaths per 100,000",
    note = "Suicide deaths per 100,000, by year of death, United States. Grey band = 2010-2015. Source: CDC WISQARS Fatal Injury Reports (2001-2024) and CDC WONDER (2000), from National Vital Statistics System death certificates.",
    small = c()),
  us_cdc_self_harm_ed = list(title = "Emergency Department Visits for Self-Harm (USA, Ages %s)", y = "Visits per 100,000",
    note = "Nonfatal self-harm injuries treated in hospital emergency departments per 100,000, United States (national estimates from a sample of about 66 hospitals, so single years carry sampling error). Grey band = 2010-2015. Source: CDC WISQARS Nonfatal Injury Reports (NEISS-AIP).",
    small = c()))
src <- commandArgs(TRUE)[1]; G <- GRAPHS[[src]]
S <- read_yaml_utf8(file.path(ROOT, "code", "settings.yaml"))[[src]]; b0 <- S$baseline[1]; b1 <- S$baseline[2]
blab <- if (b0 == b1) b0 else paste0(b0, "-", substr(b1, 3, 4))
OUT <- file.path(RESULTS, src); dir.create(file.path(OUT, "png"), recursive = TRUE, showWarnings = FALSE)
d <- fread(file.path(CLEAN, paste0(src, ".csv")))[sex %in% c("F", "M") & year <= S$last_year & age_group %in% unlist(S$age_group)]   # same last year as the change table
d[, sex := c(F = "Girls", M = "Boys")[sex]]
COL <- c(Girls = "#f47230", Boys = "#257de0"); SEC <- "#666666"
AGES <- setNames(gsub("_", "-", sub("ages_", "", unique(d$age_group))), unique(d$age_group))
plots <- list()
for (a in names(AGES)) {
  s <- d[age_group == a][order(sex, year)]
  ymax <- max(s$value) * 1.15; x_end <- max(s$year)
  ends <- s[, .(y = value[year == x_end], chg = (value[year == x_end] / mean(value[year >= b0 & year <= b1]) - 1) * 100), by = sex][order(y)]
  if (diff(ends$y) < ymax * 0.13) ends$y[2] <- ends$y[1] + ymax * 0.13
  ylim_top <- max(ymax, max(ends$y) + ymax * 0.12)
  ends[, lab := sprintf(paste0("%.0f%% %s since ", blab), abs(chg), ifelse(chg >= 0, "increase", "decrease"))]
  note <- paste0(G$note, if (a %in% names(G$small)) G$small[[a]] else "")
  yrs <- seq(min(s$year), x_end)
  p <- ggplot(s, aes(year, value, colour = sex)) +
    annotate("rect", xmin = 2010, xmax = 2015, ymin = -Inf, ymax = Inf, fill = "#e3e3e3") +
    geom_line(linewidth = 1) +
    geom_text(data = ends, aes(x = x_end + 0.8, y = y + ymax * 0.022, label = sex), hjust = 0, vjust = 0, fontface = "bold", size = 4.2) +
    geom_text(data = ends, aes(x = x_end + 0.8, y = y, label = lab), hjust = 0, vjust = 1, size = 3) +
    scale_colour_manual(values = COL, guide = "none") +
    scale_y_continuous(limits = c(0, ylim_top), expand = c(0, 0)) +
    scale_x_continuous(breaks = yrs, labels = ifelse((yrs - yrs[1]) %% 2 == 0, yrs, ""), expand = expansion(add = 0.5)) +
    coord_cartesian(xlim = c(min(yrs), x_end), clip = "off") +
    labs(title = sprintf(G$title, AGES[[a]]), x = NULL, y = G$y,
         caption = paste(strwrap(note, 175), collapse = "\n")) +
    theme_minimal(base_size = 11) +
    theme(plot.title = element_text(face = "bold", colour = "#444444", size = 13), plot.title.position = "plot",
          panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), panel.grid.major.y = element_line(colour = "#e6e6e6"),
          axis.line = element_line(colour = "#bbbbbb"), axis.ticks.x = element_line(colour = "#bbbbbb"),
          axis.text = element_text(colour = SEC), axis.text.x = element_text(angle = 90, vjust = 0.5, size = 8),
          plot.caption = element_text(colour = SEC, hjust = 0, size = 7.5), plot.caption.position = "plot",
          plot.margin = margin(10, 170, 8, 10))
  plots[[a]] <- p
  ggsave(file.path(OUT, "png", paste0(a, ".png")), p, width = 9, height = 4.6, dpi = 160, bg = "white")
}
pdf(file.path(OUT, "graphs.pdf"), width = 9, height = 4.6); invisible(lapply(plots, print)); invisible(dev.off())
