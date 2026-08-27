#---Load libraries---
setwd("C:/Users/justi/Documents/SardineSeq")
library(readxl)
library(dplyr)
library(ggplot2)
library(ggpubr)
library(rstatix)

#---Boxplot of heterozygosity---

#Read in group info from excel file
group_info <- read_excel("bams.good.xlsx") %>% 
  rename(sample_id = Code, group = Group)

group_colors <- c(
  "Namibia"    = "#E09AC8",  
  "West"       = "#009E73",  
  "Southwest"  = "#0072B2",  
  "South"      = "#56B4E9", 
  "East"       = "#E69F00")

group_info$group <- factor(group_info$group,
  levels = c("Namibia", "West", "Southwest", "South", "East"))

#Read in heterozygosity .tsv file
heterozygosity <- read.table("heterozygosity_overall.tsv", header = TRUE) %>%
  rename(sample_id = sample) %>%
  mutate(total = SFS0 + SFS1 + SFS2, H = SFS1 / total) %>%
  left_join(group_info, by = "sample_id")

#Plot heterozygosity
p <- ggplot(heterozygosity, aes(x = group, y = H, fill = group)) +
  geom_boxplot(width = 0.5, box.linewidth = 0.4, outlier.size = 0.8) +
  scale_fill_manual(values = group_colors, name = "Group") +
  theme_minimal() +
  theme(panel.grid   = element_blank(),
    panel.border = element_rect(colour = "black"),
    plot.title   = element_text(hjust = 0.5, size = 8, face = "plain"),
    axis.text.x  = element_text(colour = "black", size = 6),
    axis.text.y  = element_text(colour = "black", size = 6),
    aspect.ratio = 0.8,
    legend.position = "none") +
  labs(x = "Biogeographic population", y = "Heterozygosity")

print(p)

#---ANOVA and post hoc for significance---
m <- lm(H ~ group, data = heterozygosity)

#QQ-plot of residuals
qqnorm(resid(m)); qqline(resid(m)) #We see a "tail" --> not linear data

#Shapiro-Wilk test
shapiro.test(resid(m))

#Kruskal-Wallis <-- Which we ended up using (log-scaling did not help)
kw_res <- heterozygosity %>% kruskal_test(H ~ group)
print(kw_res)

#Dunn's post hoc with Holm correction
dunn_res <- heterozygosity %>% dunn_test(H ~ group, p.adjust.method = "holm")

dunn_plot <- dunn_res %>% filter(p.adj < 0.05) %>%
  mutate(y.position = max(heterozygosity$H) * (1.02 + 0.05 * row_number()),
    group1 = as.character(group1), group2 = as.character(group2))

p_sig <- p + stat_pvalue_manual(dunn_plot,
    label = "p.adj.signif", size = 2.5, inherit.aes = FALSE) +
  stat_compare_means(method = "kruskal.test",
    label.y = max(heterozygosity$H) * 1.2, size = 2.5)

print(p_sig)

#Median per group
aggregate(H ~ group, data = heterozygosity, FUN = median) #East significantly lower

#IQR per group
aggregate(H ~ group, data = heterozygosity, FUN = IQR) #East less spread

my_comparisons <- list(c("East", "Namibia"), c("East", "Southwest"),
  c("East", "South"))

#Add pairwise and global significance to the boxplot
p_sig <- p + stat_compare_means(comparisons = my_comparisons,
    method      = "wilcox.test",
    label       = "p.signif",   # or "p.format" for numeric p-values
    size        = 2.5) +
  stat_compare_means(method  = "kruskal.test",
    label.y = max(heterozygosity$H) * 1.05,  # move global p-value above boxes
    size    = 2.5)

print(p_sig)
