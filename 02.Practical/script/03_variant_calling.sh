#!/bin/bash

# =====================================================================
# SCRIPT 3: VARIANT CALLING
# =====================================================================
# ⚠️ ENVIRONMENT: Run this in 'variant_msa_env'
# =====================================================================

# --- SET YOUR PATHS HERE ---
REF="00_data/reference/reference.fasta"
BAM_DIR="02_results/03_alignment/"
OUT_DIR="02_results/04_variants/"

# ---------------------------------------------------------------------
mkdir -p "$OUT_DIR"

echo "Starting Variant Calling..."
echo "Looking for BAM files in: $BAM_DIR"

for BAM_FILE in "$BAM_DIR"*.sorted.bam
do
    if [ ! -f "$BAM_FILE" ]; then
        echo "ERROR: No .sorted.bam files found in $BAM_DIR"
        exit 1
    fi

    SAMPLE=$(basename "$BAM_FILE" .sorted.bam)
    
    echo "--------------------------------------------------"
    echo "Calling variants for: $SAMPLE"
    
    # Run mpileup and call
    bcftools mpileup -a AD,DP -f "$REF" "$BAM_FILE" | \
    bcftools call -mv -Oz -o "${OUT_DIR}${SAMPLE}_variants.vcf.gz"
    
    # Index the VCF
    tabix -p vcf "${OUT_DIR}${SAMPLE}_variants.vcf.gz"
    
    echo "  -> Success! Saved to ${OUT_DIR}${SAMPLE}_variants.vcf.gz"
done

echo "Variant calling complete!"
