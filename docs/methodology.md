# Methodology

This document provides the technical methodology behind **Macroeconomic Stability and FDI in Sub-Saharan Africa**. It is intended as a companion to the shorter project README and the underlying R scripts.

## 1. Analytical objective

The project examines the relationship between macroeconomic stability and foreign direct investment (FDI) per capita across Sub-Saharan African economies.

The main research question is:

> **How does macroeconomic stability, measured through inflation and exchange-rate volatility, relate to foreign direct investment per capita in Sub-Saharan Africa?**

The analysis focuses on conditional associations rather than causal effects. The empirical design controls for time-invariant country characteristics and common year shocks, but it does not claim to identify an exogenous causal effect of macroeconomic volatility on FDI.

---

## 2. Data

### Source

The project uses annual data from the **World Bank World Development Indicators (WDI)**.

The raw downloads are stored locally in the repository so that the analytical workflow does not depend on a live API connection.

### Coverage

- **Region:** Sub-Saharan Africa
- **Countries:** 48
- **Period:** 1980–2022
- **Balanced country-year grid:** 2,064 rows before variable-specific missing observations

The panel is not fully observed for every variable and every year. Regression sample sizes are therefore smaller than the full country-year grid.

### World Bank indicators

| Variable | World Bank indicator | Code | Unit |
|---|---|---|---|
| Foreign direct investment | Foreign direct investment, net inflows (BoP, current US$) | `BX.KLT.DINV.CD.WD` | Current US$ |
| Population | Population, total | `SP.POP.TOTL` | Persons |
| Official exchange rate | Official exchange rate | `PA.NUS.FCRF` | Local currency units per US$, period average |
| Inflation | Inflation, consumer prices | `FP.CPI.TOTL.ZG` | Annual % |
| GDP per capita | GDP per capita | `NY.GDP.PCAP.KD` | Constant 2015 US$ |
| Exports | Exports of goods and services | `NE.EXP.GNFS.ZS` | % of GDP |
| Imports | Imports of goods and services | `NE.IMP.GNFS.ZS` | % of GDP |

The project keeps the original World Bank downloads in `data/` and performs the reshaping and variable construction in R.

The macroeconomic and FDI source file reports a World Bank update date of **24 February 2026**, while the trade source file reports **13 July 2026**. These are source update dates; exact download dates were not recorded in the supplied files. The different update vintages do not by themselves invalidate their use in the combined panel.

---

## 3. Data preparation

### Reshaping

The World Bank downloads are supplied in wide format, with one column per year.

`01_import_and_clean.R`:

1. imports the macroeconomic and trade CSV files;
2. stacks the two files because they share the same World Bank structure;
3. reshapes the year columns into a long country-year format;
4. maps World Bank indicator codes to shorter analytical variable names; and
5. reshapes the data into one row per country-year.

The resulting analytical structure is a panel of the form:

```text
country | iso3 | year | fdi | population | exrate | inflation | gdp_pc | exports_pct_gdp | imports_pct_gdp
```

---

## 4. Variable construction

### 4.1 FDI per capita

The dependent variable begins with net FDI inflows in current US dollars and is converted to a per-capita measure:

```text
FDI per capita = FDI net inflows / population
```

This reduces the mechanical influence of country population size and makes FDI values more comparable across economies of different sizes.

### 4.2 Baseline FDI transformation

The regression outcome is:

```text
log(1 + FDI per capita)
```

implemented as:

```r
log_fdi_pc = log1p(
  if_else(
    !is.na(fdi_pc) & fdi_pc > -1,
    fdi_pc,
    NA_real_
  )
)
```

The `log1p()` transformation is numerically equivalent to `log(1 + x)`.

Because net FDI inflows can be negative, the transformation is only defined where:

```text
FDI per capita > -1
```

Observations at or below `-1` are therefore excluded from models using the logged outcome. This is an important sample limitation and is reported explicitly in the processed-data summary.

The transformation should not be interpreted as solving the broader issue of negative net FDI. It preserves the original log-based specification while making the exclusion rule transparent.

In the processed panel, negative net FDI is economically meaningful rather than automatically erroneous. The primary log-based model is therefore complemented by an inverse-hyperbolic-sine (IHS) sensitivity analysis described below.

### 4.3 GDP per capita

GDP per capita is transformed using the natural logarithm:

```text
log GDP per capita = log(GDP per capita)
```

The World Bank series used is GDP per capita in constant 2015 US dollars.

### 4.4 Trade openness

Exports and imports are both downloaded as percentages of GDP.

Trade openness is constructed as:

```text
Trade openness = Exports (% of GDP) + Imports (% of GDP)
```

This corresponds to the conventional trade-to-GDP measure of an economy's exposure to international trade.

---

## 5. Measuring macroeconomic volatility

The project deliberately uses multiple volatility measures because there is no single empirical definition of macroeconomic instability.

Three specifications are estimated.

### 5.1 Absolute annual change

#### Exchange rate

The World Bank exchange-rate series is measured in local currency units per US dollar. Raw numerical exchange-rate levels are not directly comparable across countries because each local currency uses a different unit scale.

The project therefore first converts the exchange-rate level to logs and calculates the annual log change:

```text
Exchange-rate change_t = log(Exchange rate_t) - log(Exchange rate_t-1)
```

The baseline volatility proxy is:

```text
Absolute exchange-rate change_t = |Exchange-rate change_t|
```

This creates a scale-independent measure of annual exchange-rate movement.

#### Inflation

Inflation is already an annual percentage rate.

The annual change is:

```text
Inflation change_t = Inflation_t - Inflation_t-1
```

The baseline inflation-volatility proxy is:

```text
Absolute inflation change_t = |Inflation change_t|
```

### 5.2 Five-year range

The five-year range captures the spread between the highest and lowest values within a rolling five-year window.

For exchange rates, the range is calculated from the **annual log changes**, not from raw local-currency exchange-rate levels:

```text
Exchange-rate range_5yr =
max(annual log changes in window)
-
min(annual log changes in window)
```

For inflation:

```text
Inflation range_5yr =
max(inflation rates in window)
-
min(inflation rates in window)
```

A range is produced only when all five annual observations in the rolling window are available.

### 5.3 Five-year standard deviation

The five-year standard deviation captures dispersion within the rolling window.

For exchange rates:

```text
SD_5yr(annual exchange-rate log changes)
```

For inflation:

```text
SD_5yr(inflation rate)
```

Again, the measure is produced only when all five observations in the window are available.

### Why three measures?

The alternative measures capture different aspects of instability:

- **absolute annual change** focuses on short-run year-to-year movements;
- **five-year range** captures the total spread observed over a medium-term window; and
- **five-year standard deviation** measures dispersion around the window mean.

Comparing the results across specifications helps show whether the empirical relationship depends on the way volatility is operationalised.

---

## 6. Econometric specification

The main regressions are estimated with `fixest::feols()`.

The generic specification is:

```text
log(1 + FDI_per_capita_it)
    = β1 ExchangeRateVolatility_it
    + β2 InflationVolatility_it
    + β3 TradeOpenness_it
    + β4 log(GDPperCapita_it)
    + α_i
    + λ_t
    + u_it
```

where:

- `i` indexes countries;
- `t` indexes years;
- `α_i` represents country fixed effects;
- `λ_t` represents year fixed effects; and
- `u_it` is the regression error.

### Model 1 — Absolute annual change

```text
Exchange-rate volatility = absolute annual log change
Inflation volatility     = absolute annual change
```

### Model 2 — Five-year range

```text
Exchange-rate volatility = rolling five-year range of annual log changes
Inflation volatility     = rolling five-year range of inflation
```

### Model 3 — Five-year standard deviation

```text
Exchange-rate volatility = rolling five-year SD of annual log changes
Inflation volatility     = rolling five-year SD of inflation
```

Each model includes the same control variables and fixed-effects structure.

---

## 7. Why two-way fixed effects?

### Country fixed effects

Country fixed effects control for characteristics that differ across countries but are approximately constant over the sample period.

Examples could include:

- geography;
- long-run institutional characteristics;
- structural features of the economy; and
- other persistent country-specific factors.

The estimator therefore focuses on how changes **within a country over time** are associated with changes in FDI, rather than relying only on cross-country level differences.

### Year fixed effects

Year fixed effects absorb shocks common across countries in a particular year.

Examples could include:

- global financial conditions;
- commodity-cycle shocks;
- worldwide recessions;
- broad changes in investor sentiment; and
- other common international developments.

The combination of country and year fixed effects is therefore referred to as **two-way fixed effects**.

---

## 8. Clustered standard errors

Standard errors are clustered at the **country level**:

```r
cluster = ~iso3
```

This allows regression errors to be heteroskedastic and correlated over time within the same country.

That is particularly relevant for macroeconomic panel data because unobserved shocks affecting one country can persist across multiple years.

The coefficient estimates and the uncertainty around those estimates are separate concepts: clustering changes the estimated standard errors, test statistics and confidence intervals, not the underlying fixed-effects coefficient estimates.

---

## 9. Statistical significance and interpretation

The formatted regression table reports standard errors in parentheses and uses:

```text
*** p < 0.01
 ** p < 0.05
  * p < 0.10
```

Statistical significance is not treated as a substitute for economic interpretation.

The sign, magnitude, robustness across specifications, estimation sample and construction of each variable should all be considered when interpreting a coefficient.

Because the project does not use an explicit causal identification strategy such as an instrument, natural experiment or other exogenous source of variation, the estimates are described as **associations** rather than causal effects.

---

## 10. Missing data and estimation samples

The full country-year grid contains 2,064 rows, but the effective model samples are smaller.

Sample reduction can arise from:

- missing World Bank observations;
- lagged variables;
- rolling five-year volatility windows;
- missing trade-openness observations;
- missing control variables; and
- the domain restriction required by the logged FDI transformation.

The scripts allow `fixest` to use complete observations for each specification and report the resulting model-specific number of observations in the regression table.

Because the rolling five-year specifications require complete five-observation windows, their samples can differ from the baseline annual-change specification.

---

## 11. Outcome-transformation robustness and sample sensitivity

The primary specification retains the original `log(1 + FDI per capita)` outcome, but this transformation cannot accommodate FDI per capita values at or below `-1`. To assess whether the baseline findings are driven purely by this functional-form choice, the project includes a separate diagnostic script:

```text
diagnostics/compare_log1p_vs_ihs.R
```

The diagnostic can be run independently from the repository root and saves its complete report to:

```text
outputs/tables/ihs_robustness_results.html
```

### IHS transformation

The alternative outcome is:

```text
IHS(FDI per capita) = asinh(FDI per capita)
```

Unlike the logarithm, IHS is defined for positive, zero and negative values. It therefore permits economically meaningful negative net-FDI observations to remain in the estimation sample.

### Full-sample IHS comparison

Allowing IHS to use its larger available sample recovers 97 observations in the absolute-annual-change specification and 86 observations in each five-year specification relative to the log-based models.

On this expanded sample, the exchange-rate-volatility coefficients remain negative but lose conventional statistical significance. This shows that inference is sensitive to the additional observations retained by the alternative transformation.

### Common-sample diagnostic

To separate the effect of changing the mathematical transformation from the effect of changing the estimation sample, IHS is also estimated on exactly the same observations used by the log-based models.

On the common sample, the negative exchange-rate-volatility association remains statistically significant across all three volatility specifications. This indicates that the contrast between the baseline and expanded-sample IHS results is driven substantially by **sample composition**, rather than simply by replacing `log1p()` with `asinh()`.

The common-sample exercise is therefore treated as a diagnostic robustness check rather than a competing headline model.

### IHS scale sensitivity

IHS is not invariant to arbitrary rescaling of the dependent variable, especially around zero. This project consistently expresses FDI per capita in current US dollars in both baseline and robustness models. No separate rescaling experiment is included in the reproducible workflow.

For this reason, full-sample IHS is retained as a sensitivity analysis rather than promoted to the primary specification. The primary model and IHS analysis should both be interpreted with their respective limitations in mind.

---

## 12. Descriptive figures

The two project figures plot country-level averages of:

1. exchange-rate volatility against FDI per capita; and
2. inflation volatility against FDI per capita.

A simple fitted line is included for descriptive visualisation only.

These fitted lines are **not** the estimated two-way fixed-effects regressions and should not be interpreted as such.

Zimbabwe and the Democratic Republic of Congo are omitted from the descriptive figures only when their extreme observations would compress the visual scale. They remain in the regression sample whenever the necessary model variables are available.

---

## 13. Interactive dashboard

`ssa_app.R` provides a presentation layer over the verified analytical outputs.

It reads:

```text
outputs/processed_data/ssa_panel_dataset.csv
outputs/tables/regression_results.html
```

rather than replacing the analytical scripts.

The dashboard identifies the regression dependent variable as `log(1 + FDI per capita)`, defined where FDI per capita is greater than `-1`, and displays the units of the underlying country-level series.

Its interpretation guide distinguishes common-sample from full-available-sample IHS results and links to the saved robustness report when that report has been generated.

The dashboard allows users to:

- inspect the model table;
- select countries;
- switch between macroeconomic variables;
- change the displayed year range;
- view country-specific time series;
- inspect searchable underlying values; and
- download processed data and regression outputs.

Changes to the analytical scripts should therefore be followed by rerunning `run_analysis.R` before relaunching the dashboard.

---

## 14. Reproducibility

The repository keeps the original World Bank CSV downloads locally.

The five-stage baseline analysis can be reproduced by:

1. opening the RStudio project file;
2. running `run_analysis.R`;
3. allowing the script to install any missing analysis packages;
4. waiting for all five analytical scripts to execute; and
5. launching `ssa_app.R` after the outputs have been regenerated.

The command-line equivalent for the baseline workflow is:

```bash
Rscript --vanilla run_analysis.R
```

The IHS robustness workflow can be run independently with:

```bash
Rscript --vanilla diagnostics/compare_log1p_vs_ihs.R
```

It loads the saved processed panel when available, rebuilds it from the raw files when necessary, and saves the baseline, full-available-sample IHS and common-sample comparisons in one HTML report.

The project was successfully reproduced from a clean R session with R 4.5.2, `tidyverse` 2.0.0, `slider` 0.3.3, `fixest` 0.14.1, `modelsummary` 2.6.0, `ggrepel` 0.9.8 and `gt` 1.3.0. Dashboard testing used `shiny` 1.14.0, `bslib` 0.10.0, `bsicons` 0.1.2, `DT` 0.34.0 and `htmltools` 0.5.9.

The scripts are separated by function:

```text
01_import_and_clean.R   → import and panel-data construction
02_create_variables.R   → transformations and volatility measures
03_run_models.R         → fixed-effects estimation
04_create_tables.R      → regression-table formatting
05_create_graphs.R      → descriptive visualisation
```

This structure makes the workflow easier to audit, modify and debug without changing unrelated stages of the project.

---

## 15. Limitations

The project has several limitations that should be kept in mind.

### Logged FDI outcome

Net FDI inflows can be negative. The `log(1 + FDI per capita)` transformation therefore excludes observations at or below `-1` per capita. This changes the effective estimation sample and should be considered when generalising the findings. The IHS sensitivity analysis confirms that economically meaningful negative-FDI observations can materially affect inference.

### Alternative outcome transformations

IHS permits zero and negative outcomes but is sensitive to the numerical scaling of the dependent variable. Neither the baseline log-based outcome nor IHS eliminates every modelling trade-off. The project therefore reports the baseline transparently and treats the alternative transformation as sensitivity analysis rather than selecting a specification on the basis of statistical significance.

### Missing observations

World Bank coverage varies across countries, variables and years. The final regression samples are therefore unbalanced.

### Measurement of volatility

Volatility is not directly observed; it is constructed. Results can depend on the selected volatility definition, which is why the project compares three alternative measures.

### Endogeneity

Fixed effects control for important observed and unobserved structure, but they do not eliminate all possible endogeneity. For example, investment flows and macroeconomic conditions can influence one another, and omitted time-varying factors may affect both.

### Cross-country measurement

Macroeconomic indicators can differ in data quality and reporting consistency across countries and time.

### Causal interpretation

The analysis is observational. The results should not be interpreted as proof that a change in inflation or exchange-rate volatility mechanically causes a particular change in FDI.

---

## 16. Scope of the project

The project is designed as an end-to-end empirical analysis rather than a comprehensive model of every determinant of foreign investment in Sub-Saharan Africa.

Its primary objective is to demonstrate how a macroeconomic research question can be translated into:

```text
raw data
→ reproducible data preparation
→ economically motivated variable construction
→ panel-data estimation
→ robustness across alternative measures
→ interpretable tables and figures
→ an interactive analytical interface
```

The underlying R scripts remain the source of truth for the analysis, while the README and Shiny dashboard provide progressively more accessible ways to understand and explore the project.
