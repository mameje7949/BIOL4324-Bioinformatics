#!/bin/bash

angsd -GL 1 -out dsech_wgs -nThreads 5 \
-ref /project/stuckert/bioinformatics/popgen/D.sechellia.fa \
-bam /project/stuckert/mameje/BIOL4324-Bioinformatics/Lab8/bams.txt \
-minMapQ 30 -minQ 20  \
-doMajorMinor 1 \
-SNP_pval 1e-6 -doMaf 1 \
-minMaf 0.05 \
-skipTriallelic 1 \
-doGlf 2 \
-doBcf 1 \
-dopost 1  -dogeno 1 -docounts 1 \
-r CM015602.1

module load python/3.12
pcangsd -b dsech_wgs.beagle.gz --admix --out pcangsd_results

grep "PNF" /project/stuckert/bioinformatics/popgen/flies.tsv | cut -f1 -d " " > PNF_samples.txt
grep "Anro" /project/stuckert/bioinformatics/popgen/flies.tsv | cut -f1 -d " " > Anro_samples.txt

./bcftools-1.24/bcftools query -l dsech_wgs.bcf | grep -f PNF_samples.txt - > PNF_bcf_matched.txt
./bcftools-1.24/bcftools query -l dsech_wgs.bcf | grep -f Anro_samples.txt - > Anro_bcf_matched.txt

./bcftools-1.24/bcftools view dsech_wgs.bcf -O z -o dsech_wgs.vcf.gz

./vcftools/src/cpp/vcftools --gzvcf dsech_wgs.vcf.gz \
--weir-fst-pop PNF_bcf_matched.txt \
--weir-fst-pop Anro_bcf_matched.txt \
--out PNF_vs_Anro_50kb \
--fst-window-size 50000 \
--fst-window-step 10000

