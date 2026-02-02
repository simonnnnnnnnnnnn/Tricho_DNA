#!/bin/bash

process prepare_gtf_for_vep{

    publishDir "${experiment}/results/annotation", mode: "symlink"

    input:
    path gff
    val experiment

    output:
    path "${gff.simpleName}_prepared.gff3.gz", emit: prepared_gtf

    script:
    """
    sort -k1,1 -k4,4n $gff > ${gff.simpleName}_prepared.gff3
    bgzip -c ${gff.simpleName}_prepared.gff3 > ${gff.simpleName}_prepared.gff3.gz
    tabix -p gff ${gff.simpleName}_prepared.gff3.gz
    """
}