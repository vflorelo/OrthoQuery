[![DOI](https://zenodo.org/badge/github/527517070.svg)](https://doi.org/10.5281/zenodo.25816843)

<img src="images/logo.png" width="450"/>

# Introduction

One of the most common reasons for running OrthoFinder (or any other Orthology software) is to find the orthologue of a gene you’re interested in. However, when big datasets are compared, it becomes difficult to explore the results mostly because of the size and structure of the expected output.

A simple example of the expected output is a table of orthogroups assignments with one orthogroup per row, one species per column and any number of accession numbers per cell.

|Orthogroup|Species_1    |Species_2    |Species_3           |Species_4|Species_5|
|----------|-------------|-------------|--------------------|---------|---------|
|OG0001    |sp1_a1,sp1_a2|sp2_a1       |sp3_a1,sp3_a2,sp3_a3|         |   sp5_a1|
|OG0002    |             |sp2_b1,sp2_b1|sp3_b1              |sp4_b1   |   sp5_b1|
|OG0003    |sp1_c1       |sp2_c1       |sp3_c1              |         |         |
|OG0004    |             |             |                    |sp4_d1   |   sp5_d1|
|OG0005    |sp1_e1       |             |sp3_e1              |sp4_e1   |   sp5_e1|

The orthogroup OG0001 has two representatives in Species 1, one representative in Species 2, three representatives in Species 3, no representatives in Species 4 and  one representative in Species 5.

Although the overall structure is simple, things get complicated when the analysis includes large sets of species, hundreds of thousands of orthogroups and hundreds of proteins per species per orthogroup.

In addition, although orthology analyses by themselves are quite useful, parsing the results of such analyses and incorporating additional information such as manual annotations can be time consuming and prone to errors in the absence of a standardised platform for the incorporation of manual information.

Here's when OrthoQuery comes in handy. This repo provides tools for building MySQL files necessary to mount a web interface to explore orthology results coupled with information from multiple sources (conserved domains, high-throughput cell biology, etc)

This document deals with the usage of OrthoQuery once it is mounted, users can refer to the [deployment](deployment.md) guide for further instructions.

# Usage

> The web interface starts by loading a number of species present in the orthology analysis to be processed. The idea is that users can select only the species they are interested in.

- The number of sequences available for each species is shown as a badge next to the species name

<img src="images/00_species_list.png" width="450" />

> To select any species, just click on the name, selected species will be marked in blue

<img src="images/03_selected_species.png" width="450"/>

> Once the user has selected the species to be compared, they can define whether to include orthogroups that are present in all species (strict mode: ON) or orthogroups that may or may not be present in all species.
>
> Whatever the case, at this point the user can simply click on "Download" and the backend will generate a tsv file containing the requested orthogroups

<img src="images/01_actions.png" width="450" />

<img src="images/05_download_tsv.png" width="450" />

- Alternatively, the user can start over by clicking on the "Reset" button

## Presets

> Clicking a number of species from a list can be slightly annoying, thus, users can save a list of species as part of a preset by clicking on the "Save preset button". 

<img src="images/02_presets.png" width="450">

> The user is then prompted to type a name for their preset, a descriptive name is recommended so that other users can also employ such preset.

<img src="images/04_save_preset.png" width="350"/>

> Once the user leaves the application, the saved preset will be available for future use. they simply have to select the preset from the drop-down menu and load it with the "Load preset" button.

---

> With the selected species, the user then can search for single or multiple accession numbers in the search box.
>
> The search box can take any number of accession numbers separated by commas. Please be mindful that if the "Strict mode" is on, it is possible that the accession number does not show up because the orthogroup to which it belongs does not have full coverage across the selected species.

<img src="images/06_search_box.png" width="450" />

> The webserver will return the orthogroup to which the search term belongs, and it will be highlighted in the results

<img src="images/07_search_results.png" width="450"/>

> From here, the user can click on the "Download fasta" button and a fasta file will be generated including all the amino-acid sequences present in the selected species for the corresponding orthogroup.

<img src="images/08_download_fasta.png" width="450"/>

> Alternatively, the user can click on "Download tsv" button and a tsv file will be generated with all the available information for all the proteins in the selected species for the corresponding orthogroup

<img src="images/09_download_tsv.png" width="450"/>

> Such information though, is readily available in the OrtrhoQuery information, if the user clicks on the "Info" button, a new panel appears showing the amino-acid sequences of each protein from each species of the current orthogroup.
>
> OrthoQuery was designed mostly to correlate spatial proteomics data with orthology inference, thus, if a protein has a sub-cellular location assigned by means of LOPIT or similar experiments, the accession number will be highlighted in red.
>
> Once the user clicks on the description of the protein, the sub-cellular location and other ancillary information will appear. In the example below, we can see that the query protein "CAMPCHE_11486" from *Perkinsus chesapeaki* has homologues in *Plasmodium falciparum* and *Toxoplasma gondii*, and all of them share the same sub-cellular location and associated functional domains.
>
> Based on that, it is not unrealistic to hypothesise that other proteins in the same orthogroup might be targeted to the nucleus.

<img src="images/10_OG_info.png" width="450">

# Notes and limitations

- While the database itself is *fast*, the backend creates MySQL queries that depend on the number of selected species, thus, if the user selects all species in an experiment, and the "Strict mode" is turned on, the queries might take longer to be processed.
- On the other hand, if a user wants to compare only two or three species, a cleaner approach would be to use `get_one_to_one.py` from the [OrthoCode](https://github.com/camwallerlab/OrthoCode) repository.