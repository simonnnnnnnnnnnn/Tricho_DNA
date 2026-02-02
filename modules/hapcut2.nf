#!/bin/bash

process hapcut2{

    container "community.wave.seqera.io/library/hapcut2:1.3.4--b86b2712700e6b74"
    publishDir "${experiment}/results/haplotyping", mode: "symlink"

    input:
    tuple path(vcf), path(fragment)
    val experiment

    output:
    path "${vcf.simpleName}_hapcut2_out.txt", emit: hapcut2_out

    script:
    """
    HAPCUT2 --fragments $fragment --VCF $vcf --output ${vcf.simpleName}_hapcut2_out.txt
    """
}