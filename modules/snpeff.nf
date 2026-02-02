#!/bin/bash

process snpeff {

    container "community.wave.seqera.io/library/snpeff:5.2--26b5aee29ad34e57"
    publishDir "${experiment}/results/snpeff", mode: "symlink"

    input:
    tuple path(vcf), path(snpeff_db)
    val experiment

    output:
    path "${vcf.simpleName}_annotated.vcf", emit: annotated_vcf

    script:
    """
    java -jar /opt/conda/share/snpeff*/snpEff.jar -c $snpeff_db/snpeff-config -v tricho_custom $vcf > ${vcf.simpleName}_annotated.vcf
    """
}