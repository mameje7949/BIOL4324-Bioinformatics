# Lab 9 Script

#!/bin/bash

for gene in Adh COI G6pd Rho SdhA
do
	cat /project/stuckert/bioinformatics/phylogenomics/*_"${gene}".fasta | mafft --auto - > "aligned_genes/${gene}_aligned.fasta"
done

cp aligned_genes/*_aligned.fasta multi_locus_alignments/

sed -i 's/^\([^_]*_[^_]*\).*/\1/' multi_locus_alignments/*_aligned.fasta

iqtree3 \
 -s multi_locus_alignments \
  -B 1000

grep "Best-fit model" multi_locus_alignments.iqtree

