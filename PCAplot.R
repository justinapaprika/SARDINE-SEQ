#---Load libraries---
setwd("C:/Users/justi/Documents/SardineSeq")
library(ggplot2)
library(ggrepel)
library(RcppCNPy)
library(tidyr)
library(dplyr)
library(patchwork)
library("cowplot")
library(readxl)
library("ggExtra")

#---Read in sample names---
bam_files=read.table("bams.good")[,1]
bam_files=sub("../bam_files/","",bam_files) #remove prefix
bam_files=sub(".S.sagax.ref.bam","",bam_files) #remove prefix

samples=substr(bam_files, 1, 3) #keep only 3 first letters
samples=sub("UGB", "SCB", samples) #SCB and UGB are both from 2019 sardine run
groups <- read_excel("bams.good.xlsx") #Need the "Group" column

#---Function to create a PCA plot from ANGSD .cov file---
plot_pca <- function(cov_file, plot_title = NULL) {
  #Read in file
  C <- as.matrix(read.table(cov_file))
  e <- eigen(C)
  
  #Create dataframe
  e_df <- as.data.frame(e$vectors, row.names = NULL)
  e_d  <- cbind(bam_files, data.frame(e_df, row.names = NULL))
  pca  <- cbind(e_d, samples)
  pca$Group <- groups$Group #Add "Group" column to pca dataframe
  pca$Group <- factor(pca$Group,
                      levels = c("Namibia", "West", "Southwest", "South", "East", "Mozambique")) #order west to east
  pca <- pca %>% arrange(Group) #order rest of the samples
  
  group_colors <- c(
    "Namibia"    = "#E09AC8",  
    "West"       = "#009E73",  
    "Southwest"  = "#0072B2",  
    "South"      = "#56B4E9", 
    "East"       = "#E69F00",  
    "Mozambique" = "#8B0000"
  )
  
  #Genetic variation
  e.var.per <- round(e$values / sum(e$values) * 100, 2)
  
  # Plot
  p <- ggplot(data = pca,
              aes(x = V1, y = V2, fill = Group, label = bam_files)) +
    geom_point(shape = 21, size = 3) +
    xlab(paste0("PC1 (", e.var.per[1], "%)")) +
    ylab(paste0("PC2 (", e.var.per[2], "%)")) +
    theme_minimal(base_size = 7) +
    theme(
      panel.background  = element_blank(),
      panel.border      = element_rect(fill = NA),
      panel.grid.major  = element_blank(),
      panel.grid.minor  = element_blank(),
      axis.text.x       = element_text(colour = "black", size = 8),
      axis.text.y       = element_text(colour = "black", size = 8),
      plot.margin       = unit(c(0.5, 0.5, 0.5, 0.5), "line"),
      plot.title        = element_text(hjust = 0.5, size = 8, face = "plain"),
      axis.title        = element_text(size = 8),
      legend.position   = "right"
    ) +
    labs(fill = "Samples", title = plot_title) +
    scale_fill_manual(
      values = group_colors)
  
  return(p)
}

#---Load .cov files---
scaffolds <- sprintf("scaffold_%02d", 1:24)
cov_files <- paste0(scaffolds, ".pcangsd.cov")
titles <- sprintf("Scaffold %02d", 1:24) #Better titles

#---Create PCA plots---
plots <- lapply(seq_along(cov_files), function(i) {
  plot_pca(
    cov_file   = cov_files[i],
    plot_title = titles[i]
  )
})

#---Combine all PCA plots in one figure---
pca_24 <- wrap_plots(plots, ncol = 4, nrow = 6) +
  plot_layout(guides = "collect")
pca_24

#---Plot of PCA with all LD pruned scaffolds combined---
cov_file <- "Sardine_All_Scaffolds.pcangsd.cov"
pca_LD <- plot_pca(cov_file)
pca_LD

#---Plot of PCA with Mozambican samples (IHS)---
bam_files=read.table("bams.qc")[,1]
bam_files=sub("../bam_files/","",bam_files) #remove prefix
bam_files=sub(".S.sagax.ref.bam","",bam_files) #remove prefix

samples=substr(bam_files, 1, 3) #keep only 3 first letters
samples=sub("UGB", "SCB", samples) #SCB and UGB are both from 2019 sardine run
groups <- read_excel("bams.qc.xlsx") #Need the "Group" column
cov_file <- "firstscaffold.pcangsd.cov"
pca_IHS <- plot_pca(cov_file)
pca_IHS

