#!/bin/bash

process bwa_mem_index {

    container "community.wave.seqera.io/library/bwa-mem2:2.2.1--1842774b9b0b4729"
    publishDir "${experiment}/results/bwa-mem", mode: "symlink"

    input:
    path fasta
    val experiment

    output:
    path "index", emit: index_directory

    script:
    """
    mkdir -p index
    bwa-mem2 index $fasta
    mv ${fasta.simpleName}*.* index/
    """
}