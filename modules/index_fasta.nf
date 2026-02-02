#!/bin/bash

// this process indexes the created reference genome for later variant calling
// all alterations to bwa-mems results are also saved in its folder

process index_fasta{

    container "community.wave.seqera.io/library/samtools:1.21--0d76da7c3cf7751c"
    publishDir "${experiment}/results/bwa-mem", mode: "symlink"

    input:
    path fasta
    val experiment

    output:
    path "${fasta.simpleName}.fasta", emit: indexed_fasta
    path "${fasta.simpleName}.fasta.fai", emit: index

    script:
    """
    samtools faidx $fasta
    """
}