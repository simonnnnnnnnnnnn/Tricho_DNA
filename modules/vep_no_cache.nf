#!/bin/bash

process vep_no_cache{

    container "ensemblorg/ensembl-vep:release_114.1"
    publishDir "${experiment}/results/vep", mode: "symlink"

    input:
    path vcf
    path fasta
    path gtf
    val experiment

    output:
    path "${vcf.simpleName}_annotated.vcf", emit: annotated_vcf

    script:
    """
    vep --offline --fasta $fasta --gtf $gtf --species saccharomyces_cerevisiae --dir_cache /tmp/vep_empty --input_file ${vcf} --output_file ${vcf.simpleName}_annotated.vcf --vcf --force_overwrite
    """

}