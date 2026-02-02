#!/bin/bash

process standardize_gff{

    container "gff_python"
    publishDir "${experiment}/results", mode: "symlink"

    input:
    path gff
    path script
    val experiment

    output:
    path "${gff.simpleName}_standardized.gff3", emit: standardized_gff

    script:
    """
    IN=\$(realpath $gff)
    OUT=\$(realpath ${gff.simpleName}_standardized.gff3)
    python3 $script \$IN \$OUT
    """
}