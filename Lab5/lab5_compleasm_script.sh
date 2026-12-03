#!/bin/bash
#SBATCH --job-name=drosophila_download
#SBATCH -t 1-00:01
#SBATCH --cpus-per-task=5
#SBATCH --mem=15Gb
#SBATCH --output=drosophila_download_%j.out
#SBATCH --error=drosophila_download_%j.err

cd "/project/stuckert/mameje/BIOL4324-Bioinformatics/Lab5/"
singularity exec -B ${PWD} compleasm_v0.2.9.sif compleasm download drosophila_odb12.2
