# 🧬 End-to-End Genomic Analysis Pipeline: From Raw Reads to MSA

## 📌 Project Objective
This repository provides a structured collection of tools, scripts, and resources for performing a complete genomic analysis workflow. The pipeline processes raw Illumina paired-end sequencing reads (FASTQ) through a series of analytical steps, including **Quality Control (QC), Read Trimming, Read Alignment, Variant Calling, Consensus Sequence Generation, and Multiple Sequence Alignment (MSA)**. These steps facilitate the identification of genetic variations, characterization of genomic sequences, and comparison of sequences across samples.

The primary goal is to demonstrate the application of quality standards at every step to ensure the reliability and reproducibility of downstream biological interpretations, such as outbreak tracking and phylogenetic analysis.


## 📂 1. Directory Architecture & Setup

To ensure reproducibility and prevent path errors, all scripts expect a standardized directory structure. 

**Step 1.1: Create the Workspace**
Open your terminal (Git Bash/WSL on Windows, or native terminal on Mac/Linux) and run this command to instantly generate the folder tree:

```bash
mkdir -p genomic_pipeline/{00_data/{raw_reads,reference},01_scripts,02_results/{01_qc,02_trimmed,03_alignment,04_variants,05_consensus,06_msa},03_logs}

Navigate into your new workspace:
bash

cd genomic_pipeline

Step 1.2: Download the Data
Raw FASTQ files are too large to be stored on GitHub.

    Download the raw sequencing reads from the link provided in the DOWNLOAD_DATA.md file (or your course portal).

    Move the .fastq.gz files into the 00_data/raw_reads/ folder.

    Move your reference genome (e.g., reference.fasta) into the 00_data/reference/ folder.

Step 1.3: Expected Directory Tree
Verify your workspace matches this exact tree before proceeding:
text

genomic_pipeline/
│
├── README.md                  # This documentation
│
├── 01_scripts/                # All executable bash scripts
│   ├── run_all.sh             # Master script to execute the full pipeline
│   ├── 00_qc.sh               # FastQC & MultiQC
│   ├── 01_trimming.sh         # Adapter/Quality trimming using fastp
│   ├── 02_alignment.sh        # BWA-MEM and Samtools
│   ├── 03_variant_calling.sh  # BCFtools mpileup & call
│   ├── 04_consensus.sh        # BCFtools consensus
│   └── 05_msa.sh              # MAFFT alignment
│
├── 00_data/                   # IMMUTABLE INPUT DATA (Never edit files here)
│   ├── raw_reads/             # Raw paired-end FASTQ files
│   └── reference/             # Reference genome (reference.fasta)
│
├── 02_results/                # ALL GENERATED OUTPUTS
│   ├── 01_qc/                 # HTML QC reports
│   ├── 02_trimmed/            # Cleaned FASTQ files
│   ├── 03_alignment/          # Sorted BAM files
│   ├── 04_variants/           # Compressed VCF files
│   ├── 05_consensus/          # Consensus FASTA files
│   └── 06_msa/                # Final alignment.fasta
│
└── 03_logs/                   # Execution logs (optional)

🛠️ 2. Environment Configuration (Conda)

This pipeline utilizes three separate Conda environments to prevent software dependency conflicts.

Run these commands in your terminal to install the software:
bash

# 1. Environment for Quality Control & Trimming
conda create -n qc_env -c bioconda -c conda-forge fastqc multiqc fastp -y

# 2. Environment for Alignment
conda create -n bwa_env -c bioconda bwa samtools -y

# 3. Environment for Variant Calling & MSA
conda create -n variant_msa_env -c bioconda bcftools tabix bgzip mafft -y

🚶 3. The "Crawl" Phase: Manual Execution (Single Sample)

Before using the automated scripts, you must run the pipeline manually for one single sample (e.g., ARH2440) to understand exactly what each tool does.

Make sure you are in the root genomic_pipeline/ directory.
Step 0: Quality Control

Check the raw data quality.
bash

conda activate qc_env
fastqc 00_data/raw_reads/ARH2440_R1.fastq.gz -o 02_results/01_qc/
multiqc 02_results/01_qc/ -o 02_results/01_qc/

Step 1: Read Trimming

Remove adapters and low-quality bases.
bash

fastp -i 00_data/raw_reads/ARH2440_R1.fastq.gz \
      -I 00_data/raw_reads/ARH2440_R2.fastq.gz \
      -o 02_results/02_trimmed/ARH2440_R1_trimmed.fastq.gz \
      -O 02_results/02_trimmed/ARH2440_R2_trimmed.fastq.gz \
      -h 02_results/02_trimmed/ARH2440_fastp.html

Step 2: Read Alignment

Map the clean reads to the reference genome.
(Switch to the bwa_env environment).
bash

conda deactivate
conda activate bwa_env

# 1. Index the reference (only needs to be done once)
bwa index 00_data/reference/reference.fasta

# 2. Align the reads
bwa mem 00_data/reference/reference.fasta \
        02_results/02_trimmed/ARH2440_R1_trimmed.fastq.gz \
        02_results/02_trimmed/ARH2440_R2_trimmed.fastq.gz > 02_results/03_alignment/ARH2440.sam

# 3. Convert to BAM, sort, and index
samtools view -b 02_results/03_alignment/ARH2440.sam > 02_results/03_alignment/ARH2440.bam
samtools sort 02_results/03_alignment/ARH2440.bam -o 02_results/03_alignment/ARH2440.sorted.bam
samtools index 02_results/03_alignment/ARH2440.sorted.bam

Step 3 & 4: Variant Calling & Consensus

Find mutations and build the consensus genome.
(Switch to the variant_msa_env environment).
bash

conda deactivate
conda activate variant_msa_env

# 1. Call variants
bcftools mpileup -a AD,DP -f 00_data/reference/reference.fasta 02_results/03_alignment/ARH2440.sorted.bam | \
bcftools call -mv -Oz -o 02_results/04_variants/ARH2440_variants.vcf.gz

# 2. Index the VCF
tabix -p vcf 02_results/04_variants/ARH2440_variants.vcf.gz

# 3. Create the Consensus FASTA
bcftools consensus -f 00_data/reference/reference.fasta \
                   -o 02_results/05_consensus/ARH2440_consensus.fasta \
                   02_results/04_variants/ARH2440_variants.vcf.gz

Step 5: Multiple Sequence Alignment (MSA)

Align your consensus genome with another sample. (You need at least two FASTA files for this).
bash

mafft 02_results/05_consensus/ARH2440_consensus.fasta \
      02_results/05_consensus/ARH2464_consensus.fasta > 02_results/06_msa/alignment.fasta

🏃 4. The "Run" Phase: Automated Pipeline (Multiple Samples)

Now that you understand the manual steps, you can use the automated scripts to process all your samples at once.
Option A: Fully Automated (Recommended)

The run_all.sh master script automatically activates the correct environments, loops through all samples, and executes the scripts sequentially.

    Ensure you are in the root genomic_pipeline/ directory.

    Customize the Environments: Open 01_scripts/run_all.sh in a text editor (like nano) and look at the top 3 lines. If your Conda environments are named differently, change them here:
    bash

    ENV_QC="qc_env"               
    ENV_ALIGN="bwa_env"           
    ENV_VARIANT="variant_msa_env" 

    Run the master script:
    bash

    bash 01_scripts/run_all.sh

    Monitor the terminal output. The final alignment will be generated in 02_results/06_msa/alignment.fasta.

Option B: Step-by-Step Execution (Multiple Samples)

If you want to watch the pipeline process multiple samples step-by-step, run the scripts manually in order. Make sure you are in the root genomic_pipeline/ directory.

Step 0 & 1: Quality Control & Trimming
bash

conda activate qc_env
bash 01_scripts/00_qc.sh
bash 01_scripts/01_trimming.sh
conda deactivate

Step 2: Read Alignment
bash

conda activate bwa_env
bash 01_scripts/02_alignment.sh
conda deactivate

Step 3 & 4: Variant Calling & Consensus Generation
bash

conda activate variant_msa_env
bash 01_scripts/03_variant_calling.sh
bash 01_scripts/04_consensus.sh
conda deactivate

Step 5: Multiple Sequence Alignment (MSA)
bash

conda activate variant_msa_env
bash 01_scripts/05_msa.sh
conda deactivate

🔍 5. Visualizing the Results

The final alignment (alignment.fasta) is a text-based file containing gapped sequences. To interpret the biological meaning (e.g., identifying conserved regions or lineage-specific SNPs), open this file in a visualization tool:

    Jalview: Download from jalview.org

    MEGA: Download from megasoftware.net

🚑 6. Troubleshooting & Maintenance

    Missing FASTQ Files: If the script fails at Step 0 or 1, verify your raw files are inside 00_data/raw_reads/ and are named correctly (e.g., _R1.fastq.gz). Note: This folder must contain the original RAW reads, not pre-trimmed files.

    Command Not Found: This means you forgot to activate the correct Conda environment. Check the conda activate commands in the Step-by-Step section.

    Low Mapping Rate: If samtools flagstat (in Step 2) reports a mapping rate below 80%, check your FastQC reports. You may need to increase the stringency of your trimming parameters or ensure you are using the correct reference genome for your organism.

    MAFFT Errors: Ensure you have at least two consensus FASTA files inside 02_results/05_consensus/ before running the MSA script. MAFFT will fail if it only finds one sequence. For meaningful biological comparisons (like building a phylogenetic tree), you typically need three or more sequences.
