#!/bin/bash

process bgzip{

    publishDir "${experiment}/results/variant_calling", mode: "symlink"

    input:
    path vcf
    val experiment

    output:
    path "${vcf.simpleName}.vcf.gz", emit: bgzipped_vcf

    script:
    """
    #echo "[bgzip] Starting compression on: $vcf"
    #echo "[bgzip] Working directory: \$(pwd)"
    #echo "[bgzip] File permissions:"
    #ls -l $vcf
    #file $vcf

    bgzip -c $vcf > ${vcf.simpleName}.vcf.gz
    #echo"[bgzip] Done"
    """
}