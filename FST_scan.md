# FST
This document contains the code for calculating windowed fst using ANGSD, and the Manhattan plot in R.

```bash
nano calculate_fst.sh

```

Calculation of FST windows for scaffold 04, 07, 14 and 22:
```bash
module load angsd/0.940-GCC-14.2.0

#Generate .saf files, site allele frequency likelihood (SAF)
#Sets reference genome as "ancestral" and then calculate folded SFS
#Change -b, -minInd and -out, the rest stays the same. Change -r when looking at different scaffolds

angsd -b cluster1 \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -out pop1 -doSaf 1 -GL 1 -doMajorMinor 1 -minMapQ 30 -minQ 30 \
-minInd 16 -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 -baq 2

angsd -b cluster2 \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -out pop2 -doSaf 1 -GL 1 -doMajorMinor 1 -minMapQ 30 -minQ 30 \
-minInd 38 -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 -baq 2

#Change -minInd to be 0.7-0.8xN for each population!
#Scaffold 4: pop1 - 16 (out of 22), pop2 - 38 (out of 52) --> 74 total
#Scaffold 7: pop1 - 40 (out of 53), pop2 - 15 (out of 21) --> 74 total
#Scaffold 14: pop1 - 9 (out of 12), pop2 - 25 (out of 34) --> 46 total
#Scaffold 22: pop1 - 12 (out of 16), pop2 - 17 (out of 23) --> 39 total

"""Folded spectra
If you don't have the ancestral state, you can instead estimate the folded SFS. This is done by supplying the -anc with the reference genome and applying -fold 1 to realSFS."""

#Optimization of the .saf files, will estimate the Site frequency spectrum (SFS)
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
Calculate fst for all remaining 20 scaffolds between populations; Namibia, West, Southwest, South and East.
I want to use the LD pruned sites from all 20 scaffolds, which exist in SardineANGSD_All.beagle.ldpruned.gz.
```bash

#Extract sites from the file containing the LD pruned sites
gunzip SardineANGSD_All.beagle.ldpruned.gz
cut -f1 SardineANGSD_All.beagle.ldpruned | sed 's/_/\t/' | tail -n +2 > sites.txt 
#This seperates the scaffold number and site into two seperate values in a tab seperated file, as needed for ANGSD

module load angsd/0.940-GCC-14.2.0

angsd sites index sites.txt #index sites for fast searching!

#Now run angsd with the populations, and use -sites instead of -r, and no -minInd :)

angsd -b ${biogeographic_population} \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-sites sites.txt -out ${biogeographic_population} -doSaf 1 -GL 1 -doMajorMinor 1 -minMapQ 30 -minQ 30 \ -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 -baq 2

#Optimization of the .saf files, will estimate the Site frequency spectrum (SFS)
realSFS -fold 1 -maxIter 5000 -tole 1e-6 -seed 2 pop1.saf.idx pop2.saf.idx > pop1.pop2.folded.sfs.ml

#Prepare for easy analysis (indexing)
realSFS fst index pop1.saf.idx pop2.saf.idx -whichFst 1 -sfs pop1.pop2.folded.sfs.ml -fstout here

#Global FST, not windowed
realSFS fst stats here.fst.idx

#To print all calculated fst values per site
realSFS fst print pop1.pop2.fst.idx

```

Copy output (.fst file) and export it to generate Manhattan plot in RStudio:

```R




```