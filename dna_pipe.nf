#!/bin/bash

// imported processes
include {fastqc} from './modules/fastqc'
include {trim_galore} from './modules/trim_galore'
include {multiqc} from './modules/multiqc'
include {spades} from './modules/spades'
include {bwa_mem_index} from './modules/bwa-mem_index'
include {bwa_mem} from './modules/bwa-mem'
include {sam_to_bam} from './modules/sam_to_bam'
include {variant_calling} from './modules/variant_calling'
include {index_fasta} from './modules/index_fasta'
include {quality_filtering} from './modules/quality_filtering'
include {make_bam2vcf} from './modules/make_bam2vcf'
include {extractHAIRS} from './modules/extractHAIRS'
include {make_vcf2fragment} from './modules/make_vcf2fragment'
include {hapcut2} from './modules/hapcut2'
include {bgzip} from './modules/bgzip'
include {setup_snpeff} from './modules/setup_snpeff'
include {snpeff} from './modules/snpeff'
include {liftoff} from './modules/liftoff'
include {snpeff_setup2} from './modules/snpeff_setup2'
include {snpeff_2} from './modules/snpeff_2'
include {create_gtf} from './modules/create_gtf'
include {vep_cache_reference} from './modules/vep_cache_reference'
include {vep_reference} from './modules/vep_reference'
include {vep_no_cache} from './modules/vep_no_cache'
include {prepare_gtf_for_vep} from './modules/prepare_gtf_for_vep'
include {index_for_vep} from './modules/index_for_vep'
include {augustus} from './modules/augustus'
include {bcftools_annotation} from './modules/bcftools_annotation'
include {standardize_gff} from './modules/standardize_gff'
include {agat2} from './modules/agat2'
include {further_agat} from './modules/further_agat'
include {plot_haplo} from './modules/plot_haplo'

// parameters
params.experiment = "yeast"
params.infile = "csv_holding_everything"
params.match_bam_vcf = "sdsdsd"
params.match_vcf_fragment = "sdsds"
params.gff = "fdfdf" //insert real path into params.yml
params.fasta = "fsdsds"
params.fastatest = "dssd"
params.gfftest = "fdsds"
params.genome = "tricho"
params.species = "lalalal"
params.gff_format_script = "somevalue"
params.vis_haplo = "fdfd"

// potential problem
// per paired-end read pair one genome is assembled, thereby creating multiple reference genomes.
// this then causes many results to be overwrritten with a new reference genome
// possibly create some groovy logic to do everything for all reference genomes...
// muss auf jeden Fall die geschichte aufspalten --> immer richtiges genom für alles benutzen

workflow {
    
    // initial channel

    read_ch = Channel.fromPath(params.infile)
                        .splitCsv(header:true)
                        .map{row ->
                        println "processing row: ${row}"
                        [file(row.forward), file(row.reverse)]}


    // now that the input is established --> can call the channel
    fastqc(read_ch, params.experiment)

    trim_galore(read_ch, params.experiment)

    multiqc(
        fastqc.out.zip.mix(
            fastqc.out.html,
            trim_galore.out.trimming_report,
            trim_galore.out.fastqc_report_1,
            trim_galore.out.fastqc_report_2
        ).collect(),
        params.experiment
    )

    spades(trim_galore.out.trimmed_reads, params.experiment)

    //assembled_genomes_ch = spades.out.contigs.collect()

    bwa_mem_index(spades.out.contigs, params.experiment)

    bwa_mem(trim_galore.out.trimmed_reads, bwa_mem_index.out.index_directory, params.experiment)

    sam_to_bam(bwa_mem.out.sam, params.experiment)

    // index fasta --> make faidx index on reference fasta
    index_fasta(spades.out.contigs, params.experiment)

    // hier variant calling --> bcftools
    variant_calling(index_fasta.out.indexed_fasta, index_fasta.out.index, sam_to_bam.out.sorted_bam, params.experiment)
    bgzip(variant_calling.out.variants, params.experiment)
    quality_filtering(bgzip.out.bgzipped_vcf, params.experiment)
    // plot quality filtering here

    // match bam files to vcf files for extractHAIRS
    all_bams_ch = sam_to_bam.out.collect()
    all_vcfs_ch = quality_filtering.out.filtered_vcf.collect()
    make_bam2vcf(all_bams_ch, all_vcfs_ch, file(params.match_bam_vcf), file(params.infile), params.experiment)

    // input channel for extrahairs
    extractHAIRS_ch = make_bam2vcf.out.bam2vcf.splitCsv(header:true).map{row ->
                        println "processing row: ${row}"
                        [file(row.bam), file(row.vcf)]}

    // get relevant fragments from extraHAIRS
    extractHAIRS(extractHAIRS_ch, params.experiment)

    // match vcfs and fragments for hapcut2
    all_fragments_ch = extractHAIRS.out.informative.collect()
    make_vcf2fragment(all_fragments_ch, all_vcfs_ch, file(params.match_vcf_fragment), file(params.infile), params.experiment)

    // input channel for hapcut2
    hapcut2_ch = make_vcf2fragment.out.vcf2fragment.splitCsv(header:true).map{row ->
                        println "processing row: ${row}"
                        [file(row.vcf), file(row.fragment)]}

    // finally the haplotyping
    hapcut2(hapcut2_ch, params.experiment) // bis hier läuft alles
    plot_haplo(hapcut2.out.hapcut2_out, file(params.vis_haplo), params.experiment)

    //create_gtf(file(params.gff), params.experiment)

    //prepare for annotation
    //augustus(spades.out.contigs, params.experiment)
    //standardize_gff(augustus.out.gff, file(params.gff_format_script), params.experiment)
    //agat2(augustus.out.gff, params.experiment)
    //further_agat(spades.out.contigs, agat2.out.stan_gtf, params.experiment)
    //prepare_gtf_for_vep(further_agat.out.prepared_gff, params.experiment)
    //bcftools_annotation(index_fasta.out.indexed_fasta, prepare_gtf_for_vep.out.prepared_gtf, quality_filtering.out.filtered_vcf, params.experiment)

    //vep_no_cache(quality_filtering.out.filtered_vcf, index_for_vep.out.faidxed_fasta, prepare_gtf_for_vep.out.prepared_gtf, params.experiment)
    //vep_cache_reference(file(params.fasta), create_gtf.out.gtf, params.experiment, params.species)
    //vep_reference(file(params.fasta), quality_filtering.out.filtered_vcf, vep_cache_reference.out.vep_cache_reference, params.species, params.experiment)


    // DB preparation using assembled genome
    //liftoff(file(params.fasta), spades.out.contigs, file(params.gff), params.experiment)

    //setup_snpeff(spades.out.contigs, liftoff.out.lifted_gff, params.experiment) // load gff into correct place
    //setup_snpeff(file(params.fastatest), file(params.gfftest), params.experiment)
    //snpeff_in_ch = quality_filtering.out.filtered_vcf.map {vcf -> tuple(vcf, setup_snpeff.out.snpeff_db)}
    //snpeff(snpeff_in_ch, params.experiment)


    // DB preparation using reference genome
    //snpeff_setup2(file(params.fasta), file(params.gff), params.experiment, params.genome)

    //snpeff_2(quality_filtering.out.filtered_vcf, snpeff_setup2.out.snpeff_folder, params.experiment, params.genome)

    // vis --> Circos / RCircos


    workflow.onComplete{
        // rename everything
        // timestamp traces --> this way the runs can be compared
        def timer = new Date().format("yyyy-MM-dd_HH-mm-ss")

        // get the latest tracefile
        def tracefiles = file('.').listFiles().findAll {
            it.name.startsWith('trace-') && it.name.endsWith('.txt')
        }
        if(tracefiles.size() > 0){
            def latest = tracefiles.sort {-it.lastModified()}[0]
            def chosen_trace = file("trace_${timer}.txt")
            println("renaming latest trace --> include timestamp")
            "mv ${latest.name} ${chosen_trace}".execute().waitFor()
        }

        // same treatment for the report
        def reportfiles = file('.').listFiles().findAll{
            it.name.startsWith('report-') && it.name.endsWith('.html')
        }
        if (reportfiles.size > 0){
            def latest_report = reportfiles.sort {-it.lastModified()}[0]
            def chosen_report = file("report_${timer}.html")
            println("renaming latest report --> include timestamp")
            "mv ${latest_report} ${chosen_report}".execute().waitFor()
        }
    }
}