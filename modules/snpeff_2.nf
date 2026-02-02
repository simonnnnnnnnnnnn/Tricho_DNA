#!/bin/bash

process snpeff_2{

    container "quay.io/biocontainers/snpeff:5.1d--hdfd78af_0"
    publishDir "${experiment}/results/snpeff", mode: "symlink"

    input:
    path vcf
    path snpeff_folder
    val experiment
    val genome_name

    output:
    path "${vcf.simpleName}.annotated.vcf", emit: annotated_vcf
    path "${vcf.simpleName}.snpeff.summary.html", emit: html

    script:
    """
    snpEff -dataDir $snpeff_folder -c ${snpeff_folder}/snpEff.config -nodownload -stats ${vcf.simpleName}.snpeff.summary.html $genome_name $vcf > ${vcf.simpleName}.annotated.vcf
    """
}