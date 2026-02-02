#!/bin/bash

// this process does not only convert sam to bam, some sorting and indexng is done as well

process sam_to_bam {

    container "community.wave.seqera.io/library/samtools:1.21--0d76da7c3cf7751c"
    publishDir "${experiment}/results/bwa-mem", mode: "symlink"

    input:
    path samfile
    val experiment

    output:
    path "${samfile.simpleName}_sorted.bam", emit: sorted_bam

    script:
    """
    samtools view -b $samfile > temp.bam
    samtools sort -o ${samfile.simpleName}_sorted.bam temp.bam
    samtools index ${samfile.simpleName}_sorted.bam
    rm temp.bam
    """
}