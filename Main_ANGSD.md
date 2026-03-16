# Main ANGSD Analyses
This document contains the code for the main analyses, using ANGSD v0.940.

Create script file:
```bash
nano Sardine_ANGSD_main.sh
```

The script for running the analyses:
```bash
#Get the number of the scaffold to name the new files generated with ANGSD
Scaffold=$(echo ${1} | grep -oP '[0-9]{2}(?=\.)')

#Set filters for the analyses
FILTERS="-uniqueOnly 1 -remove_bads 1 -minMapQ 30 -minQ 30 -dosnpstat 1 \
-C 50 -baq 2 -checkBamHeaders 1 -doHWE 1 -HWE_pval 1e-2 -sb_pval 1e-5 -hetbias_pval 1e-5 -skipTriallelic 1 \
-minInd 63 -snp_pval 1e-6 -minMaf 0.05 -setMaxDepth 765 -setMinDepth 240"

#Set analyses to be run
TODO="-doMajorMinor 1 -doMaf 1 -doCounts 1 -doGeno 8 -doPost 1 -doGlf 2"

#Load ANGSD module
module purge --silent
module load angsd/0.940-GCC-11.2.0

Threads="8"

#Run ANGSD
angsd -b /cluster/projects/nn9244k/for_justina/Main_ANGSD/bams.good -GL 1 $FILTERS $TODO -P ${Threads} \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta -r ${1} -out SardineANGSD_${Scaffold}
```

Run the analyses for each scaffold, named in the list Scaffolds:
```bash
cat Scaffolds | while read i; 
do echo ${i}; 
sbatch Sardine_ANGSD_main.sh ${i}; 
done
```