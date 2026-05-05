# LD pruning
This document contains the script for calculating Linkage Disequilibrium (LD) on the scaffolds, pruning the scaffold and plotting the LD decay.

Create script file:
```bash
nano Sardine_ngsLD.sh
```

Script for running ngsLD, Sardine_ngsLD.sh:
```bash
#Calculate number of sites from MAF files, and create a position file for the sites
zcat ../Main_ANGSD/finalresult/SardineANGSD_${1}.mafs.gz | cut -f 1,2 | tail -n +2 > SardineANGSD_${1}.pos
number_of_sites=$(cat SardineANGSD_${1}.pos | wc -l)
echo "Number of sites ="$number_of_sites

#Load module ngsLD
module load ngsLD/231113-GCC-14.2.0

#Run ngsLD, can pipe directly to gzip the file as the output is stdout from ngsLD
ngsLD --n_threads 8 --geno ../Main_ANGSD/finalresult/SardineANGSD_${1}.beagle.gz --pos SardineANGSD_${1}.pos \
--n_ind 75 --n_sites $number_of_sites --max_kb_dist 50 | gzip > SardineANGSD_${1}.ld.gz
```

Running the script:
```bash
cat remaining_scaffolds | while read i; 
do echo ${i}; 
sbatch Sardine_ngsLD.sh ${i}; 
done
```

Create script file:
```bash
nano LD_pruning.sh
```

Script for pruning, LD_pruning.sh:
```bash
#Load modules and export path to run prune_graph easily
module load Rust/1.88.0-GCCcore-14.3.0
export PATH=/cluster/projects/nn9244k/for_justina/LD_pruning/prune_graph/target/release:$PATH

#Unzip ld and beagle files
gunzip SardineANGSD_${1}.ld.gz
gunzip SardineANGSD_${1}.beagle.gz

tail -n +2 SardineANGSD_${1}.beagle > SardineANGSD_${1}.beagle.edit
tail -n +2 SardineANGSD_${1}.ld > SardineANGSD_${1}.ld.noheader

prune_graph --in SardineANGSD_${1}.ld.noheader --n-threads 8 -v \
--weight-field "column_7" \
--weight-filter "column_3 <= 50000 && column_7 >= 0.1" \
--out SardineANGSD_${1}.unlinked.pos

#The formatting is slightly different from the beagle file, so we need to change this do do pattern matching
sed 's/\:/\_/g' SardineANGSD_${1}.unlinked.pos > SardineANGSD_${1}.unlinked.edit.pos

#Extract SNPs that passed filtering from beagle file
LANG=C fgrep -w -f SardineANGSD_${1}.unlinked.edit.pos SardineANGSD_${1}.beagle.edit > tmp_${1}

#Combine header of original beagle file and the extracted SNPs to make a final file
head -1 SardineANGSD_${1}.beagle | cat - tmp_${1} > SardineANGSD_${1}.beagle.ldpruned
gzip SardineANGSD_${1}.beagle.ldpruned

#Remove temporary files
rm SardineANGSD_${1}.beagle.edit
rm SardineANGSD_${1}.ld.noheader
rm SardineANGSD_${1}.unlinked.edit.pos
rm tmp_${1}
```

```bash
cat remaining_scaffolds | while read i; do echo ${i}; sbatch LD_pruning.sh ${i}; done
```

Combine all scaffolds after pruning
```bash
#Create new file with header
cat SardineANGSD_01.beagle.ldpruned.gz > SardineANGSD_All.beagle.ldpruned

#Append the remaining files
for i in 02 03 05 06 08 09 10 11 12 13 15 16 17 18 19 20 21 23 24; 
do zcat SardineANGSD_${i}.beagle.ldpruned.gz | tail -n +2 >> SardineANGSD_All.beagle.ldpruned; 
done

#Compress file and confirm the number of sites
gzip SardineANGSD_All.beagle.ldpruned
zcat SardineANGSD_All.beagle.ldpruned.gz | tail -n +2 | wc -l
```

Plotting the LD decay, using the first three scaffolds:
```bash
nano ld_files.list

""" 
SardineANGSD_01.ld.gz
SardineANGSD_02.ld.gz
SardineANGSD_03.ld.gz
"""

#After creating the ld_files.list, run the script
module load R/4.5.0-container

Rscript --vanilla --slave ngsLD/scripts/fit_LDdecay.R --max_kb_dist=100 --fit_boot=100 \
--fit_level=20 --plot_data --plot_scale 3 \
--ld_files ld_files.list --out LD_decay_plot.pdf 
#seed 70001

```
