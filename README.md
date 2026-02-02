# README DNAseq Pipeline

**Disclaimer:** This README serves as the instruction manual for this pipeline, therefore it does NOT contain information about the internal workings of this pipeline. For information about this, please consult the Labbook.

### setup of environment

This should be done according to ones own preference, i however would recommend the usage of a virtual machine running ubuntu (22.04)
as this was the environment in which this pipeline was created.
From here on it will be assumed that all functionalities that ubuntu natively provides are present.

### Installations

Nextflow should be installed according to Nextflows installation manual, note: this may change over time so the approach i took may be outdated at the time you are using this pipeline.

```bash
sudo apt install git
sudo apt install docker
sudo apt install openjdk-21-jdk
curl -s https://get.nextflow.io | bash
chmod +x nextflow
sudo mv /home/ubuntu/nextflow /bin # change the directory as necessary, nextflow must be in the PATH
nextflow info # seves as confirmation of successful installation
sudo apt install tabix

```

### directory structure

Mirror the structure that can be found in gitlab, this structure is necessary to run this pipeline successfully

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

### Docker

This pipeline uses many external tools besides Nextflow itself, all of them were run in Docker containers, which are then managed and started by Nextflow. The user does not need to manage any container, only the correct images must be downloaded. For this please pull the images with the RepoDigest provided in the table below as newer versions of these containers may behave differently than the ones i used. Please use this command to pull the images listed below:

```bash
docker pull name_of_image_here
```

**images to pull**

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

Some other images must be created using Dockerfiles. Here it is important to use the **same** names for the names of the created images i used as nextflow will search for containers with these exact names. First please create a directory named after the name of the container, then go into this directory and create a Dockerfile like this:


```bash
mkdir python_vis # change the name according to the dockerfile you are using
cd python_vis
nano Dockerfile

# now you are in the nano editor, please copy the Dockerfile provided below here, then save and exit

# after creating the Dockerfile like this, now you build the container with this command:
docker build -t python_vis .
# for the python container the name is "python_vis", for the R container use the Name of the R container instead
```

**python_vis**
This is a dockerimage based on an existing python image in which i installed some libraries necessary for visualization

```bash
FROM python:3.10-slim
RUN pip install --no-cache-dir numpy==1.26.0
RUN pip install --no-cache-dir pandas==2.2.3
RUN pip install --no-cache-dir matplotlib==3.7.1
RUN pip install --no-cache-dir seaborn==0.13.2
RUN apt-get update && apt-get install -y procps && rm -rf /var/lib/apt/lists/*
```

### reads.csv

This file must be created by the user, it should include a unique namepattern for each pair of reads, as well as the read-pairs, this file is crucial to run this pipeline. All 3 columns must have strings as values, every field must be filled, missing values will result in error, use full paths for these files to be sure they are found correctly.
Below is an example of how this file has to look like:

```bash
name,forward,reverse
tricho_plate_12,tricho_plate_12_reads_1.fastq.gz,tricho_plate_12_reads_2.fastq.gz
```

### nextflow.config

Please look into this file as it contains specification on how many cpus each process is assigned and how much memory is allocated to it, make sure this fits your machine / system.
Change the values according to your systems specifications.

### params.yml

This file handles all parameters being passed to the pipeline (which is why the variables in meta.nf only have nonsensical values). Change the parameters to your input as is necessary, the table below shows what should be changed and what variable should not be changed:

| change           | keep   |
| ---------------- | ------ |
| experiment       | script |
| infile           | match_bam_vcf |
| reference_genome | match_vcf_fragment |
| genome           | ---    |
| species           | ---    |

infile only needs to be changed if the name of the file is changed. In general, the path has to be changed for all of them, but not the relative location to the rest of the directory structure outlined earlier.

### running the pipeline

As a single run, but especially the download can take a long time, it is best to use tmux to create detachable sessions (or any similar tool).

```bash
# create new session
tmux new -s name_of_session

# attach to existing session
tmux attach -t name_of_session
```

The pipeline itself was run with the following command:

```bash
nextflow run meta.nf -params-file params.yml -with-trace -with-report
```