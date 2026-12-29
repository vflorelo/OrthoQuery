#!/bin/bash
fasta_file=$1
species=$(echo ${fasta_file} | rev | cut -d\. -f2- | rev)
fasta2tsv.sh ${fasta_file} | perl -pe 's/\>//' | sort -V | uniq > ${species}.seq.tsv
grep \> ${fasta_file} | cut -d\> -f2 | awk -v species="\t" '{print $1 "\t" species}' | sort -V | uniq > ${species}.sp.tsv
