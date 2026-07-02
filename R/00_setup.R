# Setup: paths and libraries shared across all scripts.
# Run this (via run_all.R) before any of the numbered analysis scripts.

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(scales)
  library(stringr)
})

DATA_XLSX     <- "data/organized_phage_liposome_raw_data_v2.xlsx"
TABLES_DIR    <- "outputs/tables"
FIGURES_DIR   <- "outputs/figures"

dir.create(TABLES_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(FIGURES_DIR, recursive = TRUE, showWarnings = FALSE)

# Consistent theme for all figures.
theme_lab <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      panel.grid.minor = element_blank(),
      axis.text.x = element_text(angle = 30, hjust = 1),
      plot.caption = element_text(hjust = 0, face = "italic", size = 9)
    )
}
