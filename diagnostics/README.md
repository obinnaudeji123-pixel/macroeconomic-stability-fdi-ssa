# Diagnostics

`compare_log1p_vs_ihs.R` is an independently executable robustness and sensitivity workflow. It preserves the log1p models as the baseline and uses IHS only as an alternative outcome transformation.

From the repository root, run:

```bash
Rscript --vanilla diagnostics/compare_log1p_vs_ihs.R
```

If `wb_model` is not already available, the script loads `outputs/processed_data/ssa_panel_dataset.csv`. If that file is also unavailable, it creates the required output directory and rebuilds the processed panel from the raw data. The script compares:

- the primary `log(1 + FDI per capita)` models;
- full-sample IHS models;
- sample retention; and
- IHS and log-based models on an identical estimation sample.

The common-sample comparison helps distinguish functional-form sensitivity from sample-composition sensitivity.

The complete saved report is written to:

```text
outputs/tables/ihs_robustness_results.html
```

The full-available-sample IHS models retain additional observations and should not be treated as directly sample-comparable with the baseline. The saved report therefore presents those results separately from the common-sample comparisons.
