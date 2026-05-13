# dxy 

Re-use the SFS from the FST scan. Repeat for pairwise comparison of every population.
```bash
#Load in ANGSD
module load angsd/0.940-GCC-14.2.0

#Calculate dxy
realSFS dxy ${pop1}.saf.idx ${pop2}.saf.idx \
-sfs ${pop1}.${pop2}.folded.sfs.ml > ${pop1}.${pop2}.dxy.txt

```