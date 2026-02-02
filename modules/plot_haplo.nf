#!/bin/bash

process plot_haplo{

    container "python_vis"
    publishDir "${experiment}/results/haplotyping", mode: "symlink"

    input:
    path haplotxt
    path script
    val experiment

    output:
    path "*.png", emit: png

    script:
    """
    python3 $script $haplotxt ${haplotxt.simpleName}
    """
}