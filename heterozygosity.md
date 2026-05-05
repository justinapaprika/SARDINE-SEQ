# Heterozygosity
This file contains the code for calculating individual heterozygosity for all scaffolds.

Create script file:
```bash
nano calculate_heterozygosity.sh
```

The run for scaffold 04, 07, 14 and 22:
Essentially I re-use the manually selected populations from the FST, as I do not want to manually go through again when plotting.:P The middle clusters for 14 and 22 were made by taking bams.good and removing the instances that were similar in the "cluster1" and "cluster2" files.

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

#Need to combine all .est.ml files into a table, with corresponding sample names (for only one cluster(pop) per scaffold)
echo -e "sample\tSFS0\tSFS1\tSFS2" > heterozygosity_pop1_scaffold04.tsv #create header, with column names
for f in *.est.ml; do
    sample=${f%.est.ml}
    values=$(cat "$f")
    echo -e "$sample\t$values" >> heterozygosity_pop1_scaffold04.tsv
done

```
For the remaining scaffolds, I can just calculate individual heterozygosity for all 75 individuals in bams.good. Then I choose later on how to group this for plotting.

```bash
module load angsd/0.940-GCC-14.2.0

#Extract name of the sample as input is ../../bam_files/sampleID.S.sagax.ref.bam
Sample_code=$(echo ${1} | cut -d'/' -f4 | cut -d'.' -f1)
Scaffold_number=$(echo ${2} | grep -oP '[0-9]{2}(?=\.)')

#Make subdirectory for each scaffold
mkdir -p Scaffold${Scaffold_number} #p flag prevents error message since directory already exists

#Run angsd on single BAM files, for the specific scaffold
#This is essentially folded SFS (ancestral not known)
angsd -i ${1} -anc /cluster/projects/nn9244k/databases/sardines/GCA_044707015.1_SsagS4_hap1_genomic.fasta \
-r ${2} -out Scaffold${Scaffold_number}/${Sample_code} -minMapQ 30 -minQ 30 -doSaf 1 -GL 1

echo "SAF calculated"

realSFS -fold 1 -seed -1 Scaffold${Scaffold_number}/${Sample_code}.saf.idx > Scaffold${Scaffold_number}/${Sample_code}.est.ml

echo "Heterozygosity calculated"

#Then put every value together:)
cd Scaffold${Scaffold_number}

echo -e "sample\tSFS0\tSFS1\tSFS2" > heterozygosity_scaffold${Scaffold_number}.tsv
for f in *.est.ml; do
    sample=${f%.est.ml}
    values=$(cat "$f")
    echo -e "$sample\t$values" >> heterozygosity_scaffold${Scaffold_number}.tsv
done

```

Running the code:

```bash
cat bams.good | while read i;
do echo ${i}; 
./calculate_heterozygosity.sh ${i} JBIEKB010000017.1; 
done
```


Export the .tsv files to plot in RStudio.

```R

```