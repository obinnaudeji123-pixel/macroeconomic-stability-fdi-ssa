# ============================================================
# 03 — ESTIMATE THE PANEL-DATA MODELS
# ============================================================

library(fixest)

# The section after | includes country and year fixed effects.
# cluster = ~iso3 clusters standard errors at country level.

baseline_model <- feols(
  log_fdi_pc ~
    abs_exrate_change +
    abs_inflation_change +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_model,
  cluster = ~iso3
)

range_volatility_model <- feols(
  log_fdi_pc ~
    exrate_range5 +
    inflation_range5 +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_model,
  cluster = ~iso3
)

sd_volatility_model <- feols(
  log_fdi_pc ~
    exrate_sd5 +
    inflation_sd5 +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_model,
  cluster = ~iso3
)

models <- list(
  "Absolute annual change" = baseline_model,
  "Five-year range" = range_volatility_model,
  "Five-year standard deviation" = sd_volatility_model
)

# Display the model comparison in the Console.
print(
  etable(
    models,
    se.below = TRUE,
    digits = 3,
    fitstat = ~ n + r2 + wr2
  )
)

# Display the complete baseline model output in the Console.
print(summary(baseline_model))
