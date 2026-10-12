#!/bin/bash
SBATCH --job-name=She_turned_me_into_a_newt
SBATCH --mem=10G
SBATCH --time=05:00:00
SBATCH --output=She_turned_me_into_a_newt

mkdir -p newt
cd newt

# Download file 1 if it does not already exist
if [ -f "Taricha_granulosa_subsampled.1.fq" ]; then
    echo "File 1: Taricha_granulosa_subsampled.1.fq is already present."
else
    echo "File 1: Taricha_granulosa_subsampled.1.fq is not present. Downloading now..."
    wget https://raw.githubusercontent.com/AdamStuckert/Gen711/master/Lab/Files/Taricha_granulosa_subsampled.1.fq
fi

# Download file 2 if it does not already exist
if [ -f "Taricha_granulosa_subsampled.2.fq" ]; then
    echo "File 2: Taricha_granulosa_subsampled.2.fq is already present."
else
    echo "File 2: Taricha_granulosa_subsampled.2.fq is not present. Downloading now..."
    wget https://raw.githubusercontent.com/AdamStuckert/Gen711/master/Lab/Files/Taricha_granulosa_subsampled.2.fq
fi
