#!/bin/bash

process bcftools_annotation{

    container "community.wave.seqera.io/library/bcftools:1.22--a51ee80717c2467e"
    publishDir "${experiment}/results/annotation", mode: "symlink"

    input:
    path fasta
    path gff3
    path vcf
    val experiment

    output:
    path "${vcf.simpleName}_annotated", emit: annotated_vcf

    script:
    """
    bcftools csq -f $fasta -g $gff3 $vcf -Oz -o ${vcf.simpleName}_annotated.vcf.gz
    """
}