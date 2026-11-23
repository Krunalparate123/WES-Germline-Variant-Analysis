
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 01: Quality Control using FastQC
# Reference: GRCh37 | Chromosome 22
# ==========================================================

set -Eeuo pipefail

# Move to project directory
PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 01: FASTQC QUALITY CONTROL"
echo "=========================================="

# Input files
RAW_R1="data/raw/NA12878_R1.fastq.gz"
RAW_R2="data/raw/NA12878_R2.fastq.gz"

TRIMMED_R1="data/trimmed/NA12878_R1_trimmed.fastq.gz"
TRIMMED_R2="data/trimmed/NA12878_R2_trimmed.fastq.gz"

# Output directories
RAW_OUT="results/fastqc"
TRIMMED_OUT="results/fastqc_trimmed"

mkdir -p "$RAW_OUT" "$TRIMMED_OUT"

# Check input files
for file in "$RAW_R1" "$RAW_R2" "$TRIMMED_R1" "$TRIMMED_R2"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check FastQC installation
if ! command -v fastqc >/dev/null 2>&1; then
    echo "ERROR: FastQC is not installed or not in PATH."
    exit 1
fi

# Quality control of raw reads
echo "[1/2] Running FastQC on raw reads..."

fastqc -t 2 -o "$RAW_OUT" \
    "$RAW_R1" "$RAW_R2"

# Quality control of trimmed reads
echo "[2/2] Running FastQC on trimmed reads..."

fastqc -t 2 -o "$TRIMMED_OUT" \
    "$TRIMMED_R1" "$TRIMMED_R2"

echo "=========================================="
echo " FASTQC QUALITY CONTROL COMPLETED"
echo "=========================================="

echo "Raw reports: $RAW_OUT"
echo "Trimmed reports: $TRIMMED_OUT"

