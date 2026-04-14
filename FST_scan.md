# FST
This document contains the code for calculating windowed fst using ANGSD, and the Manhattan plot in R.

```bash
nano calculate_fst.sh

```

Calculation of FST windows
```bash
module load angsd/0.940-GCC-14.2.0

#Generate .saf files, site allele frequency likelihood (SAF)
#Sets reference genome as "ancestral" and then calculate folded SFS
#Change -b, -minInd and -out, the rest stays the same. Change -r when looking at different scaffolds

angsd -b cluster1 \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -out pop1 -doSaf 1 -GL 1 -doMajorMinor 1 -doMaf 1  -minMapQ 30 -minQ 30 \
-minInd 16 -snp_pval 1e-6 -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 

angsd -b cluster2 \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r JBIEKB010000004.1 -out pop2 -doSaf 1 -GL 1 -doMajorMinor 1 -doMaf 1  -minMapQ 30 -minQ 30 \
-minInd 38 -snp_pval 1e-6 -uniqueOnly 1 -remove_bads 1 -only_proper_pairs 1 

#Change -minInd to be 0.7-0.8xN for each population!
#Scaffold 4: pop1 - 16 (22), pop2 - 38 (52) --> 74
#Scaffold 7: pop1 - 40 (53), pop2 - 15 (21) --> 74
#Scaffold 14: pop1 - 9 (12), pop2 - 25 (34) --> 46
#Scaffold 22: pop1 - 12 (16), pop2 - 17 (23) --> 39

"""Folded spectra
If you don't have the ancestral state, you can instead estimate the folded SFS. This is done by supplying the -anc with the reference genome and applying -fold 1 to realSFS."""

#Optimization of the .saf files, will estimate the Site frequency spectrum (SFS)
realSFS -fold 1 -maxIter 5000 -tole 1e-6 -seed 2 pop1.saf.idx pop2.saf.idx > pop1.pop2.folded.sfs.ml

#-emaccl 0: regular EM - might fix the issue?
#Scaffold 04: 0.01 after ~1000 iterations
#Scaffold 07: 0.009 after ~1000 iterations
#Scaffold 14: 0.003 after ~800 iterations
#Scaffold 22: 0.005 after ~280 iterations

#Prepare for easy window analysis (indexing)
realSFS fst index pop1.saf.idx pop2.saf.idx -sfs pop1.pop2.folded.sfs.ml -fstout here

#Extract values from fst --> Global windowed FST estimate 
realSFS fst stats2 here.fst.idx -win 50000 -step 25000 > pop1_pop2_04.50kbslidingwindow.fst
realSFS fst stats2 here.fst.idx -win 10000 -step 5000 > pop1_pop2_04.10kbslidingwindow.fst

#nSites - 04: 1405501
#nSites - 07: 1290510
#nSites - 14: 798903
#nSites - 22: 811069
#No difference on the plot with different window sizes --> Might be due to the total size still doesn't change
```

Copy output (.fst file) and export it to generate Manhattan plot in RStudio:

```R




```