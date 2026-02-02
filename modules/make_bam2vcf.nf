#!/bin/bash

process make_bam2vcf {

    container "python_vis"
    publishDir "${experiment}/results", mode: "symlink"

    input:
    path bamfiles
    path vcffiles
    path script
    path filecsv
    val experiment

    output:
    path "bam2vcf.csv", emit: bam2vcf

    script:
    """
    python3 $script $filecsv $experiment ${bamfiles.join(' ')} ${vcffiles.join(' ')}
    """
}