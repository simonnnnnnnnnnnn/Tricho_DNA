#!/bin/bash

process augustus{

    container "quay.io/biocontainers/augustus:3.5.0--pl5321h91531cf_7"
    publishDir "${experiment}/results/augustus", mode: "symlink"

    input:
    path fasta
    val experiment

    output:
    path "${fasta.simpleName}_augustus.gff3", emit: gff

    script:
    """
    augustus --species=saccharomyces --gff3=on $fasta > ${fasta.simpleName}_augustus.gff3
    """
}