#!/bin/bash
#SBATCH --job-name=rice_admix
#SBATCH --output=rice_admix_%j.out
#SBATCH --error=rice_admix_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=5
#SBATCH --mem=32G
#SBATCH --time=06:00:00

# ==============================================================================
# 0. LOAD MODULES (Adjust module names if your cluster uses different versions)
# ==============================================================================
module load bwa
module load samtools
module load sra-toolkit
module load python/3.12

# ==============================================================================
# 1. DOWNLOAD & INDEX MASTER REFERENCE BLUEPRINTS
# ==============================================================================
wget -q -O Nipponbare.fa.gz "https://nih.gov"
wget -q -O 93-11.fa.gz "https://nih.gov"
gunzip -f Nipponbare.fa.gz 93-11.fa.gz

bwa index Nipponbare.fa
samtools faidx Nipponbare.fa

> rice_bams.txt

# ==============================================================================
# 2. SIMULATE BASELINE READS FROM NIPPONBARE (JAPONICA) & 93-11 (INDICA)
# ==============================================================================
# Creates ~10x coverage paired-end reads for each blueprint so PCAngsd can anchor K=2
wgsim -N 20000000 -1 90 -2 90 Nipponbare.fa nipponbare_1.fq nipponbare_2.fq
bwa mem -t 5 Nipponbare.fa nipponbare_1.fq nipponbare_2.fq | samtools sort -@ 5 -o Nipponbare_ref.sorted.bam
samtools index Nipponbare_ref.sorted.bam
echo "$(pwd)/Nipponbare_ref.sorted.bam" >> rice_bams.txt
rm -f nipponbare_1.fq nipponbare_2.fq

wgsim -N 20000000 -1 90 -2 90 93-11.fa indica9311_1.fq indica9311_2.fq
bwa mem -t 5 Nipponbare.fa indica9311_1.fq indica9311_2.fq | samtools sort -@ 5 -o Indica9311_ref.sorted.bam
samtools index Indica9311_ref.sorted.bam
echo "$(pwd)/Indica9311_ref.sorted.bam" >> rice_bams.txt
rm -f indica9311_1.fq indica9311_2.fq

# ==============================================================================
# 3. DOWNLOAD & MAP YOUR SRA RUNS (ERS468346 / IRIS_313-9937)
# ==============================================================================
for SRR in SRR17694630 SRR17757339 SRR17905093; do
  fasterq-dump ${SRR} --split-files -e 5
  bwa mem -t 5 Nipponbare.fa ${SRR}_1.fastq ${SRR}_2.fastq | samtools sort -@ 5 -o ${SRR}.sorted.bam
  samtools index ${SRR}.sorted.bam
  echo "$(pwd)/${SRR}.sorted.bam" >> rice_bams.txt
  rm -f ${SRR}_1.fastq ${SRR}_2.fastq
done

# ==============================================================================
# 4. CALL GENOTYPE LIKELIHOODS WITH ANGSD (Chromosome 1 = CM000138.1)
# ==============================================================================
/project/stuckert/bioinformatics/software/angsd/angsd -GL 1 -out rice_wgs -nThreads 5 \
-ref $(pwd)/Nipponbare.fa \
-bam $(pwd)/rice_bams.txt \
-minMapQ 30 -minQ 20 \
-doMajorMinor 1 \
-SNP_pval 1e-6 -doMaf 1 \
-minMaf 0.05 \
-skipTriallelic 1 \
-doGlf 2 \
-doBcf 1 \
-dopost 1 -dogeno 1 -docounts 1 \
-r CM000138.1

# ==============================================================================
# 5. RUN PCANGSD FOR STRUCTURE / ADMIXTURE PLOT
# ==============================================================================
pcangsd -b rice_wgs.beagle.gz --admix --out rice_pcangsd_results
