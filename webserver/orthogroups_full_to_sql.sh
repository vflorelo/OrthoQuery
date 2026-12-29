#!/bin/bash
target_dir="orthogroups_full_sql_files"
mkdir -p ${target_dir}
tsv_file="orthogroups.full.tsv"
num_rows=$(wc -l ${tsv_file} | awk '{print $1}')
query_count=$(echo ${num_rows} | awk '{modulo=$1%1000}{if(modulo==0){print $1/1000}else{print (($1-modulo)/1000)+1 }}')
for i in $(seq -w 1 ${query_count})
do
    echo "${i} out of ${query_count}"
    start_line=$(echo ${i} | awk '{print (($1-1)*1000)+1}')
    datablock=$(tail -n+${start_line} ${tsv_file} | head -n 1000)
    row_count=$(echo "${datablock}" | wc -l)
    head -n1 ${tsv_file} | perl -pe 's/^/INSERT INTO \`orthogroups_full\` \(\`/;s/$/\`\) VALUES/;s/\t/\`,\`/g' > ${target_dir}/chunk_${i}.sql
    echo "${datablock}" | perl -pe 's/\t/\",\"/g;s/^/\(\"/;s/$/\"\)/' | awk -v row_count="${row_count}" '{if(NR==row_count){print $0";"}else{print $0","}}' | perl -pe 's/\"\"/NULL/g' >> ${target_dir}/chunk_${i}.sql
done
