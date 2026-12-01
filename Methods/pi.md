# Pi
This document includes the code for calculation of pi.

For the calculation of pi, we re-use the SAF files generated from the FST scan. 
```bash
#Load in ANGSD
module load angsd/0.940-GCC-14.2.0

#Calculate theta stats
realSFS ${biogeographic_population}.saf.idx -fold 1 -P 4 > ${biogeographic_population}.sfs

realSFS saf2theta ${biogeographic_population}.saf.idx -sfs ${biogeographic_population}.sfs \
-fold 1 -outname ${biogeographic_population}

#Output stats
thetaStat do_stat ${biogeographic_population}.thetas.idx
```