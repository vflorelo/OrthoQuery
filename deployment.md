<img src="images/logo.png" width="450"/>
# Deployment guiee for OrthoQuery

The following steps are required for mounting OrthoQuery in a LAMP web-server.

All the code below has been tested and it should work out-of-the-box for any given orthology analysis provided the user has the necessary files:

- A table with orthogroup assignments with one orthogroup per row, one species per column and any number of accession numbers per cell.

|Orthogroup|Species_1    |Species_2    |Species_3           |Species_4|Species_5|
|----------|-------------|-------------|--------------------|---------|---------|
|OG0001    |sp1_a1,sp1_a2|sp2_a1       |sp3_a1,sp3_a2,sp3_a3|         |   sp5_a1|
|OG0002    |             |sp2_b1,sp2_b1|sp3_b1              |sp4_b1   |   sp5_b1|
|OG0003    |sp1_c1       |sp2_c1       |sp3_c1              |         |         |
|OG0004    |             |             |                    |sp4_d1   |   sp5_d1|
|OG0005    |sp1_e1       |             |sp3_e1              |sp4_e1   |   sp5_e1|

- The amino-acid sequences used in the analysis in fasta format
- Ancillary tables containing:
- - functional domains
- - sub-cellular location<sup>*</sup>

# Server requirements

- Apache or nginx
- PHP 8+
- MySQL 10+
- dos2unix
- gnu-parallel

All the php scripts provided in this repo connect to the MySQL server with a "dummy" user with passwordless access but limited permissions. You can either create a "dummy" username in your MySQL server or adjust the variables in the PHP scripts.

Some of the queries can take some time to process, it might be a good idea to adjust the maximum execution time in your php.ini config file.

Depending on the number of species and number of sequences, the database size is relatiely small, additionally, the provided shell scripts include indexing of the databases, thus, memory footprint should be relatively small regardless of the database size and usage

Since the code is reusable for multiple databases, the following procedure can be applied to any number of orthology results, just make sure to adjust the name of your databases in the PHP scripts

# Procedure

## MySQL

Users need the following files:

- A tsv file containing orthogroup assignments, one orthogroup per row, one species per column.
- A tsv file containing unassigned sequences, i.e. species-specific sequences.
- A directory containing the fasta files used in the orthology analysis.

Such files should be present in the [`db_files`](db_files) directory where all the shell scripts to prepare the database are.

A wrapper script [`create_db.sh`](db_files/create_db.sh) is provided and it will create all the required SQL files to be placed in a user-defined directory, run `./create_db.sh --help` inside the `db_files` directory for all the required options.

Once the sql files have been placed in the target directory, the user can then run `./push_db_files.sh` to push the database files to the SQL server.

# Testing

An example of the required files is placed in the `example` directory inside the `db_files`, so, users can run `create_db.sh` using the files provided there.

# Notes

- While the shell scripts in this repo should work for any given set of files provided they are in the right format, the installation time can take longer depending on the number of species and the complexity of the orthologous groups.
- Orthology analyses do not provide information on sub-cellular locations, thus, files with that information should be produced manually.
- An ancillary script `parse_domains.sh` is provided to automatically create a tsv file with accession numbers and conserved domains based on interproscan output, the user should run such analyses separately.

## Web server

Once the MySQL files have ben pushed to the SQL server, the user only needs to place the files under `web_server` in a writable location in the web server (`/var/www/html/orthoquery`), the `css.tar.gz` and `js.tar.gz` need to be decompressed.

The target directory needs to be writable by the user running the server (www-data in Ubuntu)