
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 04: PCR Duplicate Marking using GATK
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 04: GATK MARK DUPLICATES"
echo "=========================================="

# Input sorted BAM
INPUT_BAM="results/align/NA12878.sorted.bam"

# Output deduplicated BAM
OUTPUT_BAM="results/align/NA12878.dedup.bam"

# Duplicate metrics
METRICS="results/align/NA12878.dup_metrics.txt"

# Check input
if [[ ! -f "$INPUT_BAM" ]]; then
    echo "ERROR: Input BAM not found: $INPUT_BAM"
    exit 1
fi

# Check GATK
if ! command -v gatk >/dev/null 2>&1; then
    echo "ERROR: GATK is not installed or not in PATH."
    exit 1
fi

# Mark duplicates
gatk MarkDuplicates \
    -I "$INPUT_BAM" \
    -O "$OUTPUT_BAM" \
    -M "$METRICS" \
    --CREATE_INDEX true

echo "=========================================="
echo " DUPLICATE MARKING COMPLETED"
echo "=========================================="

echo "Output BAM: $OUTPUT_BAM"
echo "Duplicate metrics: $METRICS"
