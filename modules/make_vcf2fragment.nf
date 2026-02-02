#!/bin/bash

process make_vcf2fragment {

    container "python_vis"
    publishDir "${experiment}/results", mode: "symlink"

    input:
    path fragmentfiles
    path vcffiles
    path script
    path filecsv
    val experiment

    output:
    path "vcf2fragment.csv", emit: vcf2fragment

    script:
    """
    python3 $script $filecsv $experiment ${fragmentfiles.join(' ')} ${vcffiles.join(' ')}
    """
}