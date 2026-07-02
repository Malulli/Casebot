# Salphi13 phage-liposome: interim analysis summary

*Interim, self-informing analysis for lab-group review — not a polished report.
Regenerate anytime with `Rscript R/run_all.R` from the repo root.*

Source: `data/organized_phage_liposome_raw_data_v2.xlsx`
(sheets `Raw_PFU`, `Raw_Biofilm`; `README` sheet documents provenance).

## What this covers

Two linked assays for cationic liposome-encapsulated Salphi13 phage against
Salmonella biofilms:

1. **PFU recovery** — does bile/lysis treatment release more phage than an
   untreated prep contains freely? (encapsulation signal)
2. **Crystal violet biofilm biomass (OD570)** — do the phage-liposome preps
   reduce biofilm relative to untreated control?

## Stats approach

Triplicates in this dataset are very likely **technical replicates** (same
prep read three times), not independent biological replicates — this has
not yet been confirmed against the original lab records. Until it is, all
outputs use **descriptive statistics only** (mean ± SD). No p-values are
reported; with n=3 technical reps an inferential test would overstate
confidence. Revisit if biological replication is confirmed.

## Table 1 — Sample/condition inventory (`tables/01_sample_inventory.csv`)

Completeness map of every condition in the raw data (23 PFU rows + 11
biofilm rows), with replicate count and QC flags. Confirms three known gaps
called out in the brief, all preserved as **missing**, not zero or excluded:

- **LP4 (Feb 10^6)**: no matched free-phage reference row exists in the
  source (expected per README) — excluded from free-phage comparisons only.
- **Mix B extruded, 10^8**: no bile-treated counterpart — fold-recovery/EE%
  not computable for this arm.
- **Mix C**: does not appear anywhere in the raw data, despite being
  mentioned in the project description — not included in any output.

## Table 2 + Figures 1-2 — PFU recovery (`tables/02_pfu_recovery.csv`)

**Primary metric: fold-recovery = mean(bile-treated PFU) / mean(untreated
PFU)**, per matched prep pair. EE% is computed alongside for reference only
— it goes negative/behaves oddly whenever untreated > bile-treated, which is
exactly what happens for the flagged LP2 row, so it's not the headline
number here.

| Prep | Fold-recovery | EE% | Flag |
|---|---:|---:|---|
| Feb 10^9 (LP1) | 2.26x | 55.7% | |
| Feb 10^8 (LP2) | 3.50x | 71.4% | outlier replicate, see below |
| Feb 10^7 (LP3) | 1.15x | 12.7% | |
| Feb 10^6 (LP4) | 4.17x | 76.0% | no free-phage reference |
| Jun Mix A, non-extruded (10^8) | 3.00x | 66.7% | |
| Jun Mix A, extruded (10^8) | 1.00x | 0.0% | |
| Jun Mix B, non-extruded (10^8) | 1.36x | 26.3% | |
| Jun Mix B, extruded (10^8) | — | — | no bile-treated counterpart, missing |

**LP2 outlier (Feb 10^8, bile/lysis, Replicate 3):** 1.2e9 vs ~1.0e8 for
Replicates 1–2 (CV ~136%). Per the analysis brief this value is **kept in
the 3-replicate mean, not excluded or adjusted**, and is marked with `*` in
Fig. 1/2 and flagged in both CSV tables pending verification against the
original `Stock and calculations.csv`. If that source check later shows a
transcription error, the LP2 fold-recovery (currently 3.50x) and EE% will
need to be recomputed.

**Extrusion effect (Fig. 2, Mix A @ 10^8):** non-extruded fold-recovery
3.00x vs extruded 1.00x — a ~3-fold drop. This is the basis for excluding
extruded conditions from all biofilm outputs below (extrusion appears to
eliminate the protected/encapsulated phage pool that PFU recovery is
measuring).

PFU values are plotted on log10 scale throughout (Fig. 1) — raw counts span
10^6–10^9 and are unreadable linearly.

## Table 3 + Figure 3 — Biofilm % reduction vs control (`tables/03_biofilm_reduction.csv`)

% reduction = (1 − OD570[condition] / OD570[untreated control]) × 100,
computed **separately per dose run** (10^7 and 10^8 have different control
absorbance values — 0.124 vs 1.313 — and are never pooled). **Extruded
conditions are excluded** from this table and figure per the extrusion-effect
finding above.

- **10^7 run (Mix A only):** free phage 86%, liposome-only control 26%,
  non-extruded phage-liposome 75% reduction vs control.
- **10^8 run (Mix A & B):** free phage 91%, Mix A non-extruded 82%, Mix B
  non-extruded 89% reduction vs control.

Free phage alone reduces biofilm biomass as much as or more than the
encapsulated preps at both doses — the liposome formulation's benefit here
is about delivery/protection through bile (see PFU recovery above), not a
larger biofilm effect on its own in this dataset.

## Known caveats carried into every output

- LP2 bile/lysis outlier replicate — flagged, not excluded (see above).
- LP4 (Feb 10^6) has no free-phage reference — expected, not an error.
- Mix B extruded has no bile-treated counterpart — reported as missing.
- Mix C is not in the raw data and is not included anywhere.
- **Liposome-only controls are n=1, not n=3.** The February PFU liposome-only
  controls (`LPO_1` "Empty liposomes", `LPO_2` "Lipids") have only Replicate 1
  recorded (value 0); Replicates 2–3 are empty. No SD is computable for these
  rows and their "0 PFU" reads rest on a single measurement. Every other
  condition is n=3 (see Table 1, `n_replicates`). The 10^7 biofilm
  liposome-only control is n=3 and is unaffected.
- Triplicates treated as technical, not biological, replicates pending
  confirmation — descriptive stats only, no significance testing.

## Files

```
data/organized_phage_liposome_raw_data_v2.xlsx   source workbook
R/00_setup.R                                      paths, libraries, ggplot theme
R/01_load_data.R                                  reads Raw_PFU / Raw_Biofilm, computes mean/SD/n
R/02_inventory_table.R                            Table 1
R/03_pfu_recovery.R                               Table 2, Figures 1-2
R/04_biofilm_reduction.R                          Table 3, Figure 3
R/run_all.R                                       runs everything end to end
outputs/tables/01_sample_inventory.csv
outputs/tables/02_pfu_recovery.csv
outputs/tables/03_biofilm_reduction.csv
outputs/figures/fig1_pfu_untreated_vs_bile.png
outputs/figures/fig2_fold_recovery_by_prep.png
outputs/figures/fig3_biofilm_pct_reduction.png
```
