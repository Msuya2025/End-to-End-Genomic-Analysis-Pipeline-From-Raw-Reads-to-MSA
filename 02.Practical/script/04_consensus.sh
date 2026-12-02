#!/bin/bash

# =====================================================================
# SCRIPT 4: CONSENSUS GENERATION
# =====================================================================
# ⚠️ ENVIRONMENT: Run this in 'variant_msa_env'
# =====================================================================

# --- SET YOUR PATHS HERE ---
REF="00_data/reference/reference.fasta"
VCF_DIR="02_results/04_variants/"
OUT_DIR="02_results/05_consensus/"

# ---------------------------------------------------------------------
mkdir -p "$OUT_DIR"

echo "Generating Consensus Sequences..."
echo "Looking for VCFs in: $VCF_DIR"

for VCF_FILE in "$VCF_DIR"*.vcf.gz
do
    if [ ! -f "$VCF_FILE" ]; then
        echo "ERROR: No .vcf.gz files found in $VCF_DIR"
        exit 1
    fi

    SAMPLE=$(basename "$VCF_FILE" _variants.vcf.gz)
    
    echo "--------------------------------------------------"
    echo "Creating consensus for: $SAMPLE"
    
    bcftools consensus -f "$REF" -o "${OUT_DIR}${SAMPLE}_consensus.fasta" "$VCF_FILE"
    
    echo "  -> Success! Saved to ${OUT_DIR}${SAMPLE}_consensus.fasta"
done

echo "Consensus generation complete!"
