#!/bin/bash

process further_agat{

    container "quay.io/biocontainers/agat:1.4.2--pl5321hdfd78af_0"
    publishDir "${experiment}/results/agat", mode: "symlink"

    input:
    path fasta
    path standardized_gff
    val experiment

    output:
    path "${standardized_gff.simpleName}_prepared.gff3", emit: prepared_gff

    script:
    """
    /usr/local/bin/agat_sp_ensembl_output_style.pl -g $standardized_gff -o ${standardized_gff.simpleName}_prepared.gff3
    """

}