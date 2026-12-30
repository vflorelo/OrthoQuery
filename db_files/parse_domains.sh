#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --tsv_file -> tsv file containing interproscan annotations (required)"
    echo "  --threads  -> number of threads for parallel processing [$(nproc)]"
	}
export -f usage
while [ "$1" != "" ]
do
    case $1 in
        --tsv_file )
            shift
            tsv_file=$1
            ;;
        --threads  )
            shift
            threads=$1
            ;;
		--help     )
            usage
            exit 0
            ;;
	esac
	shift
done



function get_domains() {
    accession=$1
    tsv_file=$2
    datablock=$(grep -w ${accession} ${tsv_file})
    ann_str=$(echo "${datablock}" | cut -f2,3 | sort -V | uniq | perl -pe 's/\t/\:/;s/\n/\|/g' | perl -pe 's/\|$//')
    ipr_str=$(echo "${datablock}" | cut -f4   | sort -V | uniq | grep IPR | awk '{print "InterPro:"$1}' | perl -pe 's/\n/\|/' | perl -pe 's/\|$//')
    dom_str=$(echo -e "${accession}\t${ann_str}|${ipr_str}" | perl -pe 's/\|$//')
    echo "${dom_str}"
    }
export -f get_domains

source_list=$(echo -e "CDD\nGene3D\nInterPro\nNCBIfam\nPIRSF\nPRINTS\nPfam\nSFLD\nSMART\nSUPERFAMILY")
cut -f1,4,5,12 ${tsv_file} | grep -wFf <(echo "$source_list" ) | sort -V | uniq > interpro.tmp.tsv
id_list=$(cut -f1 interpro.tmp.tsv  | sort -V | uniq )

id_count=$(echo "${id_list}" | wc -l)
id_iters=$(echo ${id_count} | awk '{modulo=$1%1000}{if(modulo==0){print $1/1000}else{print (($1-modulo)/1000)+1 }}')

for iter in $(seq 1 ${id_iters})
do
    echo "${iter} out of ${id_iters}"
    start_line=$(echo "${iter}" | awk '{print (($1-1)*1000)+1}')
    id_sub_list=$(echo "${id_list}" | tail -n+${start_line} | head -n1000)
    parallel -j ${threads} get_domains ::: "${id_sub_list[@]}" ::: interpro.tmp.tsv >> accession2domains.tmp.tsv
done
sort -V accession2domains.tmp.tsv | uniq > accession2domains.tsv
rm interpro.tmp.tsv accession2domains.tmp.tsv