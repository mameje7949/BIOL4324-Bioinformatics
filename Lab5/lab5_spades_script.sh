#!/bin/bash
#SBATCH --job-name=drosopohila_spades
#SBATCH -t 1-00:01
#SBATCH --cpus-per-task=5
#SBATCH --mem=15Gb
#SBATCH --output=drosopohila_spades.%j.out
#SBATCH --error=drosopohila_spades.%j.err


cd "/project/stuckert/mameje/BIOL4324-Bioinformatics/Lab5/"
singularity exec -B "$PWD,/project/stuckert/bioinformatics/lab5_genome_assembly" compleasm_v0.2.9.sif compleasm run --assembly_path /project/stuckert/bioinformatics/lab5_genome_assembly/SPAdes.scaffolds.fasta --output_dir drosophila_spades --threads 5 --lineage drosophila --library_path "$PWD/mb_downloads"

