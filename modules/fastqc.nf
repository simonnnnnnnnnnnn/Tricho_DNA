#!/bin/bash

process fastqc{

    container "community.wave.seqera.io/library/trim-galore@sha256:4f00e7b2a09f3c8d8a9ce955120e177152fb1e56f63a2a6e186088b1250d9907"
    publishDir "${experiment}/results/fastqc", mode: "symlink"

    input:
    path infile
    val experiment

    output:
    path "*_fastqc.zip", emit: zip
    path "*_fastqc.html", emit: html

    script:
    """
    echo "assessing quality of ${infile}"
    fastqc ${infile}
    """
}