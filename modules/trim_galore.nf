#!/bin/bash

process trim_galore{

    container "community.wave.seqera.io/library/trim-galore@sha256:4f00e7b2a09f3c8d8a9ce955120e177152fb1e56f63a2a6e186088b1250d9907"
    publishDir "${experiment}/results/trim_galore", mode: "symlink"

    input:
    tuple path(forward), path(reverse)
    val experiment

    output:
    tuple path("*_val_1.fq.gz"), path("*_val_2.fq.gz"), emit: trimmed_reads
    path "*_trimming_report.txt", emit: trimming_report
    path "*_val_1_fastqc.{zip,html}", emit: fastqc_report_1
    path "*_val_2_fastqc.{zip,html}", emit: fastqc_report_2

    script:
    """
    trim_galore --fastqc --paired --quality 20 ${forward} ${reverse}
    """
}