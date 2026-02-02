# Labbook DNAseq Pipeline

**Author:** Simon Reuter

## Setup 

The Pipeline was executed on a virtual machine running Ubuntu 22.04, the VM itself ran on SimpleVMs Servers.

### Formal Requirements

 - In order to run a Virtual Machine on the SimpleVM servers the project (and the resources) must be approved by de.NBI
 - next the user must create a private Key, this key is needed to log into the virtual machine(s) using ssh.
 - the provate key has to be downloaded, the file must have sufficiently restricted access, I made root the owner of this file using the following command:

```b̀ash
sudo chown root:root /path/to/my/private/key
```

 - the ssh command to access the virtual machine is displayed in [simplevm](https://simplevm.denbi.de/portal/webapp/#/profile) after configuring the virtual machine

### Configuring the Virtual Machine

The configuration of the virtual machine was entirely done on SimpleVMs Portal, I chose the "Flavor" de.NBI medium.
This Flavor came with the following specs:

 - 14VCPUs
 - 32 GB RAM
 - 50 GB Root Disk space

I chose Ubuntu 22.04 de.NBI as the Image (2025-05-06)

### setup of high-mem machine

Later on i had access to a high memory VM, making analyses with real data possible. All following steps regarding docker or other tools that needed to be installed to run the pipeline were performed for both machines. This machine was NOT set up by me, i only created a new nextflow environment with conda in order to not interfere with other users on the same machine:

```bash
conda create -n nextflowenv openjdk=21 git
conda activate nextflowenv
curl -s https://get.nextflow.io | bash
sudo chmod +x nextflow
sudo mv /home/ubuntu/nextflow /bin
confirm: nextflow -v # this step confirms the successful installation
```

### Customisation of the VM

In order to use the virtual machine I installed some software and ran some other commands. All commands dealing with the configuration of the VM are displayed below (ordered chronologically)

```b̀ash
mkdir project
nano test.txt
sudo apt install git
sudo apt install docker
sudo apt install openjdk-21-jdk
curl -s https://get.nextflow.io | bash
chmod +x nextflow
sudo mv /home/ubuntu/nextflow /bin
nextflow info
sudo apt install unzip
sudo apt install tree
sudo apt install tabix
```

tree and unzip are not strictly necessary to run the pipeline, but depending on the format of the reference data the may be necessary, or just informative like tree.

The commands to install nextflow follow [Nextflows Instructions](https://training.nextflow.io/latest/envsetup/02_local/#download-nextflow) for the local environment (2025-05-07).

### Transfer of Files to the VM and from the VM

To keep a local directory (where the code is written) in sync with a directory on the VM **rsync** is used. The following example shows how this was done:

```b̀ash
rsync -avu --progress -e "ssh -i ~/path/to/my/private/key.org_ecdsa -p 12345" ~/path/tomy/local/directory/ ubuntu@123.45.67.8:path/to/vm/directory/
```

To get the results from the Vm back to my local machine i used rsync as well, albeit with some changes to the flags, these were necessary as i used symlinks to save results instead of using "copy" mode. In order to get actual files not broken ones the inlusion of the "-L" flag was necessary:

```bash
rsync -avL --progress -e "ssh -i ~/path/to/my/private/key.org_ecdsa -p 12345" ubuntu@123.45.67.8:path/to/vm/directory/ ~/path/to/where/plots/should/go
```


### Nextflow

Nextflow itself requires the following the following software to run properly as is stated in [Nextflows Instructions](https://training.nextflow.io/latest/envsetup/02_local/#download-nextflow) (can be seen in the **Customisation of the VM** as well).

 - Docker
 - git
 - Java (versions 11 to 21)

### Docker

Since a variety of third-party tools were utilised in this pipeline i ran them in their own docker containers. These are managed by Nextflow, i only specified the image in each process. For this i pulled the images listed below using the following command:

```bash
docker pull name_of_image_here
```

| Tool | RepoDigest |
| ---- | ---------- |
| fastqc & trimgalore | community.wave.seqera.io/library/trim-galore@sha256:4f00e7b2a09f3c8d8a9ce955120e177152fb1e56f63a2a6e186088b1250d9907 |
| multiqc | community.wave.seqera.io/library/pip_multiqc@sha256:0ebb1d9605395a7df49ad0eb366b21f46afd96a5090376b0d8941cf5294a895a |
| spades | community.wave.seqera.io/library/spades@sha256:ba173c8238678d4b330b139749258ea231e4ea5f1fe0ddc8e94e5675e7d44a56 |
| bwa-mem | community.wave.seqera.io/library/bwa-mem2@sha256:f5b4c9bd4ba5bb6d4244ab755349f073e2311727939148936756394534b56f5b |
| samtools | community.wave.seqera.io/library/samtools@sha256:5e5188b3dacf0117c4d4db891f2b9f4873d93288b4cfb26c1fba43eb7d241a4c |
| bcftools | community.wave.seqera.io/library/bcftools@sha256:0106b1fa315d8f9418e8b094f99802707244bd6949abfb8b09f4beb5d2394885 |
| hapcut2 | community.wave.seqera.io/library/hapcut2@sha256:c217903043979d2b338371f47c8b58b10f8d6e31c87dedf4799a284a637d47f5 |
| gffread | quay.io/biocontainers/gffread@sha256:f603c5f4c8fff454ab282e917068d91060794e1daa798cbde0c125ade72f189d |
| augustus | quay.io/biocontainers/augustus@sha256:994c6d999d08d2cb248a448e2eaf8d194d981c41a3326b234d2b110b315e2570 |

Since i used multiple python scripts in this pipeline i used the following dockerfile to create a suitable image, complete with the libraries i needed:

**python_vis**

```bash
FROM python:3.10-slim
RUN pip install --no-cache-dir numpy==1.26.0
RUN pip install --no-cache-dir pandas==2.2.3
RUN pip install --no-cache-dir matplotlib==3.7.1
RUN pip install --no-cache-dir seaborn==0.13.2
RUN apt-get update && apt-get install -y procps && rm -rf /var/lib/apt/lists/*
```

The image was then created using the following command (in the same directory in which the Dockerfile was)
```bash
docker build -t python_vis .
```

## testing and development

For this Pipeline i had no experimental data available, so a small test dataset from a third party was used:


### nextflow.config

This file serves as the config file for this pipeline, here i defined which process can work on how many cpus and how much memeory each process can take up. Only a few processes are given multiple cpus here as the other processes either dont profit from multi-threading or are so fast compared to the other processes that a slight increase in runtime due to multi-threading wont be noticeable.

### params.yml

This file holds all parameters passed to the pipeline, in dna_pipe.nf only nonsensical definitions for these parameters are given as i wanted to have all definitions in one place. As the nextflow only defaults to the values specified at the declaration of the parameters in dna_pipe.nf when this parameter is not listed in params.yml the random strings for values in dna_pipe.nf do no harm.

### directory structure

I set up the following directory structure to organize this pipelines scripts, inputs and outputs:

 - dna
    - modules
    - scripts
    - work
    - yeast (this is where the testdata resides)
        - material
            - files.csv
            - sources.txt (sources for the testdata)
            - fastq.gz files
            - download scripts (also from sources)
        - results
    - dna_pipe.nf
    - nextflow.config
    - params.yml


## Modules / Processes

All modules have the experiment parameter as an input, therefore it will not be listed separately in every module.

### fastqc

purpose: get an initial quality report of the reads
input: csv file containing name, forwards and reverse reads as well as the condition of each sample
output: report in html, and a zip-folder containing the reports

### trim_galore

purpose: trim the reads received after sequencing
input: forward and reverse reads
output: trimmed reads, trimming report, reports for each read in html and a corresponding zip-folder

### multiqc

purpose: bundle trimming reports and inital quality reports into one report
input: fastqc report, trimming report, individual reports
output: combined report in html (and additional data file)

### spades

purpose: assemble a genome based on paired-end reads
input: trimmed reads (from trim_galore)
output: directory with spades outputs, contigs.fasta

### bwa_mem_index

purpose: build an index for bwa-mem
input: contigs.fasta from spades
output: index directory

### bwa_mem

purpose: align reads against assembled genome
input: paired-end reads (trimmed), index directory
output: sam-file (aligned)

### sam_to_bam

purpose: convert the sam-files to their binary format (bam)
input: single samfile
output: single bamfile

### index_fasta

purpose: index the contigs.fasta file with samtools faidx
input: contigs.fasta
output: indexed fasta file, fai index file

### variant_calling

purpose: create a vcf file from the sam-files, thereby getting the variants
input: indexed fasta file, fai file, bam-file
output: vcf file

### bgzip

purpose: bgzip the vcf files for processing in the next process
input: vcf file
output: bgzipped vcf file

### quality_filtering

purpose: filter variants for SNPs and some quality metrics
input: bgzipped vcf files
output: filtered vcf file

### make_bam2vcf

purpose: match bam-files to vcf-files for later processing
input: channel with all bam-files, channel with all vcf files, csv file containing name-patters
output: csv file matching ba, and vcf files

### extractHAIRS

purpose: filter for informative fragments for the following haplotyping with hapcut2
input: channel that feeds pairs of bam and vcf files to the process
output: fragments file for each pair of bam and vcf files

### make_vcf2fragment

purpose: match fragment files to vcf files (similar to **make_bam2vcf**)
input: all fragment files, all vcf files, csv file containing name-patters
output: csv file matching vcf fiels to fragment files

### hapcut2

purpose: haplotyping
input: channel emitting pairs of fragment files and vcf files
output: text file containing hapcut2s output

### create_gtf

purpose: create a gtf file from the input gff file
input: gff file
output: gtf file

### augustus

purpose: create a gff file from spades contigs.fasta
input: contigs.fasta
output: gff file

### prepare_gtf_for_vep

purpose: prepare gtf file for the annotation
input: gff file
output: sorted, bgzipped, indexed gff file

### bcftools_annotation

purpose: annotate vcf files
input: indexed fasta file(from spades), prepared gff file, filtered vcf files


## running the pipeline

As one run can take quite a while i used tmux to detach from the session so that the run can complete in the background.
The sessions were managed with these commands:

```bash
# create new session
tmux new -s name_of_session

# attach to session
tmux attach -t name_of_session
```

The pipeline was run with this command:

```bash
nextflow run dna_pipe.nf -params-file params.yml -with-trace -with-report
```