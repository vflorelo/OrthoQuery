#!/bin/bash
accession=$1
tsv_file="interpro.tsv"
datablock=$(grep -w ${accession} ${tsv_file})
ann_str=$(echo "${datablock}" | cut -f2,3 | sort -V | uniq | perl -pe 's/\t/\:/;s/\n/\|/g' | perl -pe 's/\|$//')
ipr_str=$(echo "${datablock}" | cut -f4   | sort -V | uniq | grep IPR | awk '{print "InterPro:"$1}' | perl -pe 's/\n/\|/' | perl -pe 's/\|$//')
dom_str=$(echo -e "${accession}\t${ann_str}|${ipr_str}" | perl -pe 's/\|$//')
echo "${dom_str}"
