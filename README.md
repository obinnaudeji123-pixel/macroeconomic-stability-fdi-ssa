# Macroeconomic Stability and FDI in Sub-Saharan Africa

> **A reproducible panel-data analysis of how inflation and exchange-rate volatility relate to foreign direct investment across 48 Sub-Saharan African economies, 1980–2022.**

## Overview

This project combines **World Bank data, two-way fixed-effects econometrics, reproducible R workflows and an interactive Shiny dashboard** to examine whether macroeconomic instability is associated with foreign direct investment (FDI) per capita in Sub-Saharan Africa.

**Research question:** How does macroeconomic stability, measured through inflation and exchange-rate volatility, relate to FDI per capita in Sub-Saharan Africa?

## Project at a glance

| Component | Description |
|---|---|
| **Coverage** | 48 countries, 1980–2022 |
| **Outcome** | `log(1 + FDI per capita)` in the primary specification |
| **Core variables** | Inflation volatility and exchange-rate volatility |
| **Controls** | Trade openness and log GDP per capita |
| **Estimator** | Country and year fixed effects |
| **Inference** | Standard errors clustered by country |
| **Volatility robustness** | Absolute annual change, five-year range, five-year standard deviation |
| **Outcome sensitivity** | IHS transformation and common-sample comparison |
| **Tools** | R, `fixest`, `tidyverse`, `ggplot2`, `modelsummary`, `gt`, Shiny |

## Key findings

- **Exchange-rate volatility is negatively and statistically significantly associated with FDI per capita across all three volatility measures** in the primary specification: absolute annual change (`-0.343***`), five-year range (`-0.338**`) and five-year standard deviation (`-0.857**`).
- **Inflation volatility is negative but not statistically significant** across the three corrected specifications.
- **Log GDP per capita is positive and statistically significant at the 1% level** in all three models; trade openness is positive but not statistically significant.
- The exchange-rate result also survives an **IHS transformation when the estimation sample is held constant**. When IHS is allowed to retain additional negative-FDI observations, however, the estimates weaken and lose statistical significance, indicating sensitivity to sample composition.

> **Interpretation:** These estimates are conditional associations, not causal effects. The project explicitly documents sensitivity to the treatment of economically meaningful negative net-FDI observations.

## Interactive dashboard

**[Launch the live interactive dashboard](https://obinnaokeyudeji.shinyapps.io/macroeconomic-stability-fdi-ssa/)**

`ssa_app.R` provides a Shiny interface for viewing the regression results, selecting countries and variables, adjusting the year range, exploring country-level time series and downloading processed outputs.

The dashboard is a presentation layer; the full analytical pipeline remains independently reproducible from the R scripts.

The regression table and dashboard identify the baseline dependent variable as `log(1 + FDI per capita)`, defined for observations where FDI per capita is greater than `-1`.

## Methodology

Exchange-rate volatility is constructed from **annual log exchange-rate changes**, avoiding direct comparisons of raw local-currency-unit scales across countries. Inflation volatility is constructed from the annual inflation rate.

| Specification | Exchange-rate volatility | Inflation volatility |
|---|---|---|
| **Absolute annual change** | Absolute annual log change | Absolute annual change |
| **Five-year range** | Range of annual log changes | Range of inflation rates |
| **Five-year standard deviation** | SD of annual log changes | SD of inflation rates |

The primary outcome uses `log(1 + FDI per capita)`, which excludes observations where FDI per capita is `<= -1`. Because negative net FDI is economically meaningful, the repository also contains an **IHS outcome sensitivity analysis** and a **common-sample diagnostic** to separate functional-form effects from sample-composition effects.

For the full technical discussion, see [`docs/methodology.md`](docs/methodology.md).

## Project structure

```text
macroeconomic-stability-fdi-ssa/
├── .gitignore
├── README.md
├── run_analysis.R
├── ssa_app.R
├── macroeconomic-stability-fdi-ssa.Rproj
├── data/
│   ├── ssa_fdi_dataset.csv
│   └── trade_data.csv
├── scripts/
│   ├── 01_import_and_clean.R
│   ├── 02_create_variables.R
│   ├── 03_run_models.R
│   ├── 04_create_tables.R
│   └── 05_create_graphs.R
├── diagnostics/
│   ├── README.md
│   └── compare_log1p_vs_ihs.R
├── docs/
│   └── methodology.md
└── outputs/
    ├── tables/
    │   ├── regression_results.html
    │   └── ihs_robustness_results.html
    ├── figures/
    │   ├── exchange_rate_volatility_fdi.png
    │   └── inflation_volatility_fdi.png
    └── processed_data/
        ├── ssa_panel_dataset.csv
        └── sample_summary.csv
```

## Run the project

### Baseline analysis

1. Clone or download the repository.
2. Open `macroeconomic-stability-fdi-ssa.Rproj` in RStudio.
3. Open `run_analysis.R` and click **Source**.

The command-line equivalent, run from the repository root, is:

```bash
Rscript --vanilla run_analysis.R
```

This rebuilds the processed panel, estimates all three baseline fixed-effects specifications, and recreates the regression table and figures.

### IHS robustness analysis

The IHS analysis is an independently executable robustness workflow. From RStudio, open `diagnostics/compare_log1p_vs_ihs.R` and click **Source**, or run:

```bash
Rscript --vanilla diagnostics/compare_log1p_vs_ihs.R
```

The script loads `outputs/processed_data/ssa_panel_dataset.csv` when it exists and otherwise rebuilds the processed panel from the raw files. It saves one complete report to [`outputs/tables/ihs_robustness_results.html`](outputs/tables/ihs_robustness_results.html). The report separates the log1p baseline, full-available-sample IHS models and common-sample comparisons.

### Dashboard

After running the baseline analysis, open `ssa_app.R` in RStudio and click **Run App**, or run:

```bash
Rscript -e 'shiny::runApp("ssa_app.R")'
```

## Tested software environment

The project was successfully reproduced from a clean R session with R 4.5.2 and these principal package versions:

| Package | Version |
|---|---:|
| `tidyverse` | 2.0.0 |
| `slider` | 0.3.3 |
| `fixest` | 0.14.1 |
| `modelsummary` | 2.6.0 |
| `ggrepel` | 0.9.8 |
| `gt` | 1.3.0 |
| `shiny` | 1.14.0 |
| `bslib` | 0.10.0 |
| `bsicons` | 0.1.2 |
| `DT` | 0.34.0 |
| `htmltools` | 0.5.9 |

The scripts install missing packages from CRAN automatically (internet access is needed only for installation). Recording the tested versions makes the reproducible environment explicit; compatible later versions may also run the project.

## Data

Source: **World Bank World Development Indicators**. The repository includes the raw CSV downloads required to reproduce the analysis without a live API connection.

The macroeconomic and FDI source file reports a World Bank update date of **24 February 2026**. The trade source file reports an update date of **13 July 2026**. These are source update dates; exact download dates were not recorded in the supplied files. The different update vintages do not by themselves invalidate their use in the combined panel.

## Limitations and future extensions

The primary log-based outcome excludes sufficiently negative FDI-per-capita observations, while IHS retains them but is sensitive to outcome scaling in this dataset. Future extensions could examine negative-FDI/disinvestment episodes separately, test additional outcome estimators and investigate heterogeneous effects across countries or periods.

## Author

**Obinna Okey-Udeji**  
