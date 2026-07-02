# Runs the full Salphi13 phage-liposome interim analysis end to end.
# Usage: Rscript R/run_all.R   (run from the repository root)
# Outputs: outputs/tables/*.csv, outputs/figures/*.png

source("R/00_setup.R")
source("R/01_load_data.R")
source("R/02_inventory_table.R")
source("R/03_pfu_recovery.R")
source("R/04_biofilm_reduction.R")

pfu <- read_raw_pfu()
biofilm <- read_raw_biofilm()

inventory <- build_inventory_table(pfu, biofilm)
write.csv(inventory, file.path(TABLES_DIR, "01_sample_inventory.csv"), row.names = FALSE, na = "")

recovery_tbl <- build_pfu_recovery_table(pfu)
write.csv(recovery_tbl, file.path(TABLES_DIR, "02_pfu_recovery.csv"), row.names = FALSE, na = "")

fig1 <- make_fig1_untreated_vs_bile(recovery_tbl)
ggsave(file.path(FIGURES_DIR, "fig1_pfu_untreated_vs_bile.png"), fig1, width = 9, height = 6, dpi = 300)

fig2 <- make_fig2_fold_recovery(recovery_tbl)
ggsave(file.path(FIGURES_DIR, "fig2_fold_recovery_by_prep.png"), fig2, width = 8, height = 5.5, dpi = 300)

reduction_tbl <- build_biofilm_reduction_table(biofilm)
write.csv(reduction_tbl, file.path(TABLES_DIR, "03_biofilm_reduction.csv"), row.names = FALSE, na = "")

fig3 <- make_fig3_biofilm_reduction(reduction_tbl)
ggsave(file.path(FIGURES_DIR, "fig3_biofilm_pct_reduction.png"), fig3, width = 9, height = 5.5, dpi = 300)

message("Done. Tables in ", TABLES_DIR, ", figures in ", FIGURES_DIR)
