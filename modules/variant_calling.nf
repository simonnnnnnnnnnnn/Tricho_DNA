#!/bin/bash

process variant_calling {
    
    container "community.wave.seqera.io/library/bcftools:1.22--a51ee80717c2467e"
    publishDir "${experiment}/results/variant_calling", mode: "symlink"

    input:
    path fasta
    path fai
    path bamfile
    val experiment

    output:
    path "${bamfile.simpleName}_variants.vcf", emit: variants

    script:
    """
    bcftools mpileup -a FORMAT/DP -f $fasta $bamfile -Ou | bcftools call -mv -Ov -o ${bamfile.simpleName}_variants.vcf
    """
}