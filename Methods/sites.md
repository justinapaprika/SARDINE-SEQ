# Sites
To extract the sites LD pruned sites used for population structure analyses.

```bash
#Extract sites from the file containing the LD pruned sites
gunzip SardineANGSD_All.beagle.ldpruned.gz
cut -f1 SardineANGSD_All.beagle.ldpruned | sed 's/_/\t/' | tail -n +2 > sites.txt 
gzip SardineANGSD_All.beagle.ldpruned.gz

#Extract sites called for all scaffolds into seperate files
for i in $(seq -w 1 24); do
    gunzip SardineANGSD_${i}.beagle.gz
    cut -f1 SardineANGSD_${i}.beagle \
        | sed 's/_/\t/' \
        | tail -n +2 > sites_${i}.txt
    gzip SardineANGSD_${i}.beagle
done

#Combine 20 scaffolds except 4, 7, 14 and 22 for use as -sites flag when generating SAF files (see FST.md)
cat sites_01.txt sites_02.txt sites_03.txt \
    sites_05.txt sites_06.txt \
    sites_08.txt sites_09.txt sites_10.txt sites_11.txt sites_12.txt sites_13.txt \
    sites_15.txt sites_16.txt sites_17.txt sites_18.txt sites_19.txt sites_20.txt sites_21.txt \
    sites_23.txt sites_24.txt > sites_all_20_scaffolds.txt

#Index files for easier analyses
module load angsd/0.940-GCC-14.2.0

angsd sites index sites_04.txt
angsd sites index sites_07.txt
angsd sites index sites_14.txt
angsd sites index sites_22.txt
angsd sites index sites_all_20_scaffolds.txt
```

This seperates the scaffold number and site into two seperate values in a tab seperated file, as needed for ANGSD. I then have the file sites.txt containing the sites.

Subset of sites which are present in the genomic regions of higher FST on scaffold 04, 07, 14 and 22. Use this to re-run heterozygosity and PCA.

```bash
awk '$2 >= 7000000 && $2 <= 8050000' sites_04.txt > subset_04.txt
awk '$2 >= 100000 && $2 <= 3200000' sites_07.txt > subset_07.txt
awk '$2 >= 29175000 && $2 <= 30825000' sites_14.txt > subset_14.txt
awk '$2 >= 23500000 && $2 <= 25525000' sites_22.txt > subset_22.txt

module load angsd/0.940-GCC-14.2.0
angsd sites index subset_04.txt
angsd sites index subset_07.txt
angsd sites index subset_14.txt
angsd sites index subset_22.txt
```