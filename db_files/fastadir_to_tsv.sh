#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --fasta_dir -> directory containing amino-acid sequences used in the orthology analysis (mandatory)"
	}
export -f usage
while [ "$1" != "" ]
do
    case $1 in
        --fasta_dir )
            shift
            fasta_dir=$(realpath $1)
            ;;
		--help     )
            usage
            exit 0
            ;;
	esac
	shift
done

file_list=$(ls ${fasta_dir} | sort -V | uniq)
echo > accession2sequence.tmp.tsv
echo > accession2species.tmp.tsv
for file_name in ${file_list}
do
    sp_name=$(echo "${file_name}" | rev | cut -d\. -f2- | rev)
    perl -pe 'if(/\>/){s/ .*//;s/$/\t/};s/\n//g;s/\>/\n/g' ${fasta_dir}/${file_name} | grep -v ^$ | grep . | sort -V | uniq >> accession2sequence.tmp.tsv
    grep  ">" ${fasta_dir}/${file_name} | cut -d">" -f2 | perl -pe "s/ .*//" | awk -v sp_name="${sp_name}" 'BEGIN{OFS="\t"}{print $1,sp_name}' | sort -V | uniq >> accession2species.tmp.tsv
done
sort -V accession2sequence.tmp.tsv | uniq | grep -v ^$ | grep . > accession2sequence.tsv
sort -V accession2species.tmp.tsv  | uniq | grep -v ^$ | grep . > accession2species.tsv

rm accession2sequence.tmp.tsv accession2species.tmp.tsv