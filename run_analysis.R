# ============================================================
# RUN THE COMPLETE SSA INVESTMENT-RISK ANALYSIS
# ============================================================
# Open macroeconomic-stability-fdi-ssa.Rproj in RStudio,
# open this file, and click Source once.
# ============================================================

required_packages <- c(
  "tidyverse",
  "slider",
  "fixest",
  "modelsummary",
  "ggrepel",
  "gt"
)

missing_packages <- required_packages[
  !required_packages %in% rownames(installed.packages())
]

if (length(missing_packages) > 0) {
  message("Installing missing packages: ", paste(missing_packages, collapse = ", "))
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

# Create organised output folders.
dir.create("outputs", showWarnings = FALSE)
dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs/figures", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs/processed_data", showWarnings = FALSE, recursive = TRUE)

message("\n[1/5] Importing and cleaning World Bank data...")
source("scripts/01_import_and_clean.R")

message("[2/5] Creating analysis variables...")
source("scripts/02_create_variables.R")

message("[3/5] Estimating fixed-effects models...")
source("scripts/03_run_models.R")

message("[4/5] Creating regression tables...")
source("scripts/04_create_tables.R")

message("[5/5] Creating figures...")
source("scripts/05_create_graphs.R")

message("\nAnalysis complete.")
message("Regression results are visible in the Console and Viewer.")
message("Saved tables: outputs/tables/")
message("Saved figures: outputs/figures/")
message("Processed data: outputs/processed_data/")
