#!/bin/bash
id=$1
tsv_file="orthogroups.full.tsv"
og=$(grep -w -F "${id}" "${tsv_file}" | cut -f1 | head -n1 )
echo -e "${id}\t${og}"
