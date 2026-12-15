# By-grade panels (girls and boys) for every MTF measure.
# Writes outputs/us_mtf/graphs_by_grade.pdf and png_by_grade/*.png
# Run from the repository root: Rscript pipelines/us_mtf/plot_by_grade.R
source("config.R"); suppressPackageStartupMessages(library(ggplot2))
OUT <- file.path(OUTPUTS, "us_mtf"); dir.create(file.path(OUT, "png_by_grade"), recursive = TRUE, showWarnings = FALSE)
r <- fread(file.path(PROCESSED, "us_mtf_rates.csv"))[grade != "All grades (mean)"]
COL <- c("8th" = "#257de0", "10th" = "#f47230", "12th" = "#00b894"); SEC <- "#666666"
slug <- function(x) gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", tolower(x)))
plots <- list()
for (m in unique(r$measure)) {
  s <- r[measure == m][, sex := factor(sex, c("Girls", "Boys"))][, grade := factor(grade, names(COL))]
  ymax <- max(s$pct); gap <- ymax * 0.07
  ends <- s[, .SD[year == max(year)], by = .(sex, grade)][order(sex, pct)]
  ends[, ylab := { y <- pct; for (i in seq_along(y)[-1]) if (y[i] - y[i - 1] < gap) y[i] <- y[i - 1] + gap; y }, by = sex]
  note <- paste0("Source: Monitoring the Future student files cleaned by N. Greb; replicated rates.",
    if (m == "Depressive symptoms") " Students skipping an item excluded (corrected Dec 2026); 2021 8th/10th uses the subsample shown all items." else "")
  p <- ggplot(s, aes(year, pct, colour = grade)) +
    annotate("rect", xmin = 2019.5, xmax = 2021.5, ymin = -Inf, ymax = Inf, fill = "#eeeeee") +
    geom_line(linewidth = 0.9) +
    geom_text(data = ends, aes(x = year + 0.8, y = ylab, label = grade), colour = "#191919", hjust = 0, size = 3) +
    facet_wrap(~sex) + scale_colour_manual(values = COL, guide = "none") +
    scale_y_continuous(limits = c(0, ymax * 1.12), expand = c(0, 0)) + scale_x_continuous(limits = c(min(s$year) - 1, 2028), breaks = seq(1975, 2025, 5)) +
    labs(title = sprintf("%s (USA, Monitoring the Future)", m),
         subtitle = sprintf("%s. Weighted, one-year buckets. Grey band = 2020-21.", s$definition[1]),
         x = NULL, y = "Percent of students", caption = note) +
    theme_minimal(base_size = 10) +
    theme(plot.title = element_text(face = "bold", colour = "#191919", size = 13), plot.title.position = "plot",
          plot.subtitle = element_text(colour = SEC), strip.text = element_text(face = "bold", hjust = 0, size = 11),
          panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), panel.grid.major.y = element_line(colour = "#eeeeee"),
          axis.text = element_text(colour = SEC), plot.caption = element_text(colour = SEC, hjust = 0, size = 7.5), plot.caption.position = "plot")
  plots[[m]] <- p
  ggsave(file.path(OUT, "png_by_grade", paste0(slug(m), ".png")), p, width = 11, height = 4.4, dpi = 160, bg = "white")
}
pdf(file.path(OUT, "graphs_by_grade.pdf"), width = 11, height = 4.4); invisible(lapply(plots, print)); invisible(dev.off())
