# Girls vs boys, mean of the grades, in the Anglosphere doc's style.
# Writes results/us_mtf/graphs_girls_boys.pdf and png_girls_boys/*.png
# Run from the repository root: Rscript code/us_mtf_graphs_girls_boys.R
source("code/setup.R"); suppressPackageStartupMessages(library(ggplot2))
OUT <- file.path(RESULTS, "us_mtf"); dir.create(file.path(OUT, "png_girls_boys"), recursive = TRUE, showWarnings = FALSE)
r <- fread(file.path(CLEAN, "us_mtf_by_grade.csv"))
COL <- c(Girls = "#f47230", Boys = "#257de0"); SEC <- "#666666"
TITLE <- c("Depressive symptoms" = "Depressive Symptoms", "Sleep less than 7 hours" = "Sleep Less Than 7 Hours Per Day",
  "Satisfied with themselves" = "Satisfied with Themselves", "Loneliness" = "Loneliness", "Meaninglessness" = "Meaninglessness",
  "Uselessness" = "Uselessness", "Not much chance at successful life" = "Not Much Chance at Successful Life",
  "Enjoy risk taking" = "Enjoy Risk Taking", "Difficulty thinking or concentrating" = "Difficulty Thinking or Concentrating")
slug <- function(x) gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", tolower(x)))

plots <- list()
for (m in names(TITLE)) {
  s <- r[measure == m & grade != "All grades (mean)"]
  grades <- intersect(c("8th", "10th", "12th"), unique(s$grade))
  # mean of grades, only in years where every grade that carries the item has data
  avg <- s[, if (.N == length(grades)) .(pct = mean(pct)), by = .(sex, year)][order(sex, year)]
  who <- if (length(grades) > 1) "USA 8th, 10th, and 12th Graders" else "USA 12th Graders"
  ymax <- max(avg$pct * 1.15, 10); x_end <- max(avg$year)
  ends <- avg[, .(y = pct[year == max(year)], chg = (pct[year == max(year)] / pct[year == 2010] - 1) * 100), by = sex][order(y)]
  if (diff(ends$y) < ymax * 0.13) ends$y[2] <- ends$y[1] + ymax * 0.13
  ends[, lab := sprintf("%.0f%% %s since 2010", abs(chg), ifelse(chg >= 0, "increase", "decrease"))]
  note <- paste0(s$definition[1], ". Average of grades; weighted, one-year buckets. Grey band = 2010-2015. Source: Monitoring the Future.",
                 if (m == "Depressive symptoms") " Students skipping an item are excluded (corrected Dec 2026). 2021 8th/10th uses the random subsample shown all six items." else "")
  yrs <- seq(min(avg$year), x_end)
  p <- ggplot(avg, aes(year, pct / 100, colour = sex)) +
    annotate("rect", xmin = 2010, xmax = 2015, ymin = -Inf, ymax = Inf, fill = "#e3e3e3") +
    geom_line(linewidth = 1) +
    geom_text(data = ends, aes(x = x_end + 0.8, y = y / 100 + ymax * 0.022 / 100, label = sex), hjust = 0, vjust = 0, fontface = "bold", size = 4.2) +
    geom_text(data = ends, aes(x = x_end + 0.8, y = y / 100, label = lab), hjust = 0, vjust = 1, size = 3) +
    scale_colour_manual(values = COL, guide = "none") +
    scale_y_continuous(labels = scales::percent_format(accuracy = 1), limits = c(0, ymax / 100), expand = c(0, 0)) +
    scale_x_continuous(breaks = yrs, labels = ifelse((yrs - yrs[1]) %% 2 == 0, yrs, ""), expand = expansion(add = 0.5)) +
    coord_cartesian(xlim = c(min(yrs), x_end), clip = "off") +
    labs(title = sprintf("%s (%s)", TITLE[[m]], who), x = NULL, y = "Percent of U.S. Students", caption = paste(strwrap(note, 175), collapse = "\n")) +
    theme_minimal(base_size = 11) +
    theme(plot.title = element_text(face = "bold", colour = "#444444", size = 13), plot.title.position = "plot",
          panel.grid.major.x = element_blank(), panel.grid.minor = element_blank(), panel.grid.major.y = element_line(colour = "#e6e6e6"),
          axis.line = element_line(colour = "#bbbbbb"), axis.ticks.x = element_line(colour = "#bbbbbb"),
          axis.text = element_text(colour = SEC), axis.text.x = element_text(angle = 90, vjust = 0.5, size = 8),
          plot.caption = element_text(colour = SEC, hjust = 0, size = 7.5), plot.caption.position = "plot",
          plot.margin = margin(10, 150, 8, 10))
  plots[[m]] <- p
  ggsave(file.path(OUT, "png_girls_boys", paste0(slug(m), ".png")), p, width = 9, height = 4.6, dpi = 160, bg = "white")
}
pdf(file.path(OUT, "graphs_girls_boys.pdf"), width = 9, height = 4.6); invisible(lapply(plots, print)); invisible(dev.off())
