#!/bin/bash

# =====================================================================
# SCRIPT 5: MULTIPLE SEQUENCE ALIGNMENT (MSA)
# =====================================================================
# ⚠️ ENVIRONMENT: Run this in 'variant_msa_env'
# =====================================================================

# --- SET YOUR PATHS HERE ---
INPUT_DIR="02_results/05_consensus/"
OUT_DIR="02_results/06_msa/"

# ---------------------------------------------------------------------
mkdir -p "$OUT_DIR"

echo "Preparing for Multiple Sequence Alignment..."
echo "Combining all FASTA files in $INPUT_DIR"

# Combine all consensus FASTA files into one
cat "$INPUT_DIR"*.fasta > "${OUT_DIR}all_sequences.fasta"

# Check if MAFFT is installed
if ! command -v mafft &> /dev/null; then
    echo "ERROR: MAFFT is not installed. Activate your variant_msa_env."
    exit 1
fi

echo "Running MAFFT..."
mafft "${OUT_DIR}all_sequences.fasta" > "${OUT_DIR}alignment.fasta"

echo "MSA complete! Open ${OUT_DIR}alignment.fasta in Jalview or MEGA."
