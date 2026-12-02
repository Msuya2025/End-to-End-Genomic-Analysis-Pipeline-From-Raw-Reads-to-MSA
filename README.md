markdown

# 🧬 End-to-End Genomic Analysis Pipeline: From Raw Reads to MSA

## 📌 Project Objective
This repository provides a robust, modular, and automated bioinformatics pipeline designed for teaching and executing a complete genomic analysis. The pipeline takes raw Illumina paired-end sequencing reads (FASTQ) and processes them through Quality Control, Trimming, Read Alignment, Variant Calling, Consensus Generation, and Multiple Sequence Alignment (MSA).

The primary goal is to demonstrate the application of strict quality standards at every step to ensure the reliability and reproducibility of downstream biological interpretations, such as outbreak tracking and phylogenetic analysis.

---

## 📂 Directory Architecture
To ensure reproducibility and prevent path errors, all scripts are hardcoded to expect a standardized directory structure. Before running any scripts, verify your workspace matches this exact tree:

```text
genomic_pipeline/
│
├── README.md                  # This documentation
├── run_all.sh                 # Master script to execute the full pipeline
│
├── 00_data/                   # IMMUTABLE INPUT DATA (Never edit files here)
│   ├── raw_reads/             # Raw paired-end FASTQ files (e.g., sample_R1.fastq.gz)
│   └── reference/             # Reference genome (reference.fasta) and optional GFF3
│
├── 01_scripts/                # All executable bash scripts
│   ├── 00_qc.sh               # FastQC & MultiQC
│   ├── 01_trimming.sh         # Adapter/Quality trimming using fastp
│   ├── 02_alignment.sh        # BWA-MEM and Samtools
│   ├── 03_variant_calling.sh  # BCFtools mpileup & call
│   ├── 04_consensus.sh        # BCFtools consensus
│   └── 05_msa.sh              # MAFFT alignment
│
├── 02_results/                # ALL GENERATED OUTPUTS
│   ├── 01_qc/                 # HTML QC reports
│   ├── 02_trimmed/            # Cleaned FASTQ files
│   ├── 03_alignment/          # Sorted BAM files (.bam, .bai)
│   ├── 04_variants/           # Compressed VCF files (.vcf.gz, .tbi)
│   ├── 05_consensus/          # Consensus FASTA files
│   └── 06_msa/                # Final multiple sequence alignment.fasta
│
└── 03_logs/                   # Execution logs (optional)

Quick Setup Command: (Run this in Git Bash/WSL to auto-generate the folder tree)
bash

mkdir -p genomic_pipeline/{00_data/{raw_reads,reference},01_scripts,02_results/{01_qc,02_trimmed,03_alignment,04_variants,05_consensus,06_msa},03_logs}

🛠️ Environment Configuration (Conda)

This pipeline utilizes four separate Conda environments to prevent software dependency conflicts. You must install these before running the pipeline.

Run the following commands in your terminal:
bash

# 1. Environment for Quality Control (FastQC & MultiQC)
conda create -n qc_env -c bioconda -c conda-forge fastqc multiqc

# 2. Environment for Read Trimming (using fastp)
conda create -n trim_env -c bioconda fastp

# 3. Environment for Alignment (BWA & Samtools)
conda create -n bwa_env -c bioconda bwa samtools

# 4. Environment for Variant Calling, Consensus & MSA
conda create -n variant_msa_env -c bioconda bcftools tabix bgzip mafft

🚀 Execution Workflow

You have two options for running this pipeline.
Option A: Fully Automated (Recommended)

The run_all.sh master script will automatically activate the correct environments, execute the scripts sequentially, and generate all outputs.

    Navigate to the root genomic_pipeline/ directory.

    Run the master script:
    bash

    bash run_all.sh

    Monitor the terminal output. The final alignment will be generated in 02_results/06_msa/alignment.fasta.

Option B: Step-by-Step Execution

If you are learning the pipeline and wish to observe the outputs at each stage, execute the scripts manually using the correct environments.

Step 0: Quality Control
bash

conda activate qc_env
bash 01_scripts/00_qc.sh
conda deactivate

Output: FastQC reports and aggregated MultiQC HTML file in 02_results/01_qc/.

Step 1: Read Trimming
bash

conda activate trim_env
bash 01_scripts/01_trimming.sh
conda deactivate

Output: Trimmed FASTQ files in 02_results/02_trimmed/.

Step 2: Read Alignment
bash

conda activate bwa_env
bash 01_scripts/02_alignment.sh
conda deactivate

Output: Sorted, indexed BAM files in 02_results/03_alignment/.

Step 3 & 4: Variant Calling & Consensus Generation
bash

conda activate variant_msa_env
bash 01_scripts/03_variant_calling.sh
bash 01_scripts/04_consensus.sh
conda deactivate

Outputs: Compressed VCFs (02_results/04_variants/) and Consensus FASTAs (02_results/05_consensus/).

Step 5: Multiple Sequence Alignment (MSA)
bash

conda activate variant_msa_env
bash 01_scripts/05_msa.sh
conda deactivate

Output: Final MSA file in 02_results/06_msa/alignment.fasta.
🔍 Visualizing the Results

The final alignment (alignment.fasta) is a text-based file containing gapped sequences. To interpret the biological meaning (e.g., identifying conserved regions or lineage-specific SNPs), open this file in a visualization tool:

    Jalview: Download from jalview.org

    MEGA: Download from megasoftware.net

🚑 Troubleshooting & Maintenance

    Missing FASTQ Files: If the script fails at Step 0 or 1, verify your raw files are inside 00_data/raw_reads/ and are named correctly (e.g., _R1_001.fastq.gz).

    Command Not Found: This means you forgot to activate the correct Conda environment. Check the conda activate commands in the Step-by-Step section.

    Low Mapping Rate: If samtools flagstat (in Step 2) reports a mapping rate below 80%, check your FastQC reports. You may need to increase the stringency of your trimming parameters or ensure you are using the correct reference genome for your organism.

    MAFFT Errors: Ensure you have at least two consensus FASTA files inside 02_results/05_consensus/ before running the MSA script. MAFFT will fail if it only finds one sequence. For meaningful biological comparisons (like building a phylogenetic tree), you typically need three or more sequences.
