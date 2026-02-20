# PCA
This document contains the code to generate a PCA plot.

Run PCAngsd on the beagle files:
```bash
module load PCAngsd/1.36.4-gfbf-2025a

pcangsd -b ../Main_ANGSD/SardineANGSD_01.beagle.gz --snp-weights --selection --sites-save \
-o scaffold01.pcangsd -t 8 > PCAngsd.log
#Repeat for every scaffold, this is pretty quick
```
Then use output (covariance matrix) from PCAngsd and export it to generate PCA plot in RStudio (this code was adapted from Kersten):
```R
library(ggplot2)
library(ggrepel)
library(RcppCNPy)
library(tidyr)

#Read bam files to name points in PCA plot
bams=read.table("bams.good")[,1]
#Simplify names (remove prefix and suffix)
bams=sub("../bam_files/","",bams)
bams=sub(".S.sagax.ref.bam","",bams)
samples=substr(bams, 1, 3) #number of samples
colorcodes=c("#a6cee3","#cab2d6","#d9d9d9","#b2df8a","#6a3d9a","#1f78b4")

#read in covariance matrix and calculate eigenvectors and values
C <- as.matrix(read.table("scaffold_04.pcangsd.cov"))
e <- eigen(C)

e_df <- as.data.frame(e$vectors, row.names = NULL)
e_d <- cbind(bams, data.frame(e_df, row.names=NULL))
pca <- cbind(e_d, samples)

e.var.per <- round(e$values/sum(e$values)*100, 2)
#barplot(e.var.per)

ggplot(data=pca, aes(x=V1, y=V2, fill=samples, label=bams)) +
  #geom_label_repel(show.legend = FALSE)+
  geom_point(shape = 21, colour= "black", size=3 ) +
  xlab(paste("PC1 ( ", e.var.per[1], "% of observed genetic variation )", sep="")) +
  ylab(paste("PC2 ( ", e.var.per[2], "% of observed genetic variation )", sep="")) +
  theme_bw() +
  geom_text(size=2) +   # Add labels
  theme(panel.background = element_blank(),panel.border=element_rect(fill=NA),panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),strip.background=element_blank(),axis.text.x=element_text(colour="black"),
        axis.text.y=element_text(colour="black"),axis.ticks=element_line(colour="black"),
        plot.margin=unit(c(1,1,1,1),"line"), plot.title = element_text(hjust = 0.5, size=16, face="bold"), 
        axis.title = element_text(size=12, face="bold")) +
  labs(fill = "Samples")  +
  scale_fill_manual(values = colorcodes, labels = c("A35", "Nam", "SCB", "UGB")) +
  ggtitle("PCA (from Cov. Matrix - PCAngsd)")
```