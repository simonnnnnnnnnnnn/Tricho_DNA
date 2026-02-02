#!/bin/bash

process snpeff_setup2{

    container "quay.io/biocontainers/snpeff:5.1d--hdfd78af_0"
    publishDir "${experiment}/results", mode: "symlink"

    input:
    path reference_fasta
    path reference_gff
    val experiment
    val genome_name

    output:
    path "snpeff_db", emit: snpeff_folder

    script:
    """
    mkdir -p ${genome_name}
    mkdir -p data/${genome_name}

    # get the files in: so the build command needs them in ${genome_name}, but for the final db they must be in data
    cp $reference_fasta ${genome_name}/sequences.fa
    cp $reference_gff ${genome_name}/genes.gff

    cp $reference_fasta data/${genome_name}/sequences.fa
    cp $reference_gff data/${genome_name}/genes.gff

    # make the config file
    echo 'data.dir = ./data/' > snpEff.config
    echo "${genome_name}.genome : ${genome_name}" >> snpEff.config
    echo 'database.repository = http://downloads.sourceforge.net/project/snpeff/databases' >> snpEff.config

    # cd snpeff_db
    snpEff build -gff3 -v -noCheckCds -noCheckProtein -dataDir . -c snpEff.config $genome_name

    # wrap it up and make ready to emit
    #mkdir -p snpeff_db
    #mv data snpeff_db/
    #cp snpEff.config snpeff_db/
    cp -r data snpeff_db/
    cp snpEff.config snpeff_db/
    """
}