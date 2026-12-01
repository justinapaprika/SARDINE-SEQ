# Heterozygosity
This file contains the code for calculating individual heterozygosity for all scaffolds.

Create script file:
```bash
nano calculate_heterozygosity.sh
```

## Calculation of heterozygosity for scaffold 04, 07, 14 and 22
Essentially I re-use the manually selected populations from the FST, as I do not want to manually go through again when plotting.:P The example shows scaffold 04.

Calculation of heterozygosity:
```bash
module load angsd/0.940-GCC-14.2.0

#Extract name of the sample as input is ../../bam_files/sampleID.S.sagax.ref.bam
sample_name=$(echo ${1} | cut -d'/' -f4 | cut -d'.' -f1)

#Run -doSaf on every single bam file
angsd -i ${1} \
-ref /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \ 
-r JBIEKB010000004.1 -sites subset_04.txt -out ${2}_heterozygosity/${sample_name} -doSaf 1 -GL 1

echo "SAF calculated"

realSFS -fold 1 -seed -1 ${2}_heterozygosity/${sample_name}.saf.idx > ${2}_heterozygosity/${sample_name}.est.ml

echo "Heterozygosity calculated"

```
Then run the script for each population, pop1 and pop2 (or middlegroup/outlier):

```bash
#Make sure subdirectory exists, makes it easier to coordinate
mkdir pop1_heterozygosity

#This is run in subdirectory scaffold04, cluster1 is the same file as in FST_scan.md
cat cluster1 | while read i;
do echo ${i}; 
../calculate_heterozygosity.sh ${i} pop1; 
done

#Need to combine all .est.ml files into a table, with corresponding sample names (for only one cluster(pop) per scaffold)
cd pop1_heterozygosity
echo -e "sample\tSFS0\tSFS1\tSFS2" > heterozygosity_pop1_scaffold04.tsv #create header, with column names
for f in *.est.ml; do
    sample=${f%.est.ml}
    values=$(cat "$f")
    echo -e "$sample\t$values" >> heterozygosity_pop1_scaffold04.tsv
done

```
## Calculation of heterozygosity for the remaining 20 scaffolds
For the remaining scaffolds, I can just calculate individual heterozygosity for all 75 individuals in bams.good, using the sites from all 20 scaffolds. Then I group based on biogeographic location when plotting.

```bash
module load angsd/0.940-GCC-14.2.0

#Extract name of the sample as input is ../../bam_files/sampleID.S.sagax.ref.bam
Sample_code=$(echo ${1} | cut -d'/' -f4 | cut -d'.' -f1)

#Run -doSaf on every single bam file
angsd -i ${1} -anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-rf Scaffolds -sites sites_all_20_scaffolds.txt -out ${Sample_code} -doSaf 1 -GL 1

echo "SAF calculated"

realSFS -fold 1 -seed -1 ${Sample_code}.saf.idx > ${Sample_code}.est.ml

echo "Heterozygosity calculated"
```

Running the code:

```bash
cat bams.good | while read i;
do echo ${i}; 
./calculate_heterozygosity.sh ${i}; 
done

#Combine all calculated values in one .tsv file
echo -e "sample\tSFS0\tSFS1\tSFS2" > heterozygosity_overall.tsv
for f in *.est.ml; do
    sample=${f%.est.ml}
    values=$(cat "$f")
    echo -e "$sample\t$values" >> heterozygosity_overall.tsv
done
```

Export the .tsv files to plot in RStudio.