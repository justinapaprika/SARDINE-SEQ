#---Load libraries---
setwd("C:/Users/justi/Documents/SardineSeq")
library(ggplot2)
library(ggrepel)
library(RcppCNPy)
library(tidyr)
library(dplyr)
library(ggpubr)
library(data.table)
library(scales)
library("cowplot")
library(readxl)

#---PCA---
bam_files=read.table("bams.good")[,1] #read in file
bam_files=sub("../bam_files/","",bam_files) #remove prefix
bam_files=sub(".S.sagax.ref.bam","",bam_files) #remove suffix

samples=substr(bam_files, 1, 3) #keep only 3 first letters
samples=sub("UGB", "SCB", samples) #SCB and UGB are both from 2019 sardine run
groups <- read_excel("bams.good.xlsx") #Need the "Group" column

C <- as.matrix(read.table("scaffold22.pcangsd.cov")) #Read in matrix from ANGSD
e <- eigen(C) #Calculate eigenvectors & eigenvalues

e_df <- as.data.frame(e$vectors, row.names = NULL) #turn into dataframe for plotting
e_d <- cbind(bam_files, data.frame(e_df, row.names=NULL))
pca <- cbind(e_d, samples)
pca <- as.data.frame(pca)
pca$Group <- groups$Group #Add "Group" column to pca dataframe

pca$Group <- factor(pca$Group,
  levels = c("Namibia", "West", "Southwest", "South", "East", "Mozambique")) #order west to east

pca <- pca %>% arrange(Group) #order rest of the samples

group_colors <- c(
  "Namibia"    = "#E09AC8",  
  "West"       = "#009E73",  
  "Southwest"  = "#0072B2",  
  "South"      = "#56B4E9", 
  "East"       = "#E69F00")

e.var.per <- round(e$values/sum(e$values)*100, 2) #Calculate genetic variation
#barplot(e.var.per) #Plot genetic variation

pca_plot <- ggplot(data=pca, aes(x=V1, y=V2, fill=Group, label=bam_files)) +
  geom_point(shape = 21, size=3.5 ) +
  xlab(paste("PC1 (",(e.var.per[1]),"%)")) +
  ylab(paste("PC2 (",(e.var.per[2]),"%)")) +
  theme_minimal() +
  #geom_label(size=2) +   # Add labels to points
  theme(panel.background = element_blank(), 
        panel.border=element_rect(fill=NA), 
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        strip.background=element_blank(),
        axis.text.x=element_text(colour="black"),
        axis.text.y=element_text(colour="black"),
        plot.margin=unit(c(1,1,1,1),"line"), 
        axis.title = element_text(size=12),
        legend.position = "left",
        aspect.ratio = 1) +
  labs(fill = "Samples")  +
  scale_fill_manual(values = group_colors)
#coord_cartesian(xlim = c(0.125, 0.175), ylim = c(-0.2, 0.2)) #Zoom in on plot

#---Manhattan plot for FST---
read_fst_file <- function(file, scaffold_label) {
  df <- read.table(file, skip = 1, na = "-nan")
  colnames(df) <- c("chromsome", "position", "numerator", "denominator")
  
  df <- df %>%
    filter(!is.na(numerator), !is.na(denominator)) %>%
    mutate(fst = numerator / denominator) %>%
    filter(fst > 0) %>%
    mutate(scaffold = scaffold_label)
  
  return(df)
}

#---Read in files---
files <- c("fst_04.txt",
           "fst_07.txt",
           "fst_14.txt",
           "fst_22.txt")

scaffolds <- c("Scaffold 04", "Scaffold 07", "Scaffold 14", "Scaffold 22")

fst_files <- Map(read_fst_file, files, scaffolds)
data <- bind_rows(fst_files)

regions <- data.frame(
  scaffold = c("Scaffold 04", "Scaffold 07", "Scaffold 14", "Scaffold 22"),
  xmin_mb  = c(7, 0, 29, 23.5),
  xmax_mb  = c(8, 3.2, 31, 25.5))

make_scaffold_plot <- function(scaf_name, label) {
  dat_scaf <- data %>% filter(scaffold == scaf_name)
  reg_scaf <- regions %>% filter(scaffold == scaf_name)
  
  ggplot(dat_scaf, aes(x = position / 1e6, y = fst)) +
    geom_rect(data = reg_scaf,
              aes(xmin = xmin_mb,
                  xmax = xmax_mb,
                  ymin = 0,
                  ymax = 1),
              inherit.aes = FALSE,
              fill = "grey80",
              alpha = 0.4) +
    geom_point(alpha = 0.5, size = 0.5, color = "#bf2a22") +
    scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) +
    labs(x = "Position on scaffold (Mb)",
      y = "FST",
      title = scaf_name
    ) +
    theme_minimal() +
    theme(panel.border = element_rect(colour = "black", fill = NA),
      plot.title   = element_text(hjust = 0.5),
      plot.margin  = margin(0, 0, 0, 0) 
    )
}

fst_04 <- make_scaffold_plot("Scaffold 04")
fst_07 <- make_scaffold_plot("Scaffold 07")
fst_14 <- make_scaffold_plot("Scaffold 14")
fst_22 <- make_scaffold_plot("Scaffold 22")

#---Boxplot for heterozygosity---
cluster1 <- read.table("heterozygosity_pop1_scaffold22.tsv", header=TRUE)
cluster2 <- read.table("heterozygosity_middlegroup_scaffold22.tsv", header=TRUE)
cluster3 <- read.table("heterozygosity_pop2_scaffold22.tsv", header=TRUE)
clusters <- list(cluster1, cluster2, cluster3) #group tables

for (i in seq_along(clusters)) {
  clusters[[i]]$total <- clusters[[i]]$SFS0 + clusters[[i]]$SFS1 + clusters[[i]]$SFS2
  clusters[[i]]$H     <- clusters[[i]]$SFS1 / clusters[[i]]$total
}
names(clusters) <- c("1", "2", "3") #simple label for plot

df <- do.call(rbind, Map(function(d, nm) {
  d$cluster <- nm
  d
}, clusters, names(clusters))) #combine

heterozygosity_boxplot <- ggplot(df, aes(x = cluster, y = H)) +
  geom_boxplot(width=0.5) +
  theme_minimal() +
  theme(panel.grid = element_blank(), 
        panel.border = element_rect(colour ="black"),
        plot.title   = element_text(hjust = 0.5),
        aspect.ratio = 1.4) +
  labs(x = "Cluster", y = "Heterozygosity")

ggdraw() +
  draw_plot(fst_22, x = 0, y = 0.6, width = 1, height = 0.4) +
  draw_plot(pca_plot, x = -0.1, y = 0, width = 0.8, height = 0.6) +
  draw_plot(heterozygosity_boxplot, x = 0.6, y = 0, width = 0.3, height = 0.6)

