# Table 1: Sample/condition inventory.
# One row per condition tested (PFU + biofilm), showing n, dose, mix,
# extrusion status, and any QC flag -- the "what exists / what's missing"
# completeness map.

source("R/01_load_data.R")

build_inventory_table <- function(pfu, biofilm) {
  pfu_inv <- pfu %>%
    transmute(
      Assay = "PFU",
      Period, `Run ID`, Dose, Mix, `Prep ID`, Condition,
      `Sample class`, Extrusion,
      n_replicates = n_rep,
      # Source workbook's own QC-flag text says the outlier was "excluded
      # from mean" -- that describes its provisional Mean PFU column, not
      # this analysis, which always averages all 3 replicates per the
      # brief. Rewritten here so the flag matches what this pipeline does.
      `QC flag` = if_else(
        !is.na(`QC flag`),
        "Outlier: Rep3 ~10x Rep1/Rep2 (CV ~136%). Included in the 3-replicate mean per analysis brief, not excluded or adjusted -- flagged pending verification against source file.",
        NA_character_
      )
    )

  biofilm_inv <- biofilm %>%
    transmute(
      Assay = "Biofilm",
      Period, `Run ID`, Dose, Mix, `Prep ID`, Condition,
      `Sample class`, Extrusion,
      n_replicates = n_rep,
      `QC flag` = NA_character_
    )

  inventory <- bind_rows(pfu_inv, biofilm_inv)

  # Known-missing / known-excluded annotations from the analysis brief,
  # layered on top of any row-level QC flag already present.
  inventory <- inventory %>%
    mutate(`QC flag` = case_when(
      Assay == "PFU" & `Prep ID` %in% c("LP4_1", "LP4_2") ~
        paste(coalesce(`QC flag`, ""),
              "No matched free-phage reference (expected per README) -- excluded from free-phage comparisons.") |>
        str_trim(),
      Assay == "PFU" & Condition == "B  extruded" ~
        paste(coalesce(`QC flag`, ""),
              "No bile-treated counterpart -- fold-recovery/EE% not computable, reported as missing.") |>
        str_trim(),
      TRUE ~ `QC flag`
    )) %>%
    mutate(`QC flag` = na_if(`QC flag`, ""))

  inventory
}

if (sys.nframe() == 0) {
  pfu <- read_raw_pfu()
  biofilm <- read_raw_biofilm()
  inventory <- build_inventory_table(pfu, biofilm)
  write.csv(inventory, file.path(TABLES_DIR, "01_sample_inventory.csv"), row.names = FALSE, na = "")
  message("Wrote ", file.path(TABLES_DIR, "01_sample_inventory.csv"), " (", nrow(inventory), " rows)")
}
