
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 02: Read Trimming using fastp
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 02: READ TRIMMING USING FASTP"
echo "=========================================="

# Input FASTQ files
RAW_R1="data/raw/NA12878_R1.fastq.gz"
RAW_R2="data/raw/NA12878_R2.fastq.gz"

# Output trimmed FASTQ files
TRIMMED_R1="data/trimmed/NA12878_R1_trimmed.fastq.gz"
TRIMMED_R2="data/trimmed/NA12878_R2_trimmed.fastq.gz"

# Create output directories
mkdir -p data/trimmed results/fastp

# Check input files
for file in "$RAW_R1" "$RAW_R2"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check fastp installation
if ! command -v fastp >/dev/null 2>&1; then
    echo "ERROR: fastp is not installed or not in PATH."
    exit 1
fi

# Run paired-end read trimming
fastp \
    -i "$RAW_R1" \
    -I "$RAW_R2" \
    -o "$TRIMMED_R1" \
    -O "$TRIMMED_R2" \
    --qualified_quality_phred 20 \
    --cut_front \
    --cut_tail \
    --cut_window_size 4 \
    --cut_mean_quality 20 \
    --length_required 30 \
    --detect_adapter_for_pe \
    --thread 2 \
    --html results/fastp/NA12878_fastp.html \
    --json results/fastp/NA12878_fastp.json

echo "=========================================="
echo " FASTP READ TRIMMING COMPLETED"
echo "=========================================="

echo "Trimmed R1: $TRIMMED_R1"
echo "Trimmed R2: $TRIMMED_R2"
echo "Fastp HTML report: results/fastp/NA12878_fastp.html"
echo "Fastp JSON report: results/fastp/NA12878_fastp.json"
