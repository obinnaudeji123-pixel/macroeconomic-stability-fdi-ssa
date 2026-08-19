# ============================================================
# 05 — CREATE AND SAVE THE MAIN FIGURES
# ============================================================

library(tidyverse)
library(ggrepel)

# Zimbabwe and DR Congo are excluded only from these descriptive
# plots to prevent extreme observations from obscuring the rest
# of the country-level pattern. They remain in the regressions.
plot_data <- wb_model |>
  filter(!iso3 %in% c("ZWE", "COD"))

project_theme <- theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(size = 17, face = "bold"),
    plot.subtitle = element_text(size = 12),
    plot.caption = element_text(size = 9, hjust = 0),
    axis.title = element_text(size = 12, face = "bold"),
    axis.text = element_text(size = 10),
    panel.grid.minor = element_blank(),
    plot.margin = margin(12, 18, 12, 12)
  )

exchange_rate_plot <- plot_data |>
  group_by(iso3, country) |>
  summarise(
    average_fdi_per_capita = mean(fdi_pc, na.rm = TRUE),
    average_exchange_rate_volatility = mean(abs_exrate_change, na.rm = TRUE),
    .groups = "drop"
  ) |>
  filter(
    is.finite(average_fdi_per_capita),
    is.finite(average_exchange_rate_volatility)
  ) |>
  ggplot(
    aes(
      x = average_exchange_rate_volatility,
      y = average_fdi_per_capita
    )
  ) +
  geom_point(size = 2.8, alpha = 0.75) +
  geom_text(
    aes(label = iso3),
    size = 3,
    check_overlap = TRUE,
    vjust = -0.6
  ) +
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    linewidth = 1.1
  ) +
  labs(
    title = "Exchange-rate volatility and FDI per capita",
    subtitle = "Country-level averages across Sub-Saharan Africa",
    x = "Average absolute annual change in the log exchange rate",
    y = "Average FDI per capita (current US$)",
    caption = paste(
      "Notes: The fitted line is descriptive and does not represent the fixed-effects model.",
      "Zimbabwe and DR Congo are excluded from this figure only for visual clarity."
    )
  ) +
  project_theme

print(exchange_rate_plot)

ggsave(
  "outputs/figures/exchange_rate_volatility_fdi.png",
  exchange_rate_plot,
  width = 11,
  height = 7.5,
  dpi = 300
)

inflation_plot <- plot_data |>
  group_by(iso3, country) |>
  summarise(
    average_fdi_per_capita = mean(fdi_pc, na.rm = TRUE),
    average_inflation_volatility = mean(abs_inflation_change, na.rm = TRUE),
    .groups = "drop"
  ) |>
  filter(
    is.finite(average_fdi_per_capita),
    is.finite(average_inflation_volatility)
  ) |>
  ggplot(
    aes(
      x = average_inflation_volatility,
      y = average_fdi_per_capita
    )
  ) +
  geom_point(size = 2.8, alpha = 0.75) +
  geom_text(
    aes(label = iso3),
    size = 3,
    check_overlap = TRUE,
    vjust = -0.6
  ) +
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    linewidth = 1.1
  ) +
  labs(
    title = "Inflation volatility and FDI per capita",
    subtitle = "Country-level averages across Sub-Saharan Africa",
    x = "Average absolute annual change in inflation",
    y = "Average FDI per capita (current US$)",
    caption = paste(
      "Notes: The fitted line is descriptive and does not represent the fixed-effects model.",
      "Zimbabwe and DR Congo are excluded from this figure only for visual clarity."
    )
  ) +
  project_theme

print(inflation_plot)

ggsave(
  "outputs/figures/inflation_volatility_fdi.png",
  inflation_plot,
  width = 11,
  height = 7.5,
  dpi = 300
)
