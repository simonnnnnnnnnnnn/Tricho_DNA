#!/bin/bash

process vep_reference{

    container "complete_vep"
    publishDir "${experiment}/results/vep", mode: "symlink"
    // ensemblorg/ensembl-vep@sha256:11d5eaa8ed462d3322db853670448a2d0eaeddafd96a5d9ff4fd5f6902daf5ad

    input:
    path fasta
    path vcf
    path cache
    val species
    val experiment
    
    output:
    path "${vcf.simpleName}_annotated.vcf", emit: annotated_vcf

    script:
    """
    vep --input $vcf --fasta $fasta --offline --cache --dir_cache $cache --species $species --output_file ${vcf.simpleName}_annotated.vcf
    """
}