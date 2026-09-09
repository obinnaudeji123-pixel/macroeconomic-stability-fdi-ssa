# ============================================================
# 04 — CREATE AND SAVE REGRESSION TABLES
# ============================================================

library(modelsummary)
library(gt)
library(tibble)

coefficient_labels <- c(
  "abs_exrate_change" = "Exchange-rate volatility (absolute annual change)",
  "abs_inflation_change" = "Inflation volatility (absolute annual change)",
  "exrate_range5" = "Exchange-rate volatility (five-year range)",
  "inflation_range5" = "Inflation volatility (five-year range)",
  "exrate_sd5" = "Exchange-rate volatility (five-year standard deviation)",
  "inflation_sd5" = "Inflation volatility (five-year standard deviation)",
  "trade_open" = "Trade openness (% of GDP)",
  "log_gdp_pc" = "Log GDP per capita"
)

model_details <- tribble(
  ~term, ~`Absolute annual change`, ~`Five-year range`, ~`Five-year standard deviation`,
  "Country fixed effects", "Yes", "Yes", "Yes",
  "Year fixed effects", "Yes", "Yes", "Yes",
  "Standard errors", "Clustered by country", "Clustered by country", "Clustered by country"
)

attr(model_details, "position") <- "gof_start"

regression_table <- modelsummary(
  models,
  coef_map = coefficient_labels,
  estimate = "{estimate}{stars}",
  statistic = "({std.error})",
  fmt = modelsummary::fmt_term(
    abs_inflation_change = modelsummary::fmt_sprintf("%.4e"),
    inflation_range5 = modelsummary::fmt_sprintf("%.4e"),
    inflation_sd5 = modelsummary::fmt_sprintf("%.4e"),
    default = 3
  ),
  stars = c(
    "*" = 0.10,
    "**" = 0.05,
    "***" = 0.01
  ),
  gof_map = data.frame(
    raw = c(
      "nobs",
      "r.squared",
      "r2.within"
    ),
    clean = c(
      "Observations",
      "R-squared",
      "Within R-squared"
    ),
    fmt = c(0, 3, 3)
  ),
  add_rows = model_details,
  output = "gt"
)

# Add the title and subtitle.
regression_table <- gt::tab_header(
  data = regression_table,
  title = "Macroeconomic volatility and foreign direct investment per capita",
  subtitle = "Sub-Saharan Africa, 1980–2022"
)

# Add explanatory notes.
regression_table <- gt::tab_source_note(
  data = regression_table,
  source_note = gt::md(
    paste0(
      "**Notes:** The dependent variable is log(1 + FDI per capita), ",
      "defined for observations where FDI per capita is greater than -1. ",
      "Country and year fixed effects are included. ",
      "Standard errors are clustered at the country level and ",
      "reported in parentheses. Significance levels: ",
      "*** p < 0.01, ** p < 0.05, * p < 0.10."
    )
  )
)

# Adjust table appearance.
regression_table <- gt::tab_options(
  data = regression_table,
  table.font.size = gt::px(13),
  heading.title.font.size = gt::px(17),
  heading.subtitle.font.size = gt::px(13),
  data_row.padding = gt::px(5)
)
# Open the formatted table in RStudio's Viewer pane.
print(regression_table)

# Save a browser-friendly HTML copy.
gt::gtsave(
  regression_table,
  filename = "outputs/tables/regression_results.html"
)
