# ============================================================
# 02 — CREATE THE ANALYSIS VARIABLES
# ============================================================

library(tidyverse)
library(slider)

wb_model <- wb_wide |>
  group_by(iso3) |>
  arrange(year, .by_group = TRUE) |>
  mutate(
    # Exports and imports are already percentages of GDP.
    trade_open = exports_pct_gdp + imports_pct_gdp,

    # Foreign direct investment per person.
    fdi_pc = fdi / population,

    # Baseline dependent-variable transformation.
    # log(1 + x) is defined only when x > -1.
    # Mask inadmissible values before applying log1p(). This preserves
    # the exact fdi_pc > -1 sample while avoiding evaluation warnings.
    log_fdi_pc = log1p(
      if_else(
        !is.na(fdi_pc) & fdi_pc > -1,
        fdi_pc,
        NA_real_
      )
    ),

    # GDP per capita is in constant 2015 US$.
    log_gdp_pc = if_else(
      !is.na(gdp_pc) & gdp_pc > 0,
      log(gdp_pc),
      NA_real_
    ),

    # ----------------------------------------------------------
    # Annual volatility proxies
    # ----------------------------------------------------------

    # The World Bank exchange-rate series is LCU per US$.
    # Taking log changes makes movements comparable across
    # currencies with different numerical units.
    log_exrate = if_else(
      !is.na(exrate) & exrate > 0,
      log(exrate),
      NA_real_
    ),

    exrate_change = log_exrate - lag(log_exrate),
    abs_exrate_change = abs(exrate_change),

    inflation_change = inflation - lag(inflation),
    abs_inflation_change = abs(inflation_change),

    # ----------------------------------------------------------
    # Five-year volatility measures
    # ----------------------------------------------------------
    # A value is produced only when all five annual observations
    # in the rolling window are available.

    # Exchange-rate range and SD are calculated from annual
    # log changes, rather than raw LCU/USD levels. This avoids
    # comparing currency-unit scales across countries.
    exrate_range5 = slide_dbl(
      exrate_change,
      ~ if (sum(!is.na(.x)) == 5) max(.x) - min(.x) else NA_real_,
      .before = 4,
      .complete = TRUE
    ),

    exrate_sd5 = slide_dbl(
      exrate_change,
      ~ if (sum(!is.na(.x)) == 5) sd(.x) else NA_real_,
      .before = 4,
      .complete = TRUE
    ),

    # Inflation is already an annual percentage rate, so the
    # rolling range and SD are calculated directly on that rate.
    inflation_range5 = slide_dbl(
      inflation,
      ~ if (sum(!is.na(.x)) == 5) max(.x) - min(.x) else NA_real_,
      .before = 4,
      .complete = TRUE
    ),

    inflation_sd5 = slide_dbl(
      inflation,
      ~ if (sum(!is.na(.x)) == 5) sd(.x) else NA_real_,
      .before = 4,
      .complete = TRUE
    )
  ) |>
  ungroup()

write_csv(
  wb_model,
  "outputs/processed_data/ssa_panel_dataset.csv"
)

sample_summary <- tibble(
  measure = c(
    "Panel rows",
    "Countries",
    "Year coverage",
    "Non-missing FDI per capita",
    "FDI per capita <= 0",
    "FDI per capita <= -1 (excluded from log outcome)",
    "Non-missing trade openness"
  ),
  value = c(
    as.character(nrow(wb_model)),
    as.character(n_distinct(wb_model$iso3)),
    paste0(min(wb_model$year, na.rm = TRUE), "–", max(wb_model$year, na.rm = TRUE)),
    as.character(sum(!is.na(wb_model$fdi_pc))),
    as.character(sum(wb_model$fdi_pc <= 0, na.rm = TRUE)),
    as.character(sum(wb_model$fdi_pc <= -1, na.rm = TRUE)),
    as.character(sum(!is.na(wb_model$trade_open)))
  )
)

print(sample_summary)

write_csv(
  sample_summary,
  "outputs/processed_data/sample_summary.csv"
)
