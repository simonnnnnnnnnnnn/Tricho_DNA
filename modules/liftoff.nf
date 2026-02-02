#!/bin/bash

process liftoff{

    container "community.wave.seqera.io/library/liftoff:1.6.3--768a5845e6357ba6"
    publishDir "${experiment}/results/liftoff", mode: "symlink"

    input:
    path reference_genome
    path assembled_genome
    path reference_gff
    val experiment

    output:
    path "lifted.gff3", emit: lifted_gff

    script:
    """
    liftoff -g $reference_gff -o lifted.gff3 -p 4 $assembled_genome $reference_genome
    """

}