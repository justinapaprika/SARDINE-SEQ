# Heterozygosity
This file contains the code for calculating individual heterozygosity.

Nice tutorial: https://github.com/henriquevf/Tutorials/blob/main/Heterozigosity_angsd%20tutorial.md

Create script file:
```bash
nano calculate_heterozygosity.sh
```

Calculation of heterozygosity:
```bash
module load angsd/0.940-GCC-14.2.0

#Extract name of the sample as input is ../../bam_files/sampleID.S.sagax.ref.bam
sample_name=$(echo ${1} | cut -d'/' -f4 | cut -d'.' -f1)

#Run angsd on single BAM files, for the specific scaffolds
#This is essentially folded SFS (ancestral not known)
angsd -i ${1} -anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \ 
-r JBIEKB010000004.1 -out pop1_heterozygosity/$sample_name -minMapQ 30 -minQ 30 -doSaf 1 -GL 1

echo "SAF calculated"

realSFS -fold 1 -seed -1 pop1_heterozygosity/$sample_name.saf.idx > pop1_heterozygosity/$sample_name.est.ml

echo "Heterozygosity calculated"

```
Then run the script for each population, pop1 and pop2 (or even pop3):
This goes relatively fast per sample!

```bash
#Make sure subdirectory exists, makes it easier to coordinate
mkdir pop1_heterozygosity

#This is run in subdirectory scaffold04, cluster1 is the same file as in FST_scan.md
cat cluster1 | while read i;
do echo ${i}; 
../calculate_heterozygosity.sh ${i}; 
done

#Need to combine all .est.ml files into a table, with corresponding sample names (here only one cluster for scaffold 04)
echo -e "sample\tSFS0\tSFS1\tSFS2" > heterozygosity_pop1_scaffold04.tsv #create header, with column names
for f in *.est.ml; do
    sample=${f%.est.ml}
    values=$(cat "$f")
    echo -e "$sample\t$values" >> heterozygosity_pop1_scaffold04.tsv
done

```
Export the .tsv files to plot in RStudio.

```R

```