# ============================================================
# TEMPORARY ROBUSTNESS COMPARISON — LOG1P VS IHS
# ============================================================
#
# PURPOSE:
# Run this AFTER the normal project pipeline has created `wb_model`.
# It does NOT overwrite your existing models, tables, graphs, or app.
#
# Easiest workflow:
#   1. Open the project through the .Rproj file.
#   2. Source run_analysis.R once.
#   3. Open this script and click Source.
#
# The script estimates the SAME three two-way fixed-effects models
# twice:
#   A. Existing log(1 + FDI per capita) outcome
#   B. IHS / asinh(FDI per capita) outcome
#
# Controls, fixed effects, volatility measures, and clustering are
# identical. Only the dependent-variable transformation changes.
# ============================================================

library(fixest)
library(dplyr)


# ------------------------------------------------------------
# 1. CHECK THAT THE EXISTING ANALYSIS DATA IS AVAILABLE
# ------------------------------------------------------------

if (!exists("wb_model")) {
  stop(
    "wb_model does not exist. Source run_analysis.R first, then rerun this comparison script."
  )
}


# ------------------------------------------------------------
# 2. CREATE IHS FDI OUTCOME WITHOUT CHANGING EXISTING VARIABLES
# ------------------------------------------------------------

wb_compare <- wb_model |>
  mutate(
    ihs_fdi_pc = asinh(fdi_pc)
  )


# ------------------------------------------------------------
# 3. EXISTING LOG1P MODELS
# ------------------------------------------------------------

log1p_absolute <- feols(
  log_fdi_pc ~
    abs_exrate_change +
    abs_inflation_change +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_compare,
  cluster = ~iso3
)

log1p_range <- feols(
  log_fdi_pc ~
    exrate_range5 +
    inflation_range5 +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_compare,
  cluster = ~iso3
)

log1p_sd <- feols(
  log_fdi_pc ~
    exrate_sd5 +
    inflation_sd5 +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_compare,
  cluster = ~iso3
)


# ------------------------------------------------------------
# 4. IHS MODELS
# ------------------------------------------------------------

ihs_absolute <- feols(
  ihs_fdi_pc ~
    abs_exrate_change +
    abs_inflation_change +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_compare,
  cluster = ~iso3
)

ihs_range <- feols(
  ihs_fdi_pc ~
    exrate_range5 +
    inflation_range5 +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_compare,
  cluster = ~iso3
)

ihs_sd <- feols(
  ihs_fdi_pc ~
    exrate_sd5 +
    inflation_sd5 +
    trade_open +
    log_gdp_pc |
    iso3 + year,
  data = wb_compare,
  cluster = ~iso3
)


# ------------------------------------------------------------
# 5. DISPLAY LOG1P RESULTS
# ------------------------------------------------------------

cat("\n")
cat("============================================================\n")
cat("A. EXISTING OUTCOME: log(1 + FDI per capita)\n")
cat("============================================================\n\n")

log1p_models <- list(
  "Absolute annual change" = log1p_absolute,
  "Five-year range" = log1p_range,
  "Five-year SD" = log1p_sd
)

print(
  etable(
    log1p_models,
    se.below = TRUE,
    digits = 3,
    fitstat = ~ n + r2 + wr2
  )
)


# ------------------------------------------------------------
# 6. DISPLAY IHS RESULTS
# ------------------------------------------------------------

cat("\n")
cat("============================================================\n")
cat("B. ALTERNATIVE OUTCOME: IHS(FDI per capita)\n")
cat("============================================================\n\n")

ihs_models <- list(
  "Absolute annual change" = ihs_absolute,
  "Five-year range" = ihs_range,
  "Five-year SD" = ihs_sd
)

print(
  etable(
    ihs_models,
    se.below = TRUE,
    digits = 3,
    fitstat = ~ n + r2 + wr2
  )
)


# ------------------------------------------------------------
# 7. SAMPLE RETENTION COMPARISON
# ------------------------------------------------------------

sample_comparison <- data.frame(
  Specification = c(
    "Absolute annual change",
    "Five-year range",
    "Five-year SD"
  ),
  Log1p_N = c(
    nobs(log1p_absolute),
    nobs(log1p_range),
    nobs(log1p_sd)
  ),
  IHS_N = c(
    nobs(ihs_absolute),
    nobs(ihs_range),
    nobs(ihs_sd)
  )
)

sample_comparison$Recovered_with_IHS <-
  sample_comparison$IHS_N - sample_comparison$Log1p_N

cat("\n")
cat("============================================================\n")
cat("C. SAMPLE RETENTION\n")
cat("============================================================\n\n")

print(sample_comparison, row.names = FALSE)


# ------------------------------------------------------------
# 8. BASIC FDI DISTRIBUTION CHECK
# ------------------------------------------------------------

fdi_distribution <- data.frame(
  Category = c(
    "Positive FDI per capita",
    "Exactly zero",
    "Negative FDI per capita",
    "FDI per capita <= -1",
    "Missing FDI per capita"
  ),
  Observations = c(
    sum(wb_compare$fdi_pc > 0, na.rm = TRUE),
    sum(wb_compare$fdi_pc == 0, na.rm = TRUE),
    sum(wb_compare$fdi_pc < 0, na.rm = TRUE),
    sum(wb_compare$fdi_pc <= -1, na.rm = TRUE),
    sum(is.na(wb_compare$fdi_pc))
  )
)

cat("\n")
cat("============================================================\n")
cat("D. FDI PER-CAPITA DISTRIBUTION\n")
cat("============================================================\n\n")

print(fdi_distribution, row.names = FALSE)


cat("\nComparison complete. No existing project files were overwritten.\n")

# ============================================================
# E. COMMON-SAMPLE TEST
# Compare log(1 + FDI per capita) and IHS(FDI per capita)
# using EXACTLY the same observations
# ============================================================

# Model 1: Absolute annual change
common_abs <- wb_compare |>
  filter(
    !is.na(log_fdi_pc),
    !is.na(ihs_fdi_pc),
    !is.na(abs_exrate_change),
    !is.na(abs_inflation_change),
    !is.na(trade_open),
    !is.na(log_gdp_pc)
  )

log_abs_common <- feols(
  log_fdi_pc ~ abs_exrate_change + abs_inflation_change +
    trade_open + log_gdp_pc |
    iso3 + year,
  data = common_abs,
  cluster = ~iso3
)

ihs_abs_common <- feols(
  ihs_fdi_pc ~ abs_exrate_change + abs_inflation_change +
    trade_open + log_gdp_pc |
    iso3 + year,
  data = common_abs,
  cluster = ~iso3
)


# Model 2: Five-year range
common_range <- wb_compare |>
  filter(
    !is.na(log_fdi_pc),
    !is.na(ihs_fdi_pc),
    !is.na(exrate_range5),
    !is.na(inflation_range5),
    !is.na(trade_open),
    !is.na(log_gdp_pc)
  )

log_range_common <- feols(
  log_fdi_pc ~ exrate_range5 + inflation_range5 +
    trade_open + log_gdp_pc |
    iso3 + year,
  data = common_range,
  cluster = ~iso3
)

ihs_range_common <- feols(
  ihs_fdi_pc ~ exrate_range5 + inflation_range5 +
    trade_open + log_gdp_pc |
    iso3 + year,
  data = common_range,
  cluster = ~iso3
)


# Model 3: Five-year standard deviation
common_sd <- wb_compare |>
  filter(
    !is.na(log_fdi_pc),
    !is.na(ihs_fdi_pc),
    !is.na(exrate_sd5),
    !is.na(inflation_sd5),
    !is.na(trade_open),
    !is.na(log_gdp_pc)
  )

log_sd_common <- feols(
  log_fdi_pc ~ exrate_sd5 + inflation_sd5 +
    trade_open + log_gdp_pc |
    iso3 + year,
  data = common_sd,
  cluster = ~iso3
)

ihs_sd_common <- feols(
  ihs_fdi_pc ~ exrate_sd5 + inflation_sd5 +
    trade_open + log_gdp_pc |
    iso3 + year,
  data = common_sd,
  cluster = ~iso3
)


# ============================================================
# PRINT RESULTS
# ============================================================

cat("\n")
cat("============================================================\n")
cat("COMMON-SAMPLE TEST: LOG(1+FDI) VS IHS(FDI)\n")
cat("============================================================\n")

cat("\nA. ABSOLUTE ANNUAL CHANGE\n")
print(etable(log_abs_common, ihs_abs_common))

cat("\nB. FIVE-YEAR RANGE\n")
print(etable(log_range_common, ihs_range_common))

cat("\nC. FIVE-YEAR STANDARD DEVIATION\n")
print(etable(log_sd_common, ihs_sd_common))


# Confirm identical sample sizes
cat("\n============================================================\n")
cat("COMMON-SAMPLE OBSERVATION COUNTS\n")
cat("============================================================\n")

data.frame(
  Specification = c(
    "Absolute annual change",
    "Five-year range",
    "Five-year standard deviation"
  ),
  Common_N = c(
    nobs(log_abs_common),
    nobs(log_range_common),
    nobs(log_sd_common)
  )
) |>
  print()
