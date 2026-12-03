#!/bin/bash
#SBATCH --job-name=rice_admix
#SBATCH --output=rice_admix_%j.out
#SBATCH --error=rice_admix_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=5
#SBATCH --mem=32G
#SBATCH --time=06:00:00

set -euo pipefail

# Clean up failed empty files from earlier run
rm -f Nipponbare.fa.gz 93-11.fa.gz

BWA2="/project/stuckert/mameje/BIOL4324-Bioinformatics/Lab6/bwa-mem2-2.2.1_x64-linux/bwa-mem2"
ANGSD="/project/stuckert/bioinformatics/software/angsd/angsd"
NIPPONBARE="$(pwd)/ncbi_dataset/data/GCA_001433935.1/GCA_001433935.1_IRGSP-1.0_genomic.fna"
INDICA9311="$(pwd)/ncbi_dataset/data/GCA_000004655.2/GCA_000004655.2_ASM465v1_genomic.fna"

# 1. Index Nipponbare with bwa-mem2 and pysam (faidx)
$BWA2 index "$NIPPONBARE"
python3 -c "import pysam; pysam.faidx('$NIPPONBARE')"

# 2. Generate synthetic 90bp paired-end reads for Nipponbare (Japonica) & 93-11 (Indica) baselines
python3 - << 'PYEOF'
import random

def sim_reads(fasta, prefix, n_pairs=3000000, read_len=90, insert=300):
    seqs = []
    cur = []
    with open(fasta) as f:
        for line in f:
            if line.startswith(">"):
                if cur:
                    seqs.append("".join(cur))
                    cur = []
            else:
                cur.append(line.strip())
        if cur:
            seqs.append("".join(cur))
    # Focus on Chromosome 1 (first contig) for fast, deep coverage
    chrom = seqs[0]
    comp = str.maketrans("ACGTacgtNn", "TGCAtgcaNn")
    max_start = len(chrom) - insert - 1
    with open(f"{prefix}_1.fq", "w") as f1, open(f"{prefix}_2.fq", "w") as f2:
        for i in range(n_pairs):
            pos = random.randint(0, max_start)
            r1 = chrom[pos:pos+read_len]
            r2 = chrom[pos+insert-read_len:pos+insert].translate(comp)[::-1]
            if "N" in r1 or "N" in r2:
                continue
            qual = "I" * read_len
            f1.write(f"@{prefix}_{i}/1\n{r1}\n+\n{qual}\n")
            f2.write(f"@{prefix}_{i}/2\n{r2}\n+\n{qual}\n")

sim_reads("ncbi_dataset/data/GCA_001433935.1/GCA_001433935.1_IRGSP-1.0_genomic.fna", "nipponbare")
sim_reads("ncbi_dataset/data/GCA_000004655.2/GCA_000004655.2_ASM465v1_genomic.fna", "indica9311")
PYEOF

> rice_bams.txt

# 3. Map, Sort, and Index Nipponbare baseline, 93-11 baseline, and Rocca (SRR17694630)
for SAMPLE in nipponbare indica9311 SRR17694630; do
  if [ "$SAMPLE" == "SRR17694630" ]; then
    R1="SRR17694630_1.fastq.gz"
    R2="SRR17694630_2.fastq.gz"
  else
    R1="${SAMPLE}_1.fq"
    R2="${SAMPLE}_2.fq"
  fi

  $BWA2 mem -t 5 -o "${SAMPLE}.sam" "$NIPPONBARE" "$R1" "$R2"
  python3 -c "import pysam; pysam.sort('-@', '5', '-o', '${SAMPLE}.sorted.bam', '${SAMPLE}.sam'); pysam.index('${SAMPLE}.sorted.bam')"
  rm -f "${SAMPLE}.sam"
  [ "$SAMPLE" != "SRR17694630" ] && rm -f "$R1" "$R2"

  echo "$(pwd)/${SAMPLE}.sorted.bam" >> rice_bams.txt
done

# 4. Call Genotype Likelihoods with ANGSD (Chromosome 1 = AP014957.1)
$ANGSD -GL 1 -out rice_wgs -nThreads 5 \
  -ref "$NIPPONBARE" \
  -bam "$(pwd)/rice_bams.txt" \
  -minMapQ 30 -minQ 20 \
  -doMajorMinor 1 \
  -SNP_pval 1e-6 -doMaf 1 \
  -minMaf 0.05 \
  -skipTriallelic 1 \
  -doGlf 2 \
  -doBcf 1 \
  -dopost 1 -dogeno 1 -docounts 1 \
  -r AP014957.1

# 5. Run PCAngsd for Structure/Admixture Plot (K=2 for Japonica vs Indica)
module load python/3.12
pcangsd -b rice_wgs.beagle.gz --admix --admix_K 2 --out rice_pcangsd_results
