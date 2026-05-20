# Sites
To extract the sites LD pruned sites used for population structure analyses.

```bash
#Extract sites from the file containing the LD pruned sites
gunzip SardineANGSD_All.beagle.ldpruned.gz
cut -f1 SardineANGSD_All.beagle.ldpruned | sed 's/_/\t/' | tail -n +2 > sites.txt 
```

This seperates the scaffold number and site into two seperate values in a tab seperated file, as needed for ANGSD. I then have the file sites.txt containing the sites.