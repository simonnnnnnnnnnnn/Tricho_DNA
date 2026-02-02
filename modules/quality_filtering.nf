#!/bin/bash

process quality_filtering {

    container "bcftools_bgzip"
    publishDir "${experiment}/results/bcftools", mode: "symlink"

    input:
    path vcf
    val experiment

    output:
    path "${vcf.simpleName}_filtered.vcf", emit: filtered_vcf
    path "stats.txt", emit: stats

    script:
    """
    # see how much each step filters
    touch stats.txt
    bcftools view -i 'QUAL>20' -Oz -o ${vcf.simpleName}_quality.vcf.gz $vcf
    bcftools index ${vcf.simpleName}_quality.vcf.gz
    qual=\$(bcftools view -H ${vcf.simpleName}_quality.vcf.gz | wc -l)
    echo "quality: \$qual" > stats.txt
    rm ${vcf.simpleName}_quality.vcf.gz

    bcftools view -i 'FORMAT/DP>=3' -Oz -o ${vcf.simpleName}_mapping_depth.vcf.gz $vcf
    bcftools index ${vcf.simpleName}_mapping_depth.vcf.gz
    mapping_depth=\$(bcftools view -H ${vcf.simpleName}_mapping_depth.vcf.gz | wc -l)
    echo "mapping_depth: \$mapping_depth" >> stats.txt
    rm ${vcf.simpleName}_mapping_depth.vcf.gz

    bcftools view -i 'F_MISSING<0.1' -Oz -o ${vcf.simpleName}_missing.vcf.gz $vcf
    bcftools index ${vcf.simpleName}_missing.vcf.gz
    missing=\$(bcftools view -H ${vcf.simpleName}_missing.vcf.gz | wc -l)
    echo "missing: \$missing" >> stats.txt
    rm ${vcf.simpleName}_missing.vcf.gz

    bcftools view  -m2 -M2 -Oz -o ${vcf.simpleName}_biallelic.vcf.gz $vcf
    bcftools index ${vcf.simpleName}_biallelic.vcf.gz
    biallelic=\$(bcftools view -H ${vcf.simpleName}_biallelic.vcf.gz)
    echo "biallelic: \$biallelic" >> stats.txt
    rm ${vcf.simpleName}_biallelic.vcf.gz

    bcftools view -v snps -Oz -o ${vcf.simpleName}_snps.vcf.gz $vcf
    bcftools index ${vcf.simpleName}_snps.vcf.gz
    snps=\$(bcftools view -H ${vcf.simpleName}_snps.vcf.gz)
    echo "snps: \$snps" >> stats.txt
    rm ${vcf.simpleName}_snps.vcf.gz

    bcftools view -q 0.05_minor -Oz -o ${vcf.simpleName}_maf.vcf.gz $vcf
    bcftools index ${vcf.simpleName}_maf.vcf.gz
    maf=\$(bcftools view -H ${vcf.simpleName}_maf.vcf.gz)
    echo "maf: \$maf" >> stats.txt
    rm ${vcf.simpleName}_maf.vcf.gz

    # final step to emit filtered
    bcftools view -i 'QUAL>20 & FORMAT/DP>=3 & F_MISSING<0.1' -m2 -M2 -v snps -q 0.05:minor -Ov -o ${vcf.simpleName}_filtered.vcf $vcf
    """
}