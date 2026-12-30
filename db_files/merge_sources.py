#!/usr/bin/python3
import argparse
import pandas as pd

parser = argparse.ArgumentParser(prog="OrthoCode.py",
                                 description="A simple program to determine origin and evolution of gene families",
                                 epilog="""LICENSE:
                                 Distributed under the GNU General Public License (GPLv3). See License.md
                                 https://github.com/vflorelo/OrthoCode""")
parser.add_argument("-g",
                    "--og_file",
                    type=argparse.FileType("r"),
                    required=True,
                    help="A two-column tsv file with accession numbers and orthogroup ids")
parser.add_argument("-q",
                    "--seq_file",
                    type=argparse.FileType("r"),
                    required=True,
                    help="A two-column tsv file with accession numbers and amino-acid sequences")
parser.add_argument("-s",
                    "--sp_file",
                    type=argparse.FileType("r"),
                    required=True,
                    help="A two-column tsv file with accession numbers and species names")
parser.add_argument("-d",
                    "--dom_file",
                    type=argparse.FileType("r"),
                    required=False,
                    help="A two-column tsv file with accession numbers and domains")
parser.add_argument("-l",
                    "--loc_file",
                    type=argparse.FileType("r"),
                    required=False,
                    help="A two-column tsv file with accession numbers and locations")

args     = parser.parse_args()
dom_file = args.dom_file
loc_file = args.loc_file
og_file  = args.og_file
seq_file = args.seq_file
sp_file  = args.sp_file

og_df  = pd.read_csv(og_file, sep="\t", header=None,names=["accession","orthogroup"], index_col="accession")
sp_df  = pd.read_csv(sp_file, sep="\t", header=None,names=["accession","species"],    index_col="accession")
seq_df = pd.read_csv(seq_file,sep="\t", header=None,names=["accession","sequence"],   index_col="accession")

out_df = sp_df.join(seq_df)
out_df = out_df.join(og_df)

if (dom_file != None):
    dom_df = pd.read_csv(dom_file, sep="\t", header=None,names=["accession","domains"], index_col="accession")
    out_df = out_df.join(dom_df)

if (loc_file != None):
    loc_df = pd.read_csv(loc_file, sep="\t", header=None,names=["accession","location"], index_col="accession")
    out_df = out_df.join(loc_df)

out_df.to_csv("orthoquery.tsv",sep="\t")
