
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 05: Base Quality Score Recalibration (BQSR)
# Tool: GATK
# Reference: GRCh37 chromosome 22
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 05: BASE QUALITY SCORE RECALIBRATION"
echo "=========================================="

# Input files
REFERENCE="data/ref/chr22.fa"
INPUT_BAM="results/align/NA12878.dedup.bam"
KNOWN_SITES="data/known/dbsnp_chr22.match.vcf.gz"

# Output files
RECAL_TABLE="results/align/NA12878.recal.table"
RECAL_BAM="results/align/NA12878.recal.bam"

# Check required input files
for file in "$REFERENCE" "$INPUT_BAM" "$KNOWN_SITES"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check GATK
if ! command -v gatk >/dev/null 2>&1; then
    echo "ERROR: GATK is not installed or not in PATH."
    exit 1
fi

# Step 1: Build recalibration model
echo "[1/2] Running BaseRecalibrator..."

gatk BaseRecalibrator \
    -R "$REFERENCE" \
    -I "$INPUT_BAM" \
    --known-sites "$KNOWN_SITES" \
    -O "$RECAL_TABLE"

# Step 2: Apply recalibration
echo "[2/2] Running ApplyBQSR..."

gatk ApplyBQSR \
    -R "$REFERENCE" \
    -I "$INPUT_BAM" \
    --bqsr-recal-file "$RECAL_TABLE" \
    -O "$RECAL_BAM"

echo "=========================================="
echo " BQSR COMPLETED"
echo "=========================================="

echo "Recalibration table: $RECAL_TABLE"
echo "Recalibrated BAM: $RECAL_BAM"
