# Admixture

For calculation of admixture, first run NGSadmix on the LD pruned sites. I ran it with 5 different seeds and tested for K=2, K=3 and K=4.

Script for running NGSadmix (run_admix.sh):
```bash
#Set random seed
R=$(echo $RANDOM % 100 | bc)
S=$(bc <<<"scale=0; ${R} * ${1} * ${2}")

#Load ANGSD for NGSadmix
module load angsd/0.940-GCC-14.2.0

#RunNGSadmix
NGSadmix -likes SardineANGSD_All.beagle.ldpruned.gz -o admix_K${1}_n${2} -K ${1} -P 8 -seed ${S} -maxiter 5000
```

Running the script:
```bash
for K in $(seq 1 4);
do echo ${K};
for i in $(seq 1 5);
do sbatch run_admix.sh ${K} ${i};
done;
done;
```
We get 5 runs (with different seeds) for each K.
Determine best K using CLUMPAK. This determines best K based on log likelihoods:
```bash
#Extract best likelihoods
(for log in `ls *.log`; do grep -Po 'like=\K[^ ]+' $log; done) > logfile
```
```R
#Manipulate in R, so we have the K values appended
logs <- as.data.frame(read.table("logfile"))

logs$K <- c(rep("1", 5), rep("2", 5), rep("3", 5), rep("4", 5))
            
write.table(logs[, c(2, 1)], "logfile_formatted", row.names = F, col.names = F, quote = F)

save(logs, file = "logfile_fomatted")
```

This determines the best run for the Ks, create zip file for the .qopt files:
```bash
for i in 1 2 3 4; do zip K${i}_admix.zip admix_K${i}_*.qopt ; done ;
zip clumpak_run.zip K?_admix.zip
```
Change .qopt ending to .Q if error with CLUMPAK.

After taking this through CLUMPAK, we get the output folder, saved as "ClumpakOut". Save these as .txt files.
```bash
awk '{print $6"\t"$7}' ClumpakOut/K=2/MajorCluster/CLUMPP.files/ClumppIndFile.output > K2_Clumpak_MajorQmatrix.txt
awk '{print $6"\t"$7"\t"$8}' ClumpakOut/K=3/MajorCluster/CLUMPP.files/ClumppIndFile.output > K3_Clumpak_MajorQmatrix.txt
awk '{print $6"\t"$7"\t"$8"\t"$9}' ClumpakOut/K=4/MajorCluster/CLUMPP.files/ClumppIndFile.output > K4_Clumpak_MajorQmatrix.txt
```

Then export the Clumpak_MajorQmatrix.txt files for each K for plotting in RStudio.