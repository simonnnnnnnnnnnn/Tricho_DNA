#!/bin/bash

process vep_cache_reference{

    container "complete_vep"
    publishDir "${experiment}/results/vep", mode: "symlink"

    input:
    path fasta
    path gtf
    val experiment
    val species

    output:
    path "vep_cache_reference", emit: vep_cache_reference

    script:
    """
    mkdir -p vep_cache_reference/${species}

    /opt/vep/gtf2vep.pl --gtf $gtf --fasta $fasta --species $species --cache --dir_cache vep_cache_reference --force
    """
}