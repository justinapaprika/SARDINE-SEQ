# FST
This document contains the code for calculating windowed and pairwise fst using ANGSD.

1. Generate site allele frequency (SAF) files. Set the reference as ancestral --> Needed for SFS.
2. Run site frequency spectrum. Folded when ancestral is not known.

## Calculation of FST windows for scaffold 04, 07, 14 and 22
```bash
#Load ANGSD
module load angsd/0.940-GCC-14.2.0

#Change -minInd and -r for the different scaffolds, the rest stays the same.
angsd -b cluster1 \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -sites sites_04.txt -out pop1 -doSaf 1 -GL 1 

angsd -b cluster2 \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -sites sites_04.txt -out pop2 -doSaf 1 -GL 1 

#Optimization of the .saf files, will estimate the site frequency spectrum (SFS)
realSFS -fold 1 -maxIter 500 -tole 1e-6 -seed 2 pop1.saf.idx pop2.saf.idx > pop1.pop2.folded.sfs.ml

#Prepare for easy window analysis (indexing)
realSFS fst index pop1.saf.idx pop2.saf.idx -sfs pop1.pop2.folded.sfs.ml -fstout here

#Extract values from fst --> Global windowed FST estimate
realSFS fst stats2 here.fst.idx -win 50000 -step 25000 > pop1_pop2_04_slidingwindow.fst

#Extract values per site into a text document to plot in R
realSFS fst print here.fst.idx > fst_04.txt

```
Copy output (.fst file and .txt file) and export it to generate Manhattan plots in RStudio.

## Calculation of pairwise FST for the remaining 20 scaffolds
Generate SAF files between biogeographic populations, using the 20 remaining scaffolds. Use -rf to specify these scaffolds; "Scaffolds" file is just a file with the name of each scaffold
```bash
#Load ANGSD
module load angsd/0.940-GCC-14.2.0

#Now run angsd with the populations, and use -rf instead of -r :)
angsd -b ${biogeographic_population} \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-rf Scaffolds -sites sites_all_20_scaffolds.txt -out ${biogeographic_population} -doSaf 1 -GL 1
```

Then use the following code to calculate pairwise FST between populations; Namibia, West, Southwest, South and East.

```bash
#Optimization of the .saf files, will estimate the site frequency spectrum (SFS)
realSFS -fold 1 -maxIter 500 -tole 1e-6 -seed 2 pop1.saf.idx pop2.saf.idx > pop1.pop2.sfs.ml

#Prepare for easy analysis (indexing)
realSFS fst index pop1.saf.idx pop2.saf.idx -whichFst 1 -sfs pop1.pop2.sfs.ml -fstout here

#Global FST, not windowed
realSFS fst stats here.fst.idx 

```
Extract number for weighted FST and put in table.