#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --tsv_file   -> Table containing orthogroup assignments, one orthogroup per row, one species per column (mandatory)"
	}
export -f usage
while [ "$1" != "" ]
do
    case $1 in
        --tsv_file )
            shift
            tsv_file=$1
            ;;
		--help     )
            usage
            exit 0
            ;;
	esac
	shift
done
dos2unix ${tsv_file}
perl -pi -e 's/ //g' ${tsv_file}
echo "CREATE TABLE \`orthoquery\`.\`orthogroups_full\` ("       > create_orthogroups_full.sql
echo "  \`assoc\` int(9) NOT NULL AUTO_INCREMENT PRIMARY KEY," >> create_orthogroups_full.sql
col_names=$(./get_tsv_headers.sh ${tsv_file} | cut -d":" -f2- )
num_cols=$(echo "${col_names}" | wc -l)
counter=0
for col_name in ${col_names}
do
    counter=$(echo "${counter}" | awk '{print $1+1}')
    if [ "${counter}" -eq 1 ]
    then
        echo "\`orthogroup\` text COLLATE utf8mb4_general_ci NULL,"    >> create_orthogroups_full.sql
    elif [ "${counter}" -eq "${num_cols}" ]
    then
        echo "  \`${col_name}\` text COLLATE utf8mb4_general_ci NULL " >> create_orthogroups_full.sql
    else
        echo "  \`${col_name}\` text COLLATE utf8mb4_general_ci NULL," >> create_orthogroups_full.sql
    fi
done
echo ") ENGINE='InnoDB'   COLLATE 'utf8mb4_general_ci';" >> create_orthogroups_full.sql