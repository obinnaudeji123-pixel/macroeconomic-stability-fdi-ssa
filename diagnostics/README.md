# Diagnostics

`compare_log1p_vs_ihs.R` is a robustness/sensitivity script, not part of the production pipeline.

Run `run_analysis.R` first so that `wb_model` exists, then source the diagnostic script to compare:

- the primary `log(1 + FDI per capita)` models;
- full-sample IHS models;
- sample retention; and
- IHS and log-based models on an identical estimation sample.

The common-sample comparison helps distinguish functional-form sensitivity from sample-composition sensitivity.
