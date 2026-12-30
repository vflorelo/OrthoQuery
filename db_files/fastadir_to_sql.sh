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
file_count=$(echo "${file_list}" | wc -l )
counter=0
echo "INSERT INTO \`species\` (\`species\`,\`gene_count\`) VALUES" > species.sql
for file_name in ${file_list}
do
    counter=$(echo "${counter}" | awk '{print $1 + 1}')
    count=$(grep -c \> ${fasta_dir}/${file_name})
    sp_name=$(echo "${file_name}" | rev | cut -d\. -f2- | rev)
    if [ "${counter}" -lt "${file_count}" ]
    then
        echo "(\"${sp_name}\",${count})," >> species.sql
    else
        echo "(\"${sp_name}\",${count});" >> species.sql
    fi
done



