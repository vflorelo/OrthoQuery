#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --tsv_file -> Table containing orthogroup assignments, one orthogroup per row, one species per column (mandatory)"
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
        --threads )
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


num_proc=$(nproc)
if [ -z "${threads}" ]
then
    threads=${num_proc}
else
    threads_test=$(echo -e "${threads}\t${num_proc}" | awk '{if((int($1)==$1) && ($1<=$2)){print $1}}')
    if [ -z "${threads_test}" ]
    then
        echo "Invalid threads value. Exiting"
        exit
    fi
fi

function get_acc_list() {
    og_id=$1
    tsv_file=$2
    grep -w ${og_id} ${tsv_file} | cut -f2- | perl -pe 's/\,/\n/g;s/\t/\n/g' | sort -V | uniq | grep -v ^$ | perl -pe "s/$/\t${og_id}/"
    }
export -f get_acc_list


og_list=$(tail -n+2 ${tsv_file}  | cut -f1 | sort -V | uniq )
og_count=$(echo "${og_list}" | wc -l)
og_iters=$(echo ${og_count} | awk '{modulo=$1%1000}{if(modulo==0){print $1/1000}else{print (($1-modulo)/1000)+1 }}')

for iter in $(seq 1 ${og_iters})
do
    echo "${iter} out of ${og_iters}"
    start_line=$(echo "${iter}" | awk '{print (($1-1)*1000)+1}')
    og_sub_list=$(echo "${og_list}" | tail -n+${start_line} | head -n1000)
    parallel -j ${threads} get_acc_list ::: "${og_sub_list[@]}" ::: ${tsv_file} >> accession2orthogroups.tmp.tsv
done


sort -V accession2orthogroups.tmp.tsv | uniq > accession2orthogroups.tsv

rm accession2orthogroups.tmp.tsv