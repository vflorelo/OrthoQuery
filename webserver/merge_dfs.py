#!/usr/bin/python3
import pandas as pd
sp_df  = pd.read_csv("accession2species.tsv",     sep="\t", index_col="accession")
seq_df = pd.read_csv("accession2sequence.tsv",    sep="\t", index_col="accession")
loc_df = pd.read_csv("accession2location.tsv",    sep="\t", index_col="accession")
dom_df = pd.read_csv("accession2domains.tsv",     sep="\t", index_col="accession")
og_df  = pd.read_csv("accession2orthogroups.tsv", sep="\t", index_col="accession")
out_df = sp_df.join(loc_df)
out_df = out_df.join(dom_df)
out_df = out_df.join(seq_df)
out_df = out_df.join(og_df)
out_df.to_csv("orthoquery.tsv",sep="\t")
