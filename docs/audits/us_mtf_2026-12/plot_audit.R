# Original vs audit series, average of grades, 2005-2025.
# Run from the repository root after compare.R: Rscript docs/audits/us_mtf_2026-12/plot_audit.R
source("config.R"); suppressPackageStartupMessages(library(ggplot2))
H <- file.path(ROOT, "docs/audits/us_mtf_2026-12")
p <- fread(file.path(H, "audit_year_by_year.csv"))[grade == "All grades" & year >= 2005]
ms <- c("Depressive symptoms", "Meaninglessness", "Enjoy risk taking", "Satisfied with themselves", "Uselessness",
        "Sleep less than 7 hours", "Loneliness", "Not much chance at successful life", "Difficulty thinking or concentrating")
l <- melt(p[measure %in% ms], id.vars = c("measure", "sex", "year"), measure.vars = c("nik", "audit"), variable.name = "method")
l[, `:=`(measure = factor(measure, ms), method = factor(method, c("nik", "audit"), c("Original method (doc)", "Audit method")))]
g <- ggplot(l, aes(year, value, colour = sex, linetype = method, linewidth = method)) + geom_line() +
  facet_wrap(~measure, scales = "free_y", ncol = 3) + expand_limits(y = 0) +
  scale_colour_manual(values = c(Girls = "#f47230", Boys = "#257de0"), name = NULL) +
  scale_linetype_manual(values = c("solid", "22"), name = NULL) + scale_linewidth_manual(values = c(0.9, 0.7), name = NULL) +
  scale_x_continuous(breaks = seq(2005, 2025, 5)) +
  labs(title = "MTF audit: original vs audit series, average of grades, % of students, 2005-2025", x = NULL, y = NULL,
       caption = "Audit method: every form carrying the item pooled, non-responders dropped (depression: 5+ of 6 items answered), 2021 depression uses the real split-sample data. Lines overlap where nothing changed.") +
  theme_minimal(base_size = 9) + theme(legend.position = "top", plot.title = element_text(face = "bold", size = 12), plot.title.position = "plot",
    strip.text = element_text(face = "bold", hjust = 0, size = 10), panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
    plot.caption = element_text(colour = "#666666", hjust = 0, size = 7.5), plot.caption.position = "plot")
ggsave(file.path(H, "audit_comparison.png"), g, width = 13, height = 10, dpi = 150, bg = "white")
ggsave(file.path(H, "audit_comparison.pdf"), g, width = 13, height = 10)
