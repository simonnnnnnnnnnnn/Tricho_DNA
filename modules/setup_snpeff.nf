#!/bin/bash

process setup_snpeff{

    container "community.wave.seqera.io/library/snpeff:5.2--26b5aee29ad34e57"
    publishDir "${experiment}/results/snpeff", mode: "symlink"

//snpeff_data_${assembled_fasta.simpleName}

    input:
    path assembled_fasta
    path gff
    val experiment

    output:
    path "snpeff_data", emit: snpeff_db

    script:
    """
    mkdir -p snpeff_data/data/tricho_custom
    cp $assembled_fasta snpeff_data/data/tricho_custom/sequences.fa
    cp $gff snpeff_data/data/tricho_custom/genes.gff

    echo 'data.dir = snpeff_data/data' > snpeff_data/snpEff.config
    echo 'tricho_custom.genome : Trichoplax adhaerens SPAdes' >> snpeff_data/snpEff.config

    echo "debugging"
    echo "---config---"
    cat snpeff_data/snpEff.config
    echo "---gff head---"
    head snpeff_data/data/tricho_custom/genes.gff
    echo "---fasta head---"
    grep "^>" snpeff_data/data/tricho_custom/sequences.fa | head

    java -jar /opt/conda/share/snpeff*/snpEff.jar -c snpeff_data/snpEff.config build -gff3 -v -debug tricho_custom
    """
}