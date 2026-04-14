# Admixture

For calculation of admixture, first run NGSadmix on the LD pruned sites. I ran it with 5 different seeds and tested for K=2, K=3 and K=4.
```bash

module load angsd/0.940-GCC-14.2.0

NGSadmix -likes SardineANGSD_All.beagle.ldpruned.gz -o seed${2}_admix_K${1} -K ${1} -P 4 -minInd 52 \
-minMaf 0.05 -seed ${2}

#K=[2,3,4]
#Seeds=[1774262119, 2, 1774735643, 4, 1774812866]
```
Determine best K.
Then export the .qopt file for plotting in RStudio.