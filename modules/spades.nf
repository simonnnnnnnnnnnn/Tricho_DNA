#!/bin/bash

process spades{

    container "community.wave.seqera.io/library/spades@sha256:ba173c8238678d4b330b139749258ea231e4ea5f1fe0ddc8e94e5675e7d44a56"
    publishDir "${experiment}/results", mode: "symlink"

    input:
    tuple path(forward), path(reverse)
    val experiment

    output:
    path "${forward.simpleName}/"
    path "${forward.simpleName}/${forward.simpleName}_contigs.fasta", emit: contigs
    val "${forward.simpleName}", emit: version

    script:
    """
    mkdir -p ${forward.simpleName}
    spades.py -1 $forward -2 $reverse -o ${forward.simpleName}
    mv ${forward.simpleName}/contigs.fasta ${forward.simpleName}/${forward.simpleName}_contigs.fasta
    """
    
}