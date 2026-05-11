# Theta stats (mainly nucleotide diversity)

Re-use the SAF files generated from the FST scan. Repeat for every population.
```bash
#Load in ANGSD
module load angsd/0.940-GCC-14.2.0

#Calculate theta stats
realSFS ${1}.saf.idx -fold 1 -P 4 > ${1}.sfs

realSFS saf2theta ${1}.saf.idx -sfs ${1}.sfs -fold 1 -outname ${1}

#Output stats
thetaStat do_stat ${1}.thetas.idx
```