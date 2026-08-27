#---Load libraries---
setwd("C:/Users/justi/Documents/SardineSeq")
library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)

#---Read in sample names---
bam_files=read.table("bams.good")[,1]
bam_files=sub("../bam_files/","",bam_files) #remove prefix
bam_files=sub(".S.sagax.ref.bam","",bam_files) #remove prefix

groups <- read_excel("bams.good.xlsx") #Need the "Group" column
groups <- groups %>%
  select(Code, Group)
groups$Group <- factor(groups$Group,
  levels = c("Namibia", "West", "Southwest", "South", "East"))


#---Read in files---
K2 <- as.matrix(read.table("K2_Clumpak_MajorQmatrix.txt"))
K3 <- as.matrix(read.table("K3_Clumpak_MajorQmatrix.txt"))
K4 <- as.matrix(read.table("K4_Clumpak_MajorQmatrix.txt"))

ancestry_colors <- c(
  "K1" = "#80cdc1",
  "K2" = "#a6611a",
  "K3" = "#7e2954",
  "K4" = "#dfc27d"
)

#---Plot admixture---

# Helper function to tidy one K-matrix
tidy_K <- function(Q, Kvalue) {
  Q <- as.data.frame(Q)

    colnames(Q) <- paste0("K", seq_len(ncol(Q)))
  
  Q$Code <- bam_files
  
  Q_long <- Q %>%
    tidyr::pivot_longer(
      cols = starts_with("K"),
      names_to  = "Cluster",
      values_to = "Ancestry"
    ) %>%
    dplyr::left_join(groups, by = "Code") %>%
    dplyr::mutate(
      K       = paste0("K=", Kvalue),
      Cluster = factor(Cluster,
                       levels = paste0("K", seq_len(ncol(Q))))
    )
  
  Q_long
}

K2_long <- tidy_K(K2, 2)
K3_long <- tidy_K(K3, 3)
K4_long <- tidy_K(K4, 4)

allK_long <- dplyr::bind_rows(K2_long, K3_long, K4_long)

# Order individuals by Group then Code
indiv_order <- allK_long %>%
  dplyr::distinct(Code, Group) %>%
  dplyr::arrange(Group, Code) %>%
  dplyr::pull(Code)

allK_long$Code <- factor(allK_long$Code, levels = indiv_order)

#---Plot all Ks in one figure---
ggplot(allK_long, aes(x = Code, y = Ancestry, fill = Cluster)) +
  geom_col(width = 1) +
  facet_grid(K ~ Group, scales = "free_x", space = "free_x") +
  scale_fill_manual(values = ancestry_colors) +
  theme_bw() +
  theme(
    axis.text.x  = element_blank(),
    axis.ticks.x = element_blank(),
    panel.spacing.x = unit(0.1, "lines")
  ) +
  labs(x = "Individuals", y = "Ancestry proportion", fill = "")

