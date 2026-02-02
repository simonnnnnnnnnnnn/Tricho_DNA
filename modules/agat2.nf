#!/bin/bash

process agat2{

    container "quay.io/biocontainers/agat:1.4.2--pl5321hdfd78af_0"
    publishDir "${experiment}/results/agat", mode: "symlink"

    input:
    path augustus_gff
    val experiment

    output:
    path "${augustus_gff.simpleName}_standardized.gff3", emit: stan_gtf

    script:
    """
    /usr/local/bin/agat_convert_sp_gxf2gxf.pl -g $augustus_gff -o ${augustus_gff.simpleName}_standardized.gff3
    """

}