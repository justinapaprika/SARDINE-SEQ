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
-r JBIEKB010000004.1 -out pop1 -doSaf 1 -GL 1 -doMajorMinor 1 -doMaf 1 -minMapQ 30 -minQ 30 \
-minInd 16 -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 -baq 2

angsd -b cluster2 \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -out pop2 -doSaf 1 -GL 1 -doMajorMinor 1 -doMaf 1 -minMapQ 30 -minQ 30 \
-minInd 38 -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 -baq 2

"""Change -minInd to be 0.7-0.8xN for each population!"""
#Scaffold 4: pop1 - 16 (out of 22), pop2 - 38 (out of 52) --> 74 total
#Scaffold 7: pop1 - 40 (out of 53), pop2 - 15 (out of 21) --> 74 total
#Scaffold 14: pop1 - 9 (out of 12), pop2 - 25 (out of 34) --> 46 total
#Scaffold 22: pop1 - 12 (out of 16), pop2 - 17 (out of 23) --> 39 total

#Optimization of the .saf files, will estimate the site frequency spectrum (SFS)
realSFS -fold 1 -maxIter 500 -tole 1e-6 -seed 2 pop1.saf.idx pop2.saf.idx > pop1.pop2.folded.sfs.ml

#Prepare for easy window analysis (indexing)
realSFS fst index pop1.saf.idx pop2.saf.idx -sfs pop1.pop2.folded.sfs.ml -fstout here

#Extract values from fst --> Global windowed FST estimate 
realSFS fst stats2 here.fst.idx -win 50000 -step 25000 > pop1_pop2_04.50kbslidingwindow.fst

#nSites - 04: 1405501, 28641068 (v2)
#nSites - 07: 1290510, 26448073 (v2)
#nSites - 14: 798903, 24075963 (v2)
#nSites - 22: 811069, 20684354 (v2)

```
Copy output (.fst file) and export it to generate Manhattan plot in RStudio.

## Calculation of pairwise FST for the remaining 20 scaffolds
Generate SAF files between biogeographic populations, using the 20 remaining scaffolds. Use -rf to specify these scaffolds; "Scaffolds" file is just a file with the name of each scaffold
```bash
#Load ANGSD
module load angsd/0.940-GCC-14.2.0

#Now run angsd with the populations, and use -rf instead of -r, and no -minInd :)
angsd -b ${biogeographic_population} \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-rf Scaffolds -out ${biogeographic_population} -doSaf 1 -GL 1 -doMajorMinor 1 -minMapQ 30 -minQ 30 \ -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 -baq 2
```
Then use the following code to calculate pairwise FST between populations; Namibia, West, Southwest, South and East.

```bash
#Optimization of the .saf files, will estimate the Site frequency spectrum (SFS)
realSFS -fold 1 -maxIter 5000 -tole 1e-6 -seed 2 pop1.saf.idx pop2.saf.idx > pop1.pop2.folded.sfs.ml

#Prepare for easy analysis (indexing)
realSFS fst index pop1.saf.idx pop2.saf.idx -whichFst 1 -sfs pop1.pop2.folded.sfs.ml -fstout here

#Global FST, not windowed
realSFS fst stats here.fst.idx

#To print all calculated fst values per site
realSFS fst print pop1.pop2.fst.idx
```
Extract number for unweighted FST and put in table.