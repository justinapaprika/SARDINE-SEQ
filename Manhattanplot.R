#---Load libraries---
setwd("C:/Users/justi/Documents/SardineSeq")
library(data.table)
library(dplyr)
library(ggplot2)
library(scales)
library(patchwork)

# ---- Function to read in the fst file and clean it ----
read_fst_file <- function(file, scaffold_label) {
  df <- read.table(file, skip = 1)
  colnames(df) <- c("region", "chr", "midPos", "Nsites", "fst_weighted")
  
  df <- df %>%
    filter(Nsites >= minSites) %>%            #remove windows with too few sites
    filter(fst_weighted >= 0) %>%             #remove negative Fst
    mutate(scaffold = scaffold_label)
  
  return(df)
}

#---Read in files---
files <- c("pop1_pop2_04_slidingwindow.fst",
           "pop1_pop2_07_slidingwindow.fst",
           "pop1_pop2_14_slidingwindow.fst",
           "pop1_pop2_22_slidingwindow.fst")

scaffolds <- c("Scaffold 04", "Scaffold 07", "Scaffold 14", "Scaffold 22")

minSites <- 10     
topN <- 10 
fst_files <- Map(read_fst_file, files, scaffolds)
data <- bind_rows(fst_files)

# ----Manhattan plot function----
make_scaffold_plot <- function(scaf_name, label) {
  dat_scaf <- data %>% filter(scaffold == scaf_name)
  reg_scaf <- regions %>% filter(scaffold == scaf_name)
  
  ggplot(dat_scaf, aes(x = midPos / 1e6, y = fst_weighted)) +
    geom_point(alpha = 0.75, size = 0.8, color = "#0072B2") +
    scale_x_continuous(
      name   = "Position on scaffold (Mb)",
      breaks = pretty_breaks(n = 5)
    ) +
    labs(
      y = "FST",
      title = scaf_name
    ) +
    theme_minimal() +
    theme(
      panel.grid   = element_blank(),
      panel.border = element_rect(colour = "black", fill = NA),
      plot.title   = element_text(hjust = 0.5)
    )
}

#---Make all four plots---
p1 <- make_scaffold_plot("Scaffold 04")
p2 <- make_scaffold_plot("Scaffold 07")
p3 <- make_scaffold_plot("Scaffold 14")
p4 <- make_scaffold_plot("Scaffold 22")

#---Combine the plots---
combined <- p1 / p2 / p3 / p4 +
  plot_annotation(tag_levels = "a",
                  tag_suffix = ")")
combined
