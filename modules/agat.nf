#!/bin/bash

process agat{

    container "quay.io/biocontainers/agat:1.5.0--pl5321hdfd78af_0"
    publishDir "${experiment}/results/agat", mode: "symlink"

    input:
    path $gff
    val experiment

    output:
    path "${gff.simpleName}_standardized.gff3", emit: standardized_gff

    script:
    """
    agat_covert_sp_gff2gff.pl -g $gff -o ${gff.simpleName}_standardized.gff3
    """
}