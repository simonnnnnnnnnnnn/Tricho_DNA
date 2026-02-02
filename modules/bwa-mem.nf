#!/bin/bash

process bwa_mem{

    container "community.wave.seqera.io/library/bwa-mem2:2.2.1--1842774b9b0b4729"
    publishDir "${experiment}/results/bwa-mem", mode: "symlink"

    input:
    tuple path(forward), path(reverse)
    path index
    val experiment

    output:
    path "${forward.simpleName}_aligned.sam", emit: sam

    script:
    """
    bwa-mem2 mem ${index}/${forward.simpleName}_contigs.fasta $forward $reverse > ${forward.simpleName}_aligned.sam
    """

}