#!/bin/bash

# =====================================================================
# SCRIPT 1: READ TRIMMING
# =====================================================================
# ⚠️ ENVIRONMENT: Run this in 'trim_env'
# =====================================================================

# --- SET YOUR PATHS HERE ---
RAW_DIR="00_data/raw_reads/"
OUT_DIR="02_results/02_trimmed/"

# ---------------------------------------------------------------------
mkdir -p "$OUT_DIR"

echo "Starting Read Trimming..."
echo "Looking for raw FASTQ files in: $RAW_DIR"

# Loop through all R1 files
for R1 in "$RAW_DIR"*_R1*.fastq.gz
do
    # Check if R1 files exist
    if [ ! -f "$R1" ]; then
        echo "ERROR: No R1 files found in $RAW_DIR"
        exit 1
    fi

    # Define the R2 file based on the R1 file name
    R2="${R1/_R1/_R2}"
    
    # Extract sample name (removes path and _R1_*.fastq.gz)
    SAMPLE=$(basename "$R1" _R1*.fastq.gz)
    
    echo "--------------------------------------------------"
    echo "Processing sample: $SAMPLE"
    
    # Run fastp
    fastp -i "$R1" -I "$R2" \
          -o "${OUT_DIR}${SAMPLE}_R1_trimmed.fastq.gz" \
          -O "${OUT_DIR}${SAMPLE}_R2_trimmed.fastq.gz" \
          -h "${OUT_DIR}${SAMPLE}_fastp.html"
          
    echo "  -> Success! Trimmed files saved to $OUT_DIR"
done

echo "Trimming complete!"
