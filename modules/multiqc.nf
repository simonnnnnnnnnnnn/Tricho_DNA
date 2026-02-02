#!/bin/bash

process multiqc{

    container "community.wave.seqera.io/library/pip_multiqc@sha256:0ebb1d9605395a7df49ad0eb366b21f46afd96a5090376b0d8941cf5294a895a"
    publishDir "${experiment}/results/multiqc", mode: "symlink"

    input:
    path "*"
    val experiment

    output:
    path "${experiment}_combined_QC_report.html", emit: report
    //path "${experiment}_combined_QC_data"

    script:
    """
    multiqc . -n ${experiment}_combined_QC_report.html
    """
}