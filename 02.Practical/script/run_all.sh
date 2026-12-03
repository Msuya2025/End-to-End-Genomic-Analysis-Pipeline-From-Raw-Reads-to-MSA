#!/bin/bash

# =====================================================================
# MASTER SCRIPT: Run the entire pipeline from start to finish
# =====================================================================

# =====================================================================
# ⚠️ SET YOUR ENVIRONMENTS HERE (EDIT THESE 3 LINES)
# =====================================================================
# Look at the names of the environments you already have installed 
# (you can check by typing: conda env list). 
# Replace the names below with YOUR actual environment names.

ENV_QC="qc_env"               # Environment with fastqc, multiqc, fastp
ENV_ALIGN="bwa_env"           # Environment with bwa, samtools
ENV_VARIANT="variant_msa_env" # Environment with bcftools, tabix, mafft

# =====================================================================
# DO NOT EDIT BELOW THIS LINE
# =====================================================================

# Enable conda activation inside the script
eval "$(conda shell.bash hook)"

echo "=================================================="
echo "STARTING FULL BIOINFORMATICS PIPELINE"
echo "Using Environments: $ENV_QC | $ENV_ALIGN | $ENV_VARIANT"
echo "=================================================="

# ---------------------------------------------------------
# PART 1: Quality Control & Trimming
# ---------------------------------------------------------
echo ""
echo ">>> STEP 0 & 1: QC & Trimming (Activating $ENV_QC)"
conda activate "$ENV_QC"
if [ $? -ne 0 ]; then echo "ERROR: Could not activate $ENV_QC. Check the name."; exit 1; fi

bash 01_scripts/00_qc.sh
if [ $? -ne 0 ]; then echo "Step 0 failed. Stopping."; exit 1; fi

bash 01_scripts/01_trimming.sh
if [ $? -ne 0 ]; then echo "Step 1 failed. Stopping."; exit 1; fi
conda deactivate

# ---------------------------------------------------------
# PART 2: Read Alignment
# ---------------------------------------------------------
echo ""
echo ">>> STEP 2: Read Alignment (Activating $ENV_ALIGN)"
conda activate "$ENV_ALIGN"
if [ $? -ne 0 ]; then echo "ERROR: Could not activate $ENV_ALIGN. Check the name."; exit 1; fi

bash 01_scripts/02_alignment.sh
if [ $? -ne 0 ]; then echo "Step 2 failed. Stopping."; exit 1; fi
conda deactivate

# ---------------------------------------------------------
# PART 3: Variant Calling, Consensus & MSA
# ---------------------------------------------------------
echo ""
echo ">>> STEP 3, 4 & 5: Variants, Consensus & MSA (Activating $ENV_VARIANT)"
conda activate "$ENV_VARIANT"
if [ $? -ne 0 ]; then echo "ERROR: Could not activate $ENV_VARIANT. Check the name."; exit 1; fi

bash 01_scripts/03_variant_calling.sh
if [ $? -ne 0 ]; then echo "Step 3 failed. Stopping."; exit 1; fi

bash 01_scripts/04_consensus.sh
if [ $? -ne 0 ]; then echo "Step 4 failed. Stopping."; exit 1; fi

bash 01_scripts/05_msa.sh
if [ $? -ne 0 ]; then echo "Step 5 failed. Stopping."; exit 1; fi
conda deactivate

echo ""
echo "=================================================="
echo "🎉 PIPELINE COMPLETE!"
echo "Check the '02_results/06_msa/' folder for your final alignment."
echo "=================================================="
