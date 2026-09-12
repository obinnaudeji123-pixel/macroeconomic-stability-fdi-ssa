# FDI & Macroeconomic Stability in Sub-Saharan Africa

**An interactive analytics project exploring investment flows across 48 economies, 1980–2022.**

Built with World Bank data, two-way fixed-effects analysis and reproducible R workflows, this project examines how inflation and exchange-rate volatility relate to foreign direct investment (FDI) per capita. A live Shiny dashboard lets users explore the data, country trends and regression results.

### [Explore the live dashboard →](https://obinnaokeyudeji.shinyapps.io/macroeconomic-stability-fdi-ssa/)

**Workflow:** Data cleaning → volatility measures → panel modelling → robustness checks → visualisation and dashboard.

## Project at a glance

| Component | Description |
|---|---|
| **Coverage** | 48 Sub-Saharan African countries, 1980–2022 |
| **Focus** | Inflation volatility, exchange-rate volatility and FDI per capita |
| **Analysis** | Country and year fixed effects; standard errors clustered by country |
| **Controls** | Trade openness and log GDP per capita |
| **Validation** | Three volatility measures; IHS outcome sensitivity and common-sample comparisons |
| **Outputs** | Live dashboard, regression tables, figures and processed datasets |
| **Tools** | R, `fixest`, `tidyverse`, `ggplot2`, `modelsummary`, `gt` and Shiny |

## Key findings

- **Exchange-rate volatility is negatively associated with FDI per capita**, with statistically significant estimates across all three baseline volatility measures.
- **Inflation volatility is negative but not statistically significant** across the three baseline specifications.
- **GDP per capita is positively and statistically significantly associated with FDI per capita**; trade openness is positive but not statistically significant.
- **Sample composition matters:** the exchange-rate finding remains significant with an IHS outcome on the same sample, but weakens and loses significance when additional negative-FDI observations are included.

These are **conditional associations, not causal effects**. The outcome transformation and treatment of negative net FDI affect how the results should be interpreted.

## Explore the project

- **Dashboard:** Select countries and variables, adjust the year range, explore time series, view regression results and download processed outputs.
- **Baseline results:** [`outputs/tables/regression_results.html`](outputs/tables/regression_results.html).
- **Sensitivity report:** [`outputs/tables/ihs_robustness_results.html`](outputs/tables/ihs_robustness_results.html).
- **Technical documentation:** [`docs/methodology.md`](docs/methodology.md).

The dashboard is a presentation layer; the analytical pipeline can be run independently from the R scripts.

## Run locally

1. Clone or download the repository.
2. Open `macroeconomic-stability-fdi-ssa.Rproj` in RStudio.
3. Open `run_analysis.R` and click **Source** to rebuild the processed panel, baseline models, tables and figures.
4. Open `ssa_app.R` and click **Run App** to launch the dashboard locally.

The scripts install missing packages from CRAN automatically, requiring internet access for installation. Raw data files are included, so no live World Bank API connection is required.

<details>
<summary><strong>Command-line instructions and sensitivity workflow</strong></summary>

Run these commands from the repository root:

```bash
Rscript --vanilla run_analysis.R
Rscript --vanilla diagnostics/compare_log1p_vs_ihs.R
Rscript -e 'shiny::runApp("ssa_app.R")'
```

The IHS workflow can also be run by opening `diagnostics/compare_log1p_vs_ihs.R` in RStudio and clicking **Source**. It loads the processed panel when available and otherwise rebuilds it from the raw files. Its report separates baseline log1p models, full-available-sample IHS models and common-sample comparisons.

</details>

## Methodology and limitations

The baseline outcome is `log(1 + FDI per capita)`, defined where FDI per capita is greater than `-1`. This excludes sufficiently negative net-FDI observations, which are economically meaningful. IHS sensitivity analysis and common-sample comparisons help distinguish transformation effects from changes in the estimation sample; IHS is also sensitive to outcome scaling in this dataset.

Exchange-rate volatility is constructed from **annual log exchange-rate changes**, avoiding comparisons of raw local-currency-unit scales across countries. Inflation volatility is constructed from annual inflation rates.

| Measure | Exchange-rate volatility | Inflation volatility |
|---|---|---|
| Absolute annual change | Absolute annual log change | Absolute annual change |
| Five-year range | Range of annual log changes | Range of inflation rates |
| Five-year standard deviation | SD of annual log changes | SD of inflation rates |

Baseline exchange-rate coefficients are `-0.343` (significant at 1%), `-0.338` (5%) and `-0.857` (5%), respectively. These correspond to different volatility measures and should not be read as directly comparable effect sizes. Log GDP per capita is significant at 1% in all three baseline models.

See [`docs/methodology.md`](docs/methodology.md) for the full technical discussion. Future extensions could examine disinvestment episodes separately, test alternative outcome estimators and explore differences across countries or periods.

## Data provenance

Source: **World Bank World Development Indicators**. The repository includes the raw CSV downloads used in the analysis.

Source-file update dates are **24 February 2026** for the macroeconomic/FDI data and **13 July 2026** for trade data. These are source update dates, not download dates; exact download dates were not recorded.

<details>
<summary><strong>Repository structure</strong></summary>

```text
macroeconomic-stability-fdi-ssa/
├── README.md
├── run_analysis.R
├── ssa_app.R
├── macroeconomic-stability-fdi-ssa.Rproj
├── data/                   # Raw World Bank CSV files
├── scripts/                # Import, variables, models, tables and graphs
├── diagnostics/            # IHS and common-sample sensitivity workflow
├── docs/methodology.md     # Technical documentation
└── outputs/
    ├── tables/
    ├── figures/
    └── processed_data/
```

</details>

<details>
<summary><strong>Tested software environment</strong></summary>

Successfully reproduced from a clean R session using **R 4.5.2**, with the following principal package versions:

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

These are the tested versions; compatible later versions may also run the project.

</details>

## Author

**Obinna Okey-Udeji**
