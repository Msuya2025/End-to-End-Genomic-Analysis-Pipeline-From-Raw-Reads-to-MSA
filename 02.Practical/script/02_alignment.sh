#!/bin/bash

# =====================================================================
# SCRIPT 2: READ ALIGNMENT
# =====================================================================
# ⚠️ ENVIRONMENT: Run this in 'bwa_env'
# =====================================================================

# --- SET YOUR PATHS HERE ---
REF="00_data/reference/reference.fasta"
TRIM_DIR="02_results/02_trimmed/"
OUT_DIR="02_results/03_alignment/"

# ---------------------------------------------------------------------
mkdir -p "$OUT_DIR"

echo "Starting Read Alignment..."
echo "Reference: $REF"

# 1. Index the reference genome (if not already done)
if [ ! -f "${REF}.bwt" ]; then
    echo "Indexing reference genome..."
    bwa index "$REF"
fi

# 2. Loop through trimmed R1 files
for R1 in "$TRIM_DIR"*_R1_trimmed.fastq.gz
do
    if [ ! -f "$R1" ]; then
        echo "ERROR: No trimmed R1 files found in $TRIM_DIR"
        exit 1
    fi

    R2="${R1/_R1_trimmed.fastq.gz/_R2_trimmed.fastq.gz}"
    SAMPLE=$(basename "$R1" _R1_trimmed.fastq.gz)
    
    echo "--------------------------------------------------"
    echo "Aligning sample: $SAMPLE"
    
    # 3. Run BWA-MEM and pipe to Samtools
    bwa mem "$REF" "$R1" "$R2" | \
        samtools view -b - | \
        samtools sort -o "${OUT_DIR}${SAMPLE}.sorted.bam" -
    
    # 4. Index the BAM file
    samtools index "${OUT_DIR}${SAMPLE}.sorted.bam"
    
    echo "  -> Success! Saved ${OUT_DIR}${SAMPLE}.sorted.bam"
done

echo "Alignment complete!"
