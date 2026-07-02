# Load Raw_PFU and Raw_Biofilm sheets, compute mean/SD/n per row from the
# three replicate columns. Replicate means/SDs are always computed from ALL
# available replicates (including the flagged LP2 outlier, per analysis
# brief -- it is never excluded or adjusted here).

source("R/00_setup.R")

read_raw_pfu <- function(path = DATA_XLSX) {
  df <- read_excel(path, sheet = "Raw_PFU")
  df %>%
    rowwise() %>%
    mutate(
      reps  = list(c(`Replicate 1`, `Replicate 2`, `Replicate 3`)),
      n_rep = sum(!is.na(unlist(reps))),
      mean_pfu = mean(unlist(reps), na.rm = TRUE),
      sd_pfu   = sd(unlist(reps), na.rm = TRUE)
    ) %>%
    ungroup() %>%
    select(-reps)
}

read_raw_biofilm <- function(path = DATA_XLSX) {
  df <- read_excel(path, sheet = "Raw_Biofilm")
  df %>%
    rowwise() %>%
    mutate(
      reps  = list(c(`Replicate 1`, `Replicate 2`, `Replicate 3`)),
      n_rep = sum(!is.na(unlist(reps))),
      mean_od = mean(unlist(reps), na.rm = TRUE),
      sd_od   = sd(unlist(reps), na.rm = TRUE)
    ) %>%
    ungroup() %>%
    select(-reps)
}

if (sys.nframe() == 0) {
  pfu <- read_raw_pfu()
  biofilm <- read_raw_biofilm()
  print(pfu)
  print(biofilm)
}
