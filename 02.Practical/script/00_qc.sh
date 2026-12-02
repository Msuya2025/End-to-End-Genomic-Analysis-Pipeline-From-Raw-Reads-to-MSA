#!/bin/bash

# =====================================================================
# SCRIPT 0: QUALITY CONTROL
# =====================================================================
# ⚠️ ENVIRONMENT: Run this in 'qc_env'
# =====================================================================

# --- SET YOUR PATHS HERE ---
RAW_DIR="00_data/raw_reads/"
OUT_DIR="02_results/01_qc/"

# ---------------------------------------------------------------------
mkdir -p "$OUT_DIR"

echo "Starting Quality Control..."
echo "Looking for FASTQ files in: $RAW_DIR"

# Run FastQC on all fastq files
fastqc "$RAW_DIR"*.fastq.gz -o "$OUT_DIR"

# Run MultiQC to aggregate the results
multiqc "$OUT_DIR" -o "$OUT_DIR"

echo "QC complete! Check the HTML reports in $OUT_DIR"
