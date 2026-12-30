#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --target_dir -> Directory with individual sql files (required)"
    echo "  --db_name    -> Name of the database to push files into [\"orthoquery\"]"
	}
export -f usage
while [ "$1" != "" ]
do
    case $1 in
        --target_dir )
            shift
            target_dir=$1
            ;;
        --db_name )
            shift
            db_name=$1
            ;;
		--help     )
            usage
            exit 0
            ;;
	esac
	shift
done

mysql -u dummy -h localhost -d ${db_name} < ${target_dir}/orthoquery.sql

mysql -u dummy -h localhost -d ${db_name} < ${target_dir}/create_orthogroups_full.sql

mysql -u dummy -h localhost -d ${db_name} < ${target_dir}/species.sql

oq_list=$(ls ${target_dir}/oq_chunk_*.sql)
for oq in ${oq_list}
do
    mysql -u dummy -h localhost -d ${db_name} < ${oq}
done

og_list=$(ls ${target_dir}/og_chunk_*.sql)
for og in ${og_list}
do
    mysql -u dummy -h localhost -d ${db_name} < ${og}
done