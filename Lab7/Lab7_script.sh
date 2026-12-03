# Lab 7 Script

#!/bin/bash

STAR --runMode genomeGenerate --genomeDir /project/stuckert/mameje/BIOL4324-Bioinformatics/Lab7 --genomeFastaFiles /project/stuckert/bioinformatics/rnaseq/D.sechellia_GCF_004382195.2.fa --sjdbGTFfile /project/stuckert/bioinformatics/rnaseq/D.sechellia.gff --genomeSAindexNbases 12

for file in /project/stuckert/bioinformatics/rnaseq/*.fastq
do

   name="${file##*/}"
 
STAR --runMode alignReads --genomeDir /project/stuckert/mameje/BIOL4324-Bioinformatics/Lab7  --readFilesIn "$file" --readFilesCommand cat --outSAMtype BAM Unsorted --outFileNamePrefix "./${name}_"

        # run htseq-count
        htseq-count -f bam \
        -t exon \
        -i Parent "./${name}_Aligned.out.bam" /project/stuckert/bioinformatics/rnaseq/D.sechellia.gff > "./${name}.sam.gene.counts"

	rm "./${name}_Aligned.out.bam"
done


# after everything is finished, please rm bam files to free up disk space


# count as a base iteration
count=1
for counts in *.sam.gene.counts
do
	if [ $count -eq 1 ]
	then
		printf "gene\t$(echo $counts)\n" > gene.table.tsv
		cat $counts >> gene.table.tsv
		# iterate count to escape the first if/then statement
		# the point of this is to get the gene row names.
		((count++))
	else
		printf "\t$(echo $counts)\n" > tmp
		awk '{print $2}' $counts >> tmp
		paste gene.table.tsv tmp > tmp2
		mv tmp2 gene.table.tsv
	fi
done

rm -f tmp
