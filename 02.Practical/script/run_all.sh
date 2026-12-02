#!/bin/bash

# =====================================================================
# MASTER SCRIPT: Run the entire pipeline from start to finish
# =====================================================================
# This script automates the entire workflow by running all 6 scripts
# and switching between the 4 required conda environments.
# =====================================================================

# Enable conda activation inside the script
eval "$(conda shell.bash hook)"

echo "=================================================="
echo "STARTING FULL BIOINFORMATICS PIPELINE"
echo "=================================================="

# ---------------------------------------------------------
# PART 1: Quality Control (qc_env)
# ---------------------------------------------------------
echo ">>> STEP 0: Quality Control (Activating qc_env)"
conda activate qc_env
bash 01_scripts/00_qc.sh
if [ $? -ne 0 ]; then echo "Step 0 failed. Stopping."; exit 1; fi
conda deactivate

# ---------------------------------------------------------
# PART 2: Read Trimming (trim_env)
# ---------------------------------------------------------
echo ">>> STEP 1: Read Trimming (Activating trim_env)"
conda activate trim_env
bash 01_scripts/01_trimming.sh
if [ $? -ne 0 ]; then echo "Step 1 failed. Stopping."; exit 1; fi
conda deactivate

# ---------------------------------------------------------
# PART 3: Read Alignment (bwa_env)
# ---------------------------------------------------------
echo ">>> STEP 2: Read Alignment (Activating bwa_env)"
conda activate bwa_env
bash 01_scripts/02_alignment.sh
if [ $? -ne 0 ]; then echo "Step 2 failed. Stopping."; exit 1; fi
conda deactivate

# ---------------------------------------------------------
# PART 4: Variant Calling & Consensus (variant_msa_env)
# ---------------------------------------------------------
echo ">>> STEP 3: Variant Calling (Activating variant_msa_env)"
conda activate variant_msa_env
bash 01_scripts/03_variant_calling.sh
if [ $? -ne 0 ]; then echo "Step 3 failed. Stopping."; exit 1; fi

echo ">>> STEP 4: Consensus Generation"
bash 01_scripts/04_consensus.sh
if [ $? -ne 0 ]; then echo "Step 4 failed. Stopping."; exit 1; fi
conda deactivate

# ---------------------------------------------------------
# PART 5: Multiple Sequence Alignment (variant_msa_env)
# ---------------------------------------------------------
echo ">>> STEP 5: Multiple Sequence Alignment (Activating variant_msa_env)"
conda activate variant_msa_env
bash 01_scripts/05_msa.sh
if [ $? -ne 0 ]; then echo "Step 5 failed. Stopping."; exit 1; fi
conda deactivate

echo "=================================================="
echo "🎉 PIPELINE COMPLETE!"
echo "Check the '02_results/06_msa/' folder for your final alignment."
echo "=================================================="
