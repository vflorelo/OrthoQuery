#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --target_dir -> Directory to place individual sql files (required)"
    echo "  --tsv_file   -> Table containing orthogroup assignments, one orthogroup per row, one species per column (mandatory)"
	}
export -f usage
while [ "$1" != "" ]
do
    case $1 in
        --target_dir )
            shift
            target_dir=$1
            ;;
        --tsv_file   )
            shift
            tsv_file=$1
            ;;
		--help       )
            usage
            exit 0
            ;;
	esac
	shift
done



mkdir -p ${target_dir}
dos2unix ${tsv_file}
perl -pi -e 's/ //g' ${tsv_file}
num_rows=$(wc -l ${tsv_file} | awk '{print $1}')
query_count=$(echo ${num_rows} | awk '{modulo=$1%1000}{if(modulo==0){print $1/1000}else{print (($1-modulo)/1000)+1 }}')
for i in $(seq -w 1 ${query_count})
do
    echo "${i} out of ${query_count}"
    if [ "${i}" -eq 1 ]
    then
        start_line="2"
        datablock=$(tail -n+${start_line} ${tsv_file} | head -n 999)
    else
        start_line=$(echo ${i} | awk '{print (($1-1)*1000)+1}')
        datablock=$(tail -n+${start_line} ${tsv_file} | head -n 1000)
    fi
    head -n1 ${tsv_file} | perl -pe 's/^/INSERT INTO \`orthogroups_full\` \(\`/;s/$/\`\) VALUES/;s/\t/\`,\`/g' > ${target_dir}/og_chunk_${i}.sql
    row_count=$(echo "${datablock}" | wc -l)
    echo "${datablock}"  | perl -pe 's/\t/\",\"/g;s/^/\(\"/;s/$/\"\)/' | awk -v row_count="${row_count}" '{if(NR==row_count){print $0";"}else{print $0","}}' | perl -pe 's/\"\"/NULL/g' >> ${target_dir}/og_chunk_${i}.sql
done
