# LD pruning

Create script file:
```bash
nano Sardine_ngsLD.sh
```

Script for running ngsLD: Sardine_ngsLD.sh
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

Script for pruning: LD_pruning.sh
```bash
module load Rust/1.88.0-GCCcore-14.3.0
export PATH=/cluster/projects/nn9244k/for_justina/LD_pruning/prune_graph/target/release:$PATH

gunzip SardineANGSD_01.ld.gz
gunzip SardineANGSD_01.beagle.gz

tail -n +2 SardineANGSD_01.beagle > SardineANGSD_01.beagle.edit
tail -n +2 SardineANGSD_01.ld > SardineANGSD_01.ld.noheader

prune_graph --in SardineANGSD_01.ld.noheader \
--weight-field "column_7" \
--weight-filter "column_3 <= 50000 && column_7 >= 0.1" \
--out SardineANGSD_01.unlinked.pos
#The formatting is slightly different from the beagle file, so we need to change this do do pattern matching 
sed 's/\:/\_/g' SardineANGSD_01.unlinked.pos > SardineANGSD_01.unlinked.edit.pos

LANG=C fgrep -w -f SardineANGSD_01.unlinked.edit.pos SardineANGSD_01.beagle.edit > tmp1

head -1 SardineANGSD_01.beagle | cat - tmp1 > SardineANGSD_01.beagle.ldpruned
gzip SardineANGSD_01.beagle.ldpruned

```

```bash
 cat remaining_scaffolds | while read i; do echo ${i}; sbatch LD_pruning.sh ${i}; done
```
