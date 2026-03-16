# Quality Check
This quality check includes a pre-run of the main ANGSD analyses.

Create list of bam files
```bash
ls ../bam_files/*.bam > bams
```

Create the script:
```bash
nano Sardine_ANGSD_QC.sh
```
Script for ANGSD pre-run:
```bash
#Filters for the quality check
FILTERS="-uniqueOnly 1 -remove_bads 1 -minMapQ 25 -maxDepth 800 -checkBamHeaders 1 -C 50 -baq 2"

#Which analyses to run
TODO="-doQsDist 1 -doDepth 1 -doCounts 1 -dumpCounts 2"

#Load module
module --quiet purge
module load angsd/0.940-GCC-11.2.0

#Number of threads
Threads="12"

#Uses only the first scaffold (this is also the largest scaffold)
angsd -b bams -GL 1 $FILTERS $TODO -P ${Threads} -ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta -r JBIEKB010000001.1: -out SardineQC
```

Run the script:
```bash
./Sardine_ANGSD_QC.sh 
```

Run plotQC.R:
```bash
module load R/4.4.2-gfbf-2024a
Rscript plotQC.R prefix=SardineQC bams=bams
```