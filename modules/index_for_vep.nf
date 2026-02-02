#!/bin/bash

process index_for_vep{

    container "community.wave.seqera.io/library/samtools:1.21--0d76da7c3cf7751c"
    publishDir "${experiment}/results/annotation", mode: "symlink"

    input:
    path fasta
    val experiment

    output:
    path "${fasta.simpleName}_faidxed.fa.gz", emit: faidxed_fasta

    script:
    """
    samtools faidx $fasta > ${fasta.simpleName}_faidxed.fa.gz
    """
}