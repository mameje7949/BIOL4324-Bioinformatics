#!/bin/bash
#SBATCH --job-name=rice_finish
#SBATCH --output=rice_finish_%j.out
#SBATCH --error=rice_finish_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=5
#SBATCH --mem=32G
#SBATCH --time=02:00:00

set -euo pipefail

ANGSD="/project/stuckert/bioinformatics/software/angsd/angsd"
NIPPONBARE="$(pwd)/ncbi_dataset/data/GCA_001433935.1/GCA_001433935.1_IRGSP-1.0_genomic.fna"

# 1. Sort SRR17694630.sam using /tmp on the compute node to avoid /project/stuckert disk limit
python3 -c "import pysam; pysam.sort('-@', '5', '-m', '2G', '-T', '/tmp/srr_sort', '-o', 'SRR17694630.sorted.bam', 'SRR17694630.sam'); pysam.index('SRR17694630.sorted.bam')"

# Free ~18 GB immediately!
rm -f SRR17694630.sam

# 2. Rebuild rice_bams.txt with all 3 sorted BAMs
printf "%s/nipponbare.sorted.bam\n%s/indica9311.sorted.bam\n%s/SRR17694630.sorted.bam\n" "$(pwd)" "$(pwd)" "$(pwd)" > rice_bams.txt

# 3. Call Genotype Likelihoods with ANGSD (Chromosome 1 = AP014957.1)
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

# 4. Run PCAngsd for Structure/Admixture Plot (K=2)
module load python/3.12
pcangsd -b rice_wgs.beagle.gz --admix --admix_K 2 --out rice_pcangsd_results
