# ============================================================
# OUTCOME ROBUSTNESS COMPARISON — LOG1P VS IHS
# ============================================================
#
# PURPOSE:
# This script can run independently. It loads the saved processed panel
# when `wb_model` is absent and rebuilds that panel from raw data only if
# the saved processed file is unavailable.
#
# Easiest workflow:
#   1. Open the project through the .Rproj file.
#   2. Open this script and click Source.
#      Alternatively run:
#      Rscript diagnostics/compare_log1p_vs_ihs.R
#
# The script estimates the SAME three two-way fixed-effects models
# twice:
#   A. Existing log(1 + FDI per capita) outcome
#   B. IHS / asinh(FDI per capita) outcome
#
# Controls, fixed effects, volatility measures, and clustering are
# identical. Only the dependent-variable transformation changes.
# ============================================================

required_packages <- c(
  "tidyverse",
  "slider",
  "fixest",
  "modelsummary",
  "gt"
)

missing_packages <- required_packages[
  !required_packages %in% rownames(installed.packages())
]

if (length(missing_packages) > 0) {
  message("Installing missing packages: ", paste(missing_packages, collapse = ", "))
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

library(fixest)
library(dplyr)
library(readr)
library(modelsummary)
library(gt)
library(tibble)


# ------------------------------------------------------------
# 1. LOAD AND VALIDATE THE ANALYSIS DATA
# ------------------------------------------------------------

if (!exists("wb_model")) {
  processed_panel_file <- "outputs/processed_data/ssa_panel_dataset.csv"

  if (file.exists(processed_panel_file)) {
    message("Loading processed panel data from ", processed_panel_file)
    wb_model <- read_csv(processed_panel_file, show_col_types = FALSE)
  } else {
    message("Processed panel data not found; rebuilding it from the raw files.")
    dir.create("outputs/processed_data", recursive = TRUE, showWarnings = FALSE)
    source("scripts/01_import_and_clean.R")
    source("scripts/02_create_variables.R")
  }
}

required_columns <- c(
  "country", "iso3", "year", "fdi_pc", "log_fdi_pc",
  "abs_exrate_change", "abs_inflation_change",
  "exrate_range5", "inflation_range5",
  "exrate_sd5", "inflation_sd5", "trade_open", "log_gdp_pc"
)

missing_columns <- setdiff(required_columns, names(wb_model))

if (length(missing_columns) > 0) {
  stop(
    "The analysis data are missing required columns: ",
    paste(missing_columns, collapse = ", ")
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


cat("\nModel comparison complete. Preparing the saved robustness report.\n")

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


# ============================================================
# F. SAVE A SINGLE, CLEARLY LABELLED ROBUSTNESS REPORT
# ============================================================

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

robustness_gof_map <- data.frame(
  raw = c("nobs", "r.squared", "r2.within"),
  clean = c("Observations", "R-squared", "Within R-squared"),
  fmt = c(0, 3, 3)
)

robustness_fmt <- modelsummary::fmt_term(
  abs_inflation_change = modelsummary::fmt_sprintf("%.4e"),
  inflation_range5 = modelsummary::fmt_sprintf("%.4e"),
  inflation_sd5 = modelsummary::fmt_sprintf("%.4e"),
  default = 3
)

make_model_details <- function(model_names) {
  details <- data.frame(
    term = c(
      "Country fixed effects",
      "Year fixed effects",
      "Standard errors"
    ),
    check.names = FALSE
  )

  for (model_name in model_names) {
    details[[model_name]] <- c("Yes", "Yes", "Clustered by country")
  }

  attr(details, "position") <- "gof_start"
  details
}

make_robustness_table <- function(model_list, title, subtitle, note) {
  table <- modelsummary(
    model_list,
    coef_map = coefficient_labels,
    estimate = "{estimate}{stars}",
    statistic = "({std.error})",
    fmt = robustness_fmt,
    stars = c(
      "*" = 0.10,
      "**" = 0.05,
      "***" = 0.01
    ),
    gof_map = robustness_gof_map,
    add_rows = make_model_details(names(model_list)),
    output = "gt"
  )

  table |>
    gt::tab_header(
      title = title,
      subtitle = subtitle
    ) |>
    gt::tab_source_note(
      source_note = gt::md(
        paste0(
          "**Notes:** ", note, " Country and year fixed effects are included. ",
          "Standard errors are clustered at the country level and reported in parentheses. ",
          "Significance levels: *** p < 0.01, ** p < 0.05, * p < 0.10."
        )
      )
    ) |>
    gt::tab_options(
      table.font.size = gt::px(13),
      heading.title.font.size = gt::px(17),
      heading.subtitle.font.size = gt::px(13),
      data_row.padding = gt::px(5)
    )
}

baseline_report_table <- make_robustness_table(
  log1p_models,
  "A. Existing log1p baseline",
  "All three volatility specifications",
  paste0(
    "The dependent variable is log(1 + FDI per capita), defined for observations ",
    "where FDI per capita is greater than -1."
  )
)

full_ihs_report_table <- make_robustness_table(
  ihs_models,
  "B. Full-available-sample IHS robustness",
  "All three volatility specifications",
  paste0(
    "The dependent variable is asinh(FDI per capita), which can retain positive, zero ",
    "and negative observations. These estimates use larger available samples than the ",
    "log1p baseline, so coefficient differences reflect both transformation and sample composition."
  )
)

common_abs_report_table <- make_robustness_table(
  list("Log1p" = log_abs_common, "IHS" = ihs_abs_common),
  "C1. Common-sample comparison",
  "Absolute annual change specification",
  paste0(
    "Both models use the same ", format(nobs(log_abs_common), big.mark = ","),
    " observations. Only the dependent-variable ",
    "transformation changes; coefficient magnitudes remain on different transformed scales."
  )
)

common_range_report_table <- make_robustness_table(
  list("Log1p" = log_range_common, "IHS" = ihs_range_common),
  "C2. Common-sample comparison",
  "Five-year range specification",
  paste0(
    "Both models use the same ", format(nobs(log_range_common), big.mark = ","),
    " observations. Only the dependent-variable ",
    "transformation changes; coefficient magnitudes remain on different transformed scales."
  )
)

common_sd_report_table <- make_robustness_table(
  list("Log1p" = log_sd_common, "IHS" = ihs_sd_common),
  "C3. Common-sample comparison",
  "Five-year standard-deviation specification",
  paste0(
    "Both models use the same ", format(nobs(log_sd_common), big.mark = ","),
    " observations. Only the dependent-variable ",
    "transformation changes; coefficient magnitudes remain on different transformed scales."
  )
)

robustness_output_file <- "outputs/tables/ihs_robustness_results.html"
dir.create(dirname(robustness_output_file), recursive = TRUE, showWarnings = FALSE)

report_sections <- c(
  gt::as_raw_html(baseline_report_table),
  gt::as_raw_html(full_ihs_report_table),
  gt::as_raw_html(common_abs_report_table),
  gt::as_raw_html(common_range_report_table),
  gt::as_raw_html(common_sd_report_table)
)

robustness_html <- paste0(
  "<!doctype html><html lang='en'><head><meta charset='utf-8'>",
  "<meta name='viewport' content='width=device-width, initial-scale=1'>",
  "<title>IHS robustness results</title>",
  "<style>",
  "body{font-family:system-ui,-apple-system,'Segoe UI',sans-serif;margin:0;background:#f5f7f9;color:#111;}",
  "main{max-width:1180px;margin:0 auto;padding:28px 20px 48px;}",
  "h1{font-size:28px;margin:0 0 8px;}p.intro{max-width:900px;line-height:1.5;margin:0 0 24px;}",
  "section{background:white;margin:0 0 26px;padding:18px;border:1px solid #d9d9d9;overflow-x:auto;}",
  "</style></head><body><main>",
  "<h1>Outcome-transformation robustness analysis</h1>",
  "<p class='intro'>This report preserves the log1p baseline and evaluates IHS as a robustness transformation. ",
  "Full-sample IHS models retain additional negative-FDI observations, while the common-sample comparisons ",
  "hold the estimation sample fixed.</p>",
  paste0("<section>", report_sections, "</section>", collapse = ""),
  "</main></body></html>"
)

writeLines(robustness_html, robustness_output_file, useBytes = TRUE)
message("Saved robustness report: ", robustness_output_file)
