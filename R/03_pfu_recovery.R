# Table 2 + Figures 1-2: PFU recovery (untreated vs bile-treated), per prep.
# Primary metric is fold-recovery = mean(bile-treated) / mean(untreated).
# EE% is computed alongside for reference only (brief: EE% can be
# nonsensical/negative when untreated > bile-treated, as for LP2).

source("R/01_load_data.R")

# Explicit untreated/bile-treated prep pairs. Built by hand from the
# "Condition" text in Raw_PFU, matching the pairing already used in the
# workbook's own Summary sheet. Mix B extruded has a bile-treated row
# missing from the source data (see README) -- left as NA on purpose.
prep_pairs <- tribble(
  ~prep_label,                          ~run_id,                ~dose,  ~mix, ~extrusion,     ~untreated_condition,   ~bile_condition,
  "Feb 10^9 (LP1)",                     "Feb_PFU_10^9",         "10^9", NA,   NA,             "Total Prep",           "Total Prep (Lysis)",
  "Feb 10^8 (LP2)",                     "Feb_PFU_10^8",         "10^8", NA,   NA,             "Total Prep",           "Total Prep (Lysis)",
  "Feb 10^7 (LP3)",                     "Feb_PFU_10^7",         "10^7", NA,   NA,             "Total Prep",           "Total Prep (Lysis)",
  "Feb 10^6 (LP4)",                     "Feb_PFU_10^6",         "10^6", NA,   NA,             "Total Prep",           "Total Prep (Lysis)",
  "Jun 10^8 Mix A (non-extruded)",      "Jun_PFU_10^8_AB",      "10^8", "A",  "Non-extruded", "Mix A nonextruded",    "A  nonextruded + bile",
  "Jun 10^8 Mix A (extruded)",          "Jun_PFU_10^8_AB",      "10^8", "A",  "Extruded",     "A  extruded",          "A  extruded+bile",
  "Jun 10^8 Mix B (non-extruded)",      "Jun_PFU_10^8_AB",      "10^8", "B",  "Non-extruded", "Mix B nonextruded",    "B nonextruded + bile",
  "Jun 10^8 Mix B (extruded)",          "Jun_PFU_10^8_AB",      "10^8", "B",  "Extruded",     "B  extruded",          NA
)

# Join the pairs table to Raw_PFU twice (once per side) on Run ID + Condition.
join_side <- function(pairs, pfu, condition_col, prefix) {
  side <- pfu %>%
    select(`Run ID`, Condition, mean_pfu, sd_pfu, n_rep, `QC flag`)
  names(side) <- c("run_id", condition_col, paste0(prefix, "_mean"), paste0(prefix, "_sd"),
                    paste0(prefix, "_n"), paste0(prefix, "_qc_flag"))
  left_join(pairs, side, by = c("run_id", condition_col))
}

build_pfu_recovery_table <- function(pfu, pairs = prep_pairs) {
  pairs %>%
    join_side(pfu, "untreated_condition", "untreated") %>%
    join_side(pfu, "bile_condition", "bile") %>%
    mutate(
      fold_recovery = bile_mean / untreated_mean,
      EE_pct = (bile_mean - untreated_mean) / bile_mean * 100,
      is_outlier_flagged = !is.na(bile_qc_flag),
      bile_missing = is.na(bile_condition),
      # Source text says "excluded from mean" -- describes the workbook's
      # own provisional column, not this pipeline, which always averages
      # all 3 replicates per the analysis brief.
      bile_qc_flag = if_else(
        is_outlier_flagged,
        "Outlier: Rep3 ~10x Rep1/Rep2 (CV ~136%). Included in the 3-replicate mean per analysis brief, not excluded or adjusted -- flagged pending verification against source file.",
        NA_character_
      )
    ) %>%
    select(prep_label, run_id, dose, mix, extrusion,
           untreated_mean, untreated_sd, untreated_n,
           bile_mean, bile_sd, bile_n,
           fold_recovery, EE_pct,
           is_outlier_flagged, bile_missing, bile_qc_flag)
}

make_fig1_untreated_vs_bile <- function(recovery_tbl) {
  long <- recovery_tbl %>%
    transmute(
      prep_label,
      Untreated = untreated_mean, Untreated_sd = untreated_sd,
      `Bile-treated` = bile_mean, `Bile-treated_sd` = bile_sd,
      outlier_flag = is_outlier_flagged
    ) %>%
    pivot_longer(c(Untreated, `Bile-treated`), names_to = "condition", values_to = "mean_pfu") %>%
    mutate(
      sd_pfu = if_else(condition == "Untreated", Untreated_sd, `Bile-treated_sd`),
      outlier_flag = outlier_flag & condition == "Bile-treated",
      condition = factor(condition, levels = c("Untreated", "Bile-treated"))
    )

  ggplot(long, aes(x = prep_label, y = mean_pfu, fill = condition)) +
    geom_col(position = position_dodge(width = 0.8), width = 0.7, na.rm = TRUE) +
    geom_errorbar(
      aes(ymin = pmax(mean_pfu - sd_pfu, 1), ymax = mean_pfu + sd_pfu),
      position = position_dodge(width = 0.8), width = 0.25, na.rm = TRUE
    ) +
    geom_text(
      data = filter(long, outlier_flag),
      aes(y = mean_pfu + sd_pfu, label = "*"),
      position = position_dodge(width = 0.8), vjust = -0.3, size = 6, fontface = "bold"
    ) +
    scale_y_log10(labels = label_log(digits = 1)) +
    scale_fill_manual(values = c("Untreated" = "#6BAED6", "Bile-treated" = "#F16913")) +
    labs(
      title = "PFU recovery: untreated vs bile-treated, by prep",
      subtitle = "Log10 scale. Error bars = SD (3 technical replicates).",
      x = NULL, y = "Mean PFU (log10 scale)", fill = NULL,
      caption = paste(
        "* Feb 10^8 (LP2) bile-treated: Rep3 ~10x Rep1/Rep2 (CV ~136%). Included in mean per analysis brief;",
        "flagged pending verification against source file, not excluded or adjusted.",
        sep = "\n"
      )
    ) +
    theme_lab()
}

make_fig2_fold_recovery <- function(recovery_tbl) {
  df <- recovery_tbl %>%
    filter(!bile_missing) %>%
    mutate(extrusion_label = coalesce(extrusion, "N/A (Feb preps)"))

  ggplot(df, aes(x = prep_label, y = fold_recovery, fill = extrusion_label)) +
    geom_col(width = 0.6, na.rm = TRUE) +
    geom_hline(yintercept = 1, linetype = "dashed", color = "grey40") +
    geom_text(
      data = filter(df, is_outlier_flagged),
      aes(y = fold_recovery, label = "*"), vjust = -0.5, size = 6, fontface = "bold"
    ) +
    geom_text(aes(label = sprintf("%.2fx", fold_recovery)), vjust = -1.2, size = 3.2) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
    scale_fill_manual(values = c("Non-extruded" = "#238B45", "Extruded" = "#A1D99B", "N/A (Feb preps)" = "#969696")) +
    labs(
      title = "Fold-recovery ratio by prep (bile-treated / untreated)",
      subtitle = str_wrap("Mix A, 10^8 dose: extruded vs non-extruded shown side by side -- the extrusion-effect comparison.", 75),
      x = NULL, y = "Fold-recovery ratio", fill = "Extrusion",
      caption = paste(
        "Dashed line = 1x (no net recovery). * = includes the flagged LP2 outlier replicate (see Fig. 1).",
        "Mix B extruded has no bile-treated counterpart in source data -- omitted (not zero).",
        sep = "\n"
      )
    ) +
    theme_lab()
}

if (sys.nframe() == 0) {
  pfu <- read_raw_pfu()

  recovery_tbl <- build_pfu_recovery_table(pfu)
  write.csv(recovery_tbl, file.path(TABLES_DIR, "02_pfu_recovery.csv"), row.names = FALSE, na = "")
  message("Wrote ", file.path(TABLES_DIR, "02_pfu_recovery.csv"), " (", nrow(recovery_tbl), " rows)")

  fig1 <- make_fig1_untreated_vs_bile(recovery_tbl)
  ggsave(file.path(FIGURES_DIR, "fig1_pfu_untreated_vs_bile.png"), fig1, width = 9, height = 6, dpi = 300)

  fig2 <- make_fig2_fold_recovery(recovery_tbl)
  ggsave(file.path(FIGURES_DIR, "fig2_fold_recovery_by_prep.png"), fig2, width = 8, height = 5.5, dpi = 300)

  message("Wrote figures 1-2 to ", FIGURES_DIR)
}
