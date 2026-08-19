# ============================================================
# 01 — IMPORT AND RESHAPE THE WORLD BANK DATA
# ============================================================

library(tidyverse)

macro_file <- "data/ssa_fdi_dataset.csv"
trade_file <- "data/trade_data.csv"

if (!file.exists(macro_file)) {
  stop("Missing file: data/ssa_fdi_dataset.csv")
}

if (!file.exists(trade_file)) {
  stop("Missing file: data/trade_data.csv")
}

macro_raw <- read_csv(
  macro_file,
  show_col_types = FALSE,
  na = c("", "..", "NA")
)

trade_raw <- read_csv(
  trade_file,
  show_col_types = FALSE,
  na = c("", "..", "NA")
)

# Both downloads use the same World Bank wide format.
wb_raw <- bind_rows(macro_raw, trade_raw)

wb_long <- wb_raw |>
  rename(
    country = `Country Name`,
    iso3 = `Country Code`,
    series_name = `Series Name`,
    series_code = `Series Code`
  ) |>
  filter(!is.na(iso3), !is.na(series_code)) |>
  pivot_longer(
    cols = matches("^\\d{4}"),
    names_to = "year",
    values_to = "value"
  ) |>
  mutate(
    year = readr::parse_number(year),
    value = suppressWarnings(as.numeric(value))
  ) |>
  filter(year >= 1980, year <= 2022)

indicator_names <- c(
  "BX.KLT.DINV.CD.WD" = "fdi",
  "SP.POP.TOTL"       = "population",
  "PA.NUS.FCRF"       = "exrate",
  "FP.CPI.TOTL.ZG"    = "inflation",
  "NY.GDP.PCAP.KD"    = "gdp_pc",
  "NE.EXP.GNFS.ZS"    = "exports_pct_gdp",
  "NE.IMP.GNFS.ZS"    = "imports_pct_gdp"
)

wb_wide <- wb_long |>
  filter(series_code %in% names(indicator_names)) |>
  mutate(variable = recode(series_code, !!!indicator_names)) |>
  select(country, iso3, year, variable, value) |>
  distinct(country, iso3, year, variable, .keep_all = TRUE) |>
  pivot_wider(
    names_from = variable,
    values_from = value
  ) |>
  arrange(iso3, year)
