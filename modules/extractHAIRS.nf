#!/bin/bash

process extractHAIRS{

    container "community.wave.seqera.io/library/hapcut2:1.3.4--b86b2712700e6b74"
    publishDir "${experiment}/results/haplotyping", mode: "symlink"

    input:
    tuple path(bam), path(vcf)
    val experiment

    output:
    path "${bam.simpleName}_informative.fragments", emit: informative

    script:
    """
    extractHAIRS --bam $bam --VCF $vcf --out ${bam.simpleName}_informative.fragments
    """
}