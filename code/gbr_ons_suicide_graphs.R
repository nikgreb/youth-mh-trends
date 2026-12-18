# Girls vs boys suicide rates, England and Wales, one graph per age group, in the Anglosphere doc's style.
# Writes results/gbr_ons_suicide/graphs.pdf and png/*.png
# Run from the repository top folder: Rscript code/gbr_ons_suicide_graphs.R
source("code/setup.R"); suppressPackageStartupMessages(library(ggplot2))
OUT <- file.path(RESULTS, "gbr_ons_suicide"); dir.create(file.path(OUT, "png"), recursive = TRUE, showWarnings = FALSE)
d <- fread(file.path(CLEAN, "gbr_ons_suicide.csv"))[sex %in% c("F", "M")]
d[, sex := c(F = "Girls", M = "Boys")[sex]]
COL <- c(Girls = "#f47230", Boys = "#257de0"); SEC <- "#666666"
AGES <- c(ages_10_14 = "10-14", ages_15_19 = "15-19")
plots <- list()
for (a in names(AGES)) {
  s <- d[age_group == a][order(sex, year)]
  ymax <- max(s$value) * 1.15; x_end <- max(s$year)
  ends <- s[, .(y = value[year == x_end], chg = (value[year == x_end] / mean(value[year %in% 2008:2010]) - 1) * 100), by = sex][order(y)]
  if (diff(ends$y) < ymax * 0.13) ends$y[2] <- ends$y[1] + ymax * 0.13
  ylim_top <- max(ymax, max(ends$y) + ymax * 0.12)
  ends[, lab := sprintf("%.0f%% %s since 2008-10", abs(chg), ifelse(chg >= 0, "increase", "decrease"))]
  note <- paste0("Suicide deaths per 100,000, by year of registration, England and Wales (residents and non-residents). Grey band = 2010-2015. Source: ONS, Suicides in England and Wales, 2025 registrations.",
                 if (a == "ages_10_14") " Based on very few deaths (often under 10 a year per sex), so single years jump around; read the trend, not the year-to-year changes." else "")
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
    labs(title = sprintf("Suicide Rate (England and Wales, Ages %s)", AGES[[a]]), x = NULL, y = "Deaths per 100,000",
         caption = paste(strwrap(note, 175), collapse = "\n")) +
    theme_minimal(base_size = 11) +
    theme(plot.title = element_text(face = "bold", colour = "#444444", size = 13), plot.title.position = "plot",
          panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), panel.grid.major.y = element_line(colour = "#e6e6e6"),
          axis.line = element_line(colour = "#bbbbbb"), axis.ticks.x = element_line(colour = "#bbbbbb"),
          axis.text = element_text(colour = SEC), axis.text.x = element_text(angle = 90, vjust = 0.5, size = 8),
          plot.caption = element_text(colour = SEC, hjust = 0, size = 7.5), plot.caption.position = "plot",
          plot.margin = margin(10, 170, 8, 10))
  plots[[a]] <- p
  ggsave(file.path(OUT, "png", paste0("suicide_rate_", a, ".png")), p, width = 9, height = 4.6, dpi = 160, bg = "white")
}
pdf(file.path(OUT, "graphs.pdf"), width = 9, height = 4.6); invisible(lapply(plots, print)); invisible(dev.off())
