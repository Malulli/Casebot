# Table 3 + Figure 3: Biofilm % reduction vs control (crystal violet OD570).
# Computed separately per dose run (10^7, 10^8 have different control
# values, not pooled). Extruded conditions excluded from all biofilm
# outputs (decision in brief: fold-recovery ~= 1.0x for Mix A extruded at
# 10^8 vs ~3.0x non-extruded suggests extrusion eliminates the protected
# phage pool).

source("R/01_load_data.R")

build_biofilm_reduction_table <- function(biofilm) {
  controls <- biofilm %>%
    filter(`Sample class` == "Untreated biofilm control") %>%
    select(`Run ID`, control_mean_od = mean_od)

  biofilm %>%
    filter(Extrusion != "Extruded" | is.na(Extrusion)) %>%
    left_join(controls, by = "Run ID") %>%
    mutate(
      pct_reduction_vs_control = (1 - mean_od / control_mean_od) * 100
    ) %>%
    select(Period, `Run ID`, Dose, Mix, `Sample class`, Condition, Extrusion,
           mean_od, sd_od, n_rep, control_mean_od, pct_reduction_vs_control)
}

make_fig3_biofilm_reduction <- function(reduction_tbl) {
  short_class <- c(
    "Control/free phage" = "Free phage",
    "Liposome-only control" = "Liposome-only",
    "Phage liposome treatment" = "Phage-liposome"
  )

  df <- reduction_tbl %>%
    filter(`Sample class` != "Untreated biofilm control") %>%
    mutate(
      dose_label = paste0("Dose ", Dose),
      condition_label = if_else(
        is.na(Mix),
        short_class[`Sample class`],
        paste0(short_class[`Sample class`], " (Mix ", Mix, ")")
      )
    )

  ggplot(df, aes(x = condition_label, y = pct_reduction_vs_control, fill = dose_label)) +
    geom_col(width = 0.6, na.rm = TRUE) +
    geom_hline(yintercept = 0, color = "grey40") +
    geom_text(aes(label = sprintf("%.0f%%", pct_reduction_vs_control)), vjust = -0.4, size = 3.2) +
    facet_wrap(~dose_label, scales = "free_x") +
    scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
    scale_fill_manual(values = c("Dose 10^7" = "#3182BD", "Dose 10^8" = "#9E9AC8")) +
    labs(
      title = "Biofilm biomass % reduction vs untreated control",
      subtitle = "Crystal violet OD570. Non-extruded conditions only; extruded conditions excluded per analysis brief.",
      x = NULL, y = "% reduction vs control", fill = NULL,
      caption = "Control values differ between dose runs (10^7 vs 10^8) -- not pooled; each panel uses its own run's control."
    ) +
    theme_lab() +
    theme(legend.position = "none", axis.text.x = element_text(angle = 20, hjust = 1))
}

if (sys.nframe() == 0) {
  biofilm <- read_raw_biofilm()

  reduction_tbl <- build_biofilm_reduction_table(biofilm)
  write.csv(reduction_tbl, file.path(TABLES_DIR, "03_biofilm_reduction.csv"), row.names = FALSE, na = "")
  message("Wrote ", file.path(TABLES_DIR, "03_biofilm_reduction.csv"), " (", nrow(reduction_tbl), " rows)")

  fig3 <- make_fig3_biofilm_reduction(reduction_tbl)
  ggsave(file.path(FIGURES_DIR, "fig3_biofilm_pct_reduction.png"), fig3, width = 9, height = 5.5, dpi = 300)

  message("Wrote figure 3 to ", FIGURES_DIR)
}
