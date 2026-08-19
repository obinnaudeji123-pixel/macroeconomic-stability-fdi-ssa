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
├── README.md
├── run_analysis.R
├── ssa_app.R
├── macroeconomic-stability-fdi-ssa.Rproj
├── data/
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
    ├── figures/
    └── processed_data/
```

## Run the project

1. Clone or download the repository.
2. Open `macroeconomic-stability-fdi-ssa.Rproj` in RStudio.
3. Open `run_analysis.R` and click **Source**.
4. Open `ssa_app.R` and click **Run App**.

`run_analysis.R` rebuilds the panel dataset, estimates the primary fixed-effects specifications and recreates the saved tables and figures. The IHS comparison is intentionally kept in `diagnostics/` rather than the production pipeline.

## Data

Source: **World Bank World Development Indicators**. The repository includes the raw CSV downloads required to reproduce the analysis without a live API connection.

## Limitations and future extensions

The primary log-based outcome excludes sufficiently negative FDI-per-capita observations, while IHS retains them but is sensitive to outcome scaling in this dataset. Future extensions could examine negative-FDI/disinvestment episodes separately, test additional outcome estimators and investigate heterogeneous effects across countries or periods.

## Author

**Obinna Okey-Udeji**  

