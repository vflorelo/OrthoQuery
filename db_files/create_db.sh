#!/bin/bash
function usage(){
    echo "Options:"
    echo "  --og_file    -> Table containing orthogroup assignments, one orthogroup per row, one species per column (mandatory)"
    echo "  --xcl_file   -> Table containing unassigned sequences (species exclusive, optional)"
    echo "  --dom_file   -> Two-column table containing accession numbers and functional domains (optional)"
    echo "  --loc_file   -> Two-column table containing accession numbers and sub-cellular localizations (optional)"
    echo "  --fasta_dir  -> Directory containing FASTA files (required)"
    echo "  --target_dir -> Directory to place individual sql files (required)"
    echo "  --threads    -> number of threads for parallel processing [$(nproc)]"
	}
export -f usage
while [ "$1" != "" ]
do
    case $1 in
        --og_file )
            shift
            og_file=$1
            ;;
        --xcl_file )
            shift
            xcl_file=$1
            ;;
        --dom_file )
            shift
            dom_file=$1
            ;;
        --loc_file )
            shift
            loc_file=$1
            ;;
        --fasta_dir )
            shift
            fasta_dir=$1
            ;;
        --target_dir )
            shift
            target_dir=$1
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

mkdir -p ${target_dir}

if [ ! -z "${xcl_file}" ]
then
    echo "Exclusive sequences file provided. Merging with orthogroups file"
    cat ${og_file} <(tail -n +2 ${xcl_file}) > ${target_dir}/orthogroups.tsv
else
    cp ${og_file} ${target_dir}/orthogroups.tsv
fi

echo "Creating database files in ${target_dir}"

cp orthoquery.sql ${target_dir}/orthoquery.sql

echo "Creating accession2orthogroups.tsv file"
./accession_to_orthogroup.sh --tsv_file ${target_dir}/orthogroups.tsv --threads ${threads} 

mv accession2orthogroups.tsv ${target_dir}/accession2orthogroups.tsv

echo "Creating orthogroups database"
./create_orthogroups_db.sh --tsv_file ${target_dir}/orthogroups.tsv

mv create_orthogroups_full.sql ${target_dir}/create_orthogroups_full.sql

echo "Creating species database"
./fastadir_to_sql.sh --fasta_dir ${fasta_dir}

mv species.sql ${target_dir}/species.sql

echo "Creating accession2sequence.tsv and accession2species.tsv files"
./fastadir_to_tsv.sh --fasta_dir ${fasta_dir}

mv accession2sequence.tsv ${target_dir}/accession2sequence.tsv

mv accession2species.tsv ${target_dir}/accession2species.tsv

echo "Creating orthogroups SQL files"
./orthogroups_to_sql.sh --tsv_file ${target_dir}/orthogroups.tsv --target_dir ${target_dir}

echo "Creating aggregated main tsv file"
./merge_sources.py \
    --og_file ${target_dir}/accession2orthogroups.tsv \
    --seq_file ${target_dir}/accession2sequence.tsv \
    --sp_file ${target_dir}/accession2species.tsv \
    --dom_file ${dom_file} \
    --loc_file ${loc_file}

mv orthoquery.tsv ${target_dir}/orthoquery.tsv

echo "Creating orthoquery SQL files"
./orthoquery_to_sql.sh --tsv_file ${target_dir}/accession2orthogroups.tsv --target_dir ${target_dir}