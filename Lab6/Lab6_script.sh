#!/bin/bash
#SBATCH --job-name=fastqc_map
#SBATCH -t 1-00:01
#SBATCH --cpus-per-task=5
#SBATCH --mem=15Gb
#SBATCH --output=fastqc_map.%j.out
#SBATCH --error=fastqc_map.%j.err


# Add java
module add java


# md5values.txt vs md5sum /project/stuckert/bioinformatics/mapping/*.fastq
fqc=/project/stuckert/mameje/BIOL4324-Bioinformatics/Lab6/FastQC/fastqc

CUR_DIR=$(pwd)

cd /project/stuckert/bioinformatics/mapping/

md5sum -c md5values.txt > $CUR_DIR/md5_results.txt

mv md5_results.txt $CUR_DIR

cd $CUR_DIR


#fastqc file extrapolotaion
$fqc --outdir . /project/stuckert/bioinformatics/mapping/*.fastq

#fastp onto fastqc files


GENOME="/project/stuckert/mameje/BIOL4324-Bioinformatics/Lab6/ncbi_dataset/data/GCA_004382195.2/GCA_004382195.2_ASM438219v2_genomic.fna"


# Index the genome
./bwa-mem2-2.2.1_x64-linux/bwa-mem2 index $GENOME

# 3. Create a directory inside Lab6 to store your output alignment files
mkdir -p ./aligned_reads

# 4. Loop through your sample accessions text file
while read sample; do
    echo "Aligning sample: $sample"
    
    # Define paired-end input tracks from the shared class directory
    IN1="/project/stuckert/bioinformatics/mapping/${sample}_1.fastq"
    IN2="/project/stuckert/bioinformatics/mapping/${sample}_2.fastq"
    
    # Define your personal output path
    OUT_SAM="./aligned_reads/${sample}_aligned.sam"
    
    # Run the alignment using BOTH paired-end files
    ./bwa-mem2-2.2.1_x64-linux/bwa-mem2 mem -o "$OUT_SAM" "$GENOME" "$IN1" "$IN2"

done < D.sech.accessions.txt

echo "Alignment complete!"
